# Part C — DKMS packaging

**Owner:** Ali (Person 1)

**Status:** Not started

Depends on [Part B](../part-b-module/README.md). Package its canonical module source for installation under `/usr/src/blockcmd-1.0`. Build the same source for DKMS. Keep `dkms.conf`, Kbuild, packaging instructions, and boot configuration documentation here.

Capture `dkms add`, `dkms build`, `dkms install`, `modprobe`, boot-time load with parameters, a build for a second kernel (upgrade or `dkms build -k <other-version>`), and `dkms status` in [Part C evidence](../evidence/person1/C/).
