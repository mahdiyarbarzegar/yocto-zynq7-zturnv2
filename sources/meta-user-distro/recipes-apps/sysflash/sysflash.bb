SUMMARY = "Flash System on eMMC"
SECTION = "apps"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += " \
	file://sysflash \
	file://sysflash-completion.sh \
"

RDEPENDS:${PN} += "bash"

do_install() {
	install -d ${D}/usr/bin
	install -m 0755 ${WORKDIR}/sysflash ${D}/usr/bin
	install -d ${D}/etc/bash_completion.d 
	install -m 0755 ${WORKDIR}/sysflash-completion.sh ${D}/etc/bash_completion.d
}

FILES:${PN} += " \
	/usr/bin/sysflash \
	/etc/bash_completion.d/sysflash-completion.sh \
"

