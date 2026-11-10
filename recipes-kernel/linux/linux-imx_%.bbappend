inherit kernel-fitimage

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# for custom 1GB DTS
SRC_URI += "file://0001-Add-Custom-board-dts.patch \
            file://0002-Add-custom-device-tree-for-ATK-board.patch \
            file://0003-Fix-audio-related-device-tree.patch \
            file://0001-Add-on-board-microphone-to-device-tree.patch \
            file://0002-Add-ES8388-specific-register-configuration.patch \
            file://0004-remoteproc-imx_rproc-Allow-disabling-lifecycle-contr.patch \
            "

# Apply config fragment on top of defconfig
SRC_URI += "file://atk_vendor_mod.cfg"
SRC_URI += "file://shrink-fragment.cfg"
SRC_URI += "file://cma-usb-fragment.cfg"
SRC_URI += "file://audio-fragment.cfg"
SRC_URI += "file://reenable-regulators.cfg"

# Distro specific
SRC_URI:append:fsl-imx-headless = " file://0001-DT-Disable-lpspi3-and-spi-flash-from-Linux.patch "


# Reference meta-imx/meta-imx-bsp/recipes-kernel/linux/linux-imx_6.12.bb
# do_merge_delta_config()
DELTA_KERNEL_DEFCONFIG:imx93-custom-1gb += " atk_vendor_mod.cfg \
    shrink-fragment.cfg \
    cma-usb-fragment.cfg \
    audio-fragment.cfg \
    reenable-regulators.cfg \
    "

SRCREV = "be78e49cb4339fd38c9a40019df49b72fbb8bcb7"

