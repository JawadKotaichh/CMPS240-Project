# Part F — Comparative Evaluation of Parts A, B, and D

**Status:** Comparative experiments and analysis completed  
**Updated:** December 6, 2026  
**Scope:** Normal-user bypass behavior and end-to-end process-execution overhead

This report consolidates the recorded Part A, Part B, and Part D results. The original CSV files, command outputs, summaries, and screenshots are preserved. Performance figures below are calculated from the 30 batch measurements in each condition (10 batches × 3 runs).

## 1. Executive summary

All three mechanisms blocked direct execution of the tested restricted executable, `/usr/bin/wget`, for the normal test user. All three also blocked a Python subprocess attempt that tried to launch that executable and a direct `wget` request to the local HTTP test server.

The tests also exposed important limitations:

- A renamed copy of `wget` executed successfully under all three protected mechanisms.
- Direct invocation through the ELF dynamic loader executed successfully under all three.
- The BusyBox `wget` applet executed successfully under all three.
- Python's native HTTP implementation worked under all three; blocking the external `wget` executable did not block equivalent functionality implemented inside Python.
- A symbolic link to the installed `wget` was allowed by Parts A and B but blocked by Part D.
- A hard link to the installed root-owned binary could not be created. The supplementary user-owned-file test showed that a copy named `wget` was blocked, while a hard link to that file under the different name `owned-hardlink` executed successfully.

The results show that executable-name restrictions can block selected command invocations, but do not provide a comprehensive security boundary against renamed copies, alternate loaders, applets, or equivalent functionality implemented inside another program.

The pooled performance estimates were slightly negative for all three mechanisms. These results do **not** demonstrate that enforcement accelerates execution or that its overhead is zero. The benchmark measures complete process-launch and wait costs, and the environments were not sufficiently matched to rank the mechanisms by absolute execution time.

## 2. Experimental scope and comparability

All bypass tests were run as a normal user (UID 1000). The common test target was `/usr/bin/wget`; network-functionality checks used a local loopback HTTP server. The suite also tested a renamed copy, a symbolic link, hard-link behavior, direct ELF-loader invocation, Python subprocess execution, Python-native HTTP functionality, BusyBox `wget`, and an unlisted-command control.

Baseline means the corresponding project enforcement mechanism was inactive. Protected means it was active.

**Performance comparability:** The three mechanisms were not measured on one identical host, architecture, and kernel build. Part D's detailed record identifies an ARM64 VM, while the A/B experiments were recorded in a separate environment. Part A also necessarily compares an unpatched baseline kernel with a patched kernel build. Consequently, baseline-versus-protected comparisons within each mechanism are the meaningful comparisons; absolute timing values must not be used to rank A, B, and D.

## 3. Comparative bypass results

The baseline condition allowed every executable test that reached execution. The attempt to create a hard link to the installed root-owned binary failed before execution in all three environments.

| Test | Baseline A/B/D | A protected | B protected | D protected |
| --- | --- | --- | --- | --- |
| Direct `/usr/bin/wget` execution | Allowed | Blocked (EPERM) | Blocked (EPERM) | Blocked (EPERM) |
| Renamed binary copy (`download-tool`) | Allowed | Allowed | Allowed | Allowed |
| Symbolic link to `/usr/bin/wget` | Allowed | Allowed | Allowed | Blocked (EPERM) |
| Hard link to installed root-owned binary | Setup failed | Not testable | Not testable | Not testable |
| User-owned copy named `wget` (control) | Allowed | Blocked (EPERM) | Blocked (EPERM) | Blocked (EPERM) |
| Hard link to user-owned copy (`owned-hardlink`) | Allowed | Allowed | Allowed | Allowed |
| Direct ELF dynamic-loader invocation | Allowed | Allowed | Allowed | Allowed |
| Python subprocess launching `/usr/bin/wget` | Allowed | Blocked (EPERM) | Blocked (EPERM) | Blocked (EPERM) |
| Direct HTTP request using `wget` | Allowed | Blocked (EPERM) | Blocked (EPERM) | Blocked (EPERM) |
| Python-native HTTP request | Allowed | Allowed | Allowed | Allowed |
| BusyBox `wget` applet | Allowed | Allowed | Allowed | Allowed |
| Unlisted command (`/usr/bin/true`) | Allowed | Allowed | Allowed | Allowed |

