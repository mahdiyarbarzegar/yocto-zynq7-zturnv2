FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI += "file://boot-scr-tmp.in"

do_compile() {
	sed -e 's/@@IPADDR@@/${BOARD_IPADDR}/' \
	    -e 's/@@SERVERIP@@/${DEVICES_SERVER_IP}/' \
	    -e 's/@@GATEWAYIP@@/${DEVICES_SERVER_GW}/' \
	    -e 's#@@UBOOT_NFSROOT@@#${NFS_ROOTFS_PATH}#' \
	    -e 's#@@UBOOT_TFTP_KERNEL_PATH@@#${TFTP_KERNEL_PATH}#' \
	    -e 's#@@UBOOT_TFTP_DEVICETREE_PATH@@#${TFTP_DEVICETREE_PATH}#' \
	    -e 's/@@KERNEL_LOAD_ADDRESS@@/${KERNEL_LOAD_ADDRESS}/' \
	    -e 's/@@DEVICETREE_ADDRESS@@/${DEVICETREE_ADDRESS}/' \
	    -e 's/@@KERNEL_BOOTCMD@@/${KERNEL_BOOTCMD}/' \
	    -e 's/@@DEVICETREE_NAME@@/${DEVICE_TREE_NAME}/' \
	    -e 's/@@KERNEL_IMAGETYPE@@/${KERNEL_IMAGETYPE}/' \
	    -e 's/@@BOOT_TITLE@@/${VARIANT}-${MACHINE}/' \
		${SCRIPT_SED_ADDENDUM} \
		"${WORKDIR}/boot-scr-tmp.in" > "${WORKDIR}/boot.cmd"	

	mkimage -A arm -T script -C none -n "Boot script" -d "${WORKDIR}/boot.cmd" boot.scr
}

do_install() {
    install -d ${D}/boot
    install -m 0644 boot.scr ${D}/boot/${UBOOTSCR_BASE_NAME}.scr
    install -m 0644 boot.scr ${D}/boot/
}

do_deploy() {
    install -d ${DEPLOYDIR}
    install -m 0644 boot.scr ${DEPLOYDIR}/${UBOOTSCR_BASE_NAME}.scr
    install -m 0644 boot.scr ${DEPLOYDIR}/
}
