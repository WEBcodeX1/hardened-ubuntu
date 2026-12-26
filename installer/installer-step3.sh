#!/bin/sh

# Wait until mirror reachable
./wait-mirror.sh

# Export config to current env
. ./config.sh

# Setup chronyd (NTP client)
. ./apt-install-chrony.sh

# Set debconf selections "globally"
debconf-set-selections < debconf-selections.txt

# Install global packages
. ./apt-install-global.sh

# Install user based packages
. ./apt-install-user.sh

# Remove snapd desktop apps / icons
rm /var/lib/snapd/desktop/applications/*

# Enable custom security (service)
. ./enable-systemd-custom-security.sh

# Prepare reboot
./prepare-reboot.sh step3

# Set install status
touch ./installer-step3.done

# Trigger reboot
reboot -f
