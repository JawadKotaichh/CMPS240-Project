
#ifndef BLOCKCMD_POLICY_H
#define BLOCKCMD_POLICY_H

#define CMD_NAME_LEN 64
#define MAX_RULES 128

#define RULE_GLOBAL 1
#define RULE_SSH 2

struct command_key {
    char name[CMD_NAME_LEN];
};

#endif

