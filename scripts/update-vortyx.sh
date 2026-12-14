#!/bin/sh
# Create a new immutable Vortyx branch by merging the newest stable Linux tag.
set -eu
srctree=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$srctree"
stable_remote=${VORTYX_STABLE_REMOTE:-linux-stable}
target=${1:-}
git config rerere.enabled true
git config rerere.autoupdate true
git fetch "$stable_remote" --tags
if [ -z "$target" ]; then
    target=$(git tag -l 'v[0-9]*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1)
fi
[ -n "$target" ] || { echo 'no stable tag found' >&2; exit 2; }
git rev-parse --verify "$target^{commit}" >/dev/null
branch="vortyx-${target#v}"
if git show-ref --verify --quiet "refs/heads/$branch"; then
    echo "branch already exists: $branch" >&2; exit 3
fi
git tag "vortyx-before-update-$(date -u +%Y%m%dT%H%M%SZ)" HEAD
git switch -c "$branch"
git merge --no-ff --no-edit "$target"
"$srctree/scripts/vortyx-verify.sh" "$target"
printf '%s\n' "Update verified. Review and publish with: git push origin $branch"
