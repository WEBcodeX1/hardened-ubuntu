#!/bin/sh

# Export config to current env
. ./config.sh

# Wait until mirror reachable
./wait-mirror.sh

# Update / upgrade apt
apt-get update -y
apt-get upgrade -y

# Install openssh-server, ansible
apt-get install -qy openssh-server

# Allow passwordless (public-key-based) root login
echo "PermitRootLogin prohibit-password" >> /etc/ssh/sshd_config

# Enable / start openssh server
systemctl enable sshd.service
systemctl start sshd.service

# Prepare reboot
./prepare-reboot.sh step2

# Set install status
touch ./installer-step2-ansible.done

# Trigger reboot
reboot -f
