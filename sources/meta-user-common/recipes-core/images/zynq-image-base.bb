DESCRIPTION = "A base image for Zynq"
LICENSE = "MIT"

# Inherit core-image class for basic image generation
inherit core-image

include files/hook_publish_images.inc
do_populate_lic_deploy[postfuncs] += "hook_publish_images"

include files/hook_publish_sdk.inc
do_populate_sdk[postfuncs] += "hook_publish_sdk"

inherit extrausers

IMAGE_BOOT_FILES = "boot.bin boot.scr system.dtb uImage"

EXTRA_USERS_PARAMS = " \
    useradd -u 1001 -g users -s /bin/bash -m ${SHELL_USER}; \
    usermod -a -G sudo ${SHELL_USER}; \
    usermod -p '${SHELL_ROOT_PASSWORD}' root; \
    usermod -p '${SHELL_USER_PASSWORD}' ${SHELL_USER}; \
"

IMAGE_INSTALL:append = " \
    base-files \
    base-passwd \
"

# Install Tools
IMAGE_INSTALL:append = " \
    sqlite3 \
    libgpiod-tools \
    fpga-manager-script \
    mtd-utils \
"

# Install Libraries
IMAGE_INSTALL:append = " \
    libuv \
    libgpiod \
    libtool \
    libedit \
    libdrm \
    libstdc++ \
    libsqlite3 \
"
