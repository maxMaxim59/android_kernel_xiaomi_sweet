# Patches pedidos para la base 6.18 (ELEMENT-vortex)

Para: fork `maxMaxim59/android_kernel_xiaomi_sweet`, rama `sweet-6.18`.
Base upstream: `ecb4c2d1f` (docs: README: add Telegram contact).

Los tres trabajos pueden avanzar **en paralelo** (A y B independientes;
C necesita los símbolos de B, pero su port puede empezar en una rama aparte).

Estado en nuestro fork: A y B ya están implementados y commiteados
(`c721b862f`); A compiló en CI dos veces (runs 53097036054 y 53102807190,
artefacto con módulos strippeados: 32.220.360 bytes). B falta probarlo en CI
con `root=finasu`. C todavía es especificación: no existe patch 6.18 limpio.

Nota: revisé el fork de Kujang (`Kujang-Kernel/android_kernel_xiaomi_sweet-6.18`):
solo trae rebrand + workflow, nada de root/NoMount/SUSFS todavía.

---

## Patch A — NoMount in-tree (listo: `patches/0001-nomount-6.18.patch`)

Objetivo: subsystem de redirección VFS sin mounts, compilado dentro del kernel.

Fuente: `maxsteeel/nomount`, carpeta `kernel/src` (GPL-2.0-only, se incluye
`LICENSE` y `UPSTREAM.md` de procedencia).

Archivos (9):

- `fs/nomount/{Kconfig,Makefile,nomount.c,nomount.h,LICENSE,UPSTREAM.md}` (nuevos)
- `fs/Kconfig`: `source "fs/nomount/Kconfig"` dentro de `MISC_FILESYSTEMS`
- `fs/Makefile`: `obj-$(CONFIG_NOMOUNT) += nomount/`
- `arch/arm64/configs/sweet_defconfig`: `CONFIG_NOMOUNT=y`

Aplicar: `git apply patches/0001-nomount-6.18.patch` sobre `ecb4c2d1f`.

Pendiente (no bloquea el merge): prueba en device con el metamodule de
NoMount (`nm rule add ...`) y convivencia con los boot services de sweet.

## Patch B — FinaSU built-in (listo: `patches/0002-finasu-integration.patch`)

Objetivo: root estilo KernelSU (FinaSU) compilado dentro de la imagen
(`CONFIG_KSU=y`), backend tracepoint. La fuente del driver **no se vendoriza**:
`drivers/kernelsu` es un symlink a un checkout externo de LyraVoid/FinaSU.

Archivos (5):

- `drivers/Kconfig`: una sola línea `source "drivers/kernelsu/Kconfig"`
  antes del último `endmenu`. **Ojo:** el `setup.sh` de FinaSU inserta antes
  de *todos* los `endmenu` y en este árbol hay dos al final del archivo —
  el patch ya trae la inserción corregida; no usar el sed vanilla sin fix.
- `drivers/Makefile`: `obj-$(CONFIG_KSU) += kernelsu/`
- `sweet/root.sh` (nuevo): clona FinaSU en `.cache/`, checkout de
  `FINASU_REF` (pinear tag/commit en releases, no `dev` suelto) y corre su
  `kernel/setup.sh --dir`.
- `sweet/build.sh`: perfil `ROOT=finasu` que habilita `KSU`, `KPROBES`,
  `KALLSYMS_ALL`, `EXT4_FS`, `HEADERS_INSTALL`, `KSU_SUSFS` y
  `KSU_HOOK_TRACEPOINT`, y propaga `KSU_REQUIRE_PREINIT=1` a *todos* los
  `make` (incluidos `modules_prepare` y los `ext/`).
- `ROOT_PROFILES.md`: documentación de perfiles excluyentes.

Firma del manager (importante): el kernel valida el APK contra
`KSU_EXPECTED_SIZE/HASH` (+ slot 2) compilados en el build. Con placeholders
el kernel bootea pero el Manager no reconoce el driver. Hay que pasar los
valores de la APK release de FinaSU que se vaya a distribuir.