# for make sure fdt is properly aligned in the FIT image.
# the construction of FIT is in kernel-fitimage.bbclass (later version kernel-fit-image.bbclass)
# overwrite the functions here.  As time of writing, yocto 6.1 has already add a new variable/flag
# to do the same, but until imx moves to 6.1 this will have to do.
# The only difference adding UBOOT_MKIMAGE_EXTRA_OPTS to step 7 mkimage.
#
# Assemble fitImage
#
# $1 ... .its filename
# $2 ... fitImage name
# $3 ... include ramdisk
fitimage_assemble() {
    kernelcount=1
    dtbcount=""
    DTBS=""
    ramdiskcount=$3
    setupcount=""
    bootscr_id=""
    default_dtb_image=""
    rm -f $1 arch/${ARCH}/boot/$2

    if [ -n "${UBOOT_SIGN_IMG_KEYNAME}" -a "${UBOOT_SIGN_KEYNAME}" = "${UBOOT_SIGN_IMG_KEYNAME}" ]; then
        bbfatal "Keys used to sign images and configuration nodes must be different."
    fi

    fitimage_emit_fit_header $1

    #
    # Step 1: Prepare a kernel image section.
    #
    fitimage_emit_section_maint $1 imagestart

    uboot_prep_kimage
    fitimage_emit_section_kernel $1 $kernelcount linux.bin "$linux_comp"

    #
    # Step 2: Prepare a DTB image section
    #

    if [ -n "${KERNEL_DEVICETREE}" ]; then
        dtbcount=1
        for DTB in ${KERNEL_DEVICETREE}; do
            if echo $DTB | grep -q '/dts/'; then
                bbwarn "$DTB contains the full path to the the dts file, but only the dtb name should be used."
                DTB=`basename $DTB | sed 's,\.dts$,.dtb,g'`
            fi

            # Skip ${DTB} if it's also provided in ${EXTERNAL_KERNEL_DEVICETREE}
            if [ -n "${EXTERNAL_KERNEL_DEVICETREE}" ] && [ -s ${EXTERNAL_KERNEL_DEVICETREE}/${DTB} ]; then
                continue
            fi

            DTB_PATH="${KERNEL_OUTPUT_DIR}/dts/$DTB"
            if [ ! -e "$DTB_PATH" ]; then
                DTB_PATH="${KERNEL_OUTPUT_DIR}/$DTB"
            fi

            # Strip off the path component from the filename
            if "${@'false' if oe.types.boolean(d.getVar('KERNEL_DTBVENDORED')) else 'true'}"; then
                DTB=`basename $DTB`
            fi

            # Set the default dtb image if it exists in the devicetree.
            if [ "${FIT_CONF_DEFAULT_DTB}" = "$DTB" ];then
                default_dtb_image=$(echo "$DTB" | tr '/' '_')
            fi

            DTB=$(echo "$DTB" | tr '/' '_')

            # Skip DTB if we've picked it up previously
            echo "$DTBS" | tr ' ' '\n' | grep -xq "$DTB" && continue

            DTBS="$DTBS $DTB"
            DTB=$(echo $DTB | tr '/' '_')
            fitimage_emit_section_dtb $1 $DTB $DTB_PATH
        done
    fi

    if [ -n "${EXTERNAL_KERNEL_DEVICETREE}" ]; then
        dtbcount=1
        for DTB in $(find "${EXTERNAL_KERNEL_DEVICETREE}" -name '*.dtb' -printf '%P\n' | sort) \
        $(find "${EXTERNAL_KERNEL_DEVICETREE}" -name '*.dtbo' -printf '%P\n' | sort); do
            # Set the default dtb image if it exists in the devicetree.
            if [ ${FIT_CONF_DEFAULT_DTB} = $DTB ];then
                default_dtb_image=$(echo "$DTB" | tr '/' '_')
            fi

            DTB=$(echo "$DTB" | tr '/' '_')

            # Skip DTB/DTBO if we've picked it up previously
            echo "$DTBS" | tr ' ' '\n' | grep -xq "$DTB" && continue

            DTBS="$DTBS $DTB"

            # Also skip if a symlink. We'll later have each config section point at it
            [ $(symlink_points_below $DTB "${EXTERNAL_KERNEL_DEVICETREE}") ] && continue

            DTB=$(echo $DTB | tr '/' '_')
            fitimage_emit_section_dtb $1 $DTB "${EXTERNAL_KERNEL_DEVICETREE}/$DTB"
        done
    fi

    if [ -n "${FIT_CONF_DEFAULT_DTB}" ] && [ -z $default_dtb_image ]; then
        bbwarn "${FIT_CONF_DEFAULT_DTB} is not available in the list of device trees."
    fi

    #
    # Step 3: Prepare a u-boot script section
    #

    if [ -n "${FIT_UBOOT_ENV}" ]; then
        cp ${UNPACKDIR}/${FIT_UBOOT_ENV} ${B}
        bootscr_id="${FIT_UBOOT_ENV}"
        fitimage_emit_section_boot_script $1 "$bootscr_id" ${FIT_UBOOT_ENV}
    fi

    #
    # Step 4: Prepare a setup section. (For x86)
    #
    if [ -e ${KERNEL_OUTPUT_DIR}/setup.bin ]; then
        setupcount=1
        fitimage_emit_section_setup $1 $setupcount ${KERNEL_OUTPUT_DIR}/setup.bin
    fi

    #
    # Step 5: Prepare a ramdisk section.
    #
    if [ "x${ramdiskcount}" = "x1" ] && [ "${INITRAMFS_IMAGE_BUNDLE}" != "1" ]; then
        # Find and use the first initramfs image archive type we find
        found=
        for img in ${FIT_SUPPORTED_INITRAMFS_FSTYPES}; do
            initramfs_path="${INITRAMFS_DEPLOY_DIR_IMAGE}/${INITRAMFS_IMAGE_NAME}.$img"
            if [ -e "$initramfs_path" ]; then
                bbnote "Found initramfs image: $initramfs_path"
                found=true
                fitimage_emit_section_ramdisk $1 "$ramdiskcount" "$initramfs_path"
                break
            else
                bbnote "Did not find initramfs image: $initramfs_path"
            fi
        done

        if [ -z "$found" ]; then
            bbfatal "Could not find a valid initramfs type for ${INITRAMFS_IMAGE_NAME}, the supported types are: ${FIT_SUPPORTED_INITRAMFS_FSTYPES}"
        fi
    fi

    fitimage_emit_section_maint $1 sectend

    # Force the first Kernel and DTB in the default config
    kernelcount=1
    if [ -n "$dtbcount" ]; then
        dtbcount=1
    fi

    #
    # Step 6: Prepare a configurations section
    #
    fitimage_emit_section_maint $1 confstart

    # kernel-fitimage.bbclass currently only supports a single kernel (no less or
    # more) to be added to the FIT image along with 0 or more device trees and
    # 0 or 1 ramdisk.
    # It is also possible to include an initramfs bundle (kernel and rootfs in one binary)
    # When the initramfs bundle is used ramdisk is disabled.
    # If a device tree is to be part of the FIT image, then select
    # the default configuration to be used is based on the dtbcount. If there is
    # no dtb present than select the default configuation to be based on
    # the kernelcount.
    if [ -n "$DTBS" ]; then
        i=1
        for DTB in ${DTBS}; do
            dtb_ext=${DTB##*.}
            if [ "$dtb_ext" = "dtbo" ]; then
                fitimage_emit_section_config $1 "" "$DTB" "" "$bootscr_id" "" "`expr $i = $dtbcount`" "$default_dtb_image"
            else
                fitimage_emit_section_config $1 $kernelcount "$DTB" "$ramdiskcount" "$bootscr_id" "$setupcount" "`expr $i = $dtbcount`" "$default_dtb_image"
            fi
            i=`expr $i + 1`
        done
    else
        defaultconfigcount=1
        fitimage_emit_section_config $1 $kernelcount "" "$ramdiskcount" "$bootscr_id"  "$setupcount" $defaultconfigcount "$default_dtb_image"
    fi

    fitimage_emit_section_maint $1 sectend

    fitimage_emit_section_maint $1 fitend

    #
    # Step 7: Assemble the image
    #
    ${UBOOT_MKIMAGE} \
        ${@'-D "${UBOOT_MKIMAGE_DTCOPTS}"' if len('${UBOOT_MKIMAGE_DTCOPTS}') else ''} \
        -f $1 \
        ${UBOOT_MKIMAGE_EXTRA_OPTS} \
        ${KERNEL_OUTPUT_DIR}/$2

    #
    # Step 8: Sign the image
    #
    if [ "x${UBOOT_SIGN_ENABLE}" = "x1" ] ; then
        ${UBOOT_MKIMAGE_SIGN} \
            ${@'-D "${UBOOT_MKIMAGE_DTCOPTS}"' if len('${UBOOT_MKIMAGE_DTCOPTS}') else ''} \
            -F -k "${UBOOT_SIGN_KEYDIR}" \
            -r ${KERNEL_OUTPUT_DIR}/$2 \
            ${UBOOT_MKIMAGE_SIGN_ARGS}
    fi
}
