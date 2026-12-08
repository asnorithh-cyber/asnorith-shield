# 🛡️ Asnorith Shield — DDoS Mitigator

**Kernel-level XDP / eBPF DDoS protection, UDP flood filter & live traffic monitor**
*by Asnorith Technologies — for Linux VPS, game servers and cloud hosting nodes*

[![License: MIT](https://img.shields.io/badge/License-MIT-0EA5E9?style=flat-square)](LICENSE)
[![Engine](https://img.shields.io/badge/Engine-XDP%20%2F%20eBPF-1D232A?style=flat-square&logo=linux&logoColor=white)](#)
[![Platform](https://img.shields.io/badge/Platform-Ubuntu%20%7C%20Debian%20%7C%20AlmaLinux%20%7C%20Rocky-2563EB?style=flat-square)](#)

---

## Overview

Asnorith Shield drops malicious packets **at the NIC driver / XDP layer**, before they reach the Linux network stack (`sk_buff`) or consume application CPU. It pairs a dependency-free C eBPF program with a live terminal graph monitor.

## Quick install

Run as `root` on Ubuntu, Debian, AlmaLinux or Rocky Linux:

```bash
bash <(curl -sL https://YOUR-HOST/asnorith-shield/install.sh)
```

Or from a clone: `sudo ./install.sh` (menu) · `--install` · `--update` · `--uninstall`.

## Protection features

| Module | What it mitigates |
| :--- | :--- |
| **UDP flood & amplification filter** | Per-IP UDP PPS limiting (`BPF_MAP_TYPE_LRU_HASH`), malformed length drops, reflection source-port blocking (17, 19, 111, 123, 137, 138, 161, 389, 520, 1900, 3702, 11211). |
| **RakNet / Bedrock L7 validation** | Optional per-port packet-ID inspection (`RAKNET_PORT=19132`); drops and auto-blacklists invalid UDP. |
| **Auto-blacklist & auto-mitigate** | Flood/invalid IPs go into `acl_map` (`AUTO_BLOCK=1`); toggle `AUTO_MITIGATE=1\|0` live (XDP drop vs monitor-only). |
| **TCP SYN & invalid-flag filter** | Per-IP SYN-flood limiting; drops Null, Xmas, SYN+FIN and SYN+RST. |
| **ICMP flood limiter** | Caps echo floods per source IP. |
| **Whitelist / blacklist** | Line-rate `XDP_PASS` / `XDP_DROP` via `acl_map`. |
| **Auto native / generic mode** | Uses `xdpdrv` when the driver supports it, else `xdpgeneric`. |
| **Live sparkline & bar graphs** | `asnorith monitor`: RX/TX Mbps, PPS trend, drop trend, per-vector counters, top-8 source IPs. |

## CLI

| Command | Description |
| :--- | :--- |
| `asnorith monitor` | Live PPS, Mbps & mitigation graphs (keys: B/W/U/A/Q) |
| `asnorith status` | XDP attachment status |
| `asnorith attach` / `detach` | Attach or detach the filter on the primary NIC |
| `asnorith auto-mitigate on\|off` | Drop at XDP, or monitor-only |
| `asnorith reload` | Hot-reload `/etc/asnorith-shield/asnorith.conf` into eBPF maps |
| `asnorith whitelist <ip>` | Always allow `<ip>` |
| `asnorith blacklist <ip>` | Drop `<ip>` at XDP |
| `asnorith unblock <ip>` | Remove `<ip>` from the ACL map |

Config: `/etc/asnorith-shield/asnorith.conf` · Service: `asnorith-shield.service`

## Credits & license

MIT licensed. Asnorith Shield is derived from **ArixShield Lite** by Mudit Kumar Prajapati (MIT). See [LICENSE](LICENSE) and [NOTICE](NOTICE).
