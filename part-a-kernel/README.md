# Part A — Patched kernel

**Owner:** Ali (Person 1)

**Status:** Not started

In the Ubuntu VM, modify `fs/exec.c` to return `-EPERM` early in `bprm_execve()` for a blocked executable launched by a non-root user. Use the [baseline policy](../config/baseline-blocklist.txt) as the shared reference. Build Debian packages with `make bindeb-pkg`, install, and boot the custom kernel.

Depends on the VM setup. Keep the `diff -u` patch and reproduction steps here. Capture package build/install and boot, `uname -r`, user denial, root allowance, and the `dmesg` entry in [Part A evidence](../evidence/person1/A/).
