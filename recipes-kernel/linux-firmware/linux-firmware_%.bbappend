FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# quilt refuse to patch git format binary, force do_patch to use git
PATCHTOOL = "git"

SRC_URI += "file://0002-Fix-upstream-rtl8723d-BT-firmware-hang.patch file://0001-Fix-rtl8723-has-no-UART-parameters-in-FW-config.patch"

# Replace rtl8723d_config.bin with contains uart parameters.
# Update WHENCE checksum as rtl8723d_config.bin is no longer symlink to rtl8821c_config.bin
WHENCE_CHKSUM  = "2fbba4334c1d3bb1cf1d76dd37d0770a"

do_install:append() {
    if [ -f ${D}${nonarch_base_libdir}/firmware/rtl_bt/rtl8723d_config.bin ]; then
        # btrtl driver is expecting rtl8723ds instead of rtl8723d, create symlink
        ln -sf rtl8723d_fw.bin ${D}${nonarch_base_libdir}/firmware/rtl_bt/rtl8723ds_fw.bin
        ln -sf rtl8723d_config.bin ${D}${nonarch_base_libdir}/firmware/rtl_bt/rtl8723ds_config.bin
    fi
}
