SUMMARY = "A55 to M33 supervisor agent (xcore over RPMsg)"
DESCRIPTION = "Linux side of the M33 supervisor link: sends heartbeats to \
the Zephyr M33 core and receives telemetry over an RPMsg endpoint."
SECTION = "base"

# Replace with the real license and add LIC_FILES_CHKSUM when you have one.
LICENSE = "CLOSED"

# Local git repository. Three slashes after "git:" for an absolute path.
# Change PATH/TO to your repository. Use "branch=" with your branch name.
SRC_URI = "git://github.com/sschou/imx93_a55_xcore;protocol=https;branch=main"

# Follows the branch tip. Replace with a fixed commit hash for
# reproducible builds.
SRCREV = "${AUTOREV}"

PV = "1.0+git-${SRCREV}"

# from 5.3, yocto add BB_GIT_DEFAULT_DESTSUFFIX, use hardcode git if BB_GIT_DEFAULT_DESTSUFFIX is not present
S = "${@ '${UNPACKDIR}/' + (d.getVar('BB_GIT_DEFAULT_DESTSUFFIX') or 'git') }"

# nanopb-runtime: target library (linked statically).
# nanopb-generator-native + protobuf-native: build host generator and protoc.
DEPENDS = "nanopb-runtime nanopb-generator-native protobuf-native sqlite3"

inherit cmake systemd

# Must match the rpmsgexport / Zephyr endpoint values. These are the
# CMake cache variables defined in CMakeLists.txt.
EXTRA_OECMAKE = " \
    -DRPMSG_NAME=rpmsg-cm33 \
    -DHEARTBEAT_RPMSG_SRC_ADDR=0x48 \
    -DHEARTBEAT_RPMSG_DST_ADDR=0x40 \
    -DSERVICE_RPMSG_SRC_ADDR=0x58 \
    -DSERVICE_RPMSG_DST_ADDR=0x50 \
    -DNANOPB_GENERATOR=${STAGING_BINDIR_NATIVE}/nanopb_generator.py \
    -DXCORE_DB_PATH=${localstatedir}/lib/xcore/telemetry.db \
"

# Both programs run as root for now.
SYSTEMD_SERVICE:${PN} = "xcore-heartbeat.service xcore-service.service"
SYSTEMD_AUTO_ENABLE = "enable"

# Directory for the telemetry database (service runs as root for now).
do_install:append() {
    install -d ${D}${localstatedir}/lib/xcore

    install -D -m 0644 ${S}/xcore-heartbeat.service \
        ${D}${systemd_system_unitdir}/xcore-heartbeat.service
    install -D -m 0644 ${S}/xcore-service.service \
        ${D}${systemd_system_unitdir}/xcore-service.service
}

FILES:${PN} += "${localstatedir}/lib/xcore"

# only build this recipe for current machine/board
PACKAGE_ARCH = "${MACHINE_ARCH}"
