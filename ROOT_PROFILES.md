# Root profiles

Root implementations are selectable because KernelSU-family drivers all claim
the same `CONFIG_KSU` symbols and cannot be built together.

## FinaSU (source-integrated)

```sh
FINASU_REF=<tag-or-commit> ./sweet/root.sh finasu
ROOT=finasu ./sweet/build.sh kernel
```

The setup uses FinaSU's supported `kernel/setup.sh` integration and builds it
into the kernel (`CONFIG_KSU=y`). `KPROBES`, `KALLSYMS_ALL`, `EXT4_FS` and
`HEADERS_INSTALL` are required. The build passes `KSU_REQUIRE_PREINIT=1`.
The initial profile uses the tracepoint backend; SUSFS inline hooks are
intentionally not enabled until a 6.18-specific SUSFS patch has been reviewed
against this tree.

## Multi-manager KSU

The multi-manager option is KSU-Universal as an alternative LKM profile. It
provides KernelSU, KernelSU-Next, BakaSU, SukiSU Ultra and FinaSU manager
profiles through one module. It must not be combined with source-integrated
FinaSU; build/load it separately against this kernel's exact KMI.

## SUSFS and NoMount

NoMount is integrated in-tree and enabled as `CONFIG_NOMOUNT=y`.
`CONFIG_KSU_SUSFS` must be paired with a SUSFS kernel patch matching this
exact 6.18 tree. The 4.14 SUSFS implementation from Umbral is not ABI
compatible and is intentionally not copied.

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
