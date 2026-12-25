extends RefCounted

# 3.7: shared procedural animation helpers. The Player's combat rig, the story
# stage cast and every story reaction read from these same functions, so the
# stage moves like the combat does: real walk cycles, lunges, strike arcs,
# jump-backs, falls, kneels, talk gestures and idle breathing.

static func ease_out(t: float) -> float:
	var c: float = clamp(t, 0.0, 1.0)
	return 1.0 - (1.0 - c) * (1.0 - c)

static func ease_in(t: float) -> float:
	var c: float = clamp(t, 0.0, 1.0)
	return c * c * c

static func smooth(t: float) -> float:
	var c: float = clamp(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)

static func ease_back(t: float) -> float:
	var c: float = clamp(t, 0.0, 1.0)
	var s: float = 1.70158
	return c * c * ((s + 1.0) * c - s)

static func _parts(md: Dictionary) -> Dictionary:
	if md == null or not md.has("hips"):
		return {}
	var hips: Node3D = md["hips"]
	if hips == null or not is_instance_valid(hips):
		return {}
	var out: Dictionary = {"hips": hips}
	for k in ["arm_r", "arm_l", "leg_l", "leg_r", "head"]:
		if md.has(k) and md[k] != null and is_instance_valid(md[k]):
			out[k] = md[k]
	return out

# Idle breathing + walk/run cycle. run 0 = standing, 1 = sprint.
static func locomotion(md: Dictionary, t: float, run: float, bank: float = 0.0) -> void:
	var parts: Dictionary = _parts(md)
	if parts.is_empty():
		return
	var hips: Node3D = parts["hips"]
	var arm_r: Node3D = parts.get("arm_r")
	var arm_l: Node3D = parts.get("arm_l")
	var leg_l: Node3D = parts.get("leg_l")
	var leg_r: Node3D = parts.get("leg_r")
	var head: Node3D = parts.get("head")
	var r: float = clamp(run, 0.0, 1.0)
	var stride: float = t * (7.5 + 4.2 * r)
	var sw: float = sin(stride) * 0.74 * r
	if leg_l != null and leg_r != null:
		leg_l.rotation = Vector3(sw, 0.0, 0.0)
		leg_r.rotation = Vector3(-sw, 0.0, 0.0)
	var breathe: float = sin(t * 1.9)
	if arm_l != null:
		var arm_sw: float = cos(stride) * 0.55 * r
		arm_l.rotation = Vector3(arm_sw + breathe * 0.035, 0.0, 0.09 + breathe * 0.02)
	if arm_r != null:
		var arm_sw2: float = cos(stride) * 0.55 * r
		arm_r.rotation = Vector3(-arm_sw2 * 0.7 - 0.28 + breathe * 0.035, 0.0, -0.1 - breathe * 0.02)
	var bob: float = absf(sin(stride)) * 0.075 * r + breathe * 0.014
	var lean: float = -0.15 * r - 0.02 * breathe
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	hips.rotation = Vector3(lean, sin(stride) * 0.07 * r, bank + sin(t * 0.7) * 0.015 * (1.0 - r))
	hips.position = Vector3(0.0, base_y + bob, 0.0)
	if head != null:
		head.rotation = Vector3(0.05 * r - 0.025 * breathe, sin(t * 0.45) * 0.12 * (1.0 - r), -bank * 0.55)

