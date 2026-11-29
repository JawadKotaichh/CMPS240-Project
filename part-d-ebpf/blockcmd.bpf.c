
#include "vmlinux.h"
#include <bpf/bpf_helpers.h>
#include <bpf/bpf_tracing.h>
#include <bpf/bpf_core_read.h>
#include "policy.h"

#define EPERM 1

struct {
    __uint(type, BPF_MAP_TYPE_HASH);
    __uint(max_entries, MAX_RULES);
    __type(key, struct command_key);
    __type(value, __u32);
} blocked SEC(".maps");

SEC("lsm/bprm_check_security")
int BPF_PROG(block_command,
             struct linux_binprm *bprm,
             int ret)
{
    struct command_key key = {};
    const unsigned char *filename;
    __u32 uid;
    __u32 *rule;
    long len;

    if (ret != 0)
        return ret;

    uid = (__u32)bpf_get_current_uid_gid();

    if (uid == 0)
        return 0;

    filename = BPF_CORE_READ(
        bprm, file, f_path.dentry, d_name.name
    );

    if (!filename)
        return 0;

    len = bpf_probe_read_kernel_str(
        key.name, sizeof(key.name), filename
    );

    if (len <= 0 || len >= sizeof(key.name))
        return 0;

    rule = bpf_map_lookup_elem(&blocked, &key);

    if (!rule || *rule != RULE_GLOBAL)
        return 0;

    bpf_printk("blockcmd: denied uid=%u cmd=%s",
               uid, key.name);

    return -EPERM;
}

char LICENSE[] SEC("license") = "GPL";
