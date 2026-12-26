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
	for k in ["arm_r", "arm_l", "leg_l", "leg_r", "head",
			"fore_l", "fore_r", "shin_l", "shin_r"]:
		if md.has(k) and md[k] != null and is_instance_valid(md[k]):
			out[k] = md[k]
	return out

# Idle breathing + walk/run cycle. run 0 = standing, 1 = sprint.
static func locomotion(md: Dictionary, t: float, run: float, bank: float = 0.0, phase: float = -1.0) -> void:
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
	var stride: float = phase if phase >= 0.0 else t * (7.5 + 4.2 * r)
	var sw: float = sin(stride) * 0.74 * r
	# 3.9: knee lift on the forward half of each step
	var lift_l: float = maxf(0.0, sin(stride)) * 0.34 * r
	var lift_r: float = maxf(0.0, -sin(stride)) * 0.34 * r
	if leg_l != null and leg_r != null:
		leg_l.rotation = Vector3(sw + lift_l, 0.0, 0.0)
		leg_r.rotation = Vector3(-sw + lift_r, 0.0, 0.0)
	# 4.1: the knee folds on the leg that is swinging through, so the foot
	# lifts instead of dragging along the floor.
	var shin_l: Node3D = parts.get("shin_l")
	var shin_r: Node3D = parts.get("shin_r")
	if shin_l != null:
		shin_l.rotation = Vector3(-maxf(0.0, -sin(stride)) * 1.05 * r, 0.0, 0.0)
	if shin_r != null:
		shin_r.rotation = Vector3(-maxf(0.0, sin(stride)) * 1.05 * r, 0.0, 0.0)
	var breathe: float = sin(t * 1.9)
	# 3.9: torso counter-twist swings the arms opposite the legs
	var twist: float = sin(stride) * 0.16 * r
	if arm_l != null:
		var arm_sw: float = cos(stride) * 0.62 * r
		arm_l.rotation = Vector3(arm_sw + breathe * 0.035, 0.0, 0.09 + breathe * 0.02 + twist * 0.25)
	if arm_r != null:
		var arm_sw2: float = cos(stride) * 0.62 * r
		arm_r.rotation = Vector3(-arm_sw2 * 0.75 - 0.28 + breathe * 0.035, 0.0, -0.1 - breathe * 0.02 - twist * 0.25)
	# 3.9: two-beat bob with a soft secondary bounce
	var bob: float = absf(sin(stride)) * 0.075 * r + absf(sin(stride * 2.0 + 0.5)) * 0.022 * r + breathe * 0.014
	var lean: float = -0.15 * r - 0.02 * breathe
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	hips.rotation = Vector3(lean, twist * 0.55, bank + sin(t * 0.7) * 0.015 * (1.0 - r))
	hips.position = Vector3(0.0, base_y + bob, 0.0)
	if head != null:
		head.rotation = Vector3(0.05 * r - 0.025 * breathe, sin(t * 0.45) * 0.12 * (1.0 - r) - twist * 0.4, -bank * 0.55)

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
	# 4.1: the elbow leads the hand through the swing instead of a rigid arm
	var fore_r: Node3D = parts.get("fore_r")
	if fore_r != null:
		fore_r.rotation = Vector3(-0.35 - 0.55 * ant + 0.75 * hitp - 0.25 * follow, 0.0, 0.0)
	var fore_l: Node3D = parts.get("fore_l")
	if fore_l != null:
		fore_l.rotation = Vector3(-0.30 + 0.20 * hitp, 0.0, 0.0)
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


