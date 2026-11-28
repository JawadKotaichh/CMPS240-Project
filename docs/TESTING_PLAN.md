# Testing plan

Use the [common contract](COMMON_CONTRACT.md) and record the VM, architecture, `uname -r`, active enforcement mechanism, policy, test account, and logs for each run. Isolate the mechanism under test. Use the patched kernel for the A runs and the stock Ubuntu kernel for the B and D runs. Part E extends D and runs on stock Ubuntu.

## Common behavior

Apply the baseline blocklist for A, B, and D. Execute all four blocked commands as a normal user and confirm the denial output corresponds to `-EPERM` / `Operation not permitted`. Verify that each log entry contains the UID and command name. Attempt the same commands as root and verify that the mechanism permits them. Run an allowed external command as the normal user as a control. Verify the actual executable and ordinary permissions in the VM before comparing runs.

## Part E

Load the separate session policy. Test as the normal user at the VM console, from an SSH login, and inside a `tmux` session started during that SSH login. Compare the SSH-only `wget` rule with the global `nmap` rule. Record the output and corresponding denial log when present. Record what happens in tmux and explain the observation using the process ancestry.

| Context | `wget:ssh` observed result | `nmap` observed result | Log or evidence |
| --- | --- | --- | --- |
| VM console | | | |
| SSH login | | | |
| tmux started from SSH | | | |

## Part F

After A, B, and D are ready, implement the assigned `bypass_tests.sh` and run it separately against each. Record a renamed copy, symlink, hard link, dynamic loader, Python interpreter, and BusyBox case if installed in the [bypass template](../part-f-evaluation/templates/bypass-results.csv). Record whether each attempt was blocked, the observed output and logging, and the explanation. Distinguish an unavailable tool or executable from an execution denial.

## Overhead

Proposed team method: measure repeated executions of the same allowed external command in baseline and protected conditions. Use the same VM, architecture, user, executable and arguments, sampling method, and workload. Keep the kernel fixed within B and D comparisons and vary the active mechanism. For A, use a matched unmodified build and the patched build when available, and record both versions and any configuration differences. Record units, repetition count, and raw samples in the [overhead template](../part-f-evaluation/templates/overhead-results.csv). Compare the means using `100 × (protected mean − baseline mean) / baseline mean` and report limitations affecting the comparison.
