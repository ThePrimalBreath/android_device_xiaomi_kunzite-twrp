#!/system/bin/sh
# Turn all root modules off, or turn back on the ones this script turned off.
# usage: modules_all.sh off|on [modules folder]

MODE="$1"
MODS="${2:-/data/adb/modules}"
LIST="${MODULES_ALL_LIST:-/data/adb/.fox_modules_on}"

log() { echo "I:modules_all: $*" >> /tmp/recovery.log; }

[ -d "$MODS" ] || { log "$MODS not found"; exit 1; }

case "$MODE" in
off)
	# Write the list first, so a failure later can still be undone
	: > "$LIST.tmp" || { log "cannot write $LIST"; exit 1; }
	for d in "$MODS"/*/; do
		[ -d "$d" ] || continue
		[ -e "${d}disable" ] && continue
		basename "$d" >> "$LIST.tmp" || { log "cannot write $LIST"; exit 1; }
	done
	mv -f "$LIST.tmp" "$LIST" || exit 1
	while IFS= read -r n; do
		touch "$MODS/$n/disable" && log "off: $n"
	done < "$LIST"
	;;
on)
	if [ -s "$LIST" ]; then
		while IFS= read -r n; do
			[ -d "$MODS/$n" ] || continue
			rm -f "$MODS/$n/disable" && log "on: $n"
		done < "$LIST"
		rm -f "$LIST"
	else
		log "no saved list, turning everything on"
		for d in "$MODS"/*/; do
			[ -d "$d" ] && rm -f "${d}disable"
		done
	fi
	;;
*)
	log "unknown mode '$MODE'"
	exit 1
	;;
esac

sync
# Tell the module list to reload
command -v twrp >/dev/null 2>&1 && twrp xset rmm_refresh="$MODE$$"
exit 0
