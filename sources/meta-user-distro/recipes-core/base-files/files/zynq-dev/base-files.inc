DESCRIPTION = "Append configurations to the fstab"

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

FSTAB_1 = "/dev/mmcblk0p1   /boot	vfat	defaults	0	2"
FSTAB_2 = "${DEVICES_SERVER_IP}:${NFS_WIC_IMAGES_PATH}	/mnt/syspkg	nfs	ro,bg,soft,timeo=10,vers=3	0	0"

do_install:append(){
    install -d ${D}/mnt/syspkg
	echo ${FSTAB_1} >> ${D}${sysconfdir}/fstab
	echo ${FSTAB_2} >> ${D}${sysconfdir}/fstab
}
