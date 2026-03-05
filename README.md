# LINX1010B Dual-Camera Fix (OV2680 + AtomISP)

This repository contains two pieces needed for stable built-in camera support on the LINX1010B (Bay Trail, AtomISP):

1. A DKMS-packaged OV2680 driver patch that avoids an `xvclk` clock-name collision when both sensors are enabled.
2. A Sway-friendly camera launcher that can select front/rear camera inputs on a single `/dev/video` node.

## Why this is needed

With ISP exposed as PCI `00:03.0` (`8086:0f38`) and both camera sensors enabled in firmware, stock `ov2680` can fail on the second sensor probe with:

`failed to register clk 'xvclk' ... -EEXIST`

The patch switches OV2680 clock lookup to use an auto-generated clock ID, allowing both sensors to probe.

## Repository Layout

- `dkms/ov2680.c` - patched OV2680 driver source
- `dkms/Makefile` - external module build file
- `dkms/dkms.conf` - DKMS metadata for auto-rebuild on kernel updates
- `scripts/install-dkms.sh` - install helper for Arch-based systems
- `scripts/camera-open` - front/rear-aware camera preview launcher
- `scripts/camera-list` - list V4L2 devices and camera inputs

## Install camera helper scripts

```bash
install -Dm755 scripts/camera-open ~/.local/bin/camera-open
install -Dm755 scripts/camera-front ~/.local/bin/camera-front
install -Dm755 scripts/camera-rear ~/.local/bin/camera-rear
install -Dm755 scripts/camera-pick ~/.local/bin/camera-pick
install -Dm755 scripts/camera-list ~/.local/bin/camera-list
```

Optional config at `~/.config/linx-camera.env`:

```bash
# Optional explicit mapping
FRONT_DEVICE=/dev/video0
REAR_DEVICE=/dev/video0
FRONT_INPUT=0
REAR_INPUT=1

# Used by camera-open pick/auto fallback (front or rear)
DEFAULT_ROLE=front
```

Usage:

```bash
camera-list
camera-front
camera-rear
camera-pick
```

## Install DKMS module (Arch)

```bash
sudo pacman -S --needed dkms linux-headers
sudo ./scripts/install-dkms.sh
sudo depmod -a
sudo reboot
```

After reboot:

```bash
modinfo -n ov2680
```

Expected path should be under `updates/dkms`.

## Verify

```bash
lspci -nn | grep 0f38
journalctl -k -b | grep -Ei 'atomisp|ov2680|camera'
v4l2-ctl -d /dev/video0 --list-inputs
```

You should see both OV2680 sensors detected and two V4L2 inputs on the AtomISP video device.

## Firmware Notes (LINX1010B)

On this device, hidden setup variables control ISP visibility and camera routing. The working combination used here was:

- ISP enable: on
- ISP PCI mode: `B0D3F0`
- Rear camera: `OV2680`
- Front camera: `OV2680`

Firmware variable editing is risky. Do not change setup variables unless you have a verified backup and recovery path.
