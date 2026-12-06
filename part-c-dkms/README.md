# Part C — DKMS packaging

**Owner:** Ali (Person 1)

**Recorded result:** Installed on `7.0.0-44-generic`, built for `6.12.110-blockcmd`, and verified after a stock-kernel reboot. See the [Part C evidence](../evidence/person1/C/).

Part C packages the same module as [Part B](../part-b-lkm/README.md) under `/usr/src/blockcmd-1.0`.

## Install and load the package

On the stock kernel, verify Part B's manually loaded module and the Part D/E loaders are detached. These commands assume a fresh DKMS registration for `blockcmd/1.0`.

```bash
uname -r
sudo apt install dkms build-essential "linux-headers-$(uname -r)"
cd "$PROJECT_ROOT/part-c-dkms"
sudo install -d /usr/src/blockcmd-1.0
sudo install -m 0644 blockcmd.c Kbuild dkms.conf /usr/src/blockcmd-1.0/
sudo dkms add -m blockcmd -v 1.0
sudo dkms build -m blockcmd -v 1.0 -k "$(uname -r)"
sudo dkms install -m blockcmd -v 1.0 -k "$(uname -r)"
```

Set the module parameters and configure the stock VM to load the module on boot.

```bash
blocked=$(paste -sd, ../config/baseline-blocklist.txt)
printf 'options blockcmd blocked=%s\n' "$blocked" | sudo tee /etc/modprobe.d/blockcmd.conf
printf 'blockcmd\n' | sudo tee /etc/modules-load.d/blockcmd.conf
sudo modprobe blockcmd
dkms status
lsmod | grep '^blockcmd'
cat /sys/module/blockcmd/parameters/blocked
ping -c 1 127.0.0.1
sudo ping -c 1 127.0.0.1
sudo dmesg | grep 'blockcmd_lkm'
```

## Verify a second kernel and boot-time loading

Install the image and matching headers for a second kernel if they are not present. The recorded second kernel was the Part A build. Build for it while staying on the stock kernel.

```bash
second_kernel=6.12.110-blockcmd
test -d "/lib/modules/$second_kernel/build" &&
    sudo dkms build -m blockcmd -v 1.0 -k "$second_kernel"
dkms status
sudo reboot
```

Select the stock kernel again at boot. Without running `modprobe` manually, check `hostname`, `uname -r`, `dkms status`, `lsmod`, and `/sys/module/blockcmd/parameters/blocked`. Repeat the normal-user denial, root allowance, and log checks. The recorded second-kernel result is a build.

Before later experiments, unload the stock-kernel instance with `sudo modprobe -r blockcmd` and remove the project-created `/etc/modules-load.d/blockcmd.conf` to prevent autoload on the next reboot. This leaves the DKMS registration and its evidence available.
