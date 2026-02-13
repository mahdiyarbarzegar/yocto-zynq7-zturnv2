#!/bin/bash

if [ ! -e ".project_root" ]; then
  echo "Call this script from the root project!"
  exit 1
fi

# === Variables for required arguments ==
XSDB_CMD="xsdb"
FORCE_JTAG=""
HW_SERVER_IP="127.0.0.1"
RELEASE_PATH=""
USAGE_MODE="auto"
FPGA=""
FSBL=""
PS7_INIT=""
DTB=""
UBOOT=""

# === Usage Function ===
usage() {
  echo "Usage: <auto/manual> [OPTIONS] $0"
  echo
  echo "-------------------- auto mode:"
  echo "Required param:"
  echo "  --path <./path_to_release>    Relative path to the release images"
  echo
  echo "-------------------- manual mode:"
  echo "Required params:"
  echo "  --fpga <fpga.bit>                     FPGA Bitstream file"
  echo "  --fsbl <fsbl.elf>                     First Stage Boot Loader ELF file"
  echo "  --ps7-init <ps7_init.tcl>             PS7 init script"
  echo "  --dtb <system.dtb>                    Devicetree Blob"
  echo "  --u-boot <u-boot.elf>                 U-Boot ELF file"
  echo
  echo "Common Options:"
  echo "  --xsdb (default: xsdb)	              Path to XSDB tool"
  echo "  --force-jtag-boot-mode                Force JTAG boot mode"
  echo "  --hw_server_ip (default: 127.0.0.1)   Hardware Server IP Address"
  echo "  --help                                Show this help message"
  exit 1
}

# === Manual argument parsing ===
if [[ "$1" == "auto" ]]; then
  USAGE_MODE="auto"

  shift
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --path)                 RELEASE_PATH="$2"; shift 2 ;;
      --xsdb)	                XSDB_CMD="$2"; shift 2 ;;
      --force-jtag-boot-mode) FORCE_JTAG="--force-jtag-boot-mode"; shift ;;
      --hw_server_ip)         HW_SERVER_IP="$2"; shift 2 ;;
      --help)                 usage ;;
      *) echo "Unknown option: $1"; usage ;;
    esac
  done

  FPGA="$RELEASE_PATH/fpga.bit"
  FSBL="$RELEASE_PATH/fsbl.elf"
  PS7_INIT="$RELEASE_PATH/ps7_init.tcl"
  DTB="$RELEASE_PATH/system.dtb"
  UBOOT="$RELEASE_PATH/u-boot.elf"

elif [[ "$1" == "manual" ]]; then
  USAGE_MODE="manual"

  shift
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --fpga)      FPGA="$2"; shift 2 ;;
      --fsbl)      FSBL="$2"; shift 2 ;;
      --ps7-init)  PS7_INIT="$2"; shift 2 ;;
      --dtb)       DTB="$2"; shift 2 ;;
      --u-boot)    UBOOT="$2"; shift 2 ;;
      --xsdb)	     XSDB_CMD="$2"; shift 2 ;;
      --force-jtag-boot-mode) FORCE_JTAG="--force-jtag-boot-mode"; shift ;;
      --hw_server_ip)         HW_SERVER_IP="$2"; shift 2 ;;
      --help)      usage ;;
      *) echo "Unknown option: $1"; usage ;;
    esac
  done
else
  echo "Error: the script usage is incorrect!"
  usage
fi

# === Check that all required arguments are set ===
if [[ $USAGE_MODE == "auto" ]]; then
  [[ -z "$RELEASE_PATH" ]]  && echo "Missing: --path" && usage
elif [[ $USAGE_MODE == "manual" ]]; then
  missing=0
  [[ -z "$FPGA" ]]      && echo "Missing: --fpga" && missing=1
  [[ -z "$FSBL" ]]      && echo "Missing: --fsbl" && missing=1
  [[ -z "$PS7_INIT" ]]  && echo "Missing: --ps7-init" && missing=1
  [[ -z "$DTB" ]]       && echo "Missing: --dtb" && missing=1
  [[ -z "$UBOOT" ]]     && echo "Missing: --u-boot" && missing=1
  [[ "$missing" -eq 1 ]] && usage
fi

# === Validate file types by extension ===
validate_file() {
  local file="$1"
  local expected_ext="$2"
  if [[ "$file" != *.$expected_ext ]]; then
    echo "Error: '$file' does not have the expected .$expected_ext extension"
    exit 1
  fi
}

validate_file "$FPGA" "bit"
validate_file "$FSBL" "elf"
validate_file "$PS7_INIT" "tcl"
validate_file "$DTB" "dtb"
validate_file "$UBOOT" "elf"

# === Your logic starts here ===
echo "Force JTAG mode: $FORCE_JTAG"
echo "FPGA:     $FPGA"
echo "FSBL:     $FSBL"
echo "PS7 Init: $PS7_INIT"
echo "DTB:      $DTB"
echo "U-Boot:   $UBOOT"

# Check XSDB tool exists in path
if ! command -v "$XSDB_CMD" &> /dev/null; then
	echo "Error: 'xsdb' not found at '$XSDB_CMD' or does not exist in your path!"
	echo "Add it to your path or specify it with --xsdb option."
	exit 1
fi

if [ ! -f "./scripts/jtag-boot.tcl" ]; then
	echo "Error: 'jtag-boot.tcl' not found in the scripts directory!"
	exit 1
fi

$XSDB_CMD ./scripts/jtag-boot.tcl $FORCE_JTAG "--hw_server_ip" $HW_SERVER_IP $FPGA $FSBL $PS7_INIT $DTB $UBOOT
