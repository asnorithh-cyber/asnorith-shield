#!/usr/bin/env bash
# ==============================================================================
# Asnorith Shield — Automated Installer / Updater / Uninstaller
# Copyright (c) 2026 Asnorith Technologies
# Based on ArixShield Lite, Copyright (c) Mudit Kumar Prajapati (MIT License)
# ==============================================================================
set -euo pipefail

# Set this to wherever you host this project (or export ASNORITH_REPO_URL).
REPO_URL="${ASNORITH_REPO_URL:-https://github.com/asnorith-technologies/asnorith-shield.git}"
INSTALL_DIR="/opt/asnorith-shield"

C1='\033[38;5;45m'
C2='\033[38;5;153m'
MINT='\033[38;5;48m'
RED='\033[38;5;196m'
WHITE='\033[1;38;5;255m'
GRAY='\033[38;5;244m'
DARK='\033[38;5;239m'
NC='\033[0m'

if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}✘ Please run as root.${NC}"
    exit 1
fi

install_deps() {
    if command -v apt-get &>/dev/null; then
        apt-get update -qq
        apt-get install -y -qq clang llvm libbpf-dev iproute2 make git curl
        apt-get install -y -qq "linux-headers-$(uname -r)" 2>/dev/null || apt-get install -y -qq linux-libc-dev || true
        apt-get install -y -qq bpftool 2>/dev/null || apt-get install -y -qq linux-tools-common "linux-tools-$(uname -r)" linux-tools-generic 2>/dev/null || true
    elif command -v dnf &>/dev/null; then
        dnf install -y -q clang llvm libbpf-devel kernel-headers bpftool iproute make git curl
    fi
}

write_service() {
    cat << 'EOF_SVC' > /etc/systemd/system/asnorith-shield.service
[Unit]
Description=Asnorith Shield XDP DDoS Mitigator
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/bin/asnorith attach
ExecStop=/usr/local/bin/asnorith detach

[Install]
WantedBy=multi-user.target
EOF_SVC
    systemctl daemon-reload
    systemctl enable asnorith-shield.service >/dev/null 2>&1 || true
}

do_install() {
    echo -e "\n${C1}◆ Installing Asnorith Shield (XDP / eBPF DDoS Mitigator)...${NC}"
    if [[ -x /usr/local/bin/arixshield ]]; then
        echo -e "${C2}● Legacy ArixShield Lite detected. Both attach XDP to the same NIC, so only one can run.${NC}"
        echo -e "${C2}  Uninstall the old one first (its installer --uninstall) to avoid conflicts.${NC}"
        read -rp "Continue anyway? [y/N]: " cont
        [[ "${cont:-n}" =~ ^[Yy]$ ]] || exit 1
    fi
    install_deps
    rm -rf "$INSTALL_DIR"
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
    cd "$INSTALL_DIR"
    make install
    write_service
    systemctl restart asnorith-shield.service
    echo -e "\n${MINT}✔ Asnorith Shield installed and active!${NC}"
    echo -e " ${WHITE}Live Graphs :${NC} ${C1}asnorith monitor${NC}"
    echo -e " ${WHITE}Help Menu   :${NC} ${C2}asnorith help${NC}"
    echo -e " ${WHITE}Config File :${NC} /etc/asnorith-shield/asnorith.conf\n"
}

do_update() {
    echo -e "\n${C1}◆ Updating Asnorith Shield...${NC}"
    if [[ ! -d "${INSTALL_DIR}/.git" ]]; then
        echo -e "${C2}● Existing install not found — running fresh install...${NC}"
        do_install
        return
    fi
    cd "$INSTALL_DIR"
    git fetch --depth 1 origin main
    git reset --hard origin/main
    make clean && make install
    write_service
    systemctl restart asnorith-shield.service
    echo -e "\n${MINT}✔ Asnorith Shield updated & reloaded (config preserved)!${NC}"
    echo -e " ${WHITE}Live Graphs :${NC} ${C1}asnorith monitor${NC}"
    echo -e " ${WHITE}Help Menu   :${NC} ${C2}asnorith help${NC}\n"
}

do_uninstall() {
    echo -e "\n${RED}◆ Uninstalling Asnorith Shield...${NC}"
    if [[ -x "/usr/local/bin/asnorith" ]]; then
        /usr/local/bin/asnorith detach 2>/dev/null || true
    fi
    systemctl stop asnorith-shield.service 2>/dev/null || true
    systemctl disable asnorith-shield.service 2>/dev/null || true
    rm -f /etc/systemd/system/asnorith-shield.service
    systemctl daemon-reload 2>/dev/null || true
    rm -f /usr/local/bin/asnorith
    rm -rf "$INSTALL_DIR" /sys/fs/bpf/asnorith_shield
    read -rp "Remove config directory /etc/asnorith-shield? [y/N]: " rm_cfg
    if [[ "${rm_cfg:-n}" =~ ^[Yy]$ ]]; then
        rm -rf /etc/asnorith-shield
    fi
    echo -e "\n${MINT}✔ Asnorith Shield uninstalled cleanly.${NC}\n"
}

case "${1:-}" in
    --install)   do_install; exit 0 ;;
    --update)    do_update; exit 0 ;;
    --uninstall) do_uninstall; exit 0 ;;
esac

clear
echo -e ""
echo -e " ${C1}◆ ASNORITH SHIELD${NC} ${DARK}│${NC} ${WHITE}XDP / eBPF DDoS Mitigator & UDP Filter${NC} ${DARK}│${NC} ${GRAY}by Asnorith Technologies${NC}"
echo -e " ${DARK}╭─────────────────────────────────────────────────────────────────────────────╮${NC}"
echo -e " ${DARK}│${NC}  ${C1}[1]${NC} ${WHITE}Install Asnorith Shield${NC}                                                 ${DARK}│${NC}"
echo -e " ${DARK}│${NC}  ${C2}[2]${NC} ${WHITE}Update Asnorith Shield${NC}                                                  ${DARK}│${NC}"
echo -e " ${DARK}│${NC}  ${RED}[3]${NC} ${WHITE}Uninstall Asnorith Shield${NC}                                               ${DARK}│${NC}"
echo -e " ${DARK}│${NC}  ${GRAY}[0] Exit${NC}                                                                    ${DARK}│${NC}"
echo -e " ${DARK}╰─────────────────────────────────────────────────────────────────────────────╯${NC}"
echo -ne " ${C1}➜${NC} ${WHITE}Select Option${NC} ${GRAY}(0-3):${NC} "
read -r choice || true

case "$choice" in
    1) do_install ;;
    2) do_update ;;
    3) do_uninstall ;;
    0|*) echo -e "${GRAY}Exited.${NC}"; exit 0 ;;
esac
