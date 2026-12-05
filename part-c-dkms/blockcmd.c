// SPDX-License-Identifier: GPL-2.0
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/kprobes.h>
#include <linux/binfmts.h>
#include <linux/cred.h>
#include <linux/uidgid.h>
#include <linux/string.h>
#include <linux/errno.h>

#define MAX_BLOCKED 16
#define MAX_CMD_LEN 64

static char *blocked[MAX_BLOCKED];
static int blocked_count;
module_param_array(blocked, charp, &blocked_count, 0444);
MODULE_PARM_DESC(blocked, "Comma-separated list of command names to block for non-root users");

struct block_data {
	uid_t uid;
	char cmd[MAX_CMD_LEN];
};

static int entry_handler(struct kretprobe_instance *ri, struct pt_regs *regs)
{
	struct linux_binprm *bprm;
	struct block_data *data;
	kuid_t kuid;
	const char *base;
	int i;

	kuid = current_uid();
	if (uid_eq(kuid, GLOBAL_ROOT_UID))
		return 1;

	bprm = (struct linux_binprm *)regs_get_kernel_argument(regs, 0);
	if (!bprm || !bprm->filename)
		return 1;

	base = kbasename(bprm->filename);
	for (i = 0; i < blocked_count; i++) {
		if (blocked[i] && strcmp(base, blocked[i]) == 0) {
			data = (struct block_data *)ri->data;
			data->uid = from_kuid(&init_user_ns, kuid);
			strscpy(data->cmd, base, sizeof(data->cmd));
			return 0;
		}
	}
	return 1;
}

static int ret_handler(struct kretprobe_instance *ri, struct pt_regs *regs)
{
	struct block_data *data = (struct block_data *)ri->data;

	regs_set_return_value(regs, -EPERM);
	pr_info("blockcmd_lkm: denied uid=%u cmd=%s\n", data->uid, data->cmd);
	return 0;
}

static struct kretprobe kp = {
	.kp.symbol_name = "security_bprm_check",
	.handler = ret_handler,
	.entry_handler = entry_handler,
	.data_size = sizeof(struct block_data),
	.maxactive = 64,
};

static int __init blockcmd_init(void)
{
	int ret = register_kretprobe(&kp);
	if (ret < 0) {
		pr_err("blockcmd_lkm: register_kretprobe failed (%d)\n", ret);
		return ret;
	}
	pr_info("blockcmd_lkm: loaded with %d blocked command(s)\n", blocked_count);
	return 0;
}

static void __exit blockcmd_exit(void)
{
	unregister_kretprobe(&kp);
	pr_info("blockcmd_lkm: unloaded\n");
}

module_init(blockcmd_init);
module_exit(blockcmd_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Ali Sobh");
MODULE_DESCRIPTION("CMPS 240 Part B: Block commands via kretprobe on security_bprm_check");
