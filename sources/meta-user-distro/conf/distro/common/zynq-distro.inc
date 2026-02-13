# Inherit standard Poky distribution features
require conf/distro/poky.conf

DISTRO_FEATURES:append = " sdt"

DISTRO_FEATURES:append = " usrmerge systemd"
DISTRO_FEATURES:remove = " sysvinit"

VIRTUAL-RUNTIME_init_manager = "systemd"
VIRTUAL-RUNTIME_initscripts = ""

_REMOVE_DISTRO_FEATURES_BY_DEFAULT = " \
    x11 \
    wayland \
    alsa \
    pulseaudio \
    bluetooth \
    wifi \
    pci \
    3g \
    nfc \
    ipv6 \
    zeroconf \
    seccomp \
    multiarch \
    debuginfod \
    ptest \
    usbgadget \
    usbhost \
    pci \
    pcmcia \
    opengl \
    vulkan \
    gobject-introspection-data \
"

DISTRO_FEATURES:remove = " ${_REMOVE_DISTRO_FEATURES_BY_DEFAULT}"
DISTRO_FEATURES_BACKFILL_CONSIDERED = " ${_REMOVE_DISTRO_FEATURES_BY_DEFAULT}"

IMAGE_INSTALL:append = " systemd systemd-serialgetty"
