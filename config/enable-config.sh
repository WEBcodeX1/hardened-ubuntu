#!/bin/sh

CONFIG_ID=$1
CONFIG_PATH="../config/${CONFIG_ID}"

# Create ssh-keys dir if not exists
mkdir -p ../installer/ssh-keys

# Exit when config id is empty
if [ -z "${CONFIG_ID}" ]; then
    echo "No config template supplied, exit."
    exit 1
fi

# Only process when config exits
if [ -e "${CONFIG_PATH}" ]; then
    echo "Processing config in:${CONFIG_PATH}"
    # Clear ssh keys
    rm ../installer/ssh-keys/* 2>/dev/null
    # Copy ssh keys
    cp ${CONFIG_PATH}/ssh-keys/* ../installer/ssh-keys/
    # Copy config
    cp ${CONFIG_PATH}/config.sh ../installer/
    # Copy apt user install script
    cp ${CONFIG_PATH}/apt-install-user.sh ../installer/
    # Set dynamic grub installer cmd line
    . ${CONFIG_PATH}/config.sh
    . ./autoinstall-config.sh
fi
