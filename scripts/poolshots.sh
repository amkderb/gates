#!/usr/bin/env bash
# Gates 6.6 - emulator evidence run for the squad pool circle ("pool shots").
# Drives the real 6.6 x86_64 build over adb: seeds a save that has shadows, enters the
# E gate, opens the squad picker and summons 1 / 2 / 3 shadows (screen-recorded),
# dismisses each, then reloads a save with the Shadow Monarch class and 5 shadows for a
# five-shadow pass. Saves screencaps, screen recordings and SurfaceFlinger frame-latency
# dumps into shots/.
set -uo pipefail

OUT=shots
APK=shots-apk/gates.apk
PKG=com.ace.gates
mkdir -p "$OUT"
PROG="$OUT/progress.txt"
: > "$PROG"
say() { echo "$(date -u +%H:%M:%S) $*" | tee -a "$PROG"; }

adb() { timeout "${ADB_TIMEOUT:-90}" adb "$@"; }

ADB_TIMEOUT=120 adb wait-for-device
adb shell input keyevent 82 || true
adb shell settings put global hide_error_dialogs 1 || true
adb shell settings put system accelerometer_rotation 0 || true
adb shell settings put secure immersive_mode_confirmations confirmed || true
sleep 2
ADB_TIMEOUT=300 adb install -r "$APK" > "$OUT/install.txt" 2>&1 || { cat "$OUT/install.txt"; exit 1; }
adb shell pm clear "$PKG" > "$OUT/clear.txt" 2>&1 || true
adb logcat -c || true
sleep 2

dump_log() { ADB_TIMEOUT=45 adb logcat -d -v brief 2>/dev/null | tr -d '\r' > "$OUT/logcat.txt" || true; }
mark() { grep -qF -- "$1" "$OUT/logcat.txt" 2>/dev/null; }
mark_count() { grep -cF -- "$1" "$OUT/logcat.txt" 2>/dev/null || true; }

shot() {
  ADB_TIMEOUT=60 adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null || true
  if [ ! -s "$OUT/$1.png" ]; then rm -f "$OUT/$1.png"; fi
  say "shot $1"
}

wait_count() { # pattern timeout_s baseline -> 0 once the count of pattern is above baseline
  local pat="$1" tmo="${2:-30}" base="${3:-0}" i
  for ((i=0; i<tmo; i++)); do
    dump_log
    if [ "$(mark_count "$pat")" -gt "$base" ]; then return 0; fi
    sleep 1
  done
  return 1
}

launch_app() {
  ADB_TIMEOUT=45 adb shell am force-stop "$PKG" >/dev/null 2>&1 || true
  sleep 1
  adb logcat -c >/dev/null 2>&1 || true
  ADB_TIMEOUT=60 adb shell am start -W -n "$PKG/com.godot.game.GodotAppLauncher" >/dev/null 2>&1 \
    || adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 || true
  for i in $(seq 1 90); do
    dump_log
    if mark "GATES] BOOT" && mark "GATES] MENU"; then break; fi
    sleep 1
  done
  sleep 2
  dump_log
  mark "GATES] MENU" && say "menu up" || say "WARN menu marker not seen"
}

# ---- save access: root adbd first (emulator image), run-as fallback ----
MODE=""
REL=""
setup_save_access() {
  local u
  u=$(ADB_TIMEOUT=20 adb shell id -u 2>/dev/null | tr -d '\r')
  ADB_TIMEOUT=30 adb root > "$OUT/adb_root.txt" 2>&1 || true
  sleep 2
  ADB_TIMEOUT=60 adb wait-for-device || true
  u=$(ADB_TIMEOUT=20 adb shell id -u 2>/dev/null | tr -d '\r')
  say "adbd uid=$u"
  if [ "$u" = "0" ]; then
    MODE=root
    REL=$(ADB_TIMEOUT=30 adb shell "find /data/user/0/$PKG /data/data/$PKG -name gates_save.json 2>/dev/null | head -1" 2>/dev/null | tr -d '\r')
  else
    MODE=runas
    REL=$(ADB_TIMEOUT=30 adb shell "run-as $PKG find . -name gates_save.json 2>/dev/null | head -1" 2>/dev/null | tr -d '\r' | sed 's#^\./##')
  fi
  say "save access mode=$MODE rel=$REL"
  { adb shell "run-as $PKG ls -la files" 2>&1; adb shell "ls -la /data/data/$PKG/files" 2>&1; } > "$OUT/save_dirs.txt" || true
}
pull_save() { # $1 out file
  local f="$1"
  : > "$f"
  if [ -z "$REL" ]; then return 1; fi
  if [ "$MODE" = "root" ]; then
    ADB_TIMEOUT=45 adb exec-out cat "$REL" > "$f" 2>/dev/null || true
  else
    ADB_TIMEOUT=45 adb exec-out run-as "$PKG" cat "$REL" > "$f" 2>/dev/null || true
  fi
  [ -s "$f" ] && head -c 1 "$f" | grep -q '{'
}
push_save() { # $1 local file
  local f="$1" chk
  if [ -z "$REL" ]; then return 1; fi
  if [ "$MODE" = "root" ]; then
    ADB_TIMEOUT=45 adb shell "cat > $REL" < "$f" >/dev/null 2>&1 || return 1
    chk=$(ADB_TIMEOUT=45 adb exec-out cat "$REL" 2>/dev/null | head -c 1)
  else
    ADB_TIMEOUT=45 adb shell "run-as $PKG sh -c 'cat > $REL'" < "$f" >/dev/null 2>&1 || return 1
    chk=$(ADB_TIMEOUT=45 adb exec-out run-as "$PKG" cat "$REL" 2>/dev/null | head -c 1)
  fi
  [ "$chk" = "{" ]
}

