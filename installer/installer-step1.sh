#!/bin/sh

# Export config to current env
. ./config.sh

# Patch http(s) mirrors
. ./patch-ubuntu-mirrors-https.sh

# Setup netplan
. ./setup-netplan.sh

# Remove unwanted apt packages
. ./apt-remove-cmds.sh

# Disable services
. ./disable-services.sh
. ./disable-dbus-services.sh

# Blacklist modules
. ./modules-blacklist.sh

# Set limits
. ./set-limits.sh

# Set sysctl config
. ./set-sysctl.sh

# Set grub kernel command line
. ./set-grub-kernel-cmdline.sh

# Deploy ssh keys
. ./deploy-ssh-keys.sh

# Remove HIDPI icons
rm /etc/apt/apt.conf.d/60icons-hidpi

# Reload systemd config
systemctl daemon-reload

# Prepare reboot
./prepare-reboot.sh step1

# Set install status
touch ./installer-step1.done

# Trigger reboot
reboot -f
