#!/bin/sh
# Build Vortyx with its checked-in defaults, or use upstream defaults with VORTYX=0.
set -eu

VORTYX=${VORTYX:-1}
O=${O:-}
MAKE_ARGS=""
[ -n "$O" ] && MAKE_ARGS="O=$O"

if [ "$VORTYX" = "0" ]; then
    config_target=defconfig
else
    config_target=vortyx_defconfig
fi

# Keep an existing .config unless VORTYX_RECONFIGURE=1 is requested.
config_path=".config"
[ -n "$O" ] && config_path="$O/.config"
if [ "${VORTYX_RECONFIGURE:-0}" = "1" ] || [ ! -e "$config_path" ]; then
    # shellcheck disable=SC2086
    make $MAKE_ARGS VORTYX="$VORTYX" "$config_target"
fi

# shellcheck disable=SC2086
exec make $MAKE_ARGS VORTYX="$VORTYX" "$@"
