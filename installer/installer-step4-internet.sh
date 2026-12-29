#!/bin/sh

# Export config to current env
. ./config.sh

# Wait until mirror reachable
./wait-mirror.sh

# Check for local install
if [ -n "${LOCAL_INSTALL}" ]; then
    # install firefox
    . ./install-non-snapd-firefox.sh
fi

# Set install status
touch ./installer-step4.done
