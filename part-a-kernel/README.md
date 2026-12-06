# Part A — Patched kernel

**Owner:** Ali (Person 1)

**Recorded result:** The custom kernel `6.12.110-blockcmd` booted and enforced the four-command policy. See the [Part A evidence](../evidence/person1/A/).

The [unified patch](exec.patch) adds a basename check early in `bprm_execve()` and logs a denial before returning `-EPERM`. Its fixed policy matches the [baseline blocklist](../config/baseline-blocklist.txt).

## Build on the x86_64 Ubuntu VM

Start from the stock kernel and keep it installed for recovery and the later parts. Set `PROJECT_ROOT` as shown in the [root README](../README.md#reproduce-on-a-fresh-ubuntu-vm).

```bash
sudo apt update
sudo apt install build-essential bc bison flex libssl-dev libelf-dev dwarves debhelper devscripts rsync cpio fakeroot git xz-utils
mkdir -p "$HOME/cmps240-kernel-build"
cd "$HOME/cmps240-kernel-build"
git clone --depth 1 --branch v6.12.110 https://github.com/gregkh/linux.git linux-6.12.110
cd linux-6.12.110
git apply --check "$PROJECT_ROOT/part-a-kernel/exec.patch"
git apply "$PROJECT_ROOT/part-a-kernel/exec.patch"
```

Copy the course's Linux 6.12.110 x86_64 K1 configuration to `.config` if available. On a fresh x86_64 Ubuntu guest without that file, use the active Ubuntu kernel configuration as a starting point and clear the distro certificate filenames, which are absent from the upstream tree.

```bash
# Use these three commands only when starting from the Ubuntu configuration.
cp "/boot/config-$(uname -r)" .config
scripts/config --set-str SYSTEM_TRUSTED_KEYS ""
scripts/config --set-str SYSTEM_REVOCATION_KEYS ""
```

From either configuration, set the custom suffix and build the packages.

```bash
scripts/config --set-str LOCALVERSION "-blockcmd"
scripts/config --disable LOCALVERSION_AUTO
make olddefconfig
make -s LOCALVERSION= kernelrelease
make -j"$(nproc)" LOCALVERSION= bindeb-pkg
ls -lh ../linux-image-6.12.110-blockcmd_*.deb ../linux-headers-6.12.110-blockcmd_*.deb
sudo dpkg -i ../linux-image-6.12.110-blockcmd_*.deb ../linux-headers-6.12.110-blockcmd_*.deb
```

Confirm the reported release is `6.12.110-blockcmd` before installing the packages. If the directory contains packages from more than one build, select only the image and headers from the same build. Reboot and select `6.12.110-blockcmd` under **Advanced options for Ubuntu** in GRUB.

## Verify and return to stock Ubuntu

```bash
hostname
uname -r
id
ping -c 1 127.0.0.1
wget --version
nmap --version
curl --version
ls
sudo id
sudo ping -c 1 127.0.0.1
sudo wget --version
sudo nmap --version
sudo curl --version
sudo dmesg | grep 'blockcmd_kernel: denied'
```

The normal user should see `Operation not permitted` for the four listed commands. The unlisted `ls` should work. The root attempts should run, and the log should show the normal user's UID and command names. Reboot into the stock Ubuntu kernel before proceeding to Part B.
