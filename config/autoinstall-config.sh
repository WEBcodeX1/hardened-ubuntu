#!/bin/sh

# Get environment
grub_cmdline_extension=`printenv INSTALLER_GRUB_CMDLINE`
grub_be_quiet=`printenv INSTALLER_BE_QUIET`

# Set constants
path_autoinstall="../autoinstall"
file_config="${path_autoinstall}/grub-autoinstall-entry.cfg"
file_config_template="${file_config}.tpl"

# Reset template
cp ${file_config_template} ${file_config}

# Set installer verbosity
if [ "${grub_be_quiet}" != "false" ]; then
    grub_be_quiet=" quiet splash"
else
    grub_be_quiet=""
fi

# If extension is empty, add space
if [ -n "${grub_cmdline_extension}" ]; then
    grub_cmdline_extension="${grub_cmdline_extension} "
fi

# Replace constants
sed -i "s/\[GRUB_CMDLINE_EXTENSION\]/${grub_cmdline_extension}/g" ${file_config}
sed -i "s/\[QUIET_INSTALLER\]/${grub_be_quiet}/g" ${file_config}
