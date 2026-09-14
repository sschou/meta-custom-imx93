FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI += "file://0001-Disable-swap-filesystem.patch \
            file://0002-Mount-kernel-debugfs-during-boot.patch \
            "

