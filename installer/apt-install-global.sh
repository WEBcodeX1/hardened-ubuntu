#!/bin/sh

# package upgrade
apt-get update -y
apt-get upgrade -y

# install base packages
apt-get install -qy aptitude

aptitude -y full-upgrade

apt-get install -qy usbguard

apt-get install -qy vim
apt-get install -qy net-tools
apt-get install -qy kate

apt-get install -qy xterm foot

# disable ubuntu-fan (net) service
systemctl disable ubuntu-fan.service
