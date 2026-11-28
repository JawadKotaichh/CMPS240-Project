# Report outline

1. Project overview
2. Environment and setup
3. Part A — Patched kernel
4. Part B — Loadable kernel module
5. Part C — DKMS
6. Part D — eBPF with BPF LSM
7. Part E — Session-aware rule
8. Part F — Evaluation and overhead
9. Comparative discussion and answers to Section 7
10. Conclusion
11. Appendices and reproduction instructions

Include captioned screenshots of each part and its verification. Explain what was done and why. See the [evidence plan](EVIDENCE_PLAN.md) for the minimum captures.

## Instructor's Section 7 questions

1. Which hook does each mechanism use, and why is `execve` the right place to enforce this?
2. What does each approach need to change or load, and who can undo it?
3. Which bypasses worked against which implementation, and why?
4. Compare the three approaches on safety, effort to change the policy, tamper resistance, and overhead.
5. Why does the tmux case defeat the SSH rule, and how would you fix it?
6. When would you use AppArmor, file permissions, or seccomp instead of custom kernel code?
