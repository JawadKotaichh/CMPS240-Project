
# Environment Record

## Assignment Requirements

Project work must be performed inside an Ubuntu virtual machine with at least 2 CPUs, 4 GB RAM, and 40 GB of free disk space.

Before starting project work:
- Take a pre-project VM snapshot.
- Disable Secure Boot in the VM firmware.
- Use a normal, non-root test account.
- Configure a VM hostname based on the student's name.
- Record the active kernel version for every project run.

Part A uses the custom kernel. Parts B–E use the stock Ubuntu kernel. Part F uses the kernel appropriate to each mechanism and records it with the result.

## Student Environment Records

| Field | Ali (Person 1) | Jawad (Person 2) |
|---|---|---|
| Student name | Ali Sobh | Jawad Kotaich |
| VM hostname | ali-sobh | JawadKotaich |
| Host OS | Not recorded | Windows 11 |
| Virtualization software | Oracle VirtualBox | Oracle VirtualBox |
| Ubuntu release | Ubuntu; point release not recorded | Ubuntu 24.04.4 LTS |
| Architecture | x86_64 | ARM64 (aarch64) |
| Stock kernel version (`uname -r`) | 7.0.0-44-generic | 7.0.0-43-generic |
| Allocated vCPUs | Not recorded | 6 |
| Allocated RAM | Not recorded | 11 GiB |
| VM disk size and free space | Not recorded | Virtual disk: 120 GB; root filesystem: 117 GB total, 89 GB available |
| VM snapshot taken | Yes. Jawad confirmed it was taken before project work. The snapshot is visible in the Part A recording. | Yes - K1-preinstall-jk23 |
| Secure Boot disabled | Not independently recorded | Yes |
| Non-root test user | ali-sobh, UID 1000 | jawad-kotaich, UID 1000 |
| Relevant stock-kernel configuration | Kretprobe behavior verified in Part B | CONFIG_BPF_LSM=y |
| BPF LSM availability (especially Part D) | Not part of Ali's tests | Kernel support compiled in; runtime activation verified through `/sys/kernel/security/lsm` |

Ali's custom kernel was `6.12.110-blockcmd`. The kernel and account values come from the [Part A](../evidence/person1/A/) and [Part C](../evidence/person1/C/) evidence. Jawad's values come from [the recorded Part D environment](../evidence/person2/D/01-environment-verification.png).

## Collecting Environment Information

Run the following commands inside the Ubuntu VM to collect and verify the environment details:

```bash
echo "===== OPERATING SYSTEM ====="
lsb_release -a

echo "===== KERNEL ====="
uname -r
uname -m

echo "===== RESOURCES ====="
nproc
free -h
df -h /

echo "===== SECURE BOOT ====="
mokutil --sb-state

echo "===== KERNEL CONFIGURATION ====="
grep CONFIG_BPF_LSM /boot/config-$(uname -r)

echo "===== ACTIVE LSMs ====="
cat /sys/kernel/security/lsm

echo "===== HOSTNAME ====="
hostname

echo "===== CURRENT USER ====="
whoami
id
```

## VM Hostname Configuration

Each student must configure a hostname based on their name before starting project work.

For Jawad, the configured hostname is:

`JawadKotaich`

Verify the hostname using:

```bash
hostname
```

If hostname configuration is needed:

```bash
sudo hostnamectl set-hostname JawadKotaich
```

Update the `127.0.1.1` entry in `/etc/hosts` accordingly.

Open a new terminal or reboot and verify that the terminal prompt displays the correct hostname.

Recheck the hostname after reboots, when booting the custom kernel, and during SSH sessions.

## BPF LSM Configuration (Part D)

The kernel must support BPF LSM.

Jawad's environment reports:

```text
CONFIG_BPF_LSM=y
```

For Part D, enable BPF LSM through the GRUB boot parameters by including `bpf` in the `lsm=` list.

After rebooting, verify runtime activation:

```bash
cat /sys/kernel/security/lsm
```

The output must contain `bpf`.

The active LSM list must be captured as project evidence.

## Kernel Selection

| Project Part | Required Kernel |
|---|---|
| Part A | Custom patched Ubuntu kernel |
| Part B | Stock Ubuntu kernel |
| Part C | Stock Ubuntu kernel |
| Part D | Stock Ubuntu kernel with BPF LSM enabled |
| Part E | Stock Ubuntu kernel with BPF LSM enabled |
| Part F | Custom kernel for A; stock kernel for B and D |

Record `uname -r` before every experiment to ensure that the correct kernel is active.

## Team Coordination

Both students should use the same Ubuntu release and stock kernel version where practical.

Before comparing experimental results, document:
- Ubuntu release and kernel version.
- CPU architecture and allocated resources.
- Relevant kernel configuration options.
- Active LSM configuration.
- Any differences between the two virtual machine environments.

The assignment specifies minimum hardware resources but leaves the Ubuntu release and kernel version open.
