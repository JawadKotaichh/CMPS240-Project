
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <signal.h>
#include <unistd.h>
#include <errno.h>
#include <bpf/libbpf.h>
#include <bpf/bpf.h>

#include "policy.h"

#define BPF_OBJECT "build/blockcmd.bpf.o"

static volatile sig_atomic_t running = 1;

static void stop_handler(int sig)
{
    (void)sig;
    running = 0;
}

int main(int argc, char **argv)
{
    struct bpf_object *obj = NULL;
    struct bpf_program *prog = NULL;
    struct bpf_link *link = NULL;

    int map_fd;
    int status = EXIT_FAILURE;

    if (argc < 2 || argc - 1 > MAX_RULES) {
        fprintf(stderr,
                "Usage: %s command1 command2 ...\n",
                argv[0]);
        return EXIT_FAILURE;
    }

    for (int i = 1; i < argc; i++) {
        size_t len = strlen(argv[i]);

        if (len == 0 || len >= CMD_NAME_LEN - 1 ||
            strchr(argv[i], '/') ||
            strchr(argv[i], ':')) {
            fprintf(stderr,
                    "Invalid command name: %s\n",
                    argv[i]);
            return EXIT_FAILURE;
        }
    }

    obj = bpf_object__open_file(BPF_OBJECT, NULL);

    if (!obj || libbpf_get_error(obj)) {
        fprintf(stderr, "Failed to open BPF object\n");
        return EXIT_FAILURE;
    }

    if (bpf_object__load(obj)) {
        fprintf(stderr, "Failed to load BPF object\n");
        goto cleanup;
    }

    printf("[+] BPF object loaded successfully\n");

    map_fd = bpf_object__find_map_fd_by_name(
        obj, "blocked"
    );

    if (map_fd < 0) {
        fprintf(stderr, "Failed to find blocked map\n");
        goto cleanup;
    }

    for (int i = 1; i < argc; i++) {
        struct command_key key = {};
        uint32_t value = RULE_GLOBAL;

        memcpy(key.name, argv[i], strlen(argv[i]));

        if (bpf_map_update_elem(
                map_fd, &key, &value, BPF_ANY)) {
            fprintf(stderr,
                    "Failed to add %s: %s\n",
                    argv[i], strerror(errno));
            goto cleanup;
        }

        printf("[+] Blocking command: %s\n", key.name);
    }

    prog = bpf_object__find_program_by_name(
        obj, "block_command"
    );

    if (!prog) {
        fprintf(stderr, "Failed to find BPF program\n");
        goto cleanup;
    }

    signal(SIGINT, stop_handler);
    signal(SIGTERM, stop_handler);

    link = bpf_program__attach_lsm(prog);

    if (!link || libbpf_get_error(link)) {
        fprintf(stderr, "Failed to attach BPF program\n");
        link = NULL;
        goto cleanup;
    }

    printf("[+] Attached to bprm_check_security\n");
    printf("[+] Command restriction is active\n");
    printf("[+] Press Ctrl+C to stop\n");

    status = EXIT_SUCCESS;

    while (running)
        sleep(1);

    printf("\n[+] Detaching BPF program\n");

cleanup:
    bpf_link__destroy(link);
    bpf_object__close(obj);

    return status;
}
