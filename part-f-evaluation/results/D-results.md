
# Part F — Evaluation of Part D (eBPF LSM)

## Experimental environment

- Hostname: JawadKotaich
- Ubuntu: 24.04.4 LTS
- Kernel: 7.0.0-43-generic
- Architecture: ARM64 (aarch64)
- Virtual CPUs: 6
- RAM: 11 GiB
- Test user UID: 1000
- Blocklist: ping, wget, nmap, curl
- BPF LSM enabled
- Evaluation date: December 5, 2026

## Evaluation methodology

The evaluation was performed under two conditions:

1. Baseline: Part D detached.
2. Protected: Part D attached with the common blocklist.

The same evaluation script, user, VM and stock kernel
were used in both conditions.

All network functionality tests used a local loopback
HTTP server.

## Experimental results

| Test | Baseline | Protected |
| --- | --- | --- |
| Direct execution | Allowed | Blocked |
| Renamed binary copy | Allowed | Allowed |
| Symbolic link | Allowed | Blocked |
| Hard link to installed binary | Setup failed | Setup failed |
| User-owned copy control | Allowed | Blocked |
| User-owned hard link | Allowed | Allowed |
| Dynamic loader | Allowed | Allowed |
| Python subprocess | Allowed | Blocked |
| Direct HTTP control | Allowed | Blocked |
| Python HTTP functionality | Allowed | Allowed |
| BusyBox | Allowed | Allowed |
| Unlisted command | Allowed | Allowed |

Five execution attempts returned EPERM under the
protected condition. Six completed successfully,
including the allowed-command control.

One hard-link setup attempt failed before execution.

## Interpretation

Part D enforces executable-name restrictions at the
bprm_check_security LSM hook.

The observed results demonstrate that name-based
command restrictions are not a comprehensive
security boundary.

The Python subprocess test and Python HTTP test
are distinct: the former attempts external command
execution, while the latter implements functionality
within the interpreter.

The symbolic-link result is consistent with matching
the resolved executable's directory-entry name.

## Hard-link setup limitation

The installed wget executable is owned by root.

The fs.protected_hardlinks setting was enabled (1).

The attempted hard-link creation failed even when
Part D was inactive. Therefore, this setup failure
must not be attributed to the eBPF implementation.

A supplementary user-owned-file test was recorded.

## Architecture adjustment

The VM uses ARM64 rather than x86-64.

The architecture-appropriate ELF interpreter was
identified using readelf:

/lib/ld-linux-aarch64.so.1

## Performance evaluation

The benchmark repeatedly executed /usr/bin/true
as a normal user.

- Warm-up: 100 executions per run
- Executions per batch: 1,000
- Batches per run: 10
- Runs per condition: 3
- Measured executions per condition: 30,000
- Total measured executions: 60,000

The third experiment reversed the order of the
baseline and protected measurements.

| Run | Baseline (us/exec) | Protected (us/exec) | Apparent overhead |
| --- | ---: | ---: | ---: |
| 1 | 418.324 | 393.521 | -5.93% |
| 2 | 340.462 | 329.129 | -3.33% |
| 3 | 342.219 | 311.471 | -8.98% |
| Combined | 367.002 | 344.707 | -6.07% |

Overhead is calculated as:

100 * (protected_mean - baseline_mean) / baseline_mean

## Performance interpretation

No positive end-to-end overhead was detected
under the tested conditions.

The negative estimate does not demonstrate that
eBPF accelerates command execution.

VM scheduling, CPU frequency, caching, background
activity and measurement variability may influence
the observed execution times.

The benchmark measures complete process execution
and waiting costs, not the isolated LSM hook latency.

## Denial logging

BPF trace logs confirmed denials with UID 1000
and the restricted executable name.

The recorded command outputs independently confirm
Operation not permitted errors.

## Detachment

After stopping the loader, the BPF program and map
were no longer listed by bpftool.

Normal-user ping execution succeeded again.

## Raw results and evidence

- D-baseline-bypass/
- D-protected-bypass/
- D-baseline-run1.csv
- D-baseline-run2.csv
- D-baseline-run3.csv
- D-protected-run1.csv
- D-protected-run2.csv
- D-protected-run3.csv
- ../../../evidence/person2/F/

## Status

Part D evaluation completed.

See [F-results.md](F-results.md) for the completed Part A, Part B, and Part D comparative analysis.

