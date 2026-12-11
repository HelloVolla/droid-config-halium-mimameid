#!/bin/sh

# Android writes to persist, nvcfg and metadata. On a guest boot the host ones
# are read-only (abm-guest-emmc-ro), so bind private copies on the guest data
# partition over them. persist and nvcfg are seeded once from the host.

GUEST_DIR=/userdata/.abm-guest
ROOTFS=/var/lib/lxc/android/rootfs

# bind_private <mountpoint> <name> [empty]
bind_private() {
	mnt=$1
	copy=$GUEST_DIR/$2

	if [ "$3" = "empty" ]; then
		mkdir -p $copy
	elif [ ! -d $copy ] && mountpoint -q $mnt; then
		rm -rf $copy.tmp
		cp -a $mnt $copy.tmp && sync && mv $copy.tmp $copy
	fi

	if [ ! -d $copy ]; then
		echo "no private $mnt, host $2 stays read-only"
		return
	fi

	mkdir -p $mnt
	mount -o bind $copy $mnt
}

n=0
while [ "$(systemctl show -p SubState --value mount-android.service)" = "running" ] && [ $n -lt 300 ]; do
	sleep 0.1
	n=$((n+1))
done

if ! mountpoint -q /userdata; then
	echo "/userdata not mounted, host partitions stay read-only"
	exit 0
fi
mkdir -p $GUEST_DIR

bind_private /mnt/vendor/persist persist
bind_private /mnt/vendor/nvcfg nvcfg
bind_private /metadata metadata empty
[ -d $ROOTFS/metadata ] && mount -o bind /metadata $ROOTFS/metadata

exit 0
