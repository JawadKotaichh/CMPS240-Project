# Part B — Loadable kernel module

**Owner:** Ali (Person 1)

**Recorded result:** Built, loaded, and tested on stock Ubuntu `7.0.0-44-generic`. See the [Part B evidence](../evidence/person1/B/).

On the stock Ubuntu kernel, register a kretprobe on `security_bprm_check()`, inspect the binary name at entry, and set the return value to `-EPERM` when the rule applies. Accept the supplied blocklist as a module parameter.

## Build and test on stock Ubuntu

Boot the stock kernel. If the Part C DKMS module autoloads from an earlier run, unload it first. Detach any Part D or E loader before testing.

```bash
hostname
uname -r
id
sudo apt install build-essential "linux-headers-$(uname -r)"
cd "$PROJECT_ROOT/part-b-lkm"
make
blocked=$(paste -sd, ../config/baseline-blocklist.txt)
sudo insmod ./blockcmd.ko "blocked=$blocked"
lsmod | grep '^blockcmd'
cat /sys/module/blockcmd/parameters/blocked
```

From the normal user shell, run the four restricted commands and an unlisted control. Then check the root exemption and the kernel log.

```bash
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
sudo dmesg | grep 'blockcmd_lkm'
```

To verify the load-time parameter, unload the module and reload it with a one-entry policy.

```bash
sudo rmmod blockcmd
sudo insmod ./blockcmd.ko blocked=wget
wget --version
ping -c 1 127.0.0.1
sudo rmmod blockcmd
wget --version
```

Under the one-entry policy, wget should be denied and ping should work. After the final removal, wget should work again.
