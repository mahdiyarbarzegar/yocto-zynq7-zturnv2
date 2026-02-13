#!/bin/bash

function __check_zsh() {
	if [ -n "$ZSH_VERSION" ]; then
		return 1
	else
		return 0
	fi
}

__check_zsh
if [[ $? -eq 1 ]]; then
  SCRIPT_PATH=$(dirname $(readlink -f "$0"))
else
  SCRIPT_PATH=$(dirname $(readlink -f "${BASH_SOURCE[0]}"))
fi

if [ $# -ne 1 ]; then
	echo "Error: Expected 1 arguments!"
	echo "How to use this script?"
	echo "gen_machineconf <MACHINE_NAME>"
	exit 1
fi

MACHINE_NAME=$1
LAYER_NAME="meta-hwplat"

VIVADO_INSTALL_PATH=/opt/Xilinx/2025.2/Vivado
PROJECT_PATH="$(dirname "$SCRIPT_PATH")"
MACHINE_PATH=$PROJECT_PATH/machines/$MACHINE_NAME
META_HWPLAT_PATH=$PROJECT_PATH/build/$LAYER_NAME
REFERENCES_PATH=$PROJECT_PATH/references
GEN_MACHINECONF=$REFERENCES_PATH/meta-xilinx/gen-machine-conf/gen-machineconf
MACHINE_CONF_PATH=$PROJECT_PATH/build/conf/machine.conf

XSA_SEARCH_PATH="$MACHINE_PATH/xsa"
DTS_USER_PATH="$MACHINE_PATH/dts"
SDT_PATH="$META_HWPLAT_PATH/sdt/$MACHINE_NAME"
CONF_LAYER_PATH="$META_HWPLAT_PATH/conf"

shopt -s nullglob
DTSI_FILES=( "$DTS_USER_PATH"/*.dtsi )
if (( ${#DTSI_FILES[@]} == 0 )); then
    echo "ERROR: No .dtsi files found in $PATH_DIR" >&2
    exit 1
fi

XSA_FILE=$(find "$XSA_SEARCH_PATH" -maxdepth 1 -name '*.xsa' -print -quit) \
  || { echo "ERROR: No .xsa found at $XSA_SEARCH_PATH"; exit 1; }

XSA_PS7_INIT_FILES=$XSA_SEARCH_PATH/$(basename "$XSA_FILE" .xsa)/

echo "----------------- Machine Config Generator"
echo "XSA: $(basename "$XSA_FILE")"
echo "Layer: $LAYER_NAME"
echo "Machine Name: $MACHINE_NAME"
echo "------------------------------------------"

sed -i "/$LAYER_NAME/d" "$PROJECT_PATH"/build/conf/bblayers.conf
rm -rf "$META_HWPLAT_PATH"
bitbake-layers create-layer --add-layer $LAYER_NAME

source "$VIVADO_INSTALL_PATH/settings64.sh"
sdtgen -xsa "$XSA_FILE" -dir "$SDT_PATH" -user_dts "${DTSI_FILES[@]}"
rm -rf "$MACHINE_PATH/.Xil"

source "$REFERENCES_PATH"/poky/oe-init-build-env "$PROJECT_PATH"/build

if [ ! -e "$CONF_LAYER_PATH" ]; then
	echo "The path $CONF_LAYER_PATH does not exists!"
	exit 1
fi

MACHINE=qemuarm \
    $GEN_MACHINECONF parse-sdt \
		--hw-description "$SDT_PATH" \
		-c "$CONF_LAYER_PATH" \
		-l "$MACHINE_CONF_PATH" \
		--machine-name "$MACHINE_NAME" \
		--soc-family zynq \
		-g full \
		--psu-init-path "$XSA_PS7_INIT_FILES" \
		--multiconfigfull