cat > "$OUT/seed.py" <<'PY'
import json, sys
src, dst, phase = sys.argv[1], sys.argv[2], sys.argv[3]
d = json.load(open(src))
d["v"] = 1
d["army_lv"] = 4
d["squad_lv"] = 10
d["tut_done"] = True
d["tut2"] = {"combat": True, "hub": True, "done": True, "skipped": True}
d["level"] = 20
d["vit"] = 30
d["str"] = 30
d["int"] = 10
d["agi"] = 10
d["per"] = 10
d["pt_hp"] = 10
d["squad_pick"] = []
names = ["IRON", "TANK", "KAISEL", "BERU", "GOTO"]
shadows = []
for i in range(5):
    shadows.append({
        "sid": 101 + i, "name": names[i], "named": True, "grade": 0, "tier": 1,
        "atk": 30.0, "gate": 0, "active": 1, "qual": 0, "scale": 1.0, "kind": "",
    })
if phase == "A":
    d["class"] = ""
    shadows[4]["active"] = 0
else:
    d["class"] = "shadow_monarch"
d["shadows"] = shadows
st = d.get("settings") if isinstance(d.get("settings"), dict) else {}
st["fps_cap"] = 60
st["quality"] = "MEDIUM"
st["lang"] = "en"
d["settings"] = st
json.dump(d, open(dst, "w"))
print("seeded", phase, d["class"], sum(1 for s in shadows if s["active"] == 1))
PY

# ---- first launch so the app writes its default save ----
say "first launch (create save)"
launch_app
ADB_TIMEOUT=45 adb shell am force-stop "$PKG" >/dev/null 2>&1 || true
sleep 1
setup_save_access

say "seeding save phase A (4 active shadows, no class)"
if pull_save "$OUT/save_orig.json"; then
  python3 "$OUT/seed.py" "$OUT/save_orig.json" "$OUT/save_A.json" A >> "$PROG" 2>&1
  if push_save "$OUT/save_A.json"; then say "save A pushed"; else say "ERROR save A push failed"; fi
else
  say "ERROR could not pull the default save"
fi

# ---- relaunch with save A, wait for landscape + menu, work out the design->screen mapping ----
say "launch with save A"
launch_app

SW=0; SH=0
for i in $(seq 1 40); do
  ADB_TIMEOUT=45 adb exec-out screencap -p > "$OUT/.probe.png" 2>/dev/null || true
  read SW SH < <(python3 - "$OUT/.probe.png" <<'PY'
import struct, sys
try:
    with open(sys.argv[1], 'rb') as f:
        d = f.read(24)
    w, h = struct.unpack('>II', d[16:24])
    print(w, h)
except Exception:
    print(0, 0)
PY
)
  if [ "$SW" -gt "$SH" ] && [ "$SW" -gt 0 ]; then break; fi
  sleep 1
done
echo "screen ${SW}x${SH}" > "$OUT/screen.txt"
rm -f "$OUT/.probe.png"

read SC OFFX OFFY < <(python3 - "$SW" "$SH" <<'PY'
import sys
W, H = int(sys.argv[1] or 0), int(sys.argv[2] or 0)
if W <= 0 or H <= 0:
    W, H = 1920, 1080
sc = min(W / 1280.0, H / 720.0)
offx = (W - 1280 * sc) / 2.0
offy = (H - 720 * sc) / 2.0
print(sc, offx, offy)
PY
)
say "scale $SC off $OFFX $OFFY"

tap_d() {
  local x y
  x=$(python3 -c "print(int(round($OFFX + $1 * $SC)))")
  y=$(python3 -c "print(int(round($OFFY + $2 * $SC)))")
  ADB_TIMEOUT=25 adb shell input tap "$x" "$y" || true
}

# dismiss Android's one-time "Viewing full screen" hint (hits "Got it"; harmless when absent)
tap_d 861 349
sleep 1
shot 00-menu

