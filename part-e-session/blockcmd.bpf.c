
#include "vmlinux.h"
#include <bpf/bpf_helpers.h>
#include <bpf/bpf_tracing.h>
#include <bpf/bpf_core_read.h>
#include "policy.h"

#define EPERM 1
#define MAX_ANCESTORS 32
#define COMM_LEN 16

struct {
    __uint(type, BPF_MAP_TYPE_HASH);
    __uint(max_entries, MAX_RULES);
    __type(key, struct command_key);
    __type(value, __u32);
} blocked SEC(".maps");

static __always_inline int is_ssh_session(void)
{
    struct task_struct *task;

    task = (void *)bpf_get_current_task();

#pragma clang loop unroll(disable)
    for (int i = 0; i < MAX_ANCESTORS; i++) {
        struct task_struct *parent = NULL;
        char comm[COMM_LEN] = {};
        long len;

        if (!task)
            break;

        if (BPF_CORE_READ_INTO(&parent, task, real_parent))
            break;

        if (!parent || parent == task)
            break;

        len = bpf_core_read_str(
            comm, sizeof(comm), &parent->comm
        );

        if (len > 0 &&
            comm[0] == 's' &&
            comm[1] == 's' &&
            comm[2] == 'h' &&
            comm[3] == 'd') {

            /* Match sshd exactly. */
            if (len == 5 && comm[4] == '\0')
                return 1;

            /* Match sshd-session exactly. */
            if (len == 13 &&
                comm[4] == '-' &&
                comm[5] == 's' &&
                comm[6] == 'e' &&
                comm[7] == 's' &&
                comm[8] == 's' &&
                comm[9] == 'i' &&
                comm[10] == 'o' &&
                comm[11] == 'n' &&
                comm[12] == '\0')
                return 1;
        }

        task = parent;
    }

    return 0;
}

SEC("lsm/bprm_check_security")
int BPF_PROG(block_command,
             struct linux_binprm *bprm,
             int ret)
{
    struct command_key key = {};
    const unsigned char *filename;
    __u32 uid;
    __u32 *rule;
    __u32 mode;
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

    if (!rule)
        return 0;

    mode = *rule;

    if (mode == RULE_SSH) {
        if (!is_ssh_session())
            return 0;
    } else if (mode != RULE_GLOBAL) {
        return 0;
    }

    bpf_printk("blockcmd: denied uid=%u cmd=%s scope=%u",
               uid, key.name, mode);

    return -EPERM;
}

char LICENSE[] SEC("license") = "GPL";

