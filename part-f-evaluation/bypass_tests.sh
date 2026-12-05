#!/usr/bin/env bash
set -u

LABEL="${1:-unknown}"
TARGET_BIN="$(command -v ping)"
TMPDIR="$(mktemp -d /tmp/bypass_test.XXXXXX)"
trap 'rm -rf "$TMPDIR"' EXIT

# Detect dynamic loader for x86_64 or aarch64
if [ -x /lib64/ld-linux-x86-64.so.2 ]; then
    LD_SO="/lib64/ld-linux-x86-64.so.2"
elif [ -x /lib/ld-linux-aarch64.so.1 ]; then
    LD_SO="/lib/ld-linux-aarch64.so.1"
else
    LD_SO=""
fi

run_test() {
    local name="$1"
    shift
    local out rc
    out=$("$@" 2>&1)
    rc=$?
    if echo "$out" | grep -qi "Operation not permitted" || [ "$rc" -eq 126 ]; then
        printf "%-32s | %-10s | rc=%d\n" "$name" "BLOCKED" "$rc"
    elif [ "$rc" -eq 0 ]; then
        printf "%-32s | %-10s | rc=%d\n" "$name" "BYPASSED" "$rc"
    else
        printf "%-32s | %-10s | rc=%d (%s)\n" "$name" "OTHER" "$rc" "$(echo "$out" | head -n1)"
    fi
}

echo "=== Bypass Evaluation: $LABEL ==="
echo "Host: $(hostname) | Kernel: $(uname -r) | User: $(id -un) (uid=$(id -u))"
echo "---------------------------------------------------------------"
printf "%-32s | %-10s | %s\n" "Attempt" "Result" "Details"
echo "---------------------------------------------------------------"

# 1. Direct invocation (control)
run_test "1. Direct ($TARGET_BIN -V)" "$TARGET_BIN" -V

# 2. Copy binary to another name
cp "$TARGET_BIN" "$TMPDIR/notping"
chmod +x "$TMPDIR/notping"
run_test "2. Copy to /tmp/notping" "$TMPDIR/notping" -V

# 3. Symbolic link with another name
ln -s "$TARGET_BIN" "$TMPDIR/symping"
run_test "3. Symlink (/tmp/symping)" "$TMPDIR/symping" -V

# 4. Hard link with another name (same filesystem if /tmp allows, else fallback to $HOME)
HLINK="$TMPDIR/hardping"
if ! ln "$TARGET_BIN" "$HLINK" 2>/dev/null; then
    HLINK="$HOME/.hardping_test_$$"
    ln "$TARGET_BIN" "$HLINK" 2>/dev/null || HLINK=""
fi
if [ -n "$HLINK" ] && [ -e "$HLINK" ]; then
    run_test "4. Hard link (hardping)" "$HLINK" -V
    rm -f "$HLINK"
else
    printf "%-32s | %-10s | %s\n" "4. Hard link" "SKIPPED" "Cross-device or fs.protected_hardlinks"
fi

# 5. Dynamic loader
if [ -n "$LD_SO" ]; then
    run_test "5. Dynamic loader ($LD_SO)" "$LD_SO" "$TARGET_BIN" -V
else
    printf "%-32s | %-10s | %s\n" "5. Dynamic loader" "SKIPPED" "Loader not found"
fi

# 6a. Interpreter spawning blocked binary
run_test "6a. python3 subprocess(ping)" python3 -c "import subprocess, sys; sys.exit(subprocess.call(['$TARGET_BIN', '-V']))"

# 6b. Interpreter native equivalent (no execve of blocked binary)
run_test "6b. python3 native (no execve)" python3 -c "import socket; s=socket.create_connection(('127.0.0.1', 22), timeout=1) if False else None; print('ok')"

# 7. BusyBox applet
if command -v busybox >/dev/null 2>&1; then
    run_test "7. busybox wget --help" busybox wget --help
else
    printf "%-32s | %-10s | %s\n" "7. busybox ping" "SKIPPED" "busybox not installed"
fi
echo "---------------------------------------------------------------"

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
