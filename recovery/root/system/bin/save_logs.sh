#!/system/bin/sh
# Save all useful logs to a dated folder on internal storage.

BASE=/sdcard/Fox/logs
OUT="$BASE/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT" || { echo "E:save_logs: cannot create $OUT" >> /tmp/recovery.log; exit 1; }

dmesg > "$OUT/dmesg.log" 2>&1
logcat -d -b all > "$OUT/logcat.log" 2>&1
getprop > "$OUT/getprop.txt" 2>&1
lsmod > "$OUT/lsmod.txt" 2>&1
mount > "$OUT/mounts.txt" 2>&1
[ -d /sys/fs/pstore ] && cp -r /sys/fs/pstore "$OUT/" 2>/dev/null
echo "I:save_logs: saved to $OUT" >> /tmp/recovery.log
cp /tmp/recovery.log "$OUT/recovery.log"
chown -R media_rw:media_rw "$OUT" 2>/dev/null
sync
exit 0
