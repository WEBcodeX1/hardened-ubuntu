#!/bin/sh

# Get env vars
sys_users=`printenv DEPLOY_SSH_KEYS`

# Append public ssh key to user authorized_keys file
for user_id in ${sys_users}; do
    if [ "${user_id}" = "root" ]; then
        cat /opt/hardening/ssh-keys/sshkey-${user_id}.pub >> /root/.ssh/authorized_keys
    else
        cat /opt/hardening/ssh-keys/sshkey-${user_id}.pub >> /home/${user_id}/.ssh/authorized_keys
    fi
done
