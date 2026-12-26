menuentry "Ubuntu Autoinstall" {
	set gfxpayload=keep
	linux	/casper/vmlinuz autoinstall ds=nocloud [GRUB_CMDLINE_EXTENSION]---[QUIET_INSTALLER]
	initrd	/casper/initrd
}
