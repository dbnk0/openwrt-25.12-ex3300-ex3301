<!-- SPDX-License-Identifier: MIT -->
# Hardware

| | |
|---|---|
| SoC | EcoNet EN751627, MIPS 1004Kc, big-endian, 2 cores, 4 threads |
| RAM | 256 MiB DDR3 |
| Flash | 128 MiB SPI NAND, Winbond W25N01G |
| WiFi | MediaTek MT7915, 802.11ax, 2x2 on 2.4 GHz and 5 GHz, up to 80 MHz |
| Ethernet | 4x LAN, 1x WAN, 1000 Mbit/s, MT7530 switch in the SoC |
| USB | 1x USB 2.0. The socket is blue, but there is no USB 3 connection |
| Buttons | Reset, WPS, WiFi |
| UART | 115200 8N1 |
| Bootloader | Zyxel zloader (`ZHAL>`), then the EcoNet loader (`bldr>`) |

The WiFi chip uses two PCIe links, so it appears as two PCI devices.

The EX3301-T0 also has two phone ports (FXS).

## Flash layout

| Offset | Size | OpenWrt name | Content |
|---|---|---|---|
| `0x0000000` | 256 KiB | `bootloader` | Bootloader and MAC address |
| `0x0040000` | 256 KiB | `romfile` | Zyxel data |
| `0x0080000` | 4 MiB | `tclinux_kernel` | Slot 0: OpenWrt kernel |
| `0x0480000` | 36 MiB | `ubi` | Slot 0: OpenWrt root filesystem and settings |
| `0x2880000` | 39040 KiB | `tclinux_alt` | Slot 1: not changed by OpenWrt |
| `0x4ea0000` | 1 MiB | `wwan` | Zyxel data |
| `0x4fa0000` | 4 MiB | `factory_data` | Zyxel data |
| `0x53a0000` | 1 MiB | `rom-d` | Zyxel data |
| `0x54a0000` | 32 MiB | `misc` | Zyxel data |
| `0x74a0000` | 512 KiB | `factory` | WiFi calibration |
| `0x7520000` | 768 KiB | `reservearea` | Boot flag |

- **Slot 0** is a single partition of 40 MiB in the original firmware.
- **Boot flag:** last byte of the first 4 KiB in block 5 of `reservearea` (offset `0xa0fff`). The character `0` selects slot 0, `1` selects slot 1. `en75_chboot` changes it.
- **WiFi calibration:** start of `factory`, MT7915 EEPROM data stored as big-endian 16-bit words.

## MAC addresses

The address of the router is in `bootloader` at offset `0xff48`.

| Interface | Address |
|---|---|
| LAN | Address of the router |
| WiFi 2.4 GHz | + 1 |
| WiFi 5 GHz | + 2 |
| WAN | + 3 |
