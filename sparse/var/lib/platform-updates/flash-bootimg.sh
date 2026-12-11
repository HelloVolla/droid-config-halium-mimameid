#!/bin/sh

# On an ABM guest boot_a belongs to the host OS, ABM boots us from abm_settings
if grep -qF ABM.bootloader=1 /proc/cmdline && grep -qE '(datapart|systempart)=' /proc/cmdline; then
	echo "ABM guest boot, not flashing boot_a"
	exit 0
fi

/usr/sbin/flash-partition boot_a /boot/boot.img
#/usr/sbin/flash-partition dtbo_a /boot/dtbo.img
#/usr/sbin/flash-partition vendor_boot_a /boot/vendor_boot.img
