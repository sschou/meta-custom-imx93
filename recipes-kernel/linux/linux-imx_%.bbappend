FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# for custom 1GB DTS
SRC_URI += "file://imx93-custom-1g.dts \
            file://0001-Add-Custom-board-dts.patch \
            file://0002-Fix-audio-related-device-tree.patch  \
            "

# Apply config fragment on top of defconfig
SRC_URI += "file://atk_vendor_mod.cfg"
SRC_URI += "file://shrink-fragment.cfg"
SRC_URI += "file://cma-usb-fragment.cfg"
SRC_URI += "file://audio-fragment.cfg"


# Reference meta-imx/meta-imx-bsp/recipes-kernel/linux/linux-imx_6.12.bb
# do_merge_delta_config()
DELTA_KERNEL_DEFCONFIG:imx93-custom-1gb += " atk_vendor_mod.cfg shrink-fragment.cfg cma-usb-fragment.cfg audio-fragment.cfg"

# Copy the dts file into the kernel's architecture-specific DTS directory
do_patch:prepend() {
    cp ${UNPACKDIR}/imx93-custom-1g.dts ${STAGING_KERNEL_DIR}/arch/${ARCH}/boot/dts/freescale/
}
SRCREV = "be78e49cb4339fd38c9a40019df49b72fbb8bcb7"

