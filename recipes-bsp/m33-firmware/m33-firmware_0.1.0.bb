SUMMARY = "Prebuilt Zephyr firmware for the i.MX93 Cortex-M33"
LICENSE = "MIT"

SRC_URI = "https://github.com/sschou/imx93_m33_xcore/releases/download/v${PV}/imx93_m33_xcore-v${PV}.bin"
SRC_URI[sha256sum] = "f8ea623dbc20bbaadf5791d233c1643e6cf855814042c20bba14a29774d93528"

SRC_URI += "file://LICENSE"
LIC_FILES_CHKSUM = "file://LICENSE;md5=8ba0537a947d093f0c564a7c93cb7bda"

inherit deploy

COMPATIBLE_MACHINE = "imx93-custom-1gb"

S = "${UNPACKDIR}"

do_configure[noexec] = "1"
do_compile[noexec] = "1"
do_install[noexec] = "1"

do_deploy() {
    install -m 0644 ${UNPACKDIR}/imx93_m33_xcore-v${PV}.bin ${DEPLOYDIR}/zephyr-m33.bin
}
addtask deploy after do_install before do_build

# only build this recipe for current machine/board
PACKAGE_ARCH = "${MACHINE_ARCH}"
