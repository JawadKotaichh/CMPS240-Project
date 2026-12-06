# Part B — Loadable kernel module

**Owner:** Ali (Person 1)

**Status:** Not started

On the stock Ubuntu kernel, register a kretprobe on `security_bprm_check()`, inspect the binary name at entry, and set the return value to `-EPERM` when the rule applies. Accept the supplied blocklist as a module parameter.

Depends on the stock-kernel VM setup and [common contract](../docs/COMMON_CONTRACT.md). Keep the canonical module source, Makefile, and reproduction steps here. Capture build/load, module parameter, user denial, root allowance, and denial log in [Part B evidence](../evidence/person1/B/).
