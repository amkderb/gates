#!/usr/bin/env bash
set -uo pipefail

OUT=gauntlet
APK=gauntlet-apk/gates.apk
PKG=com.ace.gates

adb() { timeout "${ADB_TIMEOUT:-60}" adb "$@"; }

mkdir -p "$OUT"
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

dump_log() {
  ADB_TIMEOUT=45 adb logcat -d -v brief 2>/dev/null | tr -d '\r' > "$OUT/logcat.txt" || true
}
mark() { grep -qF -- "$1" "$OUT/logcat.txt" 2>/dev/null; }
mark_count() { grep -cF -- "$1" "$OUT/logcat.txt" 2>/dev/null || true; }

shot() {
  ADB_TIMEOUT=45 adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null || true
  if [ ! -s "$OUT/$1.png" ]; then rm -f "$OUT/$1.png"; fi
  echo "shot $1"
}

# Launch the app
ACT=$(adb shell cmd package resolve-activity --brief "$PKG" 2>/dev/null | tr -d '\r' | tail -1)
echo "activity: $ACT" > "$OUT/start.txt"
adb shell am start -W -n "$ACT" >> "$OUT/start.txt" 2>&1 || adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >> "$OUT/start.txt" 2>&1 || true

# Wait for boot + menu
for i in $(seq 1 90); do
  sleep 1
  dump_log
  if mark "GATES] BOOT" && mark "GATES] MENU"; then break; fi
done
sleep 2
dump_log
sleep 1
dump_log

# Wait for landscape then read screen size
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
    W, H = 2400, 1080
sc = min(W / 1280.0, H / 720.0)
offx = (W - 1280 * sc) / 2.0
offy = (H - 720 * sc) / 2.0
print(sc, offx, offy)
PY
)
echo "scale $SC off $OFFX $OFFY" >> "$OUT/screen.txt"

tap_d() {
  local x y
  x=$(python3 -c "print(int(round($OFFX + $1 * $SC)))")
  y=$(python3 -c "print(int(round($OFFY + $2 * $SC)))")
  adb shell input tap "$x" "$y" || true
}
swipe_d() {
  local x1 y1 x2 y2
  x1=$(python3 -c "print(int(round($OFFX + $1 * $SC)))")
  y1=$(python3 -c "print(int(round($OFFY + $2 * $SC)))")
  x2=$(python3 -c "print(int(round($OFFX + $3 * $SC)))")
  y2=$(python3 -c "print(int(round($OFFY + $4 * $SC)))")
  adb shell input swipe "$x1" "$y1" "$x2" "$y2" "${5:-600}" || true
}

# Dismiss Android's one-time "Viewing full screen" hint if it is up (hits "Got it"; harmless when absent)
tap_d 861 349
sleep 1
shot 01-menu 0

# Open the gate menu overlay with the bottom-right GATES button (design 1180,568)
GM_TRIES=0
while [ "$GM_TRIES" -lt 6 ]; do
  tap_d 1180 568
  for i in $(seq 1 6); do
    sleep 1
    dump_log
    if mark "GATES] GATES_MENU"; then break 2; fi
  done
  GM_TRIES=$((GM_TRIES + 1))
done
sleep 1
shot 01b-gate-menu 0

# Enter gate (ENTER GATE in the overlay at design 852,479); retry if the first tap is swallowed
ENTER_TRIES=0
while [ "$ENTER_TRIES" -lt 6 ]; do
  tap_d 852 479
  for i in $(seq 1 8); do
    sleep 1
    dump_log
    if mark "GATES] GATE_START"; then break 2; fi
  done
  ENTER_TRIES=$((ENTER_TRIES + 1))
done
sleep 2
shot 02-gate 0

# Pause / resume test: II button (1238,37), RESUME (640,288)
tap_d 1231 32
for i in $(seq 1 20); do
  sleep 1
  dump_log
  if mark "GATES] PAUSE"; then break; fi
done
sleep 1
dump_log
shot 02b-pause 0
tap_d 640 273
for i in $(seq 1 20); do
  sleep 1
  dump_log
  if mark "GATES] RESUME"; then break; fi
done
sleep 1
dump_log
shot 02c-resume 0

declare -A SHOT
ITER=0
ARISE_TAP_AT=0
DEADLINE=$(( $(date +%s) + 1260 ))

