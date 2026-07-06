FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# for custom 1GB DTS
SRC_URI += "file://0001-Add-Custom-board-dts.patch"
SRC_URI += "file://imx93-custom-1g.dts"

# Apply config fragment on top of defconfig
SRC_URI += "file://atk_vendor_mod.cfg"

# Reference meta-imx/meta-imx-bsp/recipes-kernel/linux/linux-imx_6.12.bb
# do_merge_delta_config()
DELTA_KERNEL_DEFCONFIG:imx93-custom-1gb += " atk_vendor_mod.cfg"

# Copy the dts file into the kernel's architecture-specific DTS directory
do_patch:prepend() {
    cp ${UNPACKDIR}/imx93-custom-1g.dts ${STAGING_KERNEL_DIR}/arch/${ARCH}/boot/dts/freescale/
}
