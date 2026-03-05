#!/usr/bin/env bash
set -euo pipefail

PKG_NAME="ov2680-dualcam"
PKG_VER="1.0.0"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/dkms"
DST_DIR="/usr/src/${PKG_NAME}-${PKG_VER}"

if [[ ! -f "${SRC_DIR}/ov2680.c" || ! -f "${SRC_DIR}/dkms.conf" ]]; then
  echo "Missing dkms sources in ${SRC_DIR}" >&2
  exit 1
fi

sudo install -d "${DST_DIR}"
sudo install -m 644 "${SRC_DIR}/ov2680.c" "${DST_DIR}/ov2680.c"
sudo install -m 644 "${SRC_DIR}/Makefile" "${DST_DIR}/Makefile"
sudo install -m 644 "${SRC_DIR}/dkms.conf" "${DST_DIR}/dkms.conf"

if dkms status -m "${PKG_NAME}" -v "${PKG_VER}" | grep -q .; then
  sudo dkms remove -m "${PKG_NAME}" -v "${PKG_VER}" --all
fi

sudo dkms add -m "${PKG_NAME}" -v "${PKG_VER}"
sudo dkms build -m "${PKG_NAME}" -v "${PKG_VER}"
sudo dkms install -m "${PKG_NAME}" -v "${PKG_VER}"

echo "Installed ${PKG_NAME}/${PKG_VER} via DKMS"