# Combat strike: p 0..1 over the whole swing. style 0 overhead chop, 1 sweep, 2 rising slash.
static func strike(md: Dictionary, p: float, style: int = 0) -> void:
	var parts: Dictionary = _parts(md)
	if parts.is_empty():
		return
	var hips: Node3D = parts["hips"]
	var arm_r: Node3D = parts.get("arm_r")
	var arm_l: Node3D = parts.get("arm_l")
	var leg_l: Node3D = parts.get("leg_l")
	var leg_r: Node3D = parts.get("leg_r")
	var head: Node3D = parts.get("head")
	if arm_r == null:
		return
	var pp: float = clamp(p, 0.0, 1.0)
	var ant: float = 0.0
	var hitp: float = 0.0
	var follow: float = 0.0
	if pp < 0.2:
		ant = ease_out(pp / 0.2)
	elif pp < 0.55:
		hitp = ease_out((pp - 0.2) / 0.35)
	else:
		hitp = 1.0
		follow = smooth((pp - 0.55) / 0.45)
	var hit_arc: float = sin(clamp(hitp, 0.0, 1.0) * PI)
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	if style == 1:
		var sweep: float = lerpf(-0.55, 1.25, ant) if pp < 0.2 else lerpf(1.25, -1.5, hitp)
		arm_r.rotation = Vector3(0.3 - 0.95 * hit_arc, sweep * 0.44, -1.15 + 0.35 * hit_arc)
		if arm_l != null:
			arm_l.rotation = Vector3(0.25, 0.0, 0.6 - 0.2 * hit_arc)
		hips.rotation = Vector3(-0.1 * hit_arc + 0.04 * follow, (0.42 * ant - 0.9 * hitp) * (1.0 - 0.45 * follow), 0.0)
		hips.position = Vector3(0.0, base_y + 0.02 * hit_arc - 0.05 * follow, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(0.36 * hitp, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.36 * hitp, 0.0, 0.0)
	elif style == 2:
		var sw2: float = lerpf(0.45, -2.45, ant) if pp < 0.2 else lerpf(-2.45, 1.2, hitp)
		arm_r.rotation = Vector3(sw2, 0.0, -0.35 - 0.3 * hit_arc)
		if arm_l != null:
			arm_l.rotation = Vector3(0.45 - 0.75 * hitp, 0.0, 0.35 + 0.25 * hit_arc)
		hips.rotation = Vector3(-0.22 * hit_arc + 0.1 * hitp * (1.0 - follow), (0.32 * ant - 0.8 * hitp) * (1.0 - 0.5 * follow), 0.0)
		hips.position = Vector3(0.0, base_y + 0.24 * hit_arc * (1.0 - follow * 0.7) - 0.04 * follow, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(0.48 * hit_arc, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(0.48 * hit_arc, 0.0, 0.0)
	else:
		var sw3: float = lerpf(0.35, -2.3, ant) if pp < 0.2 else lerpf(-2.3, 1.3, hitp)
		arm_r.rotation = Vector3(sw3, 0.0, -0.2 - 0.12 * hit_arc)
		if arm_l != null:
			arm_l.rotation = Vector3(0.55 - 0.5 * hitp, 0.0, 0.32)
		hips.rotation = Vector3(-0.24 * ant + 0.32 * hitp * (1.0 - follow * 0.65), -0.16 * ant + 0.2 * hitp, 0.0)
		hips.position = Vector3(0.0, base_y - 0.09 * hitp + 0.06 * ant + 0.03 * follow, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(0.36 * hitp, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.48 * hitp, 0.0, 0.0)
	if head != null:
		head.rotation = Vector3(-0.1 + 0.18 * hitp - 0.05 * follow, 0.0, 0.0)

# Roll (dodge): p 0..1.
static func roll(md: Dictionary, p: float) -> void:
	var parts: Dictionary = _parts(md)
	if parts.is_empty():
		return
	var hips: Node3D = parts["hips"]
	var arm_r: Node3D = parts.get("arm_r")
	var arm_l: Node3D = parts.get("arm_l")
	var leg_l: Node3D = parts.get("leg_l")
	var leg_r: Node3D = parts.get("leg_r")
	var head: Node3D = parts.get("head")
	var dp: float = clamp(p, 0.0, 1.0)
	var tuck: float = sin(dp * PI)
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	hips.rotation = Vector3(-TAU * smooth(dp), 0.0, 0.0)
	hips.position = Vector3(0.0, base_y + 0.24 * tuck, 0.0)
	if leg_l != null:
		leg_l.rotation = Vector3(1.15 * tuck, 0.0, 0.0)
	if leg_r != null:
		leg_r.rotation = Vector3(1.15 * tuck, 0.0, 0.0)
	if arm_l != null:
		arm_l.rotation = Vector3(-0.9 * tuck, 0.0, 0.32 * tuck)
	if arm_r != null:
		arm_r.rotation = Vector3(-1.0 * tuck, 0.0, -0.32 * tuck)
	if head != null:
		head.rotation = Vector3(0.35 * tuck, 0.0, 0.0)

# Talk / point / fold arms / reach / raise / guard. t is the elapsed time of the gesture.
static func gesture(md: Dictionary, kind: String, t: float) -> void:
	var parts: Dictionary = _parts(md)
	if parts.is_empty():
		return
	var hips: Node3D = parts["hips"]
	var arm_r: Node3D = parts.get("arm_r")
	var arm_l: Node3D = parts.get("arm_l")
	var head: Node3D = parts.get("head")
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	var wave: float = sin(t * 5.6)
	var bobg: float = sin(t * 2.8)
	if kind == "point":
		if arm_r != null:
			arm_r.rotation = Vector3(-1.5 + wave * 0.05, 0.0, -0.06)
		if arm_l != null:
			arm_l.rotation = Vector3(0.1, 0.0, 0.16)
		hips.rotation = Vector3(0.06, -0.14, 0.0)
		hips.position = Vector3(0.0, base_y + 0.012 * bobg, 0.0)
		if head != null:
			head.rotation = Vector3(0.02, -0.16 + wave * 0.04, 0.0)
	elif kind == "cross":
		if arm_r != null:
			arm_r.rotation = Vector3(-0.55, 0.0, -1.12)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.55, 0.0, 1.12)
		hips.rotation = Vector3(0.03, 0.0, 0.02)
		hips.position = Vector3(0.0, base_y + 0.01 * bobg, 0.0)
		if head != null:
			head.rotation = Vector3(-0.06, sin(t * 1.3) * 0.1, 0.0)
	elif kind == "reach":
		if arm_r != null:
			arm_r.rotation = Vector3(-1.42 + wave * 0.06, 0.0, -0.28)
		if arm_l != null:
			arm_l.rotation = Vector3(-1.35 - wave * 0.06, 0.0, 0.28)
		hips.rotation = Vector3(0.12, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y - 0.02, 0.0)
		if head != null:
			head.rotation = Vector3(-0.1, 0.0, 0.0)
	elif kind == "raise":
		if arm_r != null:
			arm_r.rotation = Vector3(-2.85 + wave * 0.12, 0.0, -0.22)
		if arm_l != null:
			arm_l.rotation = Vector3(-2.55 - wave * 0.12, 0.0, 0.24)
		hips.rotation = Vector3(-0.16, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y + 0.04 + 0.015 * bobg, 0.0)
		if head != null:
			head.rotation = Vector3(-0.3, 0.0, 0.0)
	elif kind == "guard":
		if arm_r != null:
			arm_r.rotation = Vector3(-1.0, 0.0, -0.55)
		if arm_l != null:
			arm_l.rotation = Vector3(-1.0, 0.0, 0.55)
		hips.rotation = Vector3(0.14, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y - 0.08, 0.0)
		if head != null:
			head.rotation = Vector3(0.06, 0.0, 0.0)
	elif kind == "cheer":
		if arm_r != null:
			arm_r.rotation = Vector3(-2.6 + sin(t * 9.0) * 0.35, 0.0, -0.3)
		if arm_l != null:
			arm_l.rotation = Vector3(0.2, 0.0, 0.3)
		hips.rotation = Vector3(-0.08, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y + absf(sin(t * 6.0)) * 0.06, 0.0)
		if head != null:
			head.rotation = Vector3(-0.12, 0.0, 0.0)
	else:
		# talk: one hand moving with the speech, head nods, weight shifts
		if arm_r != null:
			arm_r.rotation = Vector3(-0.85 + wave * 0.22, 0.0, -0.24 - wave * 0.08)
		if arm_l != null:
			arm_l.rotation = Vector3(0.08, 0.0, 0.14 + sin(t * 4.3) * 0.04)
		hips.rotation = Vector3(0.02, sin(t * 1.9) * 0.05, sin(t * 1.4) * 0.02)
		hips.position = Vector3(0.0, base_y + 0.014 * bobg, 0.0)
		if head != null:
			head.rotation = Vector3(-0.03 + sin(t * 4.2) * 0.06, sin(t * 2.3) * 0.14, 0.0)

# Reactions. p 0..1. fall/kneel end held at p = 1.
static func react(md: Dictionary, kind: String, p: float) -> void:
	var parts: Dictionary = _parts(md)
	if parts.is_empty():
		return
	var hips: Node3D = parts["hips"]
	var arm_r: Node3D = parts.get("arm_r")
	var arm_l: Node3D = parts.get("arm_l")
	var leg_l: Node3D = parts.get("leg_l")
	var leg_r: Node3D = parts.get("leg_r")
	var head: Node3D = parts.get("head")
	var root: Node3D = md.get("root")
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	var pp: float = clamp(p, 0.0, 1.0)
	if kind == "jump_back":
		var arc: float = sin(pp * PI)
		hips.rotation = Vector3(-0.42 * arc, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y + 0.16 * arc, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(-0.55 * arc, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(0.3 * arc, 0.0, 0.0)
		if arm_r != null:
			arm_r.rotation = Vector3(-1.1 * arc, 0.0, -0.5 * arc)
		if arm_l != null:
			arm_l.rotation = Vector3(-1.1 * arc, 0.0, 0.5 * arc)
		if head != null:
			head.rotation = Vector3(-0.2 * arc, 0.0, 0.0)
	elif kind == "recoil":
		var arc2: float = sin(pp * PI)
		hips.rotation = Vector3(-0.34 * arc2, 0.14 * arc2, 0.0)
		hips.position = Vector3(0.0, base_y - 0.03 * arc2, 0.0)
		if arm_r != null:
			arm_r.rotation = Vector3(-0.75 * arc2, 0.0, -0.35)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.55 * arc2, 0.0, 0.4)
		if head != null:
			head.rotation = Vector3(-0.24 * arc2, 0.16 * arc2, 0.0)
	elif kind == "shock":
		var arc3: float = sin(pp * PI)
		hips.rotation = Vector3(-0.16 * arc3, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y + 0.08 * arc3, 0.0)
		if arm_r != null:
			arm_r.rotation = Vector3(-0.5, 0.0, -0.85 - 0.3 * arc3)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.5, 0.0, 0.85 + 0.3 * arc3)
		if head != null:
			head.rotation = Vector3(-0.18 * arc3, 0.0, 0.0)
	elif kind == "fall":
		var t1: float = smooth(pp)
		if root != null and is_instance_valid(root):
			root.rotation.x = -1.42 * t1
			root.position.y = 0.06 * t1
		hips.rotation = Vector3(-0.15 * t1, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y - 0.25 * t1, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(0.35 * t1, 0.0, 0.16 * t1)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.2 * t1, 0.0, -0.18 * t1)
		if arm_r != null:
			arm_r.rotation = Vector3(-0.9 * t1, 0.0, -0.7 * t1)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.7 * t1, 0.0, 0.7 * t1)
		if head != null:
			head.rotation = Vector3(-0.3 * t1, 0.0, 0.0)
	elif kind == "kneel" or kind == "rise":
		var t2: float = smooth(pp)
		if kind == "rise":
			t2 = 1.0 - t2
		hips.position = Vector3(0.0, base_y - 0.42 * t2, 0.0)
		hips.rotation = Vector3(-0.12 * t2, 0.0, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(-1.3 * t2, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(0.4 * t2, 0.0, 0.0)
		if arm_r != null:
			arm_r.rotation = Vector3(0.2 * t2 - 0.1, 0.0, -0.15)
		if arm_l != null:
			arm_l.rotation = Vector3(0.2 * t2, 0.0, 0.15)
		if head != null:
			head.rotation = Vector3(0.4 * t2, 0.0, 0.0)
	else:
		locomotion(md, pp * 2.0, 0.0)
