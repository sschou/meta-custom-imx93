FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# for custom 1GB DTS
SRC_URI += "file://0001-Add-Custom-board-dts.patch \
            file://0002-Add-custom-device-tree-for-ATK-board.patch \
            file://0003-Fix-audio-related-device-tree.patch  \
            "

# Apply config fragment on top of defconfig
SRC_URI += "file://atk_vendor_mod.cfg"
SRC_URI += "file://shrink-fragment.cfg"
SRC_URI += "file://cma-usb-fragment.cfg"
SRC_URI += "file://audio-fragment.cfg"
SRC_URI += "file://reenable-regulators.cfg"


# Reference meta-imx/meta-imx-bsp/recipes-kernel/linux/linux-imx_6.12.bb
# do_merge_delta_config()
DELTA_KERNEL_DEFCONFIG:imx93-custom-1gb += " atk_vendor_mod.cfg \
    shrink-fragment.cfg \
    cma-usb-fragment.cfg \
    audio-fragment.cfg \
    reenable-regulators.cfg \
    "

SRCREV = "be78e49cb4339fd38c9a40019df49b72fbb8bcb7"

