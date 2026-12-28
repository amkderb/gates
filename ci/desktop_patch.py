#!/usr/bin/env python3
"""Gates desktop patch: make the mouse act as a finger in scripts/UI.gd.
Left click -> touch tap, left-button drag -> touch drag. Keyboard was already wired in code
(WASD/arrows move, Space/J attack, Shift/K dodge, 1-9 skills + ult, R swap, Q/E counter,
G squad, H support, F shadow step, comma/period camera, Esc/P pause).
Idempotent: does nothing when the marker is already in the file."""
import sys

path = sys.argv[1] if len(sys.argv) > 1 else "scripts/UI.gd"
src = open(path, encoding="utf-8").read()
MARK = "DESKTOP_MOUSE_TO_TOUCH"
if MARK in src:
    print("patch already applied")
    sys.exit(0)

anchor = "func _input(event: InputEvent) -> void:\n\tif main == null:\n\t\treturn\n"
if anchor not in src:
    print("anchor not found in " + path)
    sys.exit(1)

block = anchor + (
    "\t# DESKTOP_MOUSE_TO_TOUCH: on desktop the mouse acts as a finger (left click = tap, left drag = touch drag)\n"
    "\tif event is InputEventMouseButton:\n"
    "\t\tvar mbtn_d: InputEventMouseButton = event\n"
    "\t\tif mbtn_d.button_index == MOUSE_BUTTON_LEFT:\n"
    "\t\t\tvar mtouch_d: InputEventScreenTouch = InputEventScreenTouch.new()\n"
    "\t\t\tmtouch_d.index = -2\n"
    "\t\t\tmtouch_d.position = mbtn_d.position\n"
    "\t\t\tmtouch_d.pressed = mbtn_d.pressed\n"
    "\t\t\tevent = mtouch_d\n"
    "\telif event is InputEventMouseMotion:\n"
    "\t\tvar mmot_d: InputEventMouseMotion = event\n"
    "\t\tif (mmot_d.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:\n"
    "\t\t\tvar mdrag_d: InputEventScreenDrag = InputEventScreenDrag.new()\n"
    "\t\t\tmdrag_d.index = -2\n"
    "\t\t\tmdrag_d.position = mmot_d.position\n"
    "\t\t\tevent = mdrag_d\n"
)
src = src.replace(anchor, block, 1)
open(path, "w", encoding="utf-8").write(src)
print("patched " + path)
