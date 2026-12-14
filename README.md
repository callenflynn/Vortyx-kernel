![Vortyx logo](assets/vortyx.svg)

# Vortyx kernel

Vortyx is a small, stability-first Linux fork for portable x86_64 desktop builds. It tracks official Linux stable releases and keeps its downstream behavior additive, reviewable, and gated by Kconfig. It does not contain copied stale driver or subsystem files.

## Configuration

The portable desktop configuration starts with the official `arch/x86/configs/x86_64_defconfig` and applies `arch/x86/configs/vortyx.fragment`. Generate it in an output directory with:

```sh
./scripts/vortyx-config.sh ../vortyx-build
```

The fragment enables common desktop capabilities such as NVMe, AMDGPU, Bluetooth, Btrfs/XFS, overlayfs, BPF, BTF, BFQ, zram/zswap, BBR, CAKE, WireGuard, nftables, and module signing. It leaves CPU frequency policy on upstream schedutil defaults and explicitly disables known build/debug hazards such as WERROR, PM trace RTC, forced module unload, and kexec.

`CONFIG_VORTYX_TUNING` is off by default in Kconfig. The Vortyx fragment enables it and separately selects only conservative VFS cache pressure and max-map-count defaults. Scheduler, writeback, swap, readahead, and THP behavior remains upstream until measurements justify a change.

For a build using the generated configuration:

```sh
O=../vortyx-build ./scripts/vortyx-build.sh -j"$(nproc)" all
```

`VORTYX=0` selects the normal upstream x86_64 defconfig and does not overwrite an existing `.config`:

```sh
VORTYX=0 O=../linux-build ./scripts/vortyx-build.sh -j"$(nproc)" all
```

The checked-in `arch/x86/configs/vortyx_defconfig` is a generated CI/QEMU configuration. Prefer the fragment helper for desktop builds.

## Updating from stable Linux

The update path uses the official stable repository, enables Git rerere, creates a new immutable branch, and merges the selected stable tag without rewriting published history:

```sh
./scripts/update-vortyx.sh              # newest local vX.Y.Z stable tag
./scripts/update-vortyx.sh v7.3.9       # explicit stable tag
```

The script runs `scripts/vortyx-verify.sh` before printing the command to publish. It never pushes automatically. Conflicts are resolved normally, then rerere records the resolution for later stable updates. Before each update, a `vortyx-before-update-*` tag is created for rollback.

## Verification

```sh
./scripts/vortyx-verify.sh v7.3.9
VORTYX_QEMU=1 ./scripts/vortyx-verify.sh v7.3.9
```

Verification checks the allowlisted diff and line budgets, generates the portable config, runs `prepare modules_prepare`, and runs checkpatch against Vortyx commits. QEMU smoke testing requires `qemu-system-x86_64`; it is opt-in because the host may not provide QEMU.

## Policy

Stability and correctness take priority over speed. New tuning must be isolated, justified by reproducible A/B measurements on the same upstream base, and removable without copying or overwriting upstream files. Third-party patches must be pinned to an exact commit or patch revision.
