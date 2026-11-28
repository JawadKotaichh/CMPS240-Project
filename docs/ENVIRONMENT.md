# Environment record

## Assignment requirements

Do project work in an Ubuntu VM with at least 2 CPUs, 4 GB RAM, and 40 GB free disk. Take a snapshot before starting, disable Secure Boot in the VM firmware, and use a normal non-root test account. Part A uses the custom kernel. For Parts B through F, select the stock Ubuntu kernel from GRUB as directed in the [assignment](assignment.pdf). When Part F evaluates A, record the custom kernel needed for that implementation. Record the active kernel for every run.

Before project work begins, choose a VM hostname based on your name using letters, digits, and hyphens. In the VM, run `sudo hostnamectl set-hostname firstname-lastname` with your chosen hostname, update the hostname on the `127.0.1.1` line of `/etc/hosts`, and open a new terminal or reboot. Verify with `hostname` and check that the prompt shows your hostname. Recheck the prompt after reboots, on the custom kernel, and over SSH.

## Student records

| Field | Ali (Person 1) | Jawad (Person 2) |
| --- | --- | --- |
| Full student name | TODO | TODO |
| VM hostname | TODO | TODO |
| Host OS | TODO | TODO |
| Virtualization software | TODO | TODO |
| Ubuntu release | TODO | TODO |
| Architecture | TODO | TODO |
| Stock kernel version (`uname -r`) | TODO | TODO |
| Allocated vCPUs | TODO | TODO |
| Allocated RAM | TODO | TODO |
| VM disk size and free space | TODO | TODO |
| VM snapshot taken | TODO | TODO |
| Secure Boot disabled | TODO | TODO |
| Non-root test user | TODO | TODO |
| Relevant stock-kernel configuration | TODO | TODO |
| BPF LSM availability (especially Part D) | TODO | TODO |

Collect the guest details inside Ubuntu:

```bash
lsb_release -a
uname -r
uname -m
nproc
free -h
df -h
cat /sys/kernel/security/lsm
```

For Part D, enable `bpf` in the kernel LSM list through the GRUB boot parameters, reboot, and then use `cat /sys/kernel/security/lsm` to verify that the active list contains `bpf`.

## Team coordination recommendation

Use the same Ubuntu release and stock kernel version if practical. Compare architecture and relevant kernel features before interpreting results across the two VMs. The assignment specifies minimum resources and leaves the Ubuntu release and kernel version open.
