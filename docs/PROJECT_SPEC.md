# Assignment requirements

The [instructor's assignment PDF](assignment.pdf) is the source for grading and deliverables. It describes the project as an AI-expected activity. [Environment](ENVIRONMENT.md) records the required VM setup and hostname rules. [Common contract](COMMON_CONTRACT.md) records the agreed policy.

## Shared behavior

The three enforcement mechanisms intercept execution through `execve()`. Each must block at least `ping`, `wget`, `nmap`, and a team-selected fourth external command for normal users. A denial returns `-EPERM` (`Operation not permitted`) and logs the UID and command name. Root is exempt. Shell built-ins such as `cd` and `echo` are out of scope. Parts B and D must receive the blocklist when loaded.

## Parts and grading

| Part | Points | Requirements |
| --- | ---: | --- |
| A · Patched kernel | 10 | Modify `fs/exec.c` and return `-EPERM` early in `bprm_execve()` for a blocked name launched by a non-root user. Build Debian packages with `make bindeb-pkg`, install and boot the custom kernel, demonstrate normal-user denial and root access, and show the denial in `dmesg`. |
| B · Loadable kernel module | 10 | Register a kretprobe on `security_bprm_check()`, read the binary name at entry, and set the return value to `-EPERM` on return when the rule applies. Supply the blocklist as a module parameter on load. Show denial, root access, and logging. |
| C · DKMS packaging | 10 | Package the Part B module with `dkms.conf`, a Kbuild file, and source installed under `/usr/src/blockcmd-1.0`. Show `dkms add`, `dkms build`, `dkms install`, `modprobe`, and boot-time load with parameters. Prove a second-kernel build via an upgrade or `dkms build -k <other-version>`, and include `dkms status`. |
| D · eBPF with BPF LSM | 20 | Attach an eBPF program to `bprm_check_security`. Write a small C loader to fill a BPF hash map from the supplied policy and attach the program. Enable `bpf` through GRUB boot parameters, show it in `/sys/kernel/security/lsm`, and show denial in `bpftool prog tracelog`. |
| E · Session-aware rule | 10 | Extend D by checking process ancestors for `sshd` or `sshd-session`. Accept an SSH-only rule such as `wget:ssh` and a global rule such as `nmap`. Show VM console and SSH results in a table, then run `tmux` inside SSH, record the behavior, and discuss a fix for the ancestry limitation. |
| F · Evaluation | 10 | Write `bypass_tests.sh` and evaluate A, B, and D. Record whether each attempt was blocked, build the comparison table, explain the results, and provide overhead measurements. Required cases are a renamed copy, symlink, hard link, invocation through `/lib64/ld-linux-x86-64.so.2`, invocation through an interpreter such as Python, and BusyBox if installed. |
| Report and videos | 30 | Submit the screenshot-based PDF report with answers to Section 7 and both videos. The grading scheme requires a proper report and both videos for the project to be accepted. |

The grading table explicitly calls for a Video 1 demonstration and Video 2 explanation for A, B, D, E, and F. The video deliverable instructions cover all stages, including DKMS.

## Deliverables

- Code includes the `fs/exec.c` patch produced with `diff -u`, kernel module source and Makefile, DKMS files, eBPF program and C loader, and `bypass_tests.sh`.
- README with exact steps to reproduce every part on a fresh Ubuntu VM.
- Bypass comparison table covering A, B, and D. Include overhead measurements for grading.
- PDF report with captioned screenshots and explanations of what was done and why for every part, including verification. Include `uname -r`, a denied command, root allowed, denial logs, `dkms status`, and `/sys/kernel/security/lsm`. Every screenshot must show the student's VM hostname in the prompt.
- Video 1 demonstrates each stage live and explains it in the student's own words, including normal-user denial, root access, log lines, DKMS, SSH versus console, and the bypass script.
- Video 2 explains the patch, module, DKMS files, eBPF program and loader, session check, and test script. Both videos show the student's name, start with the student saying their name, and keep the prompt visible. The suggested duration is 10–15 minutes each.

## Section 7 report questions

1. Which hook does each mechanism use, and why is `execve` the right place to enforce this?
2. What does each approach need to change or load, and who can undo it?
3. Which bypasses worked against which implementation, and why?
4. Compare the three approaches on safety, effort to change the policy, tamper resistance, and overhead.
5. Why does the tmux case defeat the SSH rule, and how would you fix it?
6. When would you use AppArmor, file permissions, or seccomp instead of custom kernel code?

## Team coordination

The team selected `curl` as the fourth command. Ownership and branch names are in [CONTRIBUTING.md](../CONTRIBUTING.md). Matching VM releases and stock kernels when practical, reusing the canonical Part B source for DKMS, and the benchmark procedure in the [testing plan](TESTING_PLAN.md) are team practices.
