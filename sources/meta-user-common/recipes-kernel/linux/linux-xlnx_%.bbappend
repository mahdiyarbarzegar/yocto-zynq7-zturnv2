FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append = " file://common.cfg"

#--alldefconfig: Starts with a fully configured kernel, then applies any configuration fragments. 
#--allnoconfig: Starts with a minimal configuration, where all options are disabled by default. 
#KCONFIG_MODE = "--allnoconfig"

inherit kernel-fitimage