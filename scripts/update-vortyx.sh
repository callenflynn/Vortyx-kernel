#!/bin/sh
# Update Vortyx from official Linux while retaining its downstream commits.
set -eu

remote=${VORTYX_UPSTREAM_REMOTE:-upstream}
branch=$(git symbolic-ref --quiet --short HEAD)

case "$branch" in
    upstream-linux|master)
        echo "Refusing to rebase protected branch '$branch'; use vortyx-next." >&2
        exit 2
        ;;
esac

git diff --quiet && git diff --cached --quiet || {
    echo "Working tree is not clean; commit or stash changes first." >&2
    exit 2
}

git fetch --prune "$remote"
git tag -f "vortyx-before-update-$(date -u +%Y%m%dT%H%M%SZ)" HEAD
git branch -f upstream-linux "$remote/master"
git rebase upstream-linux

echo "Updated $branch onto upstream-linux. Review conflicts and run your normal build/tests."
echo "No remote branch was force-pushed; publish explicitly after testing."
