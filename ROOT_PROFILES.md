# Root profiles

Root implementations are selectable because KernelSU-family drivers all claim
the same `CONFIG_KSU` symbols and cannot be built together.

## FinaSU (in-tree, default)

The default build already includes FinaSU v2.2.1 (manager 33463) vendored
in `drivers/kernelsu` with the fixed version/signature from ELEMENT-vortex
(built-in, tracepoint backend), SUSFS v2.4.0 (`CONFIG_KSU_SUSFS=y`) and
NoMount — all enabled in `sweet_defconfig`. Just build as usual:

```sh
./sweet/build.sh kernel   # or a full zip: ./sweet/build.sh
```

`sweet/root.sh` + `ROOT=finasu` remains as an alternative path to rebuild
the driver from an external FinaSU checkout pinned by `FINASU_REF`.

**Rootless variant**: `ROOT=noroot ./sweet/build.sh` disables KSU, SUSFS
and NoMount in `.config` — same kernel and drivers, no root stack. The
GitHub Actions workflow exposes both variants (`finasu` / `noroot`).

## Multi-manager KSU

The multi-manager option is KSU-Universal as an alternative LKM profile. It
provides KernelSU, KernelSU-Next, BakaSU, SukiSU Ultra and FinaSU manager
profiles through one module. It must not be combined with source-integrated
FinaSU; build/load it separately against this kernel's exact KMI.

## SUSFS and NoMount

NoMount is integrated in-tree and enabled as `CONFIG_NOMOUNT=y` (v24).
SUSFS v2.4.0 for 6.18 is included (`fs/susfs.c` + hooks, adapted from
simonpunk's 6.12 patch by ELEMENT-vortex; the 4.14 implementation from
Umbral was not copied). Optional locked 90 Hz: press VOL- during flashing
and the installer adds `alba.force90=1` to the cmdline; `vx_servicios618`
then pins peak/min refresh to 90 Hz at boot.

## Identity

External codename is **Alba** (ZIP, artifact and release names only). The
kernel version string intentionally stays stock-like
(`-android17-6-g<short-sha>`, ACK style) and the build banner uses neutral
`builder` / `linux`, so no custom project name leaks into `uname -r`.

## GitHub Actions

`.github/workflows/build-kernel.yml` builds on `ubuntu-24.04`:

- Manual run from the Actions tab (`workflow_dispatch`) with root profile
  (`none`/`finasu`), mode (`kernel`/`zip`), ROM vendor and release name.
- Automatic run on push to `sweet-6.18` when the workflow, `sweet/`,
  `sweet_defconfig` or `fs/nomount/` change.
- The AOSP toolchain (~7 GB) is cached between runs.
- `kernel` mode uploads `Image.gz`, the DTB, the built `.config` and a
  stripped `modules.tar.gz` as workflow artifacts (14-day retention).
  `zip` mode additionally needs the GPU firmware: set the repository secret
  `GPU_FW_TARB64` (base64-encoded tar.gz of the files from
  `sweet/firmware.sh`) or place them in `sweet/firmware/`.
