#!/bin/sh

# On an ABM guest boot the internal eMMC belongs to the host OS. LK power-on
# write protects most of it and a rejected write takes the whole eMMC down, so
# everything is made read-only before mount-android runs. Only the modem NV
# partitions stay writable, persist, nvcfg and metadata get private copies from
# abm-guest-isolate.

DISK=mmcblk0
WRITABLE="nvdata protect1 protect2"

is_writable() {
	for name in $WRITABLE; do
		[ "$1" = "$name" ] && return 0
	done
	return 1
}

if [ ! -d /sys/block/$DISK ]; then
	echo "$DISK not found"
	exit 1
fi

ret=0

# Whole disk first, partitions re-read later inherit its read-only flag
for disk in /sys/block/$DISK /sys/block/${DISK}boot*; do
	[ -d "$disk" ] || continue
	blockdev --setro /dev/${disk##*/} || ret=1
done

for part in /sys/block/$DISK/${DISK}p*; do
	dev=${part##*/}
	name=$(sed -n 's/^PARTNAME=//p' $part/uevent)

	if is_writable "$name"; then
		echo "$dev ($name) stays writable"
		continue
	fi

	if ! blockdev --setro /dev/$dev; then
		echo "failed to make $dev ($name) read-only"
		ret=1
	fi
done

exit $ret
