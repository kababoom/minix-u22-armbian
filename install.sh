#!/bin/sh
# Prepares an ophub Armbian S922X boot partition for the MINIX NEO U22-XJ.
# Usage: ./install.sh <mounted BOOT partition>    (/boot when run on the box itself)
set -eu
dtb=meson-g12b-minix-u22xj.dtb
here=$(cd "$(dirname "$0")" && pwd)
die() { echo "Error: $*. Nothing was changed." >&2; exit 1; }

[ $# = 1 ] || die "usage: $0 <mounted BOOT partition>"
boot=${1%/}
[ -f "$here/$dtb" ] || die "$dtb is missing next to this script"
[ -f "$boot/uEnv.txt" ] && [ -d "$boot/dtb/amlogic" ] || die "$1 is not an Armbian boot partition for Amlogic"
[ "$(grep -c '^FDT=' "$boot/uEnv.txt")" = 1 ] || die "expected exactly one FDT= line in $boot/uEnv.txt"
[ -w "$boot/uEnv.txt" ] || die "no permission to write to $boot (try sudo)"

new=$(sed "s#^FDT=.*#FDT=/dtb/amlogic/$dtb#" "$boot/uEnv.txt")
[ -f "$boot/uEnv.txt.orig" ] || cat "$boot/uEnv.txt" > "$boot/uEnv.txt.orig"
cat "$here/$dtb" > "$boot/dtb/amlogic/$dtb"
printf '%s\n' "$new" > "$boot/uEnv.txt"
sync
cmp "$here/$dtb" "$boot/dtb/amlogic/$dtb"
grep '^FDT=' "$boot/uEnv.txt"
echo "Done. Eject the card properly before you take it out."
