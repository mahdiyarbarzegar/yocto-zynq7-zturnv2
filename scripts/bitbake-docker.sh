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
  HOST_PROJECT_PATH=$(dirname $(dirname $(readlink -f "$0")))
else
  HOST_PROJECT_PATH=$(dirname $(dirname $(readlink -f "${BASH_SOURCE[0]}")))
fi

DOCKER_IMAGE="yocto-builder:latest"
HOST_OUTPUT_PATH="$HOST_PROJECT_PATH/output"
HOST_SSH_KNOWS_HOSTS="$HOME/.ssh/known_hosts"
HOST_CACHE_PATH="/var/cache/yocto/xilinx/2025.2"
HOST_XILINX_INSTALL_PATH="/opt/Xilinx"
CONTAINER_USER="builder"
CONTAINER_HOME="/home/$CONTAINER_USER"
CONTAINER_PROJECT_PATH="$CONTAINER_HOME/yocto"
CONTAINER_OUTPUT_PATH="$CONTAINER_PROJECT_PATH/output"
CONTAINER_CACHE_PATH="/var/cache/yocto/xilinx/2025.2"
CONTAINER_BUILD_ENV_PATH="$CONTAINER_PROJECT_PATH/references/poky/oe-init-build-env"
CONTAINER_SSH_KNOWN_HOSTS="$CONTAINER_HOME/.ssh/known_hosts"
CONTAINER_XILINX_INSTALL_PATH="/opt/Xilinx"
CONTAINER_XILINX_XSCT_PATH="$CONTAINER_XILINX_INSTALL_PATH/2025.2/Vitis/bin"

eval $(ssh-agent -s)
ssh-add ~/.ssh/id_rsa

bitbake-docker() {
  docker run --rm \
    -u $CONTAINER_USER \
    -v $HOST_PROJECT_PATH:$CONTAINER_PROJECT_PATH \
    -v $HOST_OUTPUT_PATH:$CONTAINER_OUTPUT_PATH \
    -v $HOST_CACHE_PATH:$CONTAINER_CACHE_PATH \
    -v $SSH_AUTH_SOCK:/ssh-agent \
    -v ~/.ssh/known_hosts:$CONTAINER_HOME/.ssh/known_hosts:ro \
    -e SSH_AUTH_SOCK=/ssh-agent \
    -e GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=accept-new" \
    -w $CONTAINER_PROJECT_PATH \
    $DOCKER_IMAGE \
    bash -c "source '$CONTAINER_BUILD_ENV_PATH' build && bitbake $(printf '%q ' "$@")"
}

bitbake-docker-it() {
  docker run -it --rm \
    -u $CONTAINER_USER \
    -v $HOST_PROJECT_PATH:$CONTAINER_PROJECT_PATH \
    -v $HOST_OUTPUT_PATH:$CONTAINER_OUTPUT_PATH \
    -v $HOST_CACHE_PATH:$CONTAINER_CACHE_PATH \
    -v $SSH_AUTH_SOCK:/ssh-agent \
    -v ~/.ssh/known_hosts:$CONTAINER_HOME/.ssh/known_hosts:ro \
    -e SSH_AUTH_SOCK=/ssh-agent \
    -e GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=accept-new" \
    -w $CONTAINER_PROJECT_PATH \
    $DOCKER_IMAGE \
    bash -c "source '$CONTAINER_BUILD_ENV_PATH' build && bitbake $(printf '%q ' "$@")"
}

bitbake-layers-docker() {
  docker run --rm \
    -u $CONTAINER_USER \
    -v $HOST_PROJECT_PATH:$CONTAINER_PROJECT_PATH \
    -v $HOST_OUTPUT_PATH:$CONTAINER_OUTPUT_PATH \
    -v $HOST_CACHE_PATH:$CONTAINER_CACHE_PATH \
    -v $SSH_AUTH_SOCK:/ssh-agent \
    -v ~/.ssh/known_hosts:$CONTAINER_HOME/.ssh/known_hosts:ro \
    -e SSH_AUTH_SOCK=/ssh-agent \
    -e GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=accept-new" \
    -w $CONTAINER_PROJECT_PATH \
    $DOCKER_IMAGE \
    bash -c "source '$CONTAINER_BUILD_ENV_PATH' build && bitbake-layers $(printf '%q ' "$@")"
}

gen-machineconf-docker() {
  docker run --rm \
    -u $CONTAINER_USER \
    -v $HOST_PROJECT_PATH:$CONTAINER_PROJECT_PATH \
    -v $HOST_OUTPUT_PATH:$CONTAINER_OUTPUT_PATH \
    -v $HOST_CACHE_PATH:$CONTAINER_CACHE_PATH \
    -v $SSH_AUTH_SOCK:/ssh-agent \
    -v ~/.ssh/known_hosts:$CONTAINER_HOME/.ssh/known_hosts:ro \
    -e SSH_AUTH_SOCK=/ssh-agent \
    -e GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=accept-new" \
    -v "$HOST_XILINX_INSTALL_PATH":"$CONTAINER_XILINX_INSTALL_PATH":ro \
    -w $CONTAINER_PROJECT_PATH \
    $DOCKER_IMAGE \
    bash -c "source '$CONTAINER_BUILD_ENV_PATH' build && export PATH=$CONTAINER_XILINX_XSCT_PATH:\$PATH && $CONTAINER_PROJECT_PATH/scripts/gen-machineconf.sh \"\$@\"" -- $@
}

select-preset-docker() {
  docker run -it --rm \
    -u $CONTAINER_USER \
    -v $HOST_PROJECT_PATH:$CONTAINER_PROJECT_PATH \
    -v $HOST_OUTPUT_PATH:$CONTAINER_OUTPUT_PATH \
    -w $CONTAINER_PROJECT_PATH \
    $DOCKER_IMAGE \
    python3 $CONTAINER_PROJECT_PATH/scripts/select-preset.py "$@"
}