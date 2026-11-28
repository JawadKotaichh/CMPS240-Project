# Part D — eBPF with BPF LSM

**Owner:** Jawad (Person 2)

**Status:** Not started

Attach a program to the `bprm_check_security` BPF LSM hook. Use a small C loader to populate a BPF hash map with the runtime-supplied blocklist and attach the program.

Depends on the stock Ubuntu VM, `bpf` enabled via GRUB, and the [baseline policy](../config/baseline-blocklist.txt). Keep the eBPF program, C loader, build files, and reproduction steps here. Capture the active LSM list, build and attach, map population, denial, root allowance, and `bpftool prog tracelog` in [Part D evidence](../evidence/person2/D/).