enter_gate() {
  local tries=0 base last
  tries=0
  while [ "$tries" -lt 6 ]; do
    dump_log; base=$(mark_count "GATES] GATES_MENU")
    tap_d 1180 568
    if wait_count "GATES] GATES_MENU" 6 "$base"; then break; fi
    tries=$((tries+1))
  done
  sleep 1
  shot 00b-gates-menu
  tries=0
  while [ "$tries" -lt 6 ]; do
    dump_log; base=$(mark_count "GATES] GATE_START")
    tap_d 825 391
    if wait_count "GATES] GATE_START" 8 "$base"; then break; fi
    tries=$((tries+1))
  done
  wait_count "GATES] ARMY_CAP" 20 0 || say "WARN ARMY_CAP not seen"
  sleep 3
  dump_log
  last=$(grep -F "GATES] GATE_START" "$OUT/logcat.txt" | tail -1)
  echo "$last" | tee -a "$PROG" || true
  case "$last" in
    *TRAINING*|*"TRAINING GROUND"*) say "ERROR landed in the training ground instead of a gate" ;;
  esac
}

open_summon_picker() {
  local tries=0 base c i
  while [ "$tries" -lt 25 ]; do
    dump_log; base=$(mark_count "GATES] SQUAD_PICKER summon")
    tap_d 1150 350
    for i in 1 2 3 4 5; do
      sleep 1
      dump_log
      c=$(mark_count "GATES] SQUAD_PICKER summon")
      if [ "$c" -gt "$base" ]; then say "picker summon opened (try $tries)"; return 0; fi
    done
    tries=$((tries+1))
  done
  say "ERROR picker summon did not open"
  return 1
}

srecord_start() { # name seconds
  ADB_TIMEOUT=$(($2 + 25)) adb shell screenrecord --time-limit "$2" --size 1280x720 --bit-rate 2500000 "/sdcard/$1.mp4" >/dev/null 2>&1 &
  REC_PID=$!
  sleep 1.4
}
srecord_end() { # name
  wait "$REC_PID" 2>/dev/null || true
  ADB_TIMEOUT=60 adb pull "/sdcard/$1.mp4" "$OUT/$1.mp4" >/dev/null 2>&1 || true
  ADB_TIMEOUT=20 adb shell rm -f "/sdcard/$1.mp4" >/dev/null 2>&1 || true
  ls -l "$OUT/$1.mp4" 2>/dev/null | tee -a "$PROG" || say "WARN no $1.mp4"
}

SF_LAYERS=""
dump_lat() { # name
  local name="$1" i=0 L
  if [ -z "$SF_LAYERS" ]; then
    ADB_TIMEOUT=30 adb shell dumpsys SurfaceFlinger --list 2>/dev/null | tr -d '\r' > "$OUT/sf_layers.txt" || true
    SF_LAYERS=$(grep -E 'com.ace.gates' "$OUT/sf_layers.txt" | grep -vE 'InputSink|Background' | grep -E 'SurfaceView' || true)
    if [ -z "$SF_LAYERS" ]; then
      SF_LAYERS=$(grep -E 'com.ace.gates' "$OUT/sf_layers.txt" | grep -vE 'InputSink|Background' || true)
    fi
  fi
  while IFS= read -r L; do
    [ -z "$L" ] && continue
    i=$((i+1))
    [ "$i" -gt 3 ] && break
    ADB_TIMEOUT=30 adb shell "dumpsys SurfaceFlinger --latency '$L'" > "$OUT/lat_${name}_${i}.txt" 2>&1 || true
    echo "lat ${name} layer$i: $L" >> "$OUT/sf_used.txt"
  done <<< "$SF_LAYERS"
  ADB_TIMEOUT=30 adb shell dumpsys gfxinfo "$PKG" framestats > "$OUT/gfx_${name}.txt" 2>&1 || true
  say "lat $name dumped ($i layers)"
}

# ================= PHASE A: 4 active shadows, no class (cap 4) =================
say "phase A: enter gate"
enter_gate
sleep 1
shot 01-idle

say "A1: summon 1 shadow"
open_summon_picker
sleep 1
shot 02-picker-s4-default
tap_d 640 310; sleep 0.5
tap_d 640 392; sleep 0.5
tap_d 640 474; sleep 0.5
shot 03-picker-1-selected
dump_log; base_done=$(mark_count "GATES] SQUAD_SUMMON_DONE")
srecord_start "summon1" 6
tap_d 809 576
wait_count "GATES] SQUAD_SUMMON_DONE" 18 "$base_done" || say "WARN summon1 done not seen"
srecord_end "summon1"
sleep 1
shot 04-summon1-settled

say "A1: dismiss 1"
dump_log; base_done=$(mark_count "GATES] SQUAD_DISMISS_DONE")
tap_d 1150 350
wait_count "GATES] SQUAD_DISMISS_DONE" 12 "$base_done" || say "WARN dismiss1 done not seen"
sleep 1
shot 05-after-dismiss-1

