
# Part D — eBPF with BPF LSM

**Owner:** Jawad Kotaich

**Status:** Implemented and functionally verified.

## Objective

Restrict the execution of selected external commands by
non-root users using an eBPF Linux Security Module program
attached to the `bprm_check_security` hook.

## Tested environment

- Ubuntu 24.04.4 LTS
- Kernel: 7.0.0-43-generic
- Architecture: ARM64 (aarch64)
- Clang and LLVM: 18.1.3
- GCC: 13.3.0
- bpftool: 7.7.0
- libbpf development library: 1.3.0
- Secure Boot: Disabled
- Hostname: JawadKotaich

## Dependencies

Run inside the Ubuntu VM:

```bash
sudo apt update
sudo apt install -y build-essential clang llvm libbpf-dev libelf-dev zlib1g-dev pkg-config
sudo apt install -y linux-tools-common linux-tools-$(uname -r)
sudo apt install -y iputils-ping wget nmap curl
```

## BPF LSM configuration

Verify that the stock kernel supports BPF LSM:

```bash
grep CONFIG_BPF_LSM /boot/config-$(uname -r)
```

Back up and edit GRUB:

```bash
sudo cp /etc/default/grub /etc/default/grub.backup-part-d
sudo nano /etc/default/grub
```

On the tested VM, the configuration was:

```text
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash lsm=landlock,lockdown,yama,integrity,apparmor,bpf"
```

On other systems, preserve the existing security modules
and include bpf in the configured LSM list.

```bash
sudo update-grub
sudo reboot
```

Verify after reboot:

```bash
uname -r
cat /proc/cmdline
cat /sys/kernel/security/lsm
ls -lh /sys/kernel/btf/vmlinux
```

## Implementation files

- `blockcmd.bpf.c`: Kernel-side eBPF LSM program.
- `loader.c`: Userspace C loader using libbpf.
- `policy.h`: Shared map key and policy definitions.
- `Makefile`: Automated build configuration.

## Build

From the `part-d-ebpf` directory:

```bash
make clean
make
```

The Makefile generates vmlinux.h from the running kernel's
BTF information and compiles both the eBPF program and the
userspace loader.

ARM64 was tested successfully. The Makefile also supports
x86-64, which has not yet been independently tested.

## Run

Load the common baseline policy:

```bash
sudo ./build/loader $(cat ../config/baseline-blocklist.txt)
```

Keep the loader running during testing.

## Implementation behavior

The eBPF program:

1. Preserves previous BPF LSM denial decisions.
2. Retrieves the current user's UID.
3. Exempts UID 0 from its own restriction.
4. Reads the executable's directory-entry name.
5. Looks up the name in a BPF hash map.
6. Logs the UID and command name when denied.
7. Returns -EPERM for blocked commands.

The blocklist is supplied at runtime through the loader.
It is not hardcoded in the eBPF program.

## Normal-user testing

In another terminal:

```bash
id
ping -c 1 127.0.0.1
wget --version
nmap --version
curl --version
```

All four commands returned Operation not permitted.

Unlisted commands, including ls, whoami, and date,
executed normally.

## Root testing

```bash
sudo id
sudo ping -c 1 127.0.0.1
sudo wget --version
sudo nmap --version
sudo curl --version
```

All four commands executed successfully as root.

## Inspect the program and map

```bash
sudo bpftool prog show name block_command
sudo bpftool map show name blocked
sudo bpftool map dump name blocked
```

The map contains 64-byte command keys, 4-byte values,
and supports up to 128 entries.

## Denial logs

```bash
sudo bpftool prog tracelog
```

Denials for all four commands were observed with UID 1000
and the corresponding command name.

## Dynamic policy verification

Stop the original loader using Ctrl+C, then run:

```bash
sudo ./build/loader wget
```

Only wget was blocked. The other three commands were
allowed without recompiling the program.

## Detachment

Press Ctrl+C in the loader terminal.

All four commands were successfully executed again
by the normal user after detachment.

## Verified results

| Test | Result |
| --- | --- |
| BPF LSM activation | PASS |
| Compilation | PASS |
| Kernel verifier and attachment | PASS |
| Runtime blocklist | PASS |
| Normal-user restrictions | PASS |
| Root exemption | PASS |
| Allowed commands | PASS |
| UID and command logging | PASS |
| BPF hash map inspection | PASS |
| Clean detachment | PASS |
| Alternative runtime blocklist | PASS |
| Clean rebuild | PASS |
| Post-rebuild functional test | PASS |

## Limitations

The implementation matches executable directory-entry
names rather than enforcing a complete security boundary.

Command-name matching limitations will be evaluated
jointly in Part F.

## Evidence

Screenshots are stored in:

[Part D evidence](../evidence/person2/D/)

Part E extends this implementation with SSH-aware rules.

