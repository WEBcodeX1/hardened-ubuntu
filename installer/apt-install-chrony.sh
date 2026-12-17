#!/bin/sh

# Update / upgrade apt
apt-get update -y
apt-get upgrade -y

# Get environment
chrony_ntp_server_ip=`printenv NET_NTP_STATIC_SERVER`

# Install chronyd (NTP client)
apt-get install -qy chrony

# Set static chrony config
if [ -n "${chrony_ntp_server_ip}" ]; then
    cp ./chrony.conf /etc/chrony/
    chmod 644 /etc/chrony/chrony.conf
    sed -i "s/\[NET_NTP_STATIC_SERVER\]/${chrony_ntp_server_ip}/g" /etc/chrony/chrony.conf
fi

# Restart chronyd
systemctl restart chrony.service
systemctl restart chronyd.service
