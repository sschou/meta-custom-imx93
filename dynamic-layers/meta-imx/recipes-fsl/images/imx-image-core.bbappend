
IMAGE_FEATURES:remove = " \
    tools-sdk \
"

# For out of tree rtl8323 wifi + bluetooth
IMAGE_INSTALL:append = " kernel-module-rtl8723ds linux-firmware-rtl8723 wireless-regdb-static "

# for debug
# IMAGE_INSTALL:append = " \
#     dtc \
#     dtc-misc \
#     devmem2 \
# "

# for audio and convenient
IMAGE_INSTALL:append = " \
    alsa-utils \
    tree \
"
# for RPMSG
IMAGE_INSTALL:append = " \
    rpmsgexport \
"
