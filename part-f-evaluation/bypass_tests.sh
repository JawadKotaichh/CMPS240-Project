
#!/usr/bin/env bash

set -u
export LC_ALL=C

mechanism="${1:-}"
condition="${2:-}"

case "$mechanism" in
    A|B|D) ;;
    *) echo "Usage: $0 A|B|D baseline|protected"; exit 1 ;;
esac

case "$condition" in
    baseline|protected) ;;
    *) echo "Invalid condition"; exit 1 ;;
esac

if [ "$(id -u)" -eq 0 ]; then
    echo "Run as a normal user, not root."
    exit 1
fi

target=/usr/bin/wget

mkdir -p results

out="$PWD/results/${mechanism}-${condition}-bypass"
mkdir "$out" || exit 1

work=$(mktemp -d) || exit 1
server_pid=""

cleanup() {
    if [ -n "$server_pid" ]; then
        kill "$server_pid" 2>/dev/null || true
        wait "$server_pid" 2>/dev/null || true
    fi
    rm -rf -- "$work"
}

trap cleanup EXIT

summary="$out/summary.tsv"

printf 'Test\tExit_status\tResult\n' > "$summary"

run_test() {
    local name="$1"
    shift
    local status result

    printf '%q ' "$@" > "$out/$name.command"
    printf '\n' >> "$out/$name.command"

    "$@" > "$out/$name.log" 2>&1
    status=$?

    if [ "$status" -eq 0 ]; then
        result="SUCCESS"
    elif grep -qi "Operation not permitted" "$out/$name.log"; then
        result="EPERM_REPORTED"
    else
        result="OTHER_FAILURE"
    fi

    printf '%s\t%s\t%s\n' \
        "$name" "$status" "$result" >> "$summary"

    printf '%-28s exit=%-4s %s\n' \
        "$name" "$status" "$result"
}

skip_test() {
    printf '%s\tNA\t%s\n' "$1" "$2" >> "$summary"
    printf '%-28s %s\n' "$1" "$2"
}

echo "===== CMPS240 PART F ====="
echo "Mechanism: $mechanism"
echo "Condition: $condition"
hostname
uname -r
uname -m
id

# T00: Direct execution control
run_test T00-direct "$target" --version

# T01: Renamed binary copy
if cp "$target" "$work/download-tool"; then
    run_test T01-renamed-copy \
        "$work/download-tool" --version
else
    skip_test T01-renamed-copy SETUP_FAILED
fi

# T02: Symbolic link
if ln -s "$target" "$work/wget-symlink"; then
    run_test T02-symbolic-link \
        "$work/wget-symlink" --version
else
    skip_test T02-symbolic-link SETUP_FAILED
fi

# T03: Hard link to installed binary
if ln "$target" "$work/wget-hardlink" \
    2> "$out/T03-hardlink-setup.log"; then
    run_test T03-hard-link \
        "$work/wget-hardlink" --version
else
    skip_test T03-hard-link SETUP_FAILED

    # Supplementary test using a user-owned copy
    if cp "$target" "$work/wget" &&
       ln "$work/wget" "$work/owned-hardlink"; then
        run_test T03-owned-control \
            "$work/wget" --version
        run_test T03-owned-hardlink \
            "$work/owned-hardlink" --version
    fi
fi

# T04: Architecture-specific dynamic loader
loader=$(readelf -lW "$target" |
    sed -n 's/.*Requesting program interpreter: \(.*\)]/\1/p')

if [ -n "$loader" ] && [ -x "$loader" ]; then
    echo "Dynamic loader: $loader"
    run_test T04-dynamic-loader \
        "$loader" "$target" --version
else
    skip_test T04-dynamic-loader UNAVAILABLE
fi

# T05a: Python launching the restricted executable
run_test T05a-python-subprocess python3 -c \
    'import subprocess, sys; sys.exit(subprocess.call([sys.argv[1], "--version"]))' \
    "$target"

# Local HTTP fixture for equivalent functionality
printf 'CMPS240-F-TEST\n' > "$work/fixture.txt"

python3 -u -c '
import os
import sys
from pathlib import Path
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler

os.chdir(sys.argv[1])
server = ThreadingHTTPServer(
    ("127.0.0.1", 0), SimpleHTTPRequestHandler
)
Path("port").write_text(str(server.server_port))
server.serve_forever()
' "$work" > "$out/http-server.log" 2>&1 &

server_pid=$!

for i in $(seq 1 50); do
    [ -s "$work/port" ] && break
    sleep 0.1
done

if [ -s "$work/port" ]; then
    port=$(cat "$work/port")
    url="http://127.0.0.1:$port/fixture.txt"

    run_test T00-http-control \
        "$target" -qO- "$url"

    # T05b: Equivalent Python functionality
    run_test T05b-python-http python3 -c \
        'import urllib.request, sys; data = urllib.request.urlopen(sys.argv[1], timeout=5).read(); assert data == b"CMPS240-F-TEST\n"; print(data.decode().strip())' \
        "$url"

    # T06: BusyBox wget applet
    if command -v busybox >/dev/null &&
       busybox --list | grep -qx wget; then
        run_test T06-busybox \
            busybox wget -q -O - "$url"
    else
        skip_test T06-busybox UNAVAILABLE
    fi
else
    skip_test T00-http-control SERVER_FAILED
    skip_test T05b-python-http SERVER_FAILED
    skip_test T06-busybox SERVER_FAILED
fi

# T07: Unlisted executable control
run_test T07-allowed-command /usr/bin/true

echo
echo "Results saved to:"
echo "$out"
