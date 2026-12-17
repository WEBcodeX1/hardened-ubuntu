#!/bin/sh

# Repository mirror URLs
export MIRROR_ADDRESS="http://archive.ubuntu.com/ubuntu"
export MIRROR_SECURITY_ADDRESS="http://security.ubuntu.com/ubuntu"

export ANSIBLE_INSTALL="true"
#export LOCAL_INSTALL="true"

# Hostname, kernel domain name
export HOST_NAME="autoinstall-test"
export KERNEL_DOMAIN_NAME="webcodex.localnet"

# Netplan ethernet
export NET_IF_NAME="eth0"
export NET_IF_MACADDRESS="08:00:27:5d:c3:45"
export NET_IF_MTU="9000"

# Chrony static NTP server
export NET_NTP_STATIC_SERVER="192.168.61.253"

# Grub cmdline
export GRUB_KERNEL_CMDLINE=""

# Sysusers (must exist in autoinstall.yaml)
export USER_IDS="administrator user1"

# Export ssh keys
export DEPLOY_SSH_KEYS="root"
