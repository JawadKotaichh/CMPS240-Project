# Common contract

The [baseline policy](../config/baseline-blocklist.txt) lists one external command per line. The instructor specifies `ping`, `wget`, and `nmap` and leaves the fourth command to the team. Ali and Jawad use `curl`. Update the baseline file by team agreement and reflect any agreed change in the separate Part E demonstration policy and its test plan.

Parts A, B, and D use the baseline policy for comparison. The assignment requires Parts B and D to receive the blocklist at load time. Part B takes a module parameter and Part D uses the loader to populate its BPF map. Each implementation documents its own interface and matching method, including what it treats as the command name and known limitations. These distinctions inform Part F.

## Expected behavior

- A normal non-root user attempting a blocked command receives `-EPERM`, presented as `Operation not permitted`.
- Each denial log includes the user's UID and the command name.
- Root can execute the commands. Other external commands remain available subject to ordinary system permissions and executable availability.
- Shell built-ins such as `cd` and `echo` are outside the assignment's scope because they ordinarily execute within the shell.

## Part E policy

The [session demonstration policy](../config/session-rules.txt) blocks `ping`, `nmap`, and `curl` globally for non-root users. The `wget:ssh` entry blocks `wget` only when the implementation identifies an SSH session. Use the baseline policy for the A, B, and D comparison, and the session policy for the Part E demonstration. Evaluate matching limitations through observed results.
