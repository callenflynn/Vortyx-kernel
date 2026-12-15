#!/bin/sh
# Build a portable Vortyx config from upstream's x86_64 defconfig plus a fragment.
set -eu
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
srctree=$(CDPATH= cd -- "$script_dir/.." && pwd)
out=${1:-"$srctree/out-vortyx"}
base=${2:-"$srctree/arch/x86/configs/x86_64_defconfig"}
arch=${ARCH:-x86_64}
cross=${CROSS_COMPILE:-}
merge="$srctree/scripts/kconfig/merge_config.sh"
[ -r "$base" ] || { echo "base config not found: $base" >&2; exit 2; }
[ -x "$merge" ] || chmod +x "$merge"
if [ -z "$cross" ] && command -v x86_64-linux-gnu-gcc >/dev/null 2>&1; then
    cross=x86_64-linux-gnu-
fi
mkdir -p "$out"
if [ "${VORTYX:-1}" = 0 ]; then
    if [ -e "$out/.config" ]; then
        echo "VORTYX=0: preserving existing $out/.config" >&2
    else
        make O="$out" ARCH="$arch" CROSS_COMPILE="$cross" x86_64_defconfig >/dev/null
    fi
else
    if [ -e "$out/.config" ]; then
        base_config="$out/.config"
    else
        make O="$out" ARCH="$arch" CROSS_COMPILE="$cross" x86_64_defconfig >/dev/null
        base_config="$out/.config"
    fi
    "$merge" -m -O "$out" "$base_config" "$srctree/arch/x86/configs/vortyx.fragment"
    yes "" | make O="$out" ARCH="$arch" CROSS_COMPILE="$cross" oldconfig
fi
# Stable trees may add hidden symbols after the base defconfig was generated.
# Answer their upstream defaults and generate auto.conf before prepare runs.
yes "" | make O="$out" ARCH="$arch" CROSS_COMPILE="$cross" syncconfig
printf '%s\n' "Vortyx config written to $out/.config"
