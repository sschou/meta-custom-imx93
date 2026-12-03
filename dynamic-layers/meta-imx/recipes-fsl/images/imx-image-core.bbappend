
IMAGE_FEATURES:remove = " \
    tools-sdk \
"

# For out of tree rtl8323 wifi + bluetooth
IMAGE_INSTALL:append = " kernel-module-rtl8723ds linux-firmware-rtl8723 wireless-regdb-static "

# for audio and convenient
IMAGE_INSTALL:append = " \
    alsa-utils \
    tree \
"

# for xcore and webui
IMAGE_INSTALL:append = " \
    xcore \
    xcore-dashboard \
"

# for device tree debug
# IMAGE_INSTALL:append = " \
#     dtc \
#     dtc-misc \
#     devmem2 \
# "


# for RPMSG debug
# IMAGE_INSTALL:append = " \
#     rpmsgexport \
# "

# for ISOTP debug
# IMAGE_INSTALL:append = " \
#     can-utils-isotp \
# "

# for stress test
# IMAGE_INSTALL:append = " \
#     stress-ng \
# "
