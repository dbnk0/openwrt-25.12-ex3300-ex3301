<!-- SPDX-License-Identifier: MIT -->
# OpenWrt 25.12 for Zyxel EX3300-T0 and EX3301-T0

OpenWrt 25.12 does not support these routers. This repository contains patches that add the support, and a script that builds the images. The OpenWrt release that the patches apply to is in [`BASE`](BASE).

| Device | Status |
|---|---|
| EX3300-T0 | Tested |
| EX3301-T0 | Builds, **not tested by me**. It is an EX3300-T0 with two phone ports |

This is an unofficial project, not affiliated with OpenWrt or Zyxel. Use it at your own risk.

## What works

- Ethernet: 4x LAN and 1x WAN, with VLANs
- WiFi: 2.4 GHz and 5 GHz, as access point and client
- USB 2.0
- LEDs and buttons
- Settings survive a reboot, and `sysupgrade` works
- Installation does not change the second slot. You can start the firmware there if it works

Not supported:

- Phone ports of the EX3301-T0
- Hardware flow offloading

## Download

Prebuilt images are in the [latest release](https://github.com/dbnk0/openwrt-25.12-ex3300-ex3301/releases/latest). It also contains an Image Builder, which creates images with your own selection of packages without compiling OpenWrt.

| Image | Use |
|---|---|
| `*-squashfs-tclinux.trx` | First installation through the bootloader |
| `*-squashfs-sysupgrade.bin` | Upgrade from OpenWrt |
| `*-initramfs-kernel.bin` | Boots from RAM for testing and backups, without installing OpenWrt |

## Build

To build the images yourself, install the [build requirements](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem) of OpenWrt, then run:

    ./build.sh

The build needs about 12 GB of disk space. To select packages first:

    ./build.sh prepare
    make -C openwrt menuconfig
    ./build.sh

- Unlike the prebuilt images, your own images do not contain the LuCI web interface (by default). Select the package `luci` to add it.
- Select all kernel modules (`kmod-*`) that you need. OpenWrt does not publish them for this target, so they cannot be installed later.

The images are in `openwrt/bin/targets/econet/en751627`.

## Install

You need a serial adapter. See [docs/install.md](docs/install.md). The hardware and the flash layout are described in [docs/hardware.md](docs/hardware.md).

## Credits

Most of the hardware support was written by others:

- [Caleb James DeLisle](https://github.com/cjdelisle): EcoNet target, EN751627 and EX3301-T0 support, [Ethernet driver](https://github.com/cjdelisle/econet_eth) and [bootloader unlock tool](https://github.com/cjdelisle/ATENv3)
- Ahmed Naseef: EN7528 support, which the EN751627 support builds on
- Navid Ghahremani: flash layout with `sysupgrade`, Ethernet, LEDs, buttons and calibration data ([#25475](https://github.com/openwrt/openwrt/pull/25475))
- koenieee: original EN751627 support in the switch driver and the Ethernet driver ([VMG8825-T50 port](https://github.com/koenieee/VMG8825-T50-Openwrt-support))
- John Rowe: updated both for current OpenWrt and tested them on another device ([#26817](https://github.com/openwrt/openwrt/pull/26817), [econet_eth #20](https://github.com/cjdelisle/econet_eth/pull/20), submitted by Andre Heider)
- Gary Dotzler: one of the packet steering fixes ([#25016](https://github.com/openwrt/openwrt/pull/25016))

I (well, Claude really) ported this to OpenWrt 25.12, added the EX3300-T0, and fixed problems in the Ethernet driver and in packet steering that made WiFi slow. Each patch describes its changes and sources.

## License

- `patches/`: [GPL-2.0-only](LICENSE), like OpenWrt. License headers of individual files in the patches still apply.
- Everything else: [MIT](LICENSES/MIT.txt)
