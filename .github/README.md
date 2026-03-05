# LINX1010B OV2680 Dual-Camera DKMS Fix

DKMS-packaged fix for dual OV2680 sensors on Intel AtomISP Bay Trail tablets, plus optional camera helper scripts for quick front/rear preview.

## Overview

This mostly absolute pile of shite project solves a common dual-camera failure on Bay Trail devices where both OV2680 sensors are enabled without having to build a custom kernel:

- stock `ov2680` can fail probing the second sensor due to a clock-name collision (`xvclk`, `-EEXIST`)
- only one sensor appears usable even though firmware and ACPI expose both

The included driver patch changes OV2680 clock lookup to use an auto-generated clock ID, which allows both sensors to probe reliably.

## Features

- DKMS package for automatic module rebuilds on kernel updates
- Minimal OV2680 patch (`xvclk` collision fix)
- Camera helper scripts for front/rear/pick/toggle/list workflows
- Desktop-agnostic launcher behavior (works from terminal or menu/shortcut)
- Safe defaults for AtomISP preview (`640x480`, `yuyv422`) to avoid blank windows

## Tested Hardware

Validated on:

- Device: LINX LINX1010B
- CPU: Intel Atom Z3735F (4 cores)
- RAM: 2 GiB
- ISP: Intel AtomISP PCI `8086:0f38`
- Sensors: dual OV2680 (`OVTI2680:00` + `OVTI2680:01`)
- OS used during validation: Arch Linux (`linux 6.18.13-arch1-1`)

## Repository Layout

- `dkms/ov2680.c` patched OV2680 driver source
- `dkms/Makefile` external module build file
- `dkms/dkms.conf` DKMS metadata
- `scripts/install-dkms.sh` DKMS install helper (Arch-oriented)
- `scripts/camera-open` main preview launcher (`front|rear|pick`)
- `scripts/camera-front` open front camera
- `scripts/camera-rear` open rear camera
- `scripts/camera-pick` interactive device/input pick
- `scripts/camera-toggle` switch between front and rear
- `scripts/camera-list` list detected V4L2 devices and inputs

## Quick Start (Arch Linux)

Install required packages:

```bash
sudo pacman -S --needed dkms linux-headers v4l-utils ffmpeg
```

Install DKMS module:

```bash
sudo ./scripts/install-dkms.sh
sudo depmod -a
sudo reboot
```

Verify active module path after reboot:

```bash
modinfo -n ov2680
```

Expected path should be under `updates/dkms`.

## Install Helper Scripts

```bash
install -Dm755 scripts/camera-open ~/.local/bin/camera-open
install -Dm755 scripts/camera-front ~/.local/bin/camera-front
install -Dm755 scripts/camera-rear ~/.local/bin/camera-rear
install -Dm755 scripts/camera-pick ~/.local/bin/camera-pick
install -Dm755 scripts/camera-toggle ~/.local/bin/camera-toggle
install -Dm755 scripts/camera-list ~/.local/bin/camera-list
```

Optional config: `~/.config/linx-camera.env`

```bash
# Optional explicit mapping (single-node AtomISP setups often use one /dev/video node)
FRONT_DEVICE=/dev/video0
REAR_DEVICE=/dev/video0

# Optional fixed inputs (leave unset to auto-detect by input name)
# FRONT_INPUT=0
# REAR_INPUT=1

# Default mode fallback for auto/pick
DEFAULT_ROLE=front

# Replace running preview before opening another
REPLACE_PREVIEW=1

# Preview format defaults tuned for AtomISP reliability
PREVIEW_SIZE=640x480
PREVIEW_PIXEL_FORMAT=yuyv422
```

Use the helpers:

```bash
camera-front
camera-rear
camera-toggle
camera-pick
camera-list
```

## Desktop Integration (Optional)

These scripts are not tied to a specific desktop environment. You can call them from:

- keyboard shortcuts (Sway, i3, GNOME, KDE, XFCE)
- launcher menus
- terminal commands
- custom touch interfaces

The picker supports multiple menu tools when available: `fuzzel`, `wofi`, `rofi`, `dmenu`, or `fzf`.

## Verification

```bash
lspci -nn | grep 0f38
journalctl -k -b | grep -Ei 'atomisp|ov2680|camera'
v4l2-ctl -d /dev/video0 --list-inputs
```

Expected result:

- AtomISP present at PCI `00:03.0`
- both OV2680 sensors detected in kernel logs
- two V4L2 inputs available on the capture node

## Firmware Notes (LINX1010B)

On this model, hidden setup variables control ISP visibility and camera routing. Working firmware combination used during validation:

- ISP enabled
- ISP PCI mode: `B0D3F0`
- rear camera: `OV2680`
- front camera: `OV2680`

Firmware setup editing is inherently risky. Only change variables if you have a verified backup and recovery path.

## Acknowledgements

This project builds on upstream Linux camera driver work.

- Special thanks to EasyNetDev for the base reference project: https://github.com/EasyNetDev/atomisp-6.10-dkms

## Project Notes

This is a niche hardware-rescue project, not a general webcam framework.

And yes: it is a weird little project for an extreme trash tablet, but now cameras work.