while [ "$(date +%s)" -lt "$DEADLINE" ]; do
  dump_log
  if mark "GATES] GATE_CLEAR" && [ -z "${SHOT[clear]:-}" ]; then
    SHOT[clear]=1
    sleep 2
    shot 08-clear 0
    break
  fi
  if mark "GATES] DEFEAT" && [ -z "${SHOT[defeat]:-}" ]; then
    SHOT[defeat]=1
    shot 08-defeat 0
    break
  fi
  if mark "GATES] ARISE_SHOWN" && [ -z "${SHOT[arise]:-}" ]; then
    SHOT[arise]=1
    shot 06-arise 0
    sleep 1
    tap_d 640 108
    ARISE_TAP_AT=$(date +%s)
    echo "tapped ARISE"
  fi
  if mark "GATES] ARISE_SHOWN" && ! mark "GATES] ARISE_DONE" && [ "$ARISE_TAP_AT" -gt 0 ]; then
    NOW=$(date +%s)
    if [ $((NOW - ARISE_TAP_AT)) -gt 4 ] && [ $((NOW - ARISE_TAP_AT)) -lt 24 ]; then
      tap_d 640 108
      ARISE_TAP_AT=$NOW
      echo "retapped ARISE"
    fi
  fi
  if mark "GATES] ARISE_DONE" && [ -z "${SHOT[arisedone]:-}" ]; then
    SHOT[arisedone]=1
    sleep 2
    shot 07-arise-done 0
  fi
  # 7.10: after ARISE the gate stays open - the arena portal is the exit. Walk into it:
  # the ENTER PORTAL prompt shows when close (GATE_PORTAL_NEAR) and stepping in leaves (GATE_EXIT).
  if mark "GATES] GATE_EXIT_READY" && [ -z "${SHOT[gateexit]:-}" ]; then
    SHOT[gateexit]=1
    sleep 1
    shot 07b-gate-exit 0
  fi
  if mark "GATES] GATE_PORTAL_NEAR" && [ -z "${SHOT[portalnear]:-}" ]; then
    SHOT[portalnear]=1
    shot 07c-enter-portal 0
  fi
  if mark "GATES] GATE_EXIT_READY" && ! mark "GATES] GATE_EXIT"; then
    NOW=$(date +%s)
    if [ -z "${EXIT_WALK_AT:-}" ] || [ $((NOW - EXIT_WALK_AT)) -gt 2 ]; then
      # hold the left stick toward the portal at the back of the arena, sweeping a little
      EXIT_WALK_N=$(( ${EXIT_WALK_N:-0} + 1 ))
      case $((EXIT_WALK_N % 5)) in
        0) swipe_d 130 550 130 370 1500 ;;
        1) swipe_d 130 550 130 400 1500 ;;
        2) swipe_d 130 550 90 410 1500 ;;
        3) swipe_d 130 550 170 410 1500 ;;
        *) swipe_d 130 550 130 390 1500 ;;
      esac
      EXIT_WALK_AT=$NOW
      echo "walked toward the portal"
    fi
  fi
  if mark "GATES] KILL" && [ -z "${SHOT[kill]:-}" ]; then
    SHOT[kill]=1
    shot 03-kill 0
  fi
  if mark "GATES] TEMP_READY" && ! mark "GATES] TEMP_ARISE"; then
    NOW=$(date +%s)
    if [ -z "${TEMP_TAP_AT:-}" ] || [ $((NOW - TEMP_TAP_AT)) -gt 5 ]; then
      tap_d 640 108
      TEMP_TAP_AT=$NOW
      echo "tapped TEMP ARISE"
    fi
  fi
  if mark "GATES] ULT_READY" && [ -z "${SHOT[ult]:-}" ]; then
    SHOT[ult]=1
    tap_d 640 614
    echo "tapped ULT"
    sleep 0.4
  fi
  if mark "GATES] TEMP_ARISE" && [ -z "${SHOT[temparise]:-}" ]; then
    SHOT[temparise]=1
    sleep 1
    shot 03b-temp-arise 0
  fi
  if mark "GATES] WAVE 2" && [ -z "${SHOT[wave2]:-}" ]; then
    SHOT[wave2]=1
    shot 04-wave2 0
  fi
  if mark "GATES] BOSS" && [ -z "${SHOT[boss]:-}" ]; then
    SHOT[boss]=1
    sleep 2
    shot 05-boss 0
  fi
  if mark "GATES] BOSS_DOWN" && [ -z "${SHOT[bossdown]:-}" ]; then
    SHOT[bossdown]=1
    sleep 1
    shot 05b-bossdown 0
  fi

  ITER=$((ITER + 1))
  # fight: attack
  tap_d 1150 600
  sleep 0.3
  tap_d 1150 600
  sleep 0.3
  # exercise dodge so its marker is checked
  if [ $((ITER % 7)) -eq 0 ]; then tap_d 1002 652; sleep 0.2; fi
  # drag in the middle of the screen to turn the camera (touch look)
  if [ "$ITER" -eq 4 ]; then swipe_d 700 300 810 330 400; sleep 0.3; fi
  # move in a slow rotating pattern so the hunter sweeps the arena
  if [ $((ITER % 4)) -eq 1 ]; then
    DIR=$(( (ITER / 4) % 4 ))
    if [ "$DIR" -eq 0 ]; then swipe_d 130 550 210 550 650; fi
    if [ "$DIR" -eq 1 ]; then swipe_d 130 550 130 470 650; fi
    if [ "$DIR" -eq 2 ]; then swipe_d 130 550 50 550 650; fi
    if [ "$DIR" -eq 3 ]; then swipe_d 130 550 130 630 650; fi
    sleep 0.4
  fi
  # use a few skills to exercise them
  if [ $((ITER % 11)) -eq 0 ]; then tap_d 644 672; sleep 0.2; fi
  if [ $((ITER % 17)) -eq 0 ]; then tap_d 714 672; sleep 0.2; fi
  if [ $((ITER % 23)) -eq 0 ]; then tap_d 434 672; sleep 0.2; fi
  if [ $((ITER % 29)) -eq 0 ]; then tap_d 504 672; sleep 0.2; fi
  if [ $((ITER % 41)) -eq 0 ]; then tap_d 784 672; sleep 0.2; fi
  if [ $((ITER % 37)) -eq 0 ]; then
    shot "mid-$ITER" 0
  fi
