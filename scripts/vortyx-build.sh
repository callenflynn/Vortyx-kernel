#!/bin/sh
# Build Vortyx from the portable upstream-base fragment.
set -eu
VORTYX=${VORTYX:-1}
out=${O:-}
[ -n "$out" ] || out=.
arch=${ARCH:-x86_64}
cross=${CROSS_COMPILE:-}
if [ -z "$cross" ] && command -v x86_64-linux-gnu-gcc >/dev/null 2>&1; then
    cross=x86_64-linux-gnu-
fi
if [ "${VORTYX_RECONFIGURE:-0}" = 1 ] || [ ! -e "$out/.config" ]; then
    VORTYX="$VORTYX" scripts/vortyx-config.sh "$out"
fi
exec make O="$out" ARCH="$arch" CROSS_COMPILE="$cross" VORTYX="$VORTYX" "$@"
