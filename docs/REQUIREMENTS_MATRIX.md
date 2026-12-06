# Requirements matrix

Requirement sources and grading are in the [assignment summary](PROJECT_SPEC.md). Update status and link to captured evidence as work progresses.

| ID | Requirement | Part | Owner | Dependency | Evidence expected | Status |
| --- | --- | --- | --- | --- | --- | --- |
| ENV-01 | Use an Ubuntu VM with at least 2 CPUs, 4 GB RAM, and 40 GB free disk. Work inside the VM. | All | Both | VM access | Completed environment records | Not started |
| ENV-02 | Take a pre-work VM snapshot and disable Secure Boot in the VM firmware. | All | Both | ENV-01 | Snapshot record and firmware setting | Not started |
| ENV-03 | Set the VM hostname to the student's name before work. Update the local hosts entry and verify the prompt after reboots and in SSH. | All | Both | ENV-01 | Hostname visible in prompt across environments | Not started |
| ENV-04 | Use a normal non-root test account and select the kernel for the mechanism under test. Use the custom kernel for A (including its evaluation) and stock Ubuntu for B–F otherwise. | A–F | Both | ENV-01 | Test account and `uname -r` per run | Not started |
| COM-01 | Block at least `ping`, `wget`, `nmap`, and the fourth chosen command (`curl`), within external command execution scope. | A, B, D | Both | Common policy | Baseline and command-level demonstrations | Not started |
| COM-02 | Return `-EPERM` for blocked commands from normal users and allow root. | A, B, D | Both | ENV-04, COM-01 | `Operation not permitted` and root access | Not started |
| COM-03 | Log each denial with the UID and command name. | A, B, D | Both | COM-02 | Matching kernel log or BPF trace entries | Not started |
| A-01 | Patch `fs/exec.c` to return `-EPERM` early in `bprm_execve()`. | A | Ali (Person 1) | ENV-01, COM-01 | `diff -u` patch | Not started |
| A-02 | Build Debian packages with `make bindeb-pkg`, install, and boot. | A | Ali (Person 1) | A-01 | Build, install, and boot captures plus `uname -r` | Not started |
| A-03 | Demonstrate normal-user denial, root allowance, and `dmesg` logging. | A | Ali (Person 1) | A-02, ENV-04 | User and root runs and matching kernel log | Not started |
| B-01 | Register a kretprobe on `security_bprm_check()`, inspect the binary name at entry, and set `-EPERM` at return where the rule applies. | B | Ali (Person 1) | ENV-01 | Module source and Makefile | Not started |
| B-02 | Supply the blocklist as a module parameter at load time. | B | Ali (Person 1) | B-01, COM-01 | Build and load with supplied parameter | Not started |
| B-03 | Demonstrate normal-user denial, root allowance, and denial logging. | B | Ali (Person 1) | B-02, ENV-04 | User and root runs and matching kernel log | Not started |
| C-01 | Package the Part B source with `dkms.conf` and a Kbuild file under `/usr/src/blockcmd-1.0` on installation. | C | Ali (Person 1) | B-02 | DKMS files and installed source layout | Not started |
| C-02 | Demonstrate `dkms add`, `dkms build`, `dkms install`, and `modprobe`. | C | Ali (Person 1) | C-01 | Installation and load output | Not started |
| C-03 | Load the module at boot with parameters. | C | Ali (Person 1) | C-02 | Boot configuration and post-reboot evidence | Not started |
| C-04 | Prove a build for a second kernel through an upgrade or `dkms build -k <other-version>`. Include `dkms status`. | C | Ali (Person 1) | C-02, second kernel | Build output and DKMS status | Not started |
| D-01 | Enable `bpf` via GRUB boot parameters and verify it in `/sys/kernel/security/lsm`. | D | Jawad (Person 2) | ENV-01, ENV-04 | Active LSM list after reboot | Complete |
| D-02 | Attach an eBPF program to `bprm_check_security` and use a BPF hash map for blocked names. | D | Jawad (Person 2) | D-01 | Program source and attach evidence | Complete |
| D-03 | Use a small C loader to populate the map from the load-time policy and attach the program. | D | Jawad (Person 2) | D-02, COM-01 | Loader source, load, and map population | Complete |
| D-04 | Demonstrate normal-user denial, root allowance, and `bpftool prog tracelog` denial logging. | D | Jawad (Person 2) | D-03 | User and root runs and matching trace entries | Complete |
| E-01 | Extend D by walking parent processes for `sshd` or `sshd-session`. | E | Jawad (Person 2) | D-03 | Session check source | Complete |
| E-02 | Support `wget:ssh` and a global rule such as `nmap`. | E | Jawad (Person 2) | E-01 | Loader accepts session and global rules | Complete |
| E-03 | Test from the VM console and SSH login and show both in a table. | E | Jawad (Person 2) | E-02 | Console and SSH results and screenshots | Complete |
| E-04 | Start `tmux` inside SSH, report the actual behavior, and explain the ancestry limitation and an improvement. | E | Jawad (Person 2) | E-03 | tmux capture, observations, and explanation | Complete |
| F-01 | Write `bypass_tests.sh` and run it against A, B, and D. | F | Both | A-03, B-03, D-04 | Script and identified runs for all three mechanisms | Complete — standardized A/B/D runs and summaries recorded in `part-f-evaluation/results/` |
| F-02 | Cover a renamed binary copy, symlink, hard link, dynamic loader, interpreter, and BusyBox if installed. | F | Both | F-01 | Attempt outcomes for each implementation | Complete — installed-binary hard-link setup limitation and user-owned hard-link fallback documented |
| F-03 | Record whether each attempt was blocked and explain why. | F | Both | F-02 | Comparative bypass table and explanations | Complete — comparative outcomes and explanations in `part-f-evaluation/results/F-results.md` |
| F-04 | Measure enforcement overhead. | F | Both | A-03, B-03, D-04 | Raw samples, conditions, and overhead comparison | Complete — three runs per condition for A/B/D; calculations and environment limitations documented |
| SUB-01 | Submit the patch, module and Makefile, DKMS files, eBPF program and loader, and bypass script. | Submission | Both | A–F | Source deliverables | Not started |
| SUB-02 | Document exact reproduction steps for all parts on a fresh Ubuntu VM. | Submission | Both | A–F | Verified reproduction README | Not started |
| SUB-03 | Submit a PDF report with captioned screenshots of steps and verification for every part and written explanations of what was done and why. Include kernel version, denial, root access, logs, DKMS status, and active LSMs. | Submission | Both | A–F | Captioned PDF report with required captures | Not started |
| SUB-04 | Show the student's VM hostname in the prompt in every screenshot, including after reboots and in SSH. | Submission | Both | ENV-03 | Readable prompt in all submitted screenshots | Not started |
| SUB-05 | Answer all six questions in assignment Section 7. | Submission | Both | A–F, SUB-03 | Report answers grounded in observed results | Not started |
| SUB-06 | Record Video 1 with a live demonstration of each stage and explain it in your own words. | Submission | Both | A–F | Demonstration video | Not started |
| SUB-07 | Record Video 2 explaining the code and project files for each part. | Submission | Both | A–F | Code explanation video | Not started |
| SUB-08 | Show and say the student's name at the start of both videos and keep the terminal prompt visible. | Submission | Both | ENV-03, SUB-06, SUB-07 | Spoken introduction and visible prompt | Not started |
