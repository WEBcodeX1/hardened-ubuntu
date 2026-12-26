#!/bin/sh

# Wait until mirror reachable
./wait-mirror.sh

# Export config to current env
. ./config.sh

# Set static nextdns addresses
. ./patch-nextdns-hosts.sh

# Install dnscrypt-proxy, libnss-resolve
. ./apt-install-dnscrypt.sh

# Prepare reboot
./prepare-reboot.sh step2

# Set install status
touch ./installer-step2-dnscrypt.done

# Trigger reboot
reboot -f
