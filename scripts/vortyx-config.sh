#!/bin/sh
# Build a portable Vortyx config from upstream's x86_64 defconfig plus a fragment.
set -eu
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
srctree=$(CDPATH= cd -- "$script_dir/.." && pwd)
out=${1:-"$srctree/out-vortyx"}
base=${2:-"$srctree/arch/x86/configs/x86_64_defconfig"}
arch=${ARCH:-x86_64}
merge="$srctree/scripts/kconfig/merge_config.sh"
[ -r "$base" ] || { echo "base config not found: $base" >&2; exit 2; }
[ -x "$merge" ] || chmod +x "$merge"
mkdir -p "$out"
make O="$out" ARCH="$arch" x86_64_defconfig >/dev/null
"$merge" -m -O "$out" "$out/.config" "$srctree/arch/x86/configs/vortyx.fragment"
make O="$out" ARCH="$arch" olddefconfig
printf '%s\n' "Vortyx config written to $out/.config"
