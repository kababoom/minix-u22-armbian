# Armbian (Debian) on the MINIX NEO U22-XJ

The MINIX NEO U22-XJ is an Android TV box with an Amlogic S922X, 4 GB of RAM, gigabit Ethernet and USB 3. MINIX left it on
Android 9. This repository makes it run mainline Linux, using the ready-made Armbian image from
[ophub/amlogic-s9xxx-armbian](https://github.com/ophub/amlogic-s9xxx-armbian).

That image already supports the Beelink GT-King, which is almost the same hardware. With the GT-King settings the U22-XJ does
start, but USB keeps resetting and there is no network. The device tree file in this repository fixes that.

> **Tested on one box**, with kernel 6.18.68. It has not been tried on other U22 models. Use it at your own risk.

## What works

| | |
|---|---|
| Gigabit Ethernet | works |
| USB 3 and USB 2 | works, about 250 MB/s from a USB 3 hard disk |
| HDMI console, keyboard | works |
| SD card, internal eMMC | works |
| Wi-Fi | driver loads and it finds networks; not used beyond that |
| Bluetooth | driver loads; not tested |
| Memory | 3.6 GB usable |
| **Sound** | **off**, see [below](#what-is-different-from-the-gt-king) |
| Hardware clock | not found; the time comes from the network |
| Video decoding, remote control, sleep | not tested |

## Used as a NAS

This is what we use the box for: a small home NAS with a 10 TB USB 3 hard disk (ext4), in use since the end of December 2026. The system runs
from the internal storage.

- **NFS** to a Proxmox server, for Jellyfin: 99 MB/s reading and 108 MB/s writing, close to the limit of gigabit Ethernet
- **DLNA** with minidlna, for VLC on an Apple TV
- About 3 TB copied to the disk so far without disk or USB errors, and around 40 °C under load

It is a single disk without redundancy, so keep a copy of anything you cannot download again.

## Installing on an SD card

Android on the internal storage is left alone.

**1. Download the image** (881 MB):
[Armbian_27.02.0_amlogic_s922x_trixie_6.18.68_server_2026.12.16.img.gz](https://github.com/ophub/amlogic-s9xxx-armbian/releases/download/Armbian_trixie_arm64_server_2026.12/Armbian_27.02.0_amlogic_s922x_trixie_6.18.68_server_2026.12.16.img.gz)

```
sha256  b000f83a55bc78a93d4dc5f0c08e55ccf0856664f3c003b7d5cbd44faa8823a9
```

There is no separate GT-King image: this one is for all S922X boxes. If the link is gone, take a newer `s922x` file from the
[releases page](https://github.com/ophub/amlogic-s9xxx-armbian/releases) and see [Other kernels](#other-kernels).

**2. Write it to an SD card**, for example with [balenaEtcher](https://etcher.balena.io/). This erases the card.

**3. Adapt the card to the U22-XJ.** Take the card out and put it back in, so that the `BOOT` partition appears. Then, on macOS or Linux:

```sh
git clone https://github.com/kababoom/minix-u22-armbian
cd minix-u22-armbian
./install.sh /Volumes/BOOT        # Linux: the folder where BOOT is mounted
```

Or by hand, which also works on Windows:

- copy `meson-g12b-minix-u22xj.dtb` to the folder `dtb/amlogic` on `BOOT`;
- in `uEnv.txt` on `BOOT`, change the line that starts with `FDT=` to
  `FDT=/dtb/amlogic/meson-g12b-minix-u22xj.dtb`

**4. Start from the card.** Put the card in the box, start Android, and turn on USB debugging in the developer options. Then, from a computer
with [adb](https://developer.android.com/tools/releases/platform-tools):

```sh
adb connect <ip address of the box>
adb shell reboot update
```

This is needed once. From then on the box looks for a system on SD, then on USB, and then on the internal storage. Take the card out and
Android starts again.

**5. Log in** over SSH or with a keyboard, as `root` with password `1234`. You have to choose a new password straight away.

## Before you update or install to eMMC

- **Kernel updates** can remove the device tree file or replace the kernel it was made for. To keep the kernel as it is:
  `sudo apt-mark hold linux-image-current-meson64`. After a kernel change, and before you restart, build the file again
  ([Other kernels](#other-kernels)) and run `sudo ./install.sh /boot`.
- **Do not run `armbian-install` just like that.** It erases Android, and this box is not on its list of supported models. Make a full
  copy of the internal storage first.

## What is different from the GT-King

All changes are in [`minix-u22xj.dtso`](minix-u22xj.dtso):

| | GT-King file | U22-XJ |
|---|---|---|
| Reset of the USB hub (Genesys 05e3:0610 / 0612) | not described; the pin is SPDIF out | GPIOH_4, must stay high |
| USB power switch | GPIOZ_7, an Ethernet data line on the U22-XJ | GPIOH_5 |
| Memory | 1 GB | 3840 MB |
| Sound | on | off: the SPDIF driver takes over GPIOH_4, which switches the USB hub off after about 14 seconds |

The pins were read from the original Android system, through `/sys/kernel/debug/gpio` and `/proc/device-tree`. HDMI sound can probably
work again if SPDIF is left out of the sound card. Pull requests are welcome.

## Other kernels

`meson-g12b-minix-u22xj.dtb` was made for kernel 6.18.68. For another version, build it from the GT-King file of that kernel:

```sh
sudo apt install device-tree-compiler      # macOS: brew install dtc
./build.sh /boot/dtb/amlogic/meson-g12b-gtking.dtb
```

## Licence and credits

The device tree is based on `meson-g12b-gtking.dts` from the Linux kernel by Neil Armstrong (BayLibre) and Christian Hewitt, and is
available under GPL-2.0+ or MIT, like the original. The rest of this repository is GPL-2.0. The image is made by
[ophub](https://github.com/ophub/amlogic-s9xxx-armbian) and is not part of this repository.

This project is not connected to MINIX, Beelink or Armbian.