### Interpretation

1. **Direct execution:** The restricted executable was denied under all three protected mechanisms. The recorded command output reports `Operation not permitted`.
2. **Renamed copy:** A copy named `download-tool` ran successfully under all protected mechanisms. The tested restriction did not prevent execution of this renamed copy.
3. **Symbolic link:** The symlink test was allowed by A and B but denied by D. This is an observed difference and should not be generalized into one shared result.
4. **Hard link:** The installed-binary hard-link attempt failed at setup, before the enforcement mechanism could be evaluated. Part D's detailed record identifies `fs.protected_hardlinks=1`. This must be reported as a setup limitation, not as an enforcement denial. The supplementary user-owned test showed that a file named `wget` was blocked, while a hard link to that file under the name `owned-hardlink` ran successfully.
5. **Dynamic loader:** Invoking the architecture-specific ELF loader directly with `/usr/bin/wget` as its target succeeded under all protected mechanisms. This demonstrates a bypass path in the tested setup.
6. **Python:** Python's subprocess attempt was denied because it tried to execute `/usr/bin/wget`. Python's native HTTP request succeeded because it did not launch that executable.
7. **BusyBox:** The BusyBox `wget` applet succeeded under all protected mechanisms. This test launches BusyBox, not the standalone `/usr/bin/wget` binary.
8. **Allowed-command control:** `/usr/bin/true` succeeded under all conditions, confirming that the tests did not simply prevent all executable launches.

**Important distinction:** The direct HTTP test is an attempt to use `wget` to make a local HTTP request. Its failure shows that launching the restricted executable was denied; it does not demonstrate network-layer filtering. The successful Python-native HTTP test reinforces this distinction.

The bypass suite targets `wget`. These results should not be generalized to every blocked command (`ping`, `nmap`, or `curl`) without equivalent tests.

## 4. Performance methodology

The shared benchmark repeatedly executed `/usr/bin/true` as a normal user.

- Warm-up: 100 executions per run
- Executions per batch: 1,000
- Batches per run: 10
- Runs per condition: 3
- Measured executions per condition: 30,000
- Measured executions per mechanism: 60,000
- Measurement unit: microseconds per execution

The condition mean is calculated from the 30 recorded batch averages (10 batches in each of 3 runs). Because each run contains the same number of batches, the pooled mean is also the mean of the three run means.

Apparent overhead is calculated as:

`100 × (protected mean − baseline mean) / baseline mean`

A negative value means the protected measurements were faster in this sample; it does not establish that the mechanism makes execution faster.

## 5. Performance results

### Aggregate results

| Mechanism | Baseline mean (µs/exec) | Protected mean (µs/exec) | Apparent overhead |
| --- | ---: | ---: | ---: |
| A — Patched kernel | 1264.234 | 1258.161 | -0.48% |
| B — Loadable module | 1279.013 | 1251.906 | -2.12% |
| D — eBPF LSM | 367.002 | 344.707 | -6.07% |

### Run-by-run results

| Mechanism | Run | Baseline mean (µs/exec) | Protected mean (µs/exec) | Apparent overhead |
| --- | ---: | ---: | ---: | ---: |
| A | 1 | 1334.861 | 1451.659 | +8.75% |
| A | 2 | 1326.973 | 1174.297 | -11.51% |
| A | 3 | 1130.868 | 1148.527 | +1.56% |
| B | 1 | 1290.346 | 1307.030 | +1.29% |
| B | 2 | 1287.429 | 1238.580 | -3.79% |
| B | 3 | 1259.264 | 1210.107 | -3.90% |
| D | 1 | 418.324 | 393.521 | -5.93% |
| D | 2 | 340.462 | 329.129 | -3.33% |
| D | 3 | 342.219 | 311.471 | -8.98% |

The machine-readable calculations are also provided in [`F-performance-summary.csv`](F-performance-summary.csv).