done

# If cleared, check the return-to-hub flow (button center design 640,544)
if mark "GATES] GATE_CLEAR"; then
  BEFORE_MENU=$(mark_count "GATES] MENU")
  sleep 1
  tap_d 640 543
  for i in $(seq 1 30); do
    sleep 1
    dump_log
    C=$(mark_count "GATES] MENU")
    if [ "$C" -gt "$BEFORE_MENU" ]; then break; fi
  done
  sleep 2
  shot 09-menu-again 0
  # dismiss the rank-up System window if it is up (past its tap lock)
  dump_log
  if mark "GATES] RANKUP"; then
    sleep 1
    tap_d 640 360
    sleep 1
  fi
  shot 09b-hub 0
  sleep 1
  # walkable hub: drag in the middle of the menu to walk the hunter (toward the chatting hunters)
  swipe_d 640 360 500 420 700
  sleep 1
  dump_log
  # VIEW button turns the lobby camera
  tap_d 1234 90
  sleep 1
  # codex panel open/close (bottom nav CODEX)
  tap_d 718 680
  sleep 2
  shot 09b2-codex 0
  tap_d 1102 124
  sleep 1
  # settings panel, then MORE OPTIONS panel
  tap_d 1186 680
  sleep 2
  shot 09c-settings 0
  tap_d 290 528
  sleep 2
  shot 09b3-options 0
  tap_d 1102 124
  sleep 1
  # gear panel and forge button
  tap_d 250 680
  sleep 2
  tap_d 1020 184
  sleep 1
  tap_d 1020 334
  sleep 1
  shot 09b1-gear 0
  tap_d 1102 124
  sleep 1
  # activity hub: open, claim the idle reward, close
  tap_d 1180 471
  sleep 2
  shot 09f-activity 0
  tap_d 640 509
  sleep 1
  dump_log
  tap_d 1102 124
  sleep 1
  # gate menu overlay: GATES opens it, the 7th gate is locked on a fresh save, X closes it
  tap_d 1180 568
  sleep 2
  tap_d 360 558
  sleep 1
  dump_log
  tap_d 1102 124
  sleep 1
  dump_log
  shot 09d-hub-clean 0
  # settings: switch to Arabic, screenshot, switch back
  tap_d 1186 680
  sleep 2
  tap_d 290 474
  sleep 2
  shot 09e-arabic 0
  tap_d 290 474
  sleep 1
  tap_d 1102 124
  sleep 1
  # start the daily challenge from the gate menu: GATES -> CHALLENGES -> START
  tap_d 1180 568
  sleep 2
  tap_d 719 551
  sleep 2
  tap_d 987 223
  for i in $(seq 1 15); do
    sleep 1
    dump_log
    if mark "GATES] CHALLENGE daily"; then break; fi
  done
  sleep 1
  shot 10-challenge 0
