#!/bin/sh

# get env vars
grub_kernel_cmdline=`printenv GRUB_KERNEL_CMDLINE`

# disable ipv6, set kernel commandline from config
sed -i "s/^GRUB_CMDLINE_LINUX_DEFAULT.*/GRUB_CMDLINE_LINUX_DEFAULT=\"quiet splash ipv6.disable=1 ${grub_kernel_cmdline}\"/" /etc/default/grub

# set crashkernel to 0M / disable
echo 'GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT crashkernel=0M"' > /etc/default/grub.d/kdump-tools.cfg

# update grub (write to mbr)
update-grub
