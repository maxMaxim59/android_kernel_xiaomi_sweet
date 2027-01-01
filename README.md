# Alba 6.18 — Redmi Note 10 Pro (sweet)

"Alba" is the external codename of this personal build (ZIP, artifact and release names only; the kernel version string stays stock-like). Forked from [ELEMENT-vortex/android_kernel_xiaomi_sweet](https://github.com/ELEMENT-vortex/android_kernel_xiaomi_sweet), with NoMount integrated in-tree and selectable FinaSU/SUSFS root profiles — see [ROOT_PROFILES.md](ROOT_PROFILES.md). Driver credit to ELEMENT-vortex/VORTEX is preserved below.

## Linux 6.18 for the Redmi Note 10 Pro (sweet)

Base source for running Android with Linux **6.18** on the Redmi Note 10 Pro (**sweet**, Snapdragon 732G / SM7150) instead of the usual 4.14.

It is the Android Common Kernel `android17-6.18-lts` (Linux 6.18.70, [commit 9a2b741e3933](https://android.googlesource.com/kernel/common/+/9a2b741e393318774a1b39b2dbc293e0415e9219)) with the device drivers ported to 6.18: display, GPU, camera, video, audio, modem, Wi-Fi, Bluetooth, NFC, IR, haptics, fingerprint, touch, microSD, USB and charging.

This is only the base: **no root** (no FinaSU, KernelSU or SUSFS), no extra apps and no test tools. **VORTEX** is a separate kernel built on top of it, with more changes. If you only want to use a kernel, install [VORTEX](https://github.com/ELEMENT-vortex/VORTEX-6.18-sweet-beta/releases).

> **Status: experimental.** The drivers are the ones VORTEX uses. This base without root has been started once on a Redmi Note 10 Pro with a ColorOS 17 port (AOSP vendor), loaded from fastboot and not installed. Keep a backup of your `boot` and `dtbo` partitions and use it at your own risk.

## What works

Checked with this base: start-up, video decoding and encoding, rear and front cameras, sound output, proximity sensor, Wi-Fi, mobile data, microSD and sleep.

With the same drivers, in VORTEX:

- Display at 60 / 90 / 120 Hz (Qualcomm SDE) and Adreno 618 GPU (KGSL)
- Rear and front cameras, flash and video recording
- Hardware video decoding and encoding (Venus)
- Audio, calls, 3.5 mm headphones and Bluetooth audio
- Wi-Fi, Bluetooth and mobile data
- NFC, IR blaster, haptics, fingerprint and touch
- microSD (UHS-I) and USB drives (OTG)
- Fast charging with Quick Charge 3 chargers

## Known issues

- FM radio and "Ok Google" with the screen off don't work
- USB-PD chargers without Quick Charge charge at 5 V only
- Possible echo in speakerphone calls
- The phone can get warmer than with 4.14 when the camera or the screen is on
- The Pro Max (sweetin) is untested

## Building

Linux x86_64 (Ubuntu 24.04 or similar), about 40 GB free and these packages:

```bash
sudo apt install git make gcc bc bison flex cpio zip unzip curl python3 libssl-dev libelf-dev libdw-dev gcc-aarch64-linux-gnu
```

```bash
git clone --depth=1 -b sweet-6.18 https://github.com/ELEMENT-vortex/android_kernel_xiaomi_sweet
cd android_kernel_xiaomi_sweet
./sweet/toolchain.sh     # AOSP Clang r596125, Rust 1.91.1 and build-tools (~7 GB, once)
./sweet/firmware.sh      # Adreno firmware from a rooted sweet (adb)
./sweet/build.sh         # -> out/linux-6.18-sweet-<name>.zip
```

- `./sweet/build.sh kernel` builds only the kernel image, the modules and the DTB
- `NAME=my-build ./sweet/build.sh` changes the version name
- `ROM=miui ./sweet/build.sh` builds the zip for ROMs with a MIUI or HyperOS vendor
- The GPU firmware belongs to Qualcomm and is not in this repository. Without a phone, copy `a615_zap.*`, `a618_gmu.bin` and `a630_sqe.fw` from `/vendor/firmware` of a sweet ROM into `sweet/firmware/`.

## Installing

1. In OrangeFox or TWRP, back up **Boot** and **DTBO**.
2. Flash the zip, reboot and wait 5 minutes: the first boot takes longer.

To go back, restore your Boot and DTBO backup.

## Layout

| Path | Contents |
|---|---|
| `arch/arm64/configs/sweet_defconfig` | Kernel configuration |
| `arch/arm64/boot/dts/qcom/sm7150-xiaomi-sweet-android.dts` | Device tree |
| `fs/sweet_boot.c`, `security/selinux/sweet_policy.c` | Start the boot services from init, without root |
| `sweet/build.sh` | Build script |
| `sweet/ramdisk/` | Early init and the boot services (audio, camera, data, Wi-Fi...) |
| `sweet/installer/` | Recovery installer (patches the boot image of the ROM) |
| `sweet/dtbo/` | DTBO source |
| `sweet/tools/` | Small tools used by the services |

The boot services adapt the vendor image of the ROM, made for 4.14, to this kernel. `init` runs them in the `su` SELinux domain, which every AOSP policy declares: the kernel opens it only to `init`, so apps and the shell get no root from it.

The first commit is Google's tree without changes, and the changes for sweet come after it. The older history of Linux is in the repository of the Android Common Kernel.

Many options and drivers have the `vx_` or `VORTEX_` prefix. They are the names used in VORTEX, kept so that changes can move between both trees.

## Credits

If you use this base in your kernel, please credit [ELEMENT-vortex](https://github.com/ELEMENT-vortex) (Telegram: [@Element_0x](https://t.me/Element_0x)) and link to [this repository](https://github.com/ELEMENT-vortex/android_kernel_xiaomi_sweet).

## License

GNU General Public License v2 (see `COPYING`). Each imported driver keeps its own license and copyright headers. The build downloads BusyBox and tinyalsa as source and `magiskboot` from the official Magisk v30.7 release.