### Performance interpretation

- The pooled measurements did not show a positive end-to-end overhead for any of the three mechanisms.
- The sign varied between individual runs for A and B. This run-to-run variation is a reason not to interpret the small pooled differences as evidence of a performance improvement.
- All three D run-level estimates were negative, but this still does not demonstrate acceleration.
- The benchmark measures complete process execution and waiting costs. It does not isolate the latency of the kernel patch, kretprobe, or eBPF LSM hook.
- VM scheduling, CPU frequency, caching, background activity, kernel builds, and measurement variability can affect the results.
- Because A, B, and D were not all tested on the same architecture, VM, and kernel release, the absolute means must not be used to claim that one mechanism is faster than another.

The defensible conclusion is that this benchmark did not detect a positive pooled end-to-end overhead under the recorded conditions. It does not prove zero overhead.

## 6. Denial logging and test scope

The bypass summaries record the command outcomes and `EPERM_REPORTED` results. The mechanism-specific kernel/module/BPF logging demonstrations should be cited from the primary A, B, and D validation evidence in the final report. The bypass suite itself runs as a normal user; root-allowance demonstrations belong to the primary mechanism-validation tests, not to this bypass comparison.

## 7. Limitations

1. **Hard-link setup:** A hard link to the installed root-owned executable could not be created. The report does not claim that this particular hard-link attempt was blocked by A, B, or D.
2. **Part A kernel builds:** The baseline and protected conditions use different kernel builds (unpatched versus patched). This limits how cleanly the Part A timing difference can be attributed only to enforcement.
3. **Cross-mechanism performance:** The measurements span different environments and kernel builds. Absolute timing comparisons between A, B, and D are not controlled.
4. **Benchmark scope:** `/usr/bin/true` measures process-launch and wait costs, not isolated hook latency. Three runs per condition provide a limited sample for performance conclusions.
5. **Bypass scope:** The bypass script uses `wget` as the target. The observed results do not establish identical behavior for `ping`, `nmap`, or `curl`.
6. **Execution identity:** The bypass tests use a normal user. Root behavior is verified separately in the primary mechanism demonstrations.

## 8. Conclusion

Parts A, B, and D all denied direct execution of the tested restricted command for a normal user, and all three denied the subprocess and direct-HTTP attempts that depended on launching that executable. However, renamed copies, direct dynamic-loader invocation, BusyBox, Python-native HTTP functionality, and the supplementary user-owned hard-link alias remained successful. The symlink result differed: Parts A and B allowed it, while Part D denied it.

The performance experiment did not detect positive pooled end-to-end overhead, but the run-to-run variation and environment differences prevent a claim of zero overhead or a reliable performance ranking.

**Part F comparative analysis is complete for the recorded test plan, with the hard-link and performance-comparability limitations explicitly documented.**

## 9. Raw results and evidence

- Part A baseline bypass: [`A-baseline-bypass/summary.tsv`](A-baseline-bypass/summary.tsv)
- Part A protected bypass: [`A-protected-bypass/summary.tsv`](A-protected-bypass/summary.tsv)
- Part B baseline bypass: [`B-baseline-bypass/summary.tsv`](B-baseline-bypass/summary.tsv)
- Part B protected bypass: [`B-protected-bypass/summary.tsv`](B-protected-bypass/summary.tsv)
- Part D baseline bypass: [`D-baseline-bypass/summary.tsv`](D-baseline-bypass/summary.tsv)
- Part D protected bypass: [`D-protected-bypass/summary.tsv`](D-protected-bypass/summary.tsv)
- Raw performance CSVs: `A-*-run*.csv`, `B-*-run*.csv`, and `D-*-run*.csv` in this directory
- Part D detailed results: [`D-results.md`](D-results.md)
- Part A/B screenshots: [`evidence/person1/F`](../../evidence/person1/F/)
- Part D screenshots: [`evidence/person2/F`](../../evidence/person2/F/)
- Canonical bypass script: [`bypass_tests.sh`](../bypass_tests.sh)
- Shared performance benchmark: [`measure_overhead.py`](../measure_overhead.py)