# 3.9: spin finisher - full body whirl with the blade flung wide, then a planted heavy chop.
static func finisher(md: Dictionary, p: float) -> void:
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
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	var pp: float = clamp(p, 0.0, 1.0)
	if pp < 0.62:
		# spin phase: two fast turns, body dips, blade held wide
		var sp: float = smooth(pp / 0.62)
		var spin: float = TAU * 2.0 * sp
		var dip: float = sin(sp * PI)
		hips.rotation = Vector3(0.18 * dip, spin, 0.0)
		hips.position = Vector3(0.0, base_y + 0.05 * dip, 0.0)
		arm_r.rotation = Vector3(0.1, 0.0, -1.45 - 0.25 * dip)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.35, 0.0, 0.85 + 0.35 * dip)
		if leg_l != null:
			leg_l.rotation = Vector3(0.42 * dip, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.42 * dip, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.12 * dip, -0.35 * dip, 0.0)
	else:
		# plant phase: drop into a low chop
		var cp: float = smooth((pp - 0.62) / 0.38)
		var hit: float = sin(cp * PI)
		hips.rotation = Vector3(0.34 * hit, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y - 0.14 * hit, 0.0)
		arm_r.rotation = Vector3(lerpf(-2.5, 1.25, cp), 0.0, -0.2)
		if arm_l != null:
			arm_l.rotation = Vector3(lerpf(-1.6, 0.95, cp), 0.0, 0.35)
		if leg_l != null:
			leg_l.rotation = Vector3(0.55 * hit, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.55 * hit, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(lerpf(-0.3, 0.28, cp), 0.0, 0.0)

# 3.9: a signature cast pose per skill. style: ruler, stealth, dash, bloodlust, rush, domain, command, frost, arise.
static func cast_skill(md: Dictionary, style: String, p: float) -> void:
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
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	var pp: float = clamp(p, 0.0, 1.0)
	var coil: float = ease_out(clamp(pp / 0.55, 0.0, 1.0))
	var rel: float = ease_out(clamp((pp - 0.55) / 0.45, 0.0, 1.0))
	hips.position = Vector3(0.0, base_y - 0.06 * coil + 0.04 * rel, 0.0)
	if style == "ruler":
		# off-hand thrusts out to pull enemies in, sword hand braces
		if arm_l != null:
			arm_l.rotation = Vector3(-0.3 - 1.35 * rel, 0.0, 0.4 - 0.25 * rel)
		arm_r.rotation = Vector3(0.55 * coil - 0.9 * rel, 0.35 * coil, -0.75 * coil - 0.15)
		hips.rotation = Vector3(0.1 * coil - 0.2 * rel, 0.3 * coil - 0.55 * rel, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(0.25 * rel, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.3 * coil, 0.0, 0.0)
	elif style == "stealth":
		# crouch low, arms folded in, then slip forward
		hips.position = Vector3(0.0, base_y - 0.34 * coil * (1.0 - 0.4 * rel), 0.0)
		hips.rotation = Vector3(0.24 * coil, 0.4 * coil - 0.75 * rel, 0.0)
		arm_r.rotation = Vector3(-0.2 - 0.5 * coil, 0.0, -0.95 * coil + 0.4 * rel)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.2 - 0.5 * coil, 0.0, 0.95 * coil - 0.4 * rel)
		if leg_l != null:
			leg_l.rotation = Vector3(0.7 * coil, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(0.7 * coil, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(0.28 * coil - 0.1 * rel, -0.25 * rel, 0.0)
	elif style == "dash":
		# deep sprinter coil, blade swept back, then launch lean
		hips.rotation = Vector3(0.32 * coil - 0.55 * rel, 0.25 * coil - 0.4 * rel, 0.0)
		arm_r.rotation = Vector3(0.95 * coil - 1.3 * rel, 0.2 * coil, -0.7 * coil + 0.35 * rel)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.9 * coil + 0.6 * rel, 0.0, 0.55 * coil)
		if leg_l != null:
			leg_l.rotation = Vector3(-0.5 * coil + 0.9 * rel, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(0.85 * coil - 0.7 * rel, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.2 * coil - 0.15 * rel, 0.0, 0.0)
	elif style == "bloodlust":
		# chest out, arms flung wide, then a roar forward
		hips.rotation = Vector3(-0.24 * rel + 0.1 * coil, 0.0, 0.0)
		arm_r.rotation = Vector3(-0.4 - 0.9 * coil - 0.5 * rel, 0.0, -0.8 - 0.45 * coil - 0.25 * rel)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.4 - 0.9 * coil - 0.5 * rel, 0.0, 0.8 + 0.45 * coil + 0.25 * rel)
		if leg_l != null:
			leg_l.rotation = Vector3(0.3 * coil, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.3 * coil, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.35 * rel, 0.0, 0.0)
	elif style == "rush":
		# fan of daggers: both hands drawn to the hip then flung forward
		hips.rotation = Vector3(0.14 * coil - 0.3 * rel, -0.4 * coil + 0.5 * rel, 0.0)
		arm_r.rotation = Vector3(0.9 * coil - 2.2 * rel, 0.3 * coil, -0.6 * coil + 0.4 * rel)
		if arm_l != null:
			arm_l.rotation = Vector3(0.85 * coil - 2.0 * rel, -0.2 * coil, 0.55 * coil - 0.35 * rel)
		if leg_l != null:
			leg_l.rotation = Vector3(0.3 * rel, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.3 * coil, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.05 + 0.12 * rel, 0.25 * coil - 0.25 * rel, 0.0)
	elif style == "domain":
		# both arms lifted to the sky, then dropped to plant the field
		arm_r.rotation = Vector3(-0.6 - 2.1 * coil + 2.4 * rel, 0.0, -0.3 - 0.3 * coil + 0.2 * rel)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.5 - 1.9 * coil + 2.1 * rel, 0.0, 0.3 + 0.3 * coil - 0.2 * rel)
		hips.rotation = Vector3(-0.28 * coil + 0.45 * rel, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y + 0.05 * coil - 0.12 * rel, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(0.35 * coil + 0.25 * rel, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.35 * coil - 0.25 * rel, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.4 * coil + 0.45 * rel, 0.0, 0.0)
	elif style == "command":
		# sword arm points the order straight ahead, off-hand at the hip
		hips.rotation = Vector3(0.08 * coil - 0.16 * rel, 0.35 * coil - 0.5 * rel, 0.0)
		arm_r.rotation = Vector3(0.4 * coil - 1.35 * rel, 0.2 * coil, -0.5 * coil + 0.25 * rel)
		if arm_l != null:
			arm_l.rotation = Vector3(0.25, 0.0, 0.65)
		if leg_l != null:
			leg_l.rotation = Vector3(0.22 * rel, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.22 * coil, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.05, 0.3 * coil - 0.3 * rel, 0.0)
	elif style == "frost":
		# both palms pushed forward, then thrown wide as the cold bursts out
		arm_r.rotation = Vector3(-0.55 - 0.85 * coil + 0.6 * rel, 0.0, -0.45 - 0.4 * coil - 0.4 * rel)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.55 - 0.85 * coil + 0.6 * rel, 0.0, 0.45 + 0.4 * coil + 0.4 * rel)
		hips.rotation = Vector3(0.2 * coil - 0.3 * rel, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y - 0.08 * coil + 0.06 * rel, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(0.35 * rel, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.35 * rel, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.1 - 0.1 * rel, 0.0, 0.0)
	elif style == "arise":
		# one hand rising high to draw the shadow up out of the ground
		var rise: float = ease_out(pp)
		arm_r.rotation = Vector3(-0.4 - 2.5 * rise, 0.0, -0.25 - 0.2 * rise)
		if arm_l != null:
			arm_l.rotation = Vector3(-0.2 - 0.7 * rise, 0.0, 0.45 + 0.3 * rise)
		hips.rotation = Vector3(-0.3 * rise, 0.0, 0.0)
		hips.position = Vector3(0.0, base_y + 0.07 * rise, 0.0)
		if leg_l != null:
			leg_l.rotation = Vector3(0.25 * rise, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.25 * rise, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.42 * rise, 0.0, 0.0)
	else:
		# generic: coil the blade back, then punch it forward
		hips.rotation = Vector3(0.14 * coil - 0.36 * rel, 0.32 * coil - 0.7 * rel, 0.0)
		arm_r.rotation = Vector3(0.55 * coil - 2.2 * rel, 0.4 * coil - 0.6 * rel, -0.75 * coil + 0.55 * rel)
		if arm_l != null:
			arm_l.rotation = Vector3(-1.25 * coil + 1.75 * rel, 0.0, 0.55 * coil - 0.3 * rel)
		if leg_l != null:
			leg_l.rotation = Vector3(0.22 * coil + 0.2 * rel, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.3 * coil - 0.14 * rel, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.12 * coil + 0.16 * rel, -0.25 * coil + 0.25 * rel, 0.0)

# 3.9: hit flinch - snap the torso back, throw the guard up, settle.
static func flinch(md: Dictionary, p: float) -> void:
	var parts: Dictionary = _parts(md)
	if parts.is_empty():
		return
	var hips: Node3D = parts["hips"]
	var arm_r: Node3D = parts.get("arm_r")
	var arm_l: Node3D = parts.get("arm_l")
	var leg_l: Node3D = parts.get("leg_l")
	var leg_r: Node3D = parts.get("leg_r")
	var head: Node3D = parts.get("head")
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	var pp: float = clamp(p, 0.0, 1.0)
	var hit: float = sin(pp * PI)
	hips.rotation = Vector3(-0.3 * hit, 0.16 * hit, 0.0)
	hips.position = Vector3(0.0, base_y - 0.05 * hit, 0.0)
	if arm_r != null:
		arm_r.rotation = Vector3(-1.35 * hit, 0.0, -0.35 - 0.3 * hit)
	if arm_l != null:
		arm_l.rotation = Vector3(-1.1 * hit, 0.0, 0.35 + 0.3 * hit)
	if leg_l != null:
		leg_l.rotation = Vector3(0.3 * hit, 0.0, 0.0)
	if leg_r != null:
		leg_r.rotation = Vector3(-0.22 * hit, 0.0, 0.0)
	if head != null:
		head.rotation = Vector3(-0.3 * hit, 0.14 * hit, 0.0)

# 4.0: weapon-class swing arcs (stab / cleave / twin / reap / thrust)
static func weapon_swing(md: Dictionary, p: float, style: int, cls: String) -> void:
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
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	var pp: float = clamp(p, 0.0, 1.0)
	var wind: float = clamp(pp / 0.28, 0.0, 1.0)
	var hit: float = clamp((pp - 0.28) / 0.34, 0.0, 1.0)
	var rec: float = clamp((pp - 0.62) / 0.38, 0.0, 1.0)
	var swing: float = sin(hit * PI)
	if cls == "spear":
		hips.rotation = Vector3(0.1 * wind - 0.32 * swing, (0.34 if style % 2 == 0 else -0.34) * wind * (1.0 - rec), 0.0)
		hips.position = Vector3(0.0, base_y - 0.06 * wind + 0.05 * swing, 0.0)
		arm_r.rotation = Vector3(lerpf(-0.9, -1.45, wind) + 1.3 * swing, 0.0, -0.25)
		arm_l.rotation = Vector3(lerpf(-0.6, -1.2, wind) + 1.1 * swing, 0.0, 0.4)
		if leg_l != null:
			leg_l.rotation = Vector3(0.42 * wind - 0.18 * swing, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.4 * wind + 0.12 * swing, 0.0, 0.0)
	elif cls == "scythe":
		var side2: float = 1.0 if style % 2 == 0 else -1.0
		hips.rotation = Vector3(0.16 * wind - 0.2 * swing, side2 * (0.7 * wind - 1.5 * hit + 0.5 * rec), 0.0)
		hips.position = Vector3(0.0, base_y - 0.05 * wind + 0.03 * swing, 0.0)
		arm_r.rotation = Vector3(lerpf(0.2, -2.2, wind) + 2.6 * hit, 0.0, -0.5 - 0.3 * wind)
		arm_l.rotation = Vector3(lerpf(0.2, -1.0, wind) + 1.2 * hit, 0.0, 0.45)
		if leg_l != null:
			leg_l.rotation = Vector3(0.3 * swing, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.3 * swing, 0.0, 0.0)
	elif cls == "dual":
		# 4.0 Part 2: true dual-wield - one blade in each hand, alternating lead with a follow-up slash
		var lead_r: bool = (style % 2) == 0
		var sw_a: float = sin(clamp(pp / 0.62, 0.0, 1.0) * PI)
		var sw_b: float = sin(clamp((pp - 0.2) / 0.66, 0.0, 1.0) * PI)
		var a_r: float = sw_a if lead_r else sw_b
		var a_l: float = sw_b if lead_r else sw_a
		hips.rotation = Vector3(0.12 * wind - 0.14 * a_r, (0.5 if lead_r else -0.5) * (a_r - a_l * 0.75), 0.0)
		hips.position = Vector3(0.0, base_y - 0.04 * wind + 0.025 * (a_r + a_l), 0.0)
		arm_r.rotation = Vector3(lerpf(0.2, -1.6, wind) + 2.7 * a_r, 0.0, -0.42 - 0.15 * a_r)
		arm_l.rotation = Vector3(lerpf(0.2, -1.6, wind) + 2.7 * a_l, 0.0, 0.42 + 0.15 * a_l)
		if leg_l != null:
			leg_l.rotation = Vector3(0.22 * swing, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.22 * swing, 0.0, 0.0)
	elif cls == "longsword":
		var side3: float = 1.0 if style % 2 == 0 else -1.0
		hips.rotation = Vector3(0.14 * wind - 0.3 * hit, side3 * (0.3 * wind - 0.9 * hit), 0.0)
		hips.position = Vector3(0.0, base_y - 0.07 * wind, 0.0)
		arm_r.rotation = Vector3(lerpf(0.1, -2.5, wind) + 2.9 * hit, 0.0, -0.3)
		arm_l.rotation = Vector3(lerpf(0.1, -1.6, wind) + 1.9 * hit, 0.0, 0.35)
		if leg_l != null:
			leg_l.rotation = Vector3(0.36 * swing, 0.0, 0.0)
		if leg_r != null:
			leg_r.rotation = Vector3(-0.3 * swing, 0.0, 0.0)
	else:
		strike(md, p, style)
		return
	if head != null:
		head.rotation = Vector3(0.1 * swing, 0.0, 0.0)

# 4.0: shadows raising arms to channel a spell or loose an arrow
static func shadow_cast(md: Dictionary, p: float, cls: String) -> void:
	var parts: Dictionary = _parts(md)
	if parts.is_empty():
		return
	var hips: Node3D = parts["hips"]
	var arm_r: Node3D = parts.get("arm_r")
	var arm_l: Node3D = parts.get("arm_l")
	if arm_r == null:
		return
	if not hips.has_meta("base_y"):
		hips.set_meta("base_y", hips.position.y)
	var base_y: float = float(hips.get_meta("base_y"))
	var pp: float = clamp(p, 0.0, 1.0)
	var lift: float = sin(pp * PI)
	hips.rotation = Vector3(-0.12 * lift, 0.0, 0.0)
	hips.position = Vector3(0.0, base_y + 0.04 * lift, 0.0)
	if cls == "mage":
		arm_r.rotation = Vector3(-1.9 * lift - 0.3, 0.0, -0.5 * lift - 0.2)
		arm_l.rotation = Vector3(-1.9 * lift - 0.3, 0.0, 0.5 * lift + 0.2)
	else:
		arm_r.rotation = Vector3(-1.5 * lift, 0.0, -0.45 * lift)
		arm_l.rotation = Vector3(0.4 * lift - 0.2, 0.0, 0.3)
	var head: Node3D = parts.get("head")
	if head != null:
		head.rotation = Vector3(-0.2 * lift, 0.0, 0.0)
