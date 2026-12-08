CLANG ?= clang
ARCH := $(shell uname -m | sed 's/x86_64/x86/; s/aarch64/arm64/')
BUILD_DIR := build
BPF_SRC := bpf/asnorith_xdp.c
BPF_OBJ := $(BUILD_DIR)/asnorith_xdp.o

CFLAGS := -O2 -g -Wall -Wextra -target bpf -D__TARGET_ARCH_$(ARCH)
INCLUDES := -I/usr/include/$(shell uname -m)-linux-gnu -I/usr/include

.PHONY: all clean install

all: $(BPF_OBJ)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BPF_OBJ): $(BPF_SRC) | $(BUILD_DIR)
	$(CLANG) $(CFLAGS) $(INCLUDES) -c $< -o $@

install: all
	install -d /opt/asnorith-shield/build /etc/asnorith-shield
	@if [ "$$(realpath $(BPF_OBJ))" != "$$(realpath /opt/asnorith-shield/build/asnorith_xdp.o 2>/dev/null || echo '')" ]; then \
		install -m 644 $(BPF_OBJ) /opt/asnorith-shield/build/asnorith_xdp.o; \
	fi
	@if [ ! -f /etc/asnorith-shield/asnorith.conf ]; then \
		install -m 644 config/asnorith.conf /etc/asnorith-shield/asnorith.conf; \
	fi
	install -m 755 scripts/asnorith.sh /usr/local/bin/asnorith

clean:
	rm -rf $(BUILD_DIR)