Aceptación: CI `workflow_dispatch` con `root=finasu, mode=kernel` en verde,
boot en sweet, `su -c id` = root, Manager reporta Built-In + Tracepoint.

## Patch C — SUSFS kernel-side para 6.18 (especificación, a portar)

Objetivo: implementación kernel de SUSFS (hiding VFS/proc) compatible con el
contrato de FinaSU, sin copiar el parche 4.14 de Umbral.

Fuentes para portar (revisar, no aplicar a ciegas):

- `simonpunk/susfs4ksu` rama `gki-android16-6.12` (SUSFS v2.4.0 original).
- Port 6.12→6.18 mantenido en `WildKernels/GKI_KernelSU_SUSFS`
  (`.github/actions/susfs/susfs618`) como referencia de adaptación de APIs.
- Notas de adaptación 6.18 de `shu0011/dijun-kernel-ci`.

Contrato que FinaSU ya cumple del lado driver (no duplicar del lado kernel):
`susfs_init()` desde init del driver, helpers SID en `kernel/selinux`
(`susfs_is_current_*_domain`, `susfs_set_batch_sid`), regla zygote
`labeledfs`, símbolos exportados `my_write_context`/`my_write_access`/
`ksu_selinux_hide_running`, y dispatch en `kernel/extension/susfs.c`
(ver `docs/builtin-integration.md` y `docs/susfs-kernel-contract.md` de FinaSU).

Lado kernel a portar:

- `fs/susfs.c`, `include/linux/susfs{,_def}.h`, alta en `fs/Makefile`.
- Opciones `CONFIG_KSU_SUSFS_*` (ya definidas en el Kconfig de FinaSU:
  SUS_PATH, SUS_MOUNT, SUS_KSTAT, SPOOF_UNAME, ENABLE_LOG,
  HIDE_KSU_SUSFS_SYMBOLS, SPOOF_CMDLINE_OR_BOOTCONFIG, OPEN_REDIRECT,
  SUS_MAP, PRIORITY_UID_FILTER).
- Hooks: `fs/namei.c`, `fs/stat.c`, `fs/open.c`, `fs/read_write.c`,
  `fs/exec.c`, `fs/proc/base.c`, `fs/proc_namespace.c` (mounts/mountinfo/
  mountstat), `kernel/reboot.c`, `kernel/sys.c`, `block/ioprio.c`.
- Flag `TIF_PROC_UMOUNTED` en thread_info + padding de task_struct
  (esta base ya trae `CONFIG_GKI_TASK_STRUCT_VENDOR_SIZE_MAX=1280`).

Hitos:

1. Tracepoint + SUSFS: `CONFIG_KSU_SUSFS=y` con backend tracepoint.
2. Recién ahí, SUSFS Inline (`CONFIG_KSU_HOOK_SUSFS_INLINE=y`): exige los
   call-sites directos `ksu_handle_*` en `drivers/input/input.c`, `fs/exec.c`,
   `fs/open.c`, `fs/stat.c`, `fs/read_write.c`, `kernel/reboot.c`,
   `kernel/sys.c` (lista exacta en la doc de FinaSU; su Kbuild los verifica).

Cuidado especial en esta base: los boot services corren desde init en el
dominio SELinux `su` (`fs/sweet_boot.c`, `security/selinux/sweet_policy.c`).
SUSFS no debe ocultar mounts/paths al dominio de init o rompen audio,
cámara, datos y Wi-Fi. Probar boot completo en ColorOS/AOSP y con vendor MIUI.

Matriz de aceptación (builds): tracepoint sin SUSFS · tracepoint+SUSFS ·
inline+SUSFS (deben pasar) · inline sin SUSFS y inline `KSU=m` (deben fallar).
En device: boot, `su`, metamodule NoMount conviviendo, ocultamiento en
`/proc/self/mounts` para una app vs visibilidad para `su`.
