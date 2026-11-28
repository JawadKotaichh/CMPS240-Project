# Evidence plan

Every screenshot must show the student's VM hostname in the terminal prompt. Check it again after rebooting, on the custom kernel, and in SSH. Keep original captures under [Ali's evidence folders](../evidence/person1/) or [Jawad's evidence folders](../evidence/person2/). For joint evaluation, each student keeps their screenshots under their own evidence folder and links them from the shared results.

| Part | Owner | Evidence to capture |
| --- | --- | --- |
| A | Ali | `uname -r`, package build and installation, custom kernel boot, normal-user denial, root access, and `dmesg` log with UID and command. |
| B | Ali | Stock kernel, module build and load, blocklist parameter, normal-user denial, root access, and denial log with UID and command. |
| C | Ali | `dkms add`, `dkms build`, `dkms install`, `modprobe`, boot-time load and parameters, second-kernel build, and `dkms status`. |
| D | Jawad | eBPF and loader build/load, map population from supplied policy, `bpf` in `/sys/kernel/security/lsm`, normal-user denial, root access, and `bpftool prog tracelog` entries. |
| E | Jawad | VM console, SSH login, tmux started from SSH, and the [session results table](TESTING_PLAN.md#part-e) showing SSH-only and global rules. |
| F | Both | A/B/D bypass runs and comparison table with explanations, plus raw samples, conditions, and overhead measurements. |

The report captions should explain what each screenshot demonstrates and why the step was performed. Both videos must show the student's name, include a spoken introduction with their name, and keep the terminal prompt visible.
