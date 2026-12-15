#!/system/bin/sh
sleep 20

settings put global window_animation_scale 0
settings put global transition_animation_scale 0
settings put global animator_duration_scale 0
settings put global disable_window_blurs 1
settings put secure accessibility_reduce_transparency 1
wm disable-blur 1 2>/dev/null

if [ -b /dev/block/zram0 ]; then
    swapoff /dev/block/zram0 2>/dev/null
    echo 1 > /sys/block/zram0/reset 2>/dev/null
    echo lz4 > /sys/block/zram0/comp_algorithm 2>/dev/null
    echo 4294967296 > /sys/block/zram0/disksize
    mkswap /dev/block/zram0 >/dev/null 2>&1
    swapon /dev/block/zram0 -p 100 2>/dev/null
fi

SWAPFILE="/data/swapfile"
SWAP_BYTES=8589934592

if [ ! -f "$SWAPFILE" ] || [ "$(wc -c < "$SWAPFILE")" -ne "$SWAP_BYTES" ]; then
    swapoff "$SWAPFILE" 2>/dev/null
    rm -f "$SWAPFILE"
    fallocate -l "$SWAP_BYTES" "$SWAPFILE" 2>/dev/null || dd if=/dev/zero of="$SWAPFILE" bs=1048576 count=8192 2>/dev/null
    chmod 600 "$SWAPFILE"
    mkswap "$SWAPFILE" >/dev/null 2>&1
fi

swapon "$SWAPFILE" -p 10 2>/dev/null || {
    LOOPDEV=$(losetup -f 2>/dev/null)
    [ -n "$LOOPDEV" ] && losetup "$LOOPDEV" "$SWAPFILE" 2>/dev/null && swapon "$LOOPDEV" -p 10 2>/dev/null
}

sysctl -w vm.swappiness=60 >/dev/null 2>&1
sysctl -w vm.vfs_cache_pressure=80 >/dev/null 2>&1
sysctl -w vm.page-cluster=0 >/dev/null 2>&1
