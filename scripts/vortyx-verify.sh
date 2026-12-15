#!/bin/sh
# Verify a Vortyx branch against the upstream tag it is based on.
set -eu
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
srctree=$(CDPATH= cd -- "$script_dir/.." && pwd)
upstream_ref=${1:-"$(git -C "$srctree" describe --tags --match 'v[0-9]*' --abbrev=0)"}
out=${VORTYX_VERIFY_OUT:-"$(mktemp -d "${TMPDIR:-/tmp}/vortyx-verify.XXXXXX")"}
allow="$srctree/scripts/vortyx-allowlist.txt"
arch=${ARCH:-x86_64}
cross=${CROSS_COMPILE:-}
if [ -z "$cross" ] && command -v x86_64-linux-gnu-gcc >/dev/null 2>&1; then
    cross=x86_64-linux-gnu-
fi
cd "$srctree"
[ -s "$allow" ]
fail=0
changed=$(mktemp "${TMPDIR:-/tmp}/vortyx-changed.XXXXXX")
git diff --name-only "$upstream_ref"..HEAD >"$changed"
while IFS= read -r file; do
    case "$file" in ''|'#'*) continue;; esac
    if ! git diff --quiet "$upstream_ref"..HEAD -- "$file" 2>/dev/null; then
        if ! grep -Fxq "$file" "$allow"; then
            echo "forbidden changed file: $file" >&2; fail=1
        fi
    fi
done <"$changed"
# Guard against stale-file overlays. Budgets are intentionally small except the generated CI config.
while read -r add del file; do
    case "$file" in
      arch/x86/configs/vortyx_defconfig) max=7000;;
      README.md) max=250;;
      *) max=120;;
    esac
    if [ "$add" != '-' ] && [ $((add + del)) -gt "$max" ]; then
        echo "line budget exceeded: $file ($add+$del > $max)" >&2; fail=1
    fi
done <<EOF2
$(git diff --numstat "$upstream_ref"..HEAD)
EOF2
[ "$fail" -eq 0 ]
ARCH="$arch" CROSS_COMPILE="$cross" "$srctree/scripts/vortyx-config.sh" "$out"
make O="$out" ARCH="$arch" CROSS_COMPILE="$cross" prepare modules_prepare
if command -v scripts/checkpatch.pl >/dev/null 2>&1; then
    for commit in $(git rev-list --no-merges "$upstream_ref"..HEAD); do
        checkpatch_log=$(mktemp "${TMPDIR:-/tmp}/vortyx-checkpatch.XXXXXX")
        if ! scripts/checkpatch.pl --no-tree --terse --no-signoff --git "$commit^..$commit" >"$checkpatch_log" 2>&1; then
            cat "$checkpatch_log" >&2
            grep -q 'ERROR:' "$checkpatch_log" && { rm -f "$checkpatch_log"; exit 1; }
        fi
        rm -f "$checkpatch_log"
    done
fi
if [ "${VORTYX_QEMU:-0}" = 1 ]; then
    command -v qemu-system-x86_64 >/dev/null 2>&1 || { echo 'VORTYX_QEMU=1 requires qemu-system-x86_64' >&2; exit 2; }
    make O="$out" ARCH="$arch" CROSS_COMPILE="$cross" -j"${JOBS:-2}" bzImage
    timeout "${QEMU_TIMEOUT:-20}" qemu-system-x86_64 -nographic -no-reboot -m 512 \
      -kernel "$out/arch/x86/boot/bzImage" -append 'console=ttyS0 panic=-1' \
      -serial stdio -display none 2>&1 | tee "$out/qemu.log" || true
    ! grep -Eiq 'BUG:|WARNING:|Oops:|kernel panic|lockdep' "$out/qemu.log"
fi
printf '%s\n' "Vortyx verification passed for $upstream_ref; output=$out"
