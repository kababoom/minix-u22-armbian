#!/bin/sh
# Builds the U22-XJ dtb from the GT-King dtb of any kernel. Needs dtc and fdtoverlay
# (Debian: apt install device-tree-compiler, macOS: brew install dtc).
# Usage: ./build.sh <meson-g12b-gtking.dtb> [output.dtb]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
[ $# -ge 1 ] || { echo "Usage: $0 <meson-g12b-gtking.dtb> [output.dtb]" >&2; exit 1; }
out=${2:-meson-g12b-minix-u22xj.dtb}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
dtc -q -@ -I dts -O dtb -o "$tmp/u22.dtbo" "$here/minix-u22xj.dtso"
fdtoverlay -i "$1" -o "$tmp/out.dtb" "$tmp/u22.dtbo"
cat "$tmp/out.dtb" > "$out"
echo "Written: $out"
