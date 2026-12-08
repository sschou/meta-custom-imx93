# meta-custom-imx93

Yocto layer for a custom i.MX93 board (ATK-DLIMX93), built on the NXP `meta-imx` BSP (walnascar release, Linux 6.12).

The board is the same hardware as the Alientek (ATK) i.MX93 board, 1 GB RAM variant. The layer ports it from the vendor's 6.1.55 kernel and U-Boot to the current NXP BSP and carries everything needed to boot and run it: machine and distro configuration, U-Boot and kernel patches, device tree, firmware fixes, and the application stack for the heterogeneous Cortex-A55 (Linux) / Cortex-M33 (Zephyr) design.

Part of a larger industrial IoT reference architecture: i.MX93 (A55 Linux + M33 Zephyr) with an STM32H753ZI sensor node over CAN.

## Status

Working: SD card and USB boot, Ethernet, USB, CAN, Wi-Fi, Bluetooth (RTL8723DS), speaker and microphone (ES8388), RPMsg between A55 and M33, M33 autoboot from U-Boot.

Known limitations:

- DVFS (`imx93-lpm`) is disabled. The DDR configuration provides a single frequency setpoint, which the ATF correctly rejects.
- 44.1 kHz audio is resampled to 48 kHz. The audio PLL has no integer divisor for the 44.1 kHz family; this matches the vendor board.
- `saveenv` fails with a CRC error. The boot order is compiled into the U-Boot default environment instead, so persistent environment is not needed.

Not verified on the target hardware:

- LVDS and MIPI-DSI display output. Display drivers are disabled in U-Boot.
- The i.MX93 NPU.
- The OV5645 camera.

## Dependencies

| Layer | Branch / release |
|---|---|
| `meta-imx` (NXP BSP, pulls in poky, `meta-freescale`, `meta-openembedded`) | walnascar, 6.12.x |

The layer has a dynamic-layers entry for `meta-imx`, so it only applies the `imx-image-core` bbappend when `meta-imx` is present.


## Layer contents

| Path | Purpose |
|---|---|
| `conf/machine/imx93-custom-1gb.conf` | Machine definition (1 GB memory map, device trees, boot image settings) |
| `conf/distro/fsl-imx-headless.conf` | Headless distro: Wayland and X11 removed via `DISTRO_FEATURES` |
| `conf/distro/headless-dbg-initrd.conf` | Debug distro: kernel, device tree and initramfs bundled as a FIT image |
| `recipes-bsp/u-boot` | `u-boot-imx` bbappend and patches: custom device tree, 1 GB DDR, Ethernet fixes, larger `bootm` limit, LPSPI, boot order (SD first), M33 firmware autoload |
| `recipes-bsp/m33-firmware` | Fetches a prebuilt, versioned M33 Zephyr binary and installs it on the boot partition |
| `recipes-kernel/linux` | `linux-imx` bbappend: board device tree, audio and microphone device tree, `imx_rproc` lifecycle patch, config fragments |
| `recipes-kernel/linux-firmware` | Fixes for RTL8723D Bluetooth firmware and config packaging |
| `recipes-kernel/rtl8723ds-mod` | Out-of-tree RTL8723DS Wi-Fi driver |
| `recipes-core/busybox` | Busybox size reduction and inittab changes |
| `recipes-connectivity/bluez5` | BlueZ bbappend |
| `recipes-multimedia/alsa` | ALSA UCM configuration for the ES8388 codec |
| `recipes-support/libgpiod` | libgpiod bbappend |
| `recipes-support/rpmsgexport` | RPMsg endpoint export tool |
| `recipes-utils/xcore` | Linux side of the A55/M33 messaging and heartbeat services |
| `recipes-utils/xcore-dashboard` | Local telemetry dashboard (Flask, htmx) |
| `recipes-fsl/images/board-dbg-image-initramfs.bb` | Debug initramfs image |
| `dynamic-layers/meta-imx` | `imx-image-core` bbappend, applied only when `meta-imx` is present |

## Images

| Image | Distro | Output | Use |
|---|---|---|---|
| `imx-image-core` | `fsl-imx-headless` | wic | Production headless image |
| `board-dbg-image-initramfs` | `headless-dbg-initrd` | FIT image (kernel + dtb + ramdisk) | Bring-up and debugging |

Use separate build directories for the two images. They can share `DL_DIR` and `SSTATE_DIR` without causing rebuilds.

## Building

This layer is fetched through a fork of the NXP `imx-manifest` that adds `meta-custom-imx93` to the walnascar BSP manifest.

1. Fetch the BSP with `repo`:

   ```sh
   mkdir imx-yocto && cd imx-yocto
   repo init -u https://github.com/sschou/imx-manifest.git -b imx-linux-walnascar -m imx-6.12.34-2.1.0_custom_imx93.xml
   repo sync
   ```

2. Set up the build directory:

   ```sh
   MACHINE=imx93-custom-1gb DISTRO=fsl-imx-headless source imx-setup-release.sh -b build
   bitbake-layers add-layer ../sources/meta-custom-imx93
   ```

   For the debug image, use `DISTRO=headless-dbg-initrd` and a separate build directory (for example `build-dbg`).

3. Build:

   ```sh
   bitbake imx-image-core            # production
   bitbake board-dbg-image-initramfs # debug
   ```

## Flashing and booting

Flash the complete `.wic` image to the SD card. It contains the partition layout, bootloader, and root filesystem. The bootloader is placed at the raw offset expected by the i.MX93 Boot ROM. 

- Compressed image
```sh
zstd -dcf <imx-boot-image>.wic.zst | sudo dd of=/dev/<sdcard> bs=4M status=progress conv=fsync
```
or

- Uncompressed wic image
```sh
sudo dd if=<imx-boot-image> of=/dev/<sdcard> bs=4M status=progress conv=fsync
```

Make sure to specify the SD card device itself (e.g. `/dev/sdX`), not a partition (e.g. `/dev/sdX1`).

U-Boot tries boot targets in the order `mmc1 mmc0 usb0 dhcp`, so the SD card takes priority over the on-board eMMC. The vendor image on eMMC stays untouched as a fallback.

## M33 firmware

The M33 Zephyr firmware is built and released separately. This layer does not contain the Zephyr toolchain. The `m33-firmware` recipe downloads a versioned binary from a GitHub release and verifies it against a pinned checksum. U-Boot loads the binary from the boot partition and starts the M33 before Linux boots.

- Firmware repository: [M33 firmware](https://github.com/sschou/imx93_m33_xcore.git)
- Zephyr repository: [Zephyr manifest](https://github.com/sschou/iot-zephyr-workspace.git)
  - To build Zephyr, follow the instruction for installing `west` tool and instructions from 
    https://docs.zephyrproject.org/latest/develop/getting_started/index.html
    and use manifest from above instead.
  - To build M33 firmware, set up Zephyr environment then follow the instructions from
    https://github.com/sschou/imx93_m33_xcore
- To update: bump the version and checksum in `recipes-bsp/m33-firmware/m33-firmware_<version>.bb`.

## Patches

Patches under `recipes-bsp/u-boot/files` and `recipes-kernel/linux/files` apply in numeric order and are named after the problem they fix. Device tree patches are based on the vendor's 6.1.55 source, adapted to the 6.12 bindings.

When bumping `meta-imx`, re-check the `KERNEL_DEVICETREE:remove` entries in the machine configuration. `meta-freescale` appends NXP EVK device trees for the `use-nxp-bsp` override, and the machine removes them.

## License

MIT, see `COPYING.MIT`. Patches carry the license of the component they modify. The Wi-Fi driver and firmware files keep their upstream licenses.
