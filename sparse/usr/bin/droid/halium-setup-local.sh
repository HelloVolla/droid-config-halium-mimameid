#! /bin/sh

# prevent gralloc.default.so from being loaded by libhybris
mount -o bind /dev/null /vendor/lib64/hw/gralloc.default.so

mkdir -p /data/vendor/audiohal/audio_param/

# On system-as-root /android/system is a separate mount, so the halium-overlay
# binds on it never reach the container, bind system files into its rootfs
OVERLAYDIR=/usr/share/halium-overlay
for f in $(find $OVERLAYDIR/system -type f); do
	mount -o bind $f /var/lib/lxc/android/rootfs/${f#"$OVERLAYDIR"/}
done