say "A2: summon 2 shadows"
sleep 6
open_summon_picker
sleep 1
shot 06-picker-2-preselect
tap_d 640 310; sleep 0.5
shot 07-picker-2-selected
dump_log; base_done=$(mark_count "GATES] SQUAD_SUMMON_DONE")
srecord_start "summon2" 6
tap_d 809 576
wait_count "GATES] SQUAD_SUMMON_DONE" 18 "$base_done" || say "WARN summon2 done not seen"
srecord_end "summon2"
sleep 1
shot 08-summon2-settled

say "A2: dismiss 2"
dump_log; base_pick=$(mark_count "GATES] SQUAD_PICKER dismiss"); base_done=$(mark_count "GATES] SQUAD_DISMISS_DONE")
tap_d 1150 350
wait_count "GATES] SQUAD_PICKER dismiss" 10 "$base_pick" || say "WARN dismiss picker 2 not seen"
sleep 1
shot 09-dismiss-picker-2
tap_d 809 576
wait_count "GATES] SQUAD_DISMISS_DONE" 18 "$base_done" || say "WARN dismiss2 done not seen"
sleep 1
shot 10-after-dismiss-2

say "A3: summon 3 shadows"
sleep 6
open_summon_picker
sleep 1
shot 11-picker-3-preselect
tap_d 640 392; sleep 0.5
shot 12-picker-3-selected
dump_log; base_done=$(mark_count "GATES] SQUAD_SUMMON_DONE")
srecord_start "summon3" 7
tap_d 809 576
wait_count "GATES] SQUAD_SUMMON_DONE" 18 "$base_done" || say "WARN summon3 done not seen"
srecord_end "summon3"
sleep 1
shot 13-summon3-settled

say "A3: dismiss 3"
dump_log; base_pick=$(mark_count "GATES] SQUAD_PICKER dismiss"); base_done=$(mark_count "GATES] SQUAD_DISMISS_DONE")
tap_d 1150 350
wait_count "GATES] SQUAD_PICKER dismiss" 10 "$base_pick" || say "WARN dismiss picker 3 not seen"
sleep 1
srecord_start "dismiss3" 9
tap_d 809 576
wait_count "GATES] SQUAD_DISMISS_DONE" 20 "$base_done" || say "WARN dismiss3 done not seen"
srecord_end "dismiss3"
sleep 1
shot 14-after-dismiss-3

# ================= PHASE B: Shadow Monarch class, 5 shadows =================
say "phase B: swap save (Shadow Monarch, 5 active shadows)"
ADB_TIMEOUT=45 adb shell am force-stop "$PKG" >/dev/null 2>&1 || true
sleep 1
BASE_SAVE="$OUT/save_A.json"
if pull_save "$OUT/save_afterA.json"; then BASE_SAVE="$OUT/save_afterA.json"; fi
python3 "$OUT/seed.py" "$BASE_SAVE" "$OUT/save_B.json" B >> "$PROG" 2>&1
if push_save "$OUT/save_B.json"; then say "save B pushed"; else say "ERROR save B push failed"; fi

launch_app
enter_gate
grep -F "GATES] ARMY_CAP" "$OUT/logcat.txt" | tail -1 | tee -a "$PROG" || true
sleep 2
shot 20-five-idle
dump_lat idle
srecord_start "idle5" 5
srecord_end "idle5"

say "B: summon 5 shadows"
open_summon_picker
sleep 1
shot 21-picker-5-default
dump_log; base_done=$(mark_count "GATES] SQUAD_SUMMON_DONE")
srecord_start "summon5" 10
tap_d 809 576
sleep 3
dump_lat burst5
wait_count "GATES] SQUAD_SUMMON_DONE" 14 "$base_done" || say "WARN summon5 done not seen"
srecord_end "summon5"
sleep 1
dump_lat stood5
shot 22-five-settled

say "B: dismiss 5"
dump_log; base_pick=$(mark_count "GATES] SQUAD_PICKER dismiss"); base_done=$(mark_count "GATES] SQUAD_DISMISS_DONE")
tap_d 1150 350
wait_count "GATES] SQUAD_PICKER dismiss" 10 "$base_pick" || say "WARN dismiss picker 5 not seen"
sleep 1
shot 23-dismiss-picker-5
tap_d 809 576
wait_count "GATES] SQUAD_DISMISS_DONE" 22 "$base_done" || say "WARN dismiss5 done not seen"
sleep 1
shot 24-five-after-dismiss

dump_log
ADB_TIMEOUT=20 adb shell pidof "$PKG" > "$OUT/pid.txt" 2>&1 || true
say "done"
ls -la "$OUT" | tee -a "$PROG"
exit 0
