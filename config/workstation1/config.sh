#!/bin/sh

# Repository mirror URLs (override local mirror, non-https)
export MIRROR_ADDRESS="http://archive.ubuntu-mirror.localnet/ubuntu"
export MIRROR_SECURITY_ADDRESS="http://security.ubuntu-mirror.localnet/ubuntu"

# Enable all Ansible dependencies
export ANSIBLE_INSTALL="true"

# Hostname, kernel domain name
export HOST_NAME="workstation1"
export KERNEL_DOMAIN_NAME="webcodex.localnet"

# Netplan ethernet
export NET_IF_NAME="eth0"
export NET_IF_MACADDRESS="12:34:56:78:9a:bc"
export NET_IF_MTU="9000"

# Chrony static NTP server (install only)
export NET_NTP_STATIC_SERVER="192.168.178.253"

# Grub cmdline
export GRUB_KERNEL_CMDLINE="ipv6.disable=1 intel_iommu=igfx_off iommu.strict=1"

# Sysusers (must exist in autoinstall.yaml)
export USER_IDS="administrator user1"

# Export ssh keys
export DEPLOY_SSH_KEYS="root"
