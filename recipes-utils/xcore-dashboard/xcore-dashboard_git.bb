SUMMARY = "Local web dashboard for the xcore telemetry database"
DESCRIPTION = "Flask and htmx page that reads the SQLite database written \
by xcore_service and shows live values, charts and recent samples. \
Read-only, no authentication (LAN use)."
SECTION = "base"

# Replace with the real license and add LIC_FILES_CHKSUM when you have one.
LICENSE = "CLOSED"

# Same repository as xcore_git.bb. The dashboard lives in dashboard/.
SRC_URI = "git://github.com/sschou/xcore-dashboard;protocol=https;branch=main"
SRCREV = "${AUTOREV}"
PV = "1.0+git-${SRCREV}"

S = "${@ '${UNPACKDIR}/' + (d.getVar('BB_GIT_DEFAULT_DESTSUFFIX') or 'git') }"

# python3-flask is in meta-python (pulls in jinja2 and werkzeug).
RDEPENDS:${PN} = "python3-core python3-flask python3-sqlite3"

inherit systemd

SYSTEMD_SERVICE:${PN} = "xcore-dashboard.service"
SYSTEMD_AUTO_ENABLE = "enable"

do_configure[noexec] = "1"
do_compile[noexec] = "1"

do_install() {
    install -d ${D}${datadir}/xcore-dashboard
    cp -r --no-preserve=ownership \
        ${S}/app.py \
        ${S}/templates \
        ${S}/static \
        ${D}${datadir}/xcore-dashboard/

    install -D -m 0644 ${S}/xcore-dashboard.service \
        ${D}${systemd_system_unitdir}/xcore-dashboard.service
}

FILES:${PN} += "${datadir}/xcore-dashboard"

# only build this recipe for current machine/board
PACKAGE_ARCH = "${MACHINE_ARCH}"