fi

dump_log
: > "$OUT/checks.txt"
check() {
  if mark "$2"; then echo "$1: YES" >> "$OUT/checks.txt"; else echo "$1: NO" >> "$OUT/checks.txt"; fi
}
check boot "GATES] BOOT"
check version "BOOT v"
check audio "GATES] AUDIO ok"
check menu "GATES] MENU"
check gate_start "GATES] GATE_START"
check moved "GATES] MOVE"
check attacked "GATES] ATTACK"
check dodged "GATES] DODGE"
check killed "GATES] KILL"
check wave2 "GATES] WAVE 2"
check boss "GATES] BOSS"
check boss_down "GATES] BOSS_DOWN"
check arise_prompt "GATES] ARISE_SHOWN"
check arise_done "GATES] ARISE_DONE"
check shadow_ready "GATES] SHADOW_READY"
check gate_exit_ready "GATES] GATE_EXIT_READY"
check portal_near "GATES] GATE_PORTAL_NEAR"
check gate_exit "GATES] GATE_EXIT"
check gate_clear "GATES] GATE_CLEAR"
check level_up "GATES] LEVELUP"
check loot "GATES] LOOT"
check skill_used "GATES] SKILL"
check command "GATES] COMMAND"
check paused "GATES] PAUSE"
check resumed "GATES] RESUME"
check temp_ready "GATES] TEMP_READY"
check temp_arise "GATES] TEMP_ARISE"
check menu_again_marker "GATES] MENU"
check rankup "GATES] RANKUP"
check combo "GATES] COMBO"
check panel_settings "GATES] PANEL settings"
check panel_codex "GATES] PANEL codex"
check panel_options "GATES] PANEL options"
check tutorial "GATES] TUTORIAL"
check boss_intro "GATES] BOSS_INTRO"
check ult "GATES] ULT "
check panel_gear "GATES] PANEL gear"
check forge "GATES] FORGE"
check gate_locked "GATES] GATE_LOCKED 6"
check lang_ar "GATES] LANG ar"
check lang_en "GATES] LANG en"
check challenge "GATES] CHALLENGE daily"
check login_streak "GATES] LOGIN_STREAK"
check elite "GATES] ELITE"
check elite_kill "GATES] ELITE_KILL"
check assassin "GATES] ASSASSIN"
check wraith "GATES] WRAITH"
check hub_walk "GATES] HUB_WALK"
check gates_menu "GATES] GATES_MENU"
check gates_close "GATES] GATES_CLOSE"
check cam_look "GATES] CAM_LOOK"
check hub_rotate "GATES] HUB_ROTATE"
check npc_talk "GATES] NPC_TALK"
check activity_claim "GATES] ACTIVITY_CLAIM"

# extra: dodge exercise (pure tap at 928,640) and a couple of shots
if ! mark "GATES] GATE_CLEAR"; then
  echo "note: gate not cleared, see logcat" >> "$OUT/checks.txt"
fi

if [ -s "$OUT/01-menu.png" ]; then echo "shot_menu: YES" >> "$OUT/checks.txt"; else echo "shot_menu: NO" >> "$OUT/checks.txt"; fi
if [ -s "$OUT/02-gate.png" ]; then echo "shot_gate: YES" >> "$OUT/checks.txt"; else echo "shot_gate: NO" >> "$OUT/checks.txt"; fi
if [ -s "$OUT/08-clear.png" ]; then echo "shot_clear: YES" >> "$OUT/checks.txt"; else echo "shot_clear: NO" >> "$OUT/checks.txt"; fi

if grep -qE "FATAL EXCEPTION|Fatal signal 11|Process com\.ace\.gates.*has died" "$OUT/logcat.txt"; then
  echo "crash: YES" >> "$OUT/checks.txt"
  grep -E "FATAL EXCEPTION|Fatal signal 11|Process com\.ace\.gates.*has died" -A 25 "$OUT/logcat.txt" > "$OUT/crash.txt" || true
else
  echo "crash: NO" >> "$OUT/checks.txt"
  : > "$OUT/crash.txt"
fi

PID=$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r')
if [ -n "$PID" ]; then echo "alive_end: YES" >> "$OUT/checks.txt"; else echo "alive_end: NO" >> "$OUT/checks.txt"; fi
echo "pid: $PID" >> "$OUT/screen.txt"

echo "--- checks ---"
cat "$OUT/checks.txt"
ls -la "$OUT"
exit 0
