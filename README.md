# Restricting Command Execution in Linux

CMPS 240 · Operating Systems · American University of Beirut · Fall 2026–2027

The project compares three ways to restrict command execution on Ubuntu: a patched kernel, a loadable kernel module, and an eBPF program using BPF LSM.

| Owner | Work |
| --- | --- |
| Ali (Person 1) | A: kernel patch, B: module, C: DKMS packaging |
| Jawad (Person 2) | D: eBPF and loader, E: SSH-aware rules |
| Both | F: evaluation, integration, reproduction steps, report, and two videos |

Ali and Jawad can develop their assigned parts in parallel. C packages B, E extends D, and joint evaluation exercises A, B, and D.

## Get started

1. Read the [assignment PDF](docs/assignment.pdf) and [requirements summary](docs/PROJECT_SPEC.md).
2. Prepare your Ubuntu VM and fill in the [environment record](docs/ENVIRONMENT.md). Set the VM hostname before starting project work.
3. Read the [contribution workflow](CONTRIBUTING.md) and start your development branch from the shared `main`.
4. Follow the [common contract](docs/COMMON_CONTRACT.md) and your part's README. Update the [requirements matrix](docs/REQUIREMENTS_MATRIX.md) as work progresses.

## Repository layout

- [config/](config/) contains the baseline and Part E policies.
- [docs/](docs/) contains the assignment, specification summary, environment record, [testing plan](docs/TESTING_PLAN.md), [evidence plan](docs/EVIDENCE_PLAN.md), and [report outline](docs/REPORT_OUTLINE.md).
- [Part A](part-a-kernel/README.md), [Part B](part-b-module/README.md), [Part C](part-c-dkms/README.md), [Part D](part-d-ebpf/README.md), [Part E](part-e-session/README.md), and [Part F](part-f-evaluation/README.md) each describe their scope and deliverables.
- [evidence/](evidence/) holds each student's captures. [report/](report/README.md) and [videos/](videos/README.md) describe the joint submission work.

Exact reproduction steps for each part on a fresh Ubuntu VM will be added as the implementations become available and verified jointly before submission.
