#!/bin/bash

if [ ! -e ".project_root" ]; then
  echo "Call this script from the root project!"
  exit 1
fi

DL_PATH="/var/cache/yocto/xilinx/2025.2/downloads"
SSTATE_PATH="/var/cache/yocto/xilinx/2025.2/aarch64"

[[ -d $DL_PATH ]] || (sudo mkdir -p $DL_PATH && sudo chmod 777 -R $DL_PATH)
[[ -d $SSTATE_PATH ]] || (sudo mkdir -p $SSTATE_PATH && sudo chmod 777 -R $SSTATE_PATH)

python3 "scripts/generate-env-conf.py"

echo "Project initialization done."
