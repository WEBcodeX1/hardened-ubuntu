#!/bin/sh

# Prepare cron next boot
set_cron_reboot_cmd() {
    echo "@reboot cd /opt/hardening && ./$1.sh" | crontab -
    exit 0
}

# Get script parameter (installer step)
installer_step=$1

# Get environment
local_install=`printenv LOCAL_INSTALL`
ansible_install=`printenv ANSIBLE_INSTALL`

# On step1 && ansible_install
if [ "${installer_step}" = "step1" ] && [ "${ansible_install}" = "true" ]; then
    set_cron_reboot_cmd "installer-step2-ansible"
fi

# On step1 && local_install
if [ "${installer_step}" = "step1" ] && [ "${local_install}" = "true" ]; then
    set_cron_reboot_cmd "installer-step3"
fi

# On step1 && otherwise (internet install)
if [ "${installer_step}" = "step1" ]; then
    set_cron_reboot_cmd "installer-step2-dnscrypt"
fi

# On step2 (always proceed to step3)
if [ "${installer_step}" = "step2" ]; then
    set_cron_reboot_cmd "installer-step3"
fi

# On step3 (always proceed to step4)
if [ "${installer_step}" = "step3" ]; then
    set_cron_reboot_cmd "installer-step4-internet"
fi
