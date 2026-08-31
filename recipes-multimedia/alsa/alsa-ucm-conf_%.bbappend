# Remove unused config files
do_install:append() {
    # Using simple-audio-card, these configs are not used.
    rm -rf ${D}${datadir}/alsa/ucm2/*
}
