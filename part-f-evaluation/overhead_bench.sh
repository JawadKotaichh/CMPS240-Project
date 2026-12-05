#!/usr/bin/env bash
LABEL="${1:-unknown}"
N=1000

echo "=== Overhead Benchmark: $LABEL (N=$N execs of /bin/true) ==="
echo "Host: $(hostname) | Kernel: $(uname -r)"

python3 - "$N" << 'PY'
import subprocess, sys, time
n = int(sys.argv[1])
t0 = time.perf_counter()
for _ in range(n):
    subprocess.run(["/bin/true"], check=True)
t1 = time.perf_counter()
total_ms = (t1 - t0) * 1000
per_exec_us = (t1 - t0) * 1e6 / n
print(f"Total: {total_ms:.2f} ms | Avg per exec: {per_exec_us:.1f} us")
PY
