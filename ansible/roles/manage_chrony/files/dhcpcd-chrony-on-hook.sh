#!/bin/sh

CHRONY_DHCP_DIR="/run/chrony-dhcp"
[ -z "$IFACE" ] && exit 0

IFINDEX=$(cat "/sys/class/net/$IFACE/ifindex" 2>/dev/null)
LEASE_FILE="/run/systemd/netif/leases/$IFINDEX"

mkdir -p "$CHRONY_DHCP_DIR"
SOURCES_FILE="$CHRONY_DHCP_DIR/$IFACE.sources"
TMP_FILE="$SOURCES_FILE.tmp"
: > "$TMP_FILE"

if [ -r "$LEASE_FILE" ]; then
    NTP_SERVERS=$(awk -F= '/^NTP=/ {print $2}' "$LEASE_FILE")
    for server in $NTP_SERVERS; do
        echo "server $server iburst" >> "$TMP_FILE"
    done
fi

if [ -s "$TMP_FILE" ]; then
    mv "$TMP_FILE" "$SOURCES_FILE"
else
    rm -f "$TMP_FILE" "$SOURCES_FILE"
fi

if systemctl is-active --quiet chrony.service; then
    chronyc reload sources >/dev/null 2>&1 || true
fi
