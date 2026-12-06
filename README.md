# Restricting Command Execution in Linux

CMPS 240 · Operating Systems · American University of Beirut · Fall 2026–2027

The project compares three ways to restrict command execution on Ubuntu: a patched kernel, a loadable kernel module, and an eBPF program using BPF LSM.

| Owner | Work |
| --- | --- |
| Ali (Person 1) | A: kernel patch, B: module, C: DKMS packaging |
| Jawad (Person 2) | D: eBPF and loader, E: SSH-aware rules |
| Both | F: evaluation, integration, reproduction steps, report, and two videos |

## Submission

- [Project report (PDF)](report/CMPS240_Project_Report.pdf)
- [Video 1: live demonstration](videos/video1-final.mp4)
- [Video 2: code walkthrough](videos/video2-final.mp4)
- [Part F comparison and overhead results](part-f-evaluation/results/F-results.md)

## Reproduce on a fresh Ubuntu VM

1. Follow the [VM setup and kernel selection](docs/ENVIRONMENT.md). Work as the VM's normal user and run privileged commands with `sudo` where indicated. Take a snapshot, disable Secure Boot, and verify the name-based hostname before capturing evidence.
2. In the VM, obtain the project and install the common test commands.

   ```bash
   sudo apt update
   sudo apt install git iputils-ping wget nmap curl
   cd "$HOME"
   git clone https://github.com/JawadKotaichh/CMPS240-Project.git
   cd CMPS240-Project
   export PROJECT_ROOT="$PWD"
   ```

3. Follow the per-part steps below from `$PROJECT_ROOT`. After a reboot or new login, set `export PROJECT_ROOT="$HOME/CMPS240-Project"` again. Use the custom kernel for A, the stock kernel for B and C, and a BPF-LSM-enabled stock kernel for D and E. Finish each phase's cleanup before starting the next.

   | Part | Reproduction steps |
   | --- | --- |
   | A | [Apply, build, boot, and verify the patched kernel](part-a-kernel/README.md) |
   | B | [Build, configure, test, and unload the module](part-b-lkm/README.md) |
   | C | [Install with DKMS and verify boot-time loading and a second-kernel build](part-c-dkms/README.md) |
   | D | [Enable BPF LSM, then build, attach, test, and detach the loader](part-d-ebpf/README.md) |
   | E | [Build the session-aware loader and compare console and SSH behavior](part-e-session/README.md) |
   | F | [Prepare isolated measurement conditions and locate the evaluation results](part-f-evaluation/README.md) |

The [common contract](docs/COMMON_CONTRACT.md) defines the policy behavior. The [requirements matrix](docs/REQUIREMENTS_MATRIX.md) records the available evidence and any gaps.

## Repository layout

- [config/](config/) contains the baseline and Part E policies.
- [docs/](docs/) contains the assignment, specification summary, environment record, [testing plan](docs/TESTING_PLAN.md), [evidence plan](docs/EVIDENCE_PLAN.md), and [report outline](docs/REPORT_OUTLINE.md).
- [Part A](part-a-kernel/README.md), [Part B](part-b-lkm/README.md), [Part C](part-c-dkms/README.md), [Part D](part-d-ebpf/README.md), [Part E](part-e-session/README.md), and [Part F](part-f-evaluation/README.md) each describe their scope and deliverables.
- [evidence/](evidence/) holds each student's captures. [report/](report/README.md) and [videos/](videos/README.md) describe the joint submission work.
