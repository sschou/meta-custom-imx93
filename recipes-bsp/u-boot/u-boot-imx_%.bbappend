FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://0001-Copy-upstream-dts-as-base-for-further-modification.patch \
            file://0002-Change-model-name-in-dts.patch \
            file://0003-Update-memory-size-to-1GB-instead-of-2GB.patch \
            file://0004-Port-ATK-device-tree-from-6.1.55-to-current-ver.patch \
            file://0005-Change-board-DDR-size-to-1GB.patch \
            file://0006-Update-default-config-to-use-custom-dts.patch \
            file://0007-Enable-meminfo-command.patch \
            file://0008-Enable-LPSPI-for-accessing-SPI-flash.patch \
            file://0009-Disable-video-display-related-driver.patch \
            file://0001-Remove-wrong-ethernet-phy-properties.patch \
            file://0001-Fix-ethernet-does-not-work-in-u-boot.patch \
            file://0001-Increase-bootm-memory-limit.patch \
            file://0001-Change-boot-device-order-and-auto-load-M33-firmware.patch \
            "
