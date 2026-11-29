
CC := gcc
CLANG := clang
BPFTOOL := bpftool

BUILD_DIR := build
ARCH := $(shell uname -m)

ifeq ($(ARCH),aarch64)
    BPF_ARCH := arm64
else ifeq ($(ARCH),x86_64)
    BPF_ARCH := x86
else
    $(error Unsupported architecture: $(ARCH))
endif

BPF_CFLAGS := -O2 -g -target bpfel \
    -D__TARGET_ARCH_$(BPF_ARCH) \
    -Wall -Wno-missing-declarations \
    -I$(BUILD_DIR)

CFLAGS := -O2 -g -Wall -Wextra
LIBBPF_FLAGS := $(shell pkg-config --cflags --libs libbpf)

.PHONY: all clean
.DELETE_ON_ERROR:

all: $(BUILD_DIR)/blockcmd.bpf.o $(BUILD_DIR)/loader

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/vmlinux.h: /sys/kernel/btf/vmlinux | $(BUILD_DIR)
	$(BPFTOOL) btf dump file /sys/kernel/btf/vmlinux format c > $@

$(BUILD_DIR)/blockcmd.bpf.o: blockcmd.bpf.c policy.h $(BUILD_DIR)/vmlinux.h
	$(CLANG) $(BPF_CFLAGS) -c blockcmd.bpf.c -o $@

$(BUILD_DIR)/loader: loader.c policy.h | $(BUILD_DIR)
	$(CC) $(CFLAGS) loader.c -o $@ $(LIBBPF_FLAGS)

clean:
	rm -rf $(BUILD_DIR)

