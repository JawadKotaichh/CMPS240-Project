# Part E — Session-aware rule

**Owner:** Jawad (Person 2)

**Status:** Not started

Extend [Part D](../part-d-ebpf/README.md) so the program checks ancestors for `sshd` or `sshd-session` and the loader accepts global and SSH-only rules. Use the [Part E demonstration policy](../config/session-rules.txt). Changes to the shared program and loader belong with the Part D source. Keep session-specific reproduction steps and the results table here.

Capture console, SSH, and tmux-inside-SSH results in [Part E evidence](../evidence/person2/E/). Explain the observed behavior and discuss an improvement for persistent sessions.
