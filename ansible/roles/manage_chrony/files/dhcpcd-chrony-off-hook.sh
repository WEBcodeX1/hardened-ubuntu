#!/bin/sh

CHRONY_DHCP_DIR="/run/chrony-dhcp"
[ -z "$IFACE" ] && exit 0

if [ -f "$CHRONY_DHCP_DIR/$IFACE.sources" ]; then
    rm -f "$CHRONY_DHCP_DIR/$IFACE.sources"
    if systemctl is-active --quiet chrony.service; then
        chronyc reload sources >/dev/null 2>&1 || true
    fi
fi
