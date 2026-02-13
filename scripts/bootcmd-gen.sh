#!/bin/bash

function __check_prj_root_dir() {
  if [ ! -e "$1/.project_root" ]; then
      printf "Error: Run this script in the root of your project.\n"
      return 1
  fi
}

function __check_zsh() {
	if [ -n "$ZSH_VERSION" ]; then
		return 1
	else
		return 0
	fi
}

__check_zsh
if [[ $? -eq 1 ]]; then
  PROJECT_PATH=$(dirname $(dirname $(readlink -f "$0")))
else
  PROJECT_PATH=$(dirname $(dirname $(readlink -f "${BASH_SOURCE[0]}")))
fi

__check_prj_root_dir $PROJECT_PATH
if [ $? -ne 0 ]; then exit 1; fi

source $PROJECT_PATH/scripts/devices_server.env

usage() {
  echo "Usage: ./bootcmd-gen.sh <publish-group-package>"
  echo
  echo "Publish-Group-Packages"
  echo "  --package <package-name>  Group packages inside 'output' directory"
  echo "Options:"
  echo "  -h, --help                Show menu help."
  echo "  -l, --list                List the available publish group packages"
}

NFS_USER="$USER"
PUBLISH_PACKAGE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -l | --list)
      echo $(ls -1 $PROJECT_PATH/output)
      exit 0
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    --package)
      PUBLISH_PACKAGE="$2"
      shift 2
      ;;
    *)
      usage
      exit 1
      ;;
  esac
done

if ! ls $PROJECT_PATH/output | grep -q -x "$PUBLISH_PACKAGE"; then
  echo "Error: the publish package group does not exist!"
  exit 1;
fi

echo "#################################"
echo "Publish Package: $PUBLISH_PACKAGE"
echo "#################################"

if [[ "$DEVICES_SERVER_IP" =~ ^([0-9]+\.[0-9]+\.[0-9]+)\.[0-9]+$ ]]; then
	DEVICE_IP_PREFIX="${BASH_REMATCH[1]}."
else
	echo "Invalid IPV4 DEVICES_SERVER_IP"
	exit 1
fi

echo -n "Board ip: ${DEVICE_IP_PREFIX}"
read DEVICE_IP_PART4

DEVICE_IP="${DEVICE_IP_PREFIX}${DEVICE_IP_PART4}"

a="setenv ipaddr $DEVICE_IP;setenv serverip $DEVICES_SERVER_IP;setenv build_preset $PUBLISH_PACKAGE;"
b="setenv gatewayip $DEVICES_SERVER_GW;setenv rootfsaddr \${serverip}:/var/lib/nfs/share/myir_zturnv2/\${build_preset}/rootfs/;setenv imageaddr \${build_preset}/boot/Image;setenv bootargs \" earlycon console=ttyPS0,115200 clk_ignore_unused root=/dev/nfs nfsroot=\${rootfsaddr},nfsvers=3 ip=\${ipaddr}:\${serverip}:\${gatewayip} rw\";tftpboot 0x00200000 \${imageaddr};bootm 0x00200000 - 0x00100000;"

printf "\nYour UBoot NFS boot command:\n\n$a$b\n"
