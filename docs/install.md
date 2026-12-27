<!-- SPDX-License-Identifier: MIT -->
# Installation

**Risk:** if the bootloader is damaged, the router can only be repaired with a flash programmer. Nothing below writes to the bootloader. Don't use the bootloader commands `ATUB` and `ATCM`.

The flash has two slots for firmware. OpenWrt is written to slot 0. Slot 1 is not changed. You can go back to the firmware there, but only if it works. Any firmware in slot 0 is lost.

These steps were tested on the EX3300-T0. For the EX3301-T0, use its model name and images instead.

## You need

- A 3.3 V serial adapter, connected to GND, RX and TX, **not** to VCC. Settings: 115200 8N1.
- A computer connected to a LAN port, with the static address `192.168.1.2/24`
- A TFTP client. The commands below are for `tftp-hpa`.
- [ATENv3](https://github.com/cjdelisle/ATENv3), which computes the bootloader password

## 1. Unlock the bootloader

1. Power on the router and press `b` within one second. The prompt `ZHAL>` appears.
2. Run `ATSE EX3300-T0`. It prints a seed.
3. On the computer, run `./atenv3_passwd <seed>`.
4. Run `ATEN 1,<password>`.

The seed changes with every start, so repeat this each time you need the bootloader.

## 2. Back up the flash

Recommended. The `factory` partition contains the WiFi calibration of your router and cannot be replaced.

1. At `ZHAL>`, run `ATLD x`. The router starts a TFTP server.
2. On the computer:

       tftp -m binary 192.168.1.1 -c put openwrt-*-zyxel_ex3300-t0-initramfs-kernel.bin x

3. When the prompt is back, run `ATGU`, then `jump 80020000` at `bldr>`. OpenWrt starts from RAM.
4. On the computer, save all partitions:

       ssh root@192.168.1.1 cat /proc/mtd | tee mtd.txt
       for i in $(sed -n 's/^mtd\([0-9]*\):.*/\1/p' mtd.txt); do
           ssh root@192.168.1.1 cat /dev/mtd$i > mtd$i.bin
       done

5. Check that all files are complete:

       grep -q '"factory"' mtd.txt || echo "mtd.txt is incomplete"
       sed -n 's/^mtd\([0-9]*\): \([0-9a-f]*\).*/\1 \2/p' mtd.txt | while read i size; do
           [ "$(wc -c < mtd$i.bin)" -eq $((0x$size)) ] || echo "mtd$i.bin is incomplete"
       done

   The commands print nothing if everything is fine. If a file is reported as incomplete, copy it again before you continue. If it is `mtd.txt`, repeat the whole step 4. The `factory` partition is the most important one.
6. Reboot and unlock the bootloader again.

The backup contains passwords and other private data. Do not publish it.

## 3. Install OpenWrt

1. At `ZHAL>`, run `ATUR RAS.bin,0`. The router starts a TFTP server.
2. On the computer:

       tftp -m binary 192.168.1.1 -c put openwrt-*-zyxel_ex3300-t0-squashfs-tclinux.trx RAS.bin

3. Wait. The router writes slot 0, selects it and starts OpenWrt at `192.168.1.1`.

WiFi is off by default, and no root password is set.

## Upgrade

Use `sysupgrade` with the `*-squashfs-sysupgrade.bin` image. Installing through the bootloader again also works, but deletes all settings.

An EX3301-T0 with OpenWrt that has a read-only root filesystem uses a different flash layout. Install it through the bootloader.

## Warning about the original firmware

Zyxel firmware V5.50(ABVY.7.2)C0 (likely others too) contains a bootloader updater. At every start, it compares the serial number of the router with a list and replaces the bootloader if it is listed. A failed update makes the router unusable.

## Switch between the slots

| From | To | How |
|---|---|---|
| OpenWrt | Slot 1 | `en75_chboot factory`, then `reboot` |
| Bootloader | Slot 1, once | `ATCF 1`, then `ATGO` |
| Bootloader | OpenWrt, once | `ATCF 0`, then `ATGO`. To keep it, run `en75_chboot openwrt` in OpenWrt |

If OpenWrt does not start, use the bootloader to start slot 1 or to install OpenWrt again.
