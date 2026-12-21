#!/bin/sh
# Jazz² Resurrection launcher for Pandory DX. Lives in <card>/roms_pandory/scripts/; the game is in <card>/pandory/jazz2/.
BIN_NAME="jazz2"
GAME_DIR=""
for DIR in \
    "/media/usb0/pandory/jazz2" \
    "/media/sdcard/pandory/jazz2" \
    "/mnt/sdcard/pandory/jazz2" \
    "/media/mmcblk1p1/pandory/jazz2"
do
    if [ -x "${DIR}/${BIN_NAME}" ]; then GAME_DIR="$DIR"; break; fi
done
if [ -z "$GAME_DIR" ]; then echo "ERROR: Could not find ${BIN_NAME}" >&2; exit 1; fi
cd "$GAME_DIR" || exit 1
for GOV in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    echo performance > "$GOV" 2>/dev/null
done
# Test build: the log is written to jazz2.log in the game folder (the game also keeps its own Jazz2.log under .config).
# An empty file named "nolog" in the game folder turns it off.
if [ -e "${GAME_DIR}/nolog" ]; then LOG=/dev/null; else LOG="${GAME_DIR}/jazz2.log"; fi
echo "governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)" > "$LOG"
echo "stack limit: $(ulimit -s), $(grep -E 'MemAvailable|MemFree' /proc/meminfo 2>/dev/null | head -1)" >> "$LOG"
# Sound (CLAUDE.md 8.1): the stock sound setup first, then the stock card. SDL's "default" can be busy and the game would be mute.
[ -x /usr/bin/av_config_hp.sh ] && /usr/bin/av_config_hp.sh --set-playback internal >/dev/null 2>&1
amixer cset name='Playback Path' 'HP' >/dev/null 2>&1
AUDIODEV=internal; export AUDIODEV
# OpenAL Soft would open the card with 32-bit float, which "internal" plays as static: alsoft.conf forces 16-bit.
ALSOFT_CONF="${GAME_DIR}/alsoft.conf"; export ALSOFT_CONF
ALSOFT_LOGLEVEL=3; export ALSOFT_LOGLEVEL   # logs the format OpenAL Soft opened
HOLD=""; for P in $(fuser /dev/snd/pcmC*p 2>/dev/null); do case "$P" in *[!0-9]*) continue;; esac; HOLD="$HOLD $P($(cat /proc/$P/comm 2>/dev/null))"; done   # BusyBox fuser: no -v
echo "audio: /tmp/alsa_device.cfg = $(cat /tmp/alsa_device.cfg 2>/dev/null), AUDIODEV=$AUDIODEV, card held by:${HOLD:- nobody}, mixer $(amixer cget name='Master Playback Volume' 2>/dev/null | sed -n 's/.*: values=//p')" >> "$LOG"
# The volume knob: started from here the game would play at full volume. pandory_volume.sh sets the knob's level and
# follows the knob while the game runs (from the game folder, or a shared copy in <card>/pandory/). Without it, as before.
CARD="${GAME_DIR%%/pandory/*}"
set -- ./"$BIN_NAME" "$@"
for VOL in "${GAME_DIR}/pandory_volume.sh" "${CARD}/pandory/pandory_volume.sh"; do
    if [ -f "$VOL" ]; then set -- sh "$VOL" run "$@"; break; fi
done
echo "volume knob: $(od -An -tu1 -j11 -N1 /tmp/pipe1 2>/dev/null | tr -d ' \n'), mixer before: $(amixer cget name='Master Playback Volume' 2>/dev/null | sed -n 's/.*: values=//p')" >> "$LOG"
# Profile run (pgo.sh): the instrumented game writes its .gcda files to <game>/pgo when it ends normally (Quit in the menu).
if [ -d "${GAME_DIR}/pgo" ]; then GCOV_PREFIX="${GAME_DIR}/pgo"; GCOV_PREFIX_STRIP=0; export GCOV_PREFIX GCOV_PREFIX_STRIP; fi
# The device sets XDG_CONFIG_HOME (=/data), which wins over HOME: keep settings, saves and Jazz2.log on the card.
XDG_CONFIG_HOME="${GAME_DIR}/.config" HOME="$GAME_DIR" \
    "$@" >> "$LOG" 2>&1
EXIT_CODE=$?
echo "${BIN_NAME} exit code: $EXIT_CODE (128 + n: killed by signal n)" >> "$LOG"
unset BIN_NAME GAME_DIR DIR GOV LOG CARD VOL HOLD P
exit "$EXIT_CODE"
