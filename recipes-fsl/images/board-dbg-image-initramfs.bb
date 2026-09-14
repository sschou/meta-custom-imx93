SUMMARY = "Board debug initramfs image for help debug device tree or hardware related issues."
LICENSE = "MIT"

# make sure systemd is included and not using sysvinit
# REQUIRED_DISTRO_FEATURES = "systemd"
# CONFLICT_DISTRO_FEATURES = "sysvinit"

# we use as few packages as possible for base
IMAGE_INSTALL = "${VIRTUAL-RUNTIME_base-utils} ${VIRTUAL-RUNTIME_dev_manager} \ 
				 bash base-files base-passwd ${ROOTFS_BOOTSTRAP_INSTALL} ${VIRTUAL-RUNTIME_init_manager} \
                 kernel-modules "

# for wifi 
IMAGE_INSTALL += "kernel-module-rtl8723ds wireless-regdb-static iwd"

# for bluetooth firmware
IMAGE_INSTALL += " linux-firmware-rtl8723 "

# exclude the kernel image from rootfs otherwise it is a duplicate image takes up size 
# as the kernel itself is bundled with initramfs already.
PACKAGE_EXCLUDE = "kernel-image-*"

# create static console file to avoid warning message
# Warning: unable to open an initial console.
create_static_devs() {
    mknod -m 622 ${IMAGE_ROOTFS}/dev/console c 5 1
    mknod -m 666 ${IMAGE_ROOTFS}/dev/null c 1 3
}
ROOTFS_POSTPROCESS_COMMAND += "create_static_devs; "

# for hardware utilities
IMAGE_INSTALL += " \
    i2c-tools \
    spitools \
    libgpiod-tools \
    can-utils \
    dtc \
    dtc-misc \
    ethtool \
    iproute2 \
    e2fsprogs \
    mtd-utils \
    mmc-utils \
    dosfstools \
    alsa-utils \
    tree \
    bluez5 \
    devmem2 \
"

IMAGE_INSTALL:remove = " packagegroup-fsl-optee-imx"
PACKAGE_EXCLUDE += " shared-mime-info"

IMAGE_FEATURES = "allow-empty-password empty-root-password allow-root-login"

IMAGE_NAME_SUFFIX ?= ""
IMAGE_LINGUAS = ""

# don't actually generate an image, just the artifacts needed for one
IMAGE_FSTYPES = "${INITRAMFS_FSTYPES}"

inherit core-image

IMAGE_ROOTFS_SIZE = "8192"
IMAGE_ROOTFS_EXTRA_SPACE = "0"

# include bootloader (u-boot, imx-boot) as dependency.
# It won't be combined with rootfs/image, but it will get built and copied to
# deploy folder
EXTRA_IMAGEDEPENDS += "virtual/bootloader imx-boot"
