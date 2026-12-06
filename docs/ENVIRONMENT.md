
# Environment Record

## Assignment Requirements

Project work must be performed inside an Ubuntu virtual machine with at least 2 CPUs, 4 GB RAM, and 40 GB of free disk space.

Before starting project work:
- Take a pre-project VM snapshot.
- Disable Secure Boot in the VM firmware.
- Use a normal, non-root test account.
- Configure a VM hostname based on the student's name.
- Record the active kernel version for every project run.

Part A uses the custom kernel. Parts B through F use the stock Ubuntu kernel as directed in the assignment. When Part F evaluates Part A, record the custom kernel used for that implementation.

## Student Environment Records

| Field | Ali (Person 1) | Jawad (Person 2) |
|---|---|---|
| Student name | Ali | Jawad |
| VM hostname | TODO | JawadKotaich |
| Host OS | TODO | Windows 11 |
| Virtualization software | TODO | Oracle VirtualBox |
| Ubuntu release | TODO | Ubuntu 24.04.4 LTS |
| Architecture | TODO | ARM64 (aarch64) |
| Stock kernel version (`uname -r`) | TODO | 7.0.0-43-generic |
| Allocated vCPUs | TODO | 6 |
| Allocated RAM | TODO | 11 GiB |
| VM disk size and free space | TODO | Virtual disk: 120 GB; root filesystem: 117 GB total, 89 GB available |
| VM snapshot taken | TODO | Yes - K1-preinstall-jk23 |
| Secure Boot disabled | TODO | Yes |
| Non-root test user | TODO | jawad-kotaich |
| Relevant stock-kernel configuration | TODO | CONFIG_BPF_LSM=y |
| BPF LSM availability (especially Part D) | TODO | Kernel support compiled in; runtime activation verified through `/sys/kernel/security/lsm` |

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
