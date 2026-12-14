#!/bin/sh
# Build Vortyx from the portable upstream-base fragment.
set -eu
VORTYX=${VORTYX:-1}
out=${O:-}
[ -n "$out" ] || out=.
if [ "${VORTYX_RECONFIGURE:-0}" = 1 ] || [ ! -e "$out/.config" ]; then
    VORTYX="$VORTYX" scripts/vortyx-config.sh "$out"
fi
exec make O="$out" VORTYX="$VORTYX" "$@"
