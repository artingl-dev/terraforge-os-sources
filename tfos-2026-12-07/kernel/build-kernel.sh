#!/bin/sh
# Builds the three TF OS kernels exactly as shipped (Linux 6.18.63, riscv64), from this directory:
#   tf-board  the desk computer and the server (tfos-install.img, tfos-server.img)
#   tf-lite   the embedded board (tfos-lite.img)
#   tf-router the router appliance (tfos-router.img)
# Needs a riscv64 cross compiler (Debian/Ubuntu: gcc-riscv64-linux-gnu), make, flex, bison, bc, cpio.
#   sh build-kernel.sh [board|lite|router ...]       (all three by default; out/<name>/arch/riscv/boot/Image)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
SRC=$HERE/linux-6.18.63
if [ ! -d "$SRC" ]; then
  cat "$ROOT"/linux/linux-6.18.63.tar.xz.part-* > "$HERE/linux-6.18.63.tar.xz"
  (cd "$ROOT/linux" && sha256sum -c SHA256SUMS --ignore-missing)
  tar xJf "$HERE/linux-6.18.63.tar.xz" -C "$HERE"
  for p in "$HERE"/patches/*.patch; do patch -s -p1 -d "$SRC" < "$p"; done
fi
for name in ${*:-board lite router}; do
  O=$HERE/out/$name
  mkdir -p "$O"
  make -s -C "$SRC" ARCH=riscv CROSS_COMPILE=riscv64-linux-gnu- O="$O" tinyconfig
  case $name in
    board)  cat "$HERE/fragments/tf-board.config" >> "$O/.config" ;;
    lite)   cat "$HERE/fragments/tf-lite.config" >> "$O/.config" ;;
    router) cat "$HERE/fragments/tf-lite.config" "$HERE/fragments/tf-router.config" >> "$O/.config" ;;
    *) echo "board, lite or router" >&2; exit 1 ;;
  esac
  make -s -C "$SRC" ARCH=riscv CROSS_COMPILE=riscv64-linux-gnu- O="$O" olddefconfig
  # (the result is the configuration shipped: config-<name> beside this script)
  cmp -s "$O/.config" "$HERE/config-$name" || echo "note: $name's .config differs from config-$name (a different compiler version changes a few CC_/AS_ lines)" >&2
  make -s -C "$SRC" ARCH=riscv CROSS_COMPILE=riscv64-linux-gnu- O="$O" -j"$(nproc)" Image
  echo "$name: $O/arch/riscv/boot/Image"
done
