![Vortyx banner](assets/vortyx-banner2.png)

# Vortyx kernel

Vortyx is a branded x86_64 Linux kernel fork focused on desktop responsiveness, performance, and stability. It follows official Linux `master` through the `upstream` remote while carrying a downstream Vortyx source/configuration delta.

## What is included

Vortyx currently preserves the project’s existing scheduler, memory-management, I/O, networking, PCI, graphics, and CPU-frequency changes, together with its original branding and x86_64 configuration. The configuration enables the Vortyx defaults, including 1000 Hz ticks, preemption, performance CPU-frequency defaults, LZ4 zswap, Zstd kernel compression, and NTSYNC where supported by the selected upstream tree.

Source-level changes are part of the Vortyx branch and are therefore active in a Vortyx build by default. Configuration defaults are kept in `arch/x86/configs/vortyx_defconfig`.

## Build

For a normal Vortyx build, use the convenience target:

```sh
make vortyx
```

This generates the Vortyx configuration if no `.config` exists, then builds the kernel. To force regeneration of the configuration:

```sh
VORTYX_RECONFIGURE=1 ./scripts/vortyx-build.sh
```

The script supports an out-of-tree build directory:

```sh
O=../vortyx-build ./scripts/vortyx-build.sh -j"$(nproc)"
```

If you want upstream configuration defaults instead of the Vortyx defconfig, use:

```sh
VORTYX=0 make vortyx
```

or:

```sh
VORTYX=0 ./scripts/vortyx-build.sh -j"$(nproc)"
```

`VORTYX=0` opts out of Vortyx configuration defaults. It does not remove source-level changes from a Vortyx checkout. To build an unmodified official kernel, switch to the clean `upstream-linux` branch.

An existing `.config` is not overwritten automatically. Use `VORTYX_RECONFIGURE=1` when intentionally regenerating it.

## Repository branches

The maintained layout is:

```text
upstream-linux   exact local tracking branch for upstream/master
vortyx-next      active Vortyx development branch
master           release branch; update only from tested vortyx-next
vortyx-legacy    preserved pre-restructure branch
```

The `upstream` remote points to the official Linux repository. The `origin` remote remains the Vortyx GitHub fork.

## Updating from official Linux

Run this from `vortyx-next` with a clean worktree:

```sh
./scripts/update-vortyx.sh
```

The script fetches `upstream/master`, advances `upstream-linux`, tags the current Vortyx state, and rebases `vortyx-next` onto the new upstream. It never force-pushes or changes the GitHub fork automatically.

If a conflict occurs:

```sh
git status
# resolve the file(s)
git add path/to/resolved-file
git rebase --continue
```

To abandon the update:

```sh
git rebase --abort
```

After building and testing, publish explicitly:

```sh
git push --force-with-lease origin vortyx-next
```

Do not force-push `master` after publishing a release. Promote a tested development branch with a fast-forward merge and tag it:

```sh
git switch master
git merge --ff-only vortyx-next
git tag -a vortyx-<version> -m "Vortyx <version>"
git push origin master --tags
```

## Performance and stability policy

Each new performance change should be an identifiable commit and should be benchmarked against the same upstream base. A faster result on one workload is not enough: test latency, throughput, power/thermal behavior, suspend/resume, graphics, networking, storage, and general stability on the hardware Vortyx targets.

Third-party patches must be imported at a pinned commit or exact patch revision. Do not download an unpinned “latest” patch set during builds; reproducible Vortyx releases must be rebuildable from the Git history and configuration in this repository.

## Kernel documentation

The upstream kernel documentation remains authoritative for toolchain requirements, configuration, testing, and reporting bugs:

- [Building requirements](Documentation/process/changes.rst)
- [Kernel configuration](Documentation/kbuild/kconfig.rst)
- [Submitting patches](Documentation/process/submitting-patches.rst)
- [Reporting bugs](Documentation/admin-guide/reporting-issues.rst)
