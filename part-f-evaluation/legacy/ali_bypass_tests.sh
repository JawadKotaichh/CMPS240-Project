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
