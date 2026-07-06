FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://imx93-custom-1g.dts"

# Apply config fragment on top of defconfig
SRC_URI += "file://atk_vendor_mod.cfg"

# Reference meta-imx/meta-imx-bsp/recipes-kernel/linux/linux-imx_6.12.bb
# do_merge_delta_config()
DELTA_KERNEL_DEFCONFIG:imx93-custom-1gb += " atk_vendor_mod.cfg"
