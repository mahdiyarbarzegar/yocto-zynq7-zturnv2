#!/bin/bash

SCRIPT_PATH="$(dirname "$(readlink -f "$0")")"

docker build -t yocto-builder $SCRIPT_PATH
