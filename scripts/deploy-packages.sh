#!/bin/bash

function __check_zsh() {
	if [ -n "$ZSH_VERSION" ]; then
		return 1
	else
		return 0
	fi
}

function __check_prj_root_dir() {
  if [ ! -e "$1/.project_root" ]; then
      printf "Error: Run this script in the root of your project.\n"
      return 1
  fi
}

__check_zsh
if [[ $? -eq 1 ]]; then
  setopt rm_star_silent
  setopt null_glob
  PROJECT_PATH=$(dirname $(dirname $(readlink -f "$0")))
else
  PROJECT_PATH=$(dirname $(dirname $(readlink -f "${BASH_SOURCE[0]}")))
fi

__check_prj_root_dir $PROJECT_PATH
if [ $? -ne 0 ]; then exit 1; fi

source $PROJECT_PATH/scripts/devices_server.env

usage() {
  echo "Usage: ./deploy-packages.sh <publish-group-package> <type>"
  echo
  echo "Publish-Group-Packages"
  echo "  --package <package-name>  Group packages inside 'output' directory"
  echo "Types:"
  echo "  --rootfs                  Deploy rootfs into /nfs/.../rootfs."
  echo "  --wic                     Deploy WIC images into /nfs/.../images."
  echo "  --sdk                     Deploy SDK into /nfs/.../sdk."
  echo "Options:"
  echo "  -h, --help                Show menu help."
  echo "  -l, --list                List the available publish group packages"
}

PUBLISH_PACKAGE=""
sflag_rootfs=0
sflag_wic=0
sflag_sdk=0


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
    --rootfs)
      sflag_rootfs=1
      shift
      ;;
    --wic)
      sflag_wic=1
      shift
      ;;
    --sdk)
      sflag_sdk=1
      shift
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

HOST_IMAGES_PATH="$PROJECT_PATH/output/$PUBLISH_PACKAGE"
DEPLOY_NFS_BASE_PATH="/var/lib/nfs/share/myir-zturnv2"
DEPLOY_TFTP_BASE_PATH="/var/lib/tftpboot/myir-zturnv2"

DEPLOY_NFS_ROOTFS_PATH="$DEPLOY_NFS_BASE_PATH/$PUBLISH_PACKAGE/rootfs"
DEPLOY_NFS_IMAGES_PATH="$DEPLOY_NFS_BASE_PATH/images"
DEPLOY_NFS_SDK_PATH="$DEPLOY_NFS_BASE_PATH/$PUBLISH_PACKAGE/sdk"
DEPLOY_TFTP_BOOT_PATH="$DEPLOY_TFTP_BASE_PATH/$PUBLISH_PACKAGE/boot"

if [ "$sflag_rootfs" -eq 1 ]; then
  echo "Deploying rootfs..."

  sudo mkdir -p "$DEPLOY_NFS_ROOTFS_PATH"
  sudo mkdir -p "$DEPLOY_NFS_IMAGES_PATH"
  sudo mkdir -p "$DEPLOY_TFTP_BOOT_PATH"

  sudo rm -rf "$DEPLOY_NFS_ROOTFS_PATH"/*

  sudo tar xzpf "$HOST_IMAGES_PATH"/image-rootfs.tar.gz -C "$DEPLOY_NFS_ROOTFS_PATH"

  echo "The rootfs deployed on the $DEPLOY_NFS_ROOTFS_PATH"

  sudo cp "$HOST_IMAGES_PATH"/uImage "$DEPLOY_TFTP_BOOT_PATH"
  sudo cp "$HOST_IMAGES_PATH"/system.dtb "$DEPLOY_TFTP_BOOT_PATH"

  echo "The uImage & system.dtb deployed on the $DEPLOY_TFTP_BOOT_PATH"
fi

if [ "$sflag_wic" -eq 1 ]; then
  echo "Deploying wic images..."

  if [[ "$(find "$HOST_IMAGES_PATH"/ -regex '.+\.\(wic.gz\|bmap\)$' | wc -l)" == 2 ]]; then
    PUBLISH_PACKAGE_TAG="$(git describe --tags --always)"
    WIC_IMAGE_DIR=${PUBLISH_PACKAGE}_${PUBLISH_PACKAGE_TAG}

    sudo mkdir -p "$DEPLOY_NFS_IMAGES_PATH"/"$WIC_IMAGE_DIR"

    sudo cp "$HOST_IMAGES_PATH"/*.wic.gz "$HOST_IMAGES_PATH"/*.bmap "$DEPLOY_NFS_IMAGES_PATH"/"$WIC_IMAGE_DIR"

    echo "The WIC image deployed on the $DEPLOY_NFS_IMAGES_PATH/$WIC_IMAGE_DIR"
  else
    echo "The wic.gz and bmap files not found!"
  fi
fi

if [ "$sflag_sdk" -eq 1 ]; then
  echo "Deploying sdk..."

  sudo mkdir -p $DEPLOY_NFS_SDK_PATH

  if [[ "$(find $HOST_IMAGES_PATH -name 'sdk.sh' | wc -l)" == 1 ]]; then
    sudo cp $HOST_IMAGES_PATH/sdk.sh $DEPLOY_NFS_SDK_PATH
    echo "The SDK deployed on the $DEPLOY_NFS_SDK_PATH"
  else
    echo "The sdk.sh in $PUBLISH_PACKAGE not found!"
  fi
fi
