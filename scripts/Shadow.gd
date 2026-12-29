extends Node3D

const Models = preload("res://scripts/Models.gd")
const Fx = preload("res://scripts/Fx.gd")
const Combat = preload("res://scripts/Combat.gd")
const Anim = preload("res://scripts/Anim.gd")

var main = null
var model: Dictionary = {}
var hp: float = 80.0
var max_hp: float = 80.0
var atk: float = 15.0
var speed: float = 5.4
var alive: bool = true
var vel: Vector3 = Vector3.ZERO
var knock: Vector3 = Vector3.ZERO
var attack_cd: float = 0.0
var attack_anim: float = 0.0
var attack_fx_done: bool = true
var hit_flash: float = 0.0
var anim_t: float = 0.0
var rise_t: float = 0.9
var rising: bool = true
var tier: int = 1
var name_str: String = "Shadow Soldier"
var sid: int = 0
var target = null
var idle_t: float = 0.0
var is_temp: bool = false
var kind: String = "shadow"
var hips_base: Vector3 = Vector3(0, 0.92, 0)
var can_lean: bool = true
var can_legs: bool = true
var mark_node: MeshInstance3D = null
var command_t: float = 0.0
var atk_mult: float = 1.0
var glow_t: float = 0.0
var leap_t: float = 0.0
var leap_cd: float = 0.0
var leap_from: Vector3 = Vector3.ZERO
var leap_to: Vector3 = Vector3.ZERO
var leap_target = null
var bank: float = 0.0
var evo: int = 0
var aura_t: float = 1.0
# 3.3: squad slot around the hunter, follow marker
var slot_idx: int = 0
var follow_marked: bool = false
# 4.0: shadow archetype AI (knight / assassin / ranger / mage)
var sclass: String = "knight"
var cast_anim: float = 0.0
var shield_hp: float = 0.0
var shield_max: float = 0.0
# 4.0 Part 2: promotion rank (0 Common .. 4 General) and extraction quality (0..3)
var promo: int = 0
var qual: int = 0
# 5.1: shadow grade (0 Normal, 1 Elite, 2 Knight) - scales ATK and HP
var grade: int = 0
# 6.1: summoned out of the hunter's shadow pool and dismissed back into it - rise 0.45 s
# scaling 0.2 -> 1.0 from 0.4 m below ground; dismiss kneels on the 5.3 knee pose 0.40 s,
# then sinks 0.50 s scaling 1.0 -> 0.15 down to 0.5 m below ground
var dismissing: bool = false
var dismiss_t: float = 0.0
var dismiss_base: Vector3 = Vector3.ONE
var pool_rising: bool = false
var pool_rise_t: float = 0.0
var pool_rise_base: Vector3 = Vector3.ONE
var blob_mesh = null
const KNEEL_HIP_DROP: float = 0.33
const KNEEL_HIP_TILT: float = -0.22
const KNEEL_LEG_L: float = 0.32
const KNEEL_SHIN_L: float = 1.47
const KNEEL_LEG_R: float = -1.28
const KNEEL_SHIN_R: float = 1.60
const DISMISS_KNEEL_TIME: float = 0.40
const DISMISS_SINK_TIME: float = 0.50
const DISMISS_SINK_DEPTH: float = 0.5
const DISMISS_SINK_SCALE: float = 0.15
const POOL_RISE_DEPTH: float = 0.4
const POOL_RISE_SCALE: float = 0.2
const POOL_RISE_TIME: float = 0.45
# 6.4: summoned shadows stand at their own true size again - 6.3's hunter-height normalisation
# is gone (tier / evolution / variant scale and the dead enemy's record scale stand as in 6.2).
# Their own blob stays hidden while out - the hunter's pool is the one shadow for the squad.
# vis_height / vis_foot_r are measured from the built body meshes in measure_size(), so the
# hunter's pool circle can grow to fit the real shadows instead of shrinking them to fit it.
var vis_height: float = 1.85
var vis_foot_r: float = 0.52
var pool_rise_depth: float = POOL_RISE_DEPTH
var dismiss_sink_depth: float = DISMISS_SINK_DEPTH

func setup(main_ref, tier_v: int, atk_v: float, nm: String, kind_str: String = "shadow", variant_v: int = 0, evo_v: int = 0, sclass_v: String = "knight", promo_v: int = 0, qual_v: int = 0, grade_v: int = 0) -> void:
	main = main_ref
	tier = tier_v
	atk = atk_v
	name_str = nm
	kind = kind_str
	evo = evo_v
	sclass = sclass_v
	promo = clampi(promo_v, 0, 4)
	qual = clampi(qual_v, 0, 3)
	grade = clampi(grade_v, 0, 2)
	if promo > 0:
		atk *= float(Combat.SHADOW_PROMO_ATK[promo])
	if grade > 0:
		atk *= float(Combat.SHADOW_GRADE_MULT[grade])
	if main != null and main.has_method("shadow_atk_bonus"):
		atk *= float(main.shadow_atk_bonus())
	var gl: Color = Color(0.35, 0.9, 1.0)
	if main != null and main.gate.has("accent"):
		gl = main.gate["accent"]
	# 7.11: class-specific shadow soldiers (knight / assassin / ranger / mage) and blood-red Igris
	var is_igris: bool = kind == "igris" or nm == "Igris"
	if is_igris:
		gl = Color(1.0, 0.28, 0.2)
		model = Models.build_shadow_class(gl, "knight", variant_v, tier_v, true, evo)
	elif kind == "ranged":
		model = Models.build_shadow_class(gl, "ranger", variant_v, tier_v, false, evo)
	elif kind == "melee":
		model = Models.build_shadow_class(gl, "knight", variant_v, tier_v, false, evo)
	else:
		model = Models.build_shadow_class(gl, sclass, variant_v, tier_v, false, evo)
	add_child(model["root"])
	model["root"].position = Vector3(0, -2.4, 0)
	hips_base = (model["hips"] as Node3D).position
	can_lean = model["hips"] != model["leg_l"]
	can_legs = model["leg_l"] != model["hips"]
	max_hp = 55.0 + float(tier) * 25.0
	if is_temp:
		max_hp = 38.0 + float(tier) * 12.0
	if evo > 0:
		max_hp *= 1.0 + 0.35 * float(evo)
	if promo > 0:
		max_hp *= 1.0 + 0.12 * float(promo)
	if grade > 0:
		max_hp *= float(Combat.SHADOW_GRADE_MULT[grade])
	if main != null and main.has_method("shadow_train_hp_bonus"):
		max_hp *= float(main.shadow_train_hp_bonus())
	if main != null and main.has_method("shadow_hp_bonus"):
		max_hp *= float(main.shadow_hp_bonus())
	if main != null and main.has_method("set_bonus_val"):
		max_hp *= 1.0 + float(main.set_bonus_val("shadow_hp"))
	hp = max_hp
	if sclass == "knight":
		shield_max = max_hp * 0.55
		shield_hp = shield_max
	# subtle blue rim: add a small glow orb above to mark it as a shadow
	var gm: StandardMaterial3D = Models.mat(gl, gl, 1.6, 0.3, 0.0, 1.0, true)
	mark_node = Models.add_sphere(self, 0.09, gm, Vector3(0, float(model.get("height", 1.6)) + 0.3, 0))
	mark_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if evo >= 1 and model.has("head") and not is_igris:
		var rootn: Node3D = model["root"]
		var head_n: Node3D = model["head"]
		var m_gold: StandardMaterial3D = Models.mat(Color(1.0, 0.84, 0.45), Color(1.0, 0.84, 0.45), 2.6, 0.3, 0.0, 1.0, true)
		var m_red: StandardMaterial3D = Models.mat(Color(0.85, 0.16, 0.16), Color(1.0, 0.25, 0.2), 2.2, 0.3, 0.2, 1.0, true)
		var m_ant: StandardMaterial3D = Models.mat(Color(0.32, 0.2, 0.1), Color(1.0, 0.7, 0.3), 1.4, 0.35, 0.4)
		var rs: Vector3 = rootn.scale
		if sclass == "knight":
			# Igris knight form: horned helm, crimson plume and a long red cape
			var halo: MeshInstance3D = Models.add_torus(head_n, 0.24, 0.3, m_gold, Vector3(0, 0.38, -0.04))
			halo.rotation_degrees = Vector3(90, 0, 0)
			var horn_l: MeshInstance3D = Models.add_cone(head_n, 0.06, 0.36, m_gold, Vector3(-0.16, 0.4, 0))
			horn_l.rotation_degrees = Vector3(0, 0, 26)
			var horn_r: MeshInstance3D = Models.add_cone(head_n, 0.06, 0.36, m_gold, Vector3(0.16, 0.4, 0))
			horn_r.rotation_degrees = Vector3(0, 0, -26)
			var plume: MeshInstance3D = Models.add_cone(head_n, 0.09, 0.52, m_red, Vector3(0, 0.58, -0.06))
			if evo >= 2:
				# Igris, Blood-Red Commander: taller crest, shoulder spikes, larger frame
				plume.scale = Vector3(1.3, 1.5, 1.3)
				for k2 in [-1.0, 1.0]:
					var spike: MeshInstance3D = Models.add_cone(head_n, 0.07, 0.4, m_red, Vector3(0.3 * float(k2), 0.2, 0))
					spike.rotation_degrees = Vector3(0, 0, 48.0 * float(k2))
				rootn.scale = rs * 1.34
			else:
				rootn.scale = rs * 1.18
		elif sclass == "assassin":
			# Beru ant king form: antennae, golden carapace and wings
			var ant_l: MeshInstance3D = Models.add_cone(head_n, 0.035, 0.4, m_ant, Vector3(-0.1, 0.46, 0.06))
			ant_l.rotation_degrees = Vector3(-18, 0, 22)
			var ant_r: MeshInstance3D = Models.add_cone(head_n, 0.035, 0.4, m_ant, Vector3(0.1, 0.46, 0.06))
			ant_r.rotation_degrees = Vector3(-18, 0, -22)
			var carapace: MeshInstance3D = Models.add_box(head_n, Vector3(0.36, 0.12, 0.3), m_gold, Vector3(0, 0.24, -0.02))
			carapace.rotation_degrees = Vector3(18, 0, 0)
			if evo >= 2:
				var m_wing: StandardMaterial3D = Models.mat(Color(0.3, 0.14, 0.08, 0.72), Color(0.9, 0.55, 0.2), 1.6, 0.4, 0.0, 0.72, true)
				for k3 in [-1.0, 1.0]:
					for w in range(2):
						var wing: MeshInstance3D = Models.add_box(rootn, Vector3(0.62, 0.05, 0.34), m_wing, Vector3(0.42 * float(k3) + 0.2 * float(k3) * float(w), 1.7 + 0.22 * float(w), -0.22))
						wing.rotation_degrees = Vector3(12.0 - 10.0 * float(w), 24.0 * float(k3), -18.0 * float(k3))
				rootn.scale = rs * 1.42
			else:
				rootn.scale = rs * 1.22
		else:
			# ranger / mage: arcane crown and floating rune halo
			var halo2: MeshInstance3D = Models.add_torus(head_n, 0.24, 0.3, m_gold, Vector3(0, 0.38, -0.04))
			halo2.rotation_degrees = Vector3(90, 0, 0)
			if evo >= 2:
				Models.add_cone(head_n, 0.1, 0.42, m_gold, Vector3(0, 0.56, 0))
				var orbit: MeshInstance3D = Models.add_torus(rootn, 0.5, 0.56, m_gold, Vector3(0, 1.25, 0))
				orbit.rotation_degrees = Vector3(14, 0, 10)
				rootn.scale = rs * 1.32
			else:
				rootn.scale = rs * 1.16
		if mark_node != null:
			mark_node.material_override = Models.mat(Color(1.0, 0.84, 0.45), Color(1.0, 0.84, 0.45), 2.8, 0.3, 0.0, 1.0, true)
	# promotion look: Elite emblem, Knight pauldrons, General crown and aura ring
	if promo >= 1 and model.has("hips"):
		var m_pr: StandardMaterial3D = Models.mat(Color(1.0, 0.84, 0.45), Color(1.0, 0.84, 0.45), 2.0, 0.3, 0.0, 1.0, true)
		var hips_n: Node3D = model["hips"]
		Models.add_box(hips_n, Vector3(0.1, 0.1, 0.04), m_pr, Vector3(0, 0.5, 0.19))
	if promo >= 2:
		var m_pr2: StandardMaterial3D = Models.mat(Color(0.95, 0.78, 0.4), Color(0.95, 0.78, 0.4), 1.6, 0.35, 0.6)
		var hips_n2: Node3D = model["hips"]
		for k4 in [-1.0, 1.0]:
			Models.add_sphere(hips_n2, 0.15, m_pr2, Vector3(0.4 * float(k4), 0.56, 0)).scale = Vector3(1.1, 0.7, 1.0)
	if promo >= 4:
		var m_pr3: StandardMaterial3D = Models.mat(Color(1.0, 0.86, 0.42), Color(1.0, 0.86, 0.42), 2.6, 0.25, 0.4, 1.0, true)
		var head_n3: Node3D = model["head"] if model.has("head") else model["hips"]
		for k5 in range(3):
			var ang5: float = -0.55 + 0.55 * float(k5)
			Models.add_cone(head_n3, 0.05, 0.26, m_pr3, Vector3(sin(ang5) * 0.16, 0.42, 0)).rotation_degrees = Vector3(0, 0, -rad_to_deg(ang5) * 1.4)
		var ring2: MeshInstance3D = Models.add_torus(self, 0.62, 0.7, m_pr3, Vector3(0, 0.06, 0))
		ring2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 6.4: own true size kept (no hunter-height normalisation); own blob still hidden
	_grab_blob()
	_show_blob(false)
	measure_size()

# 4.1: adopt a rig that someone else built (the ARISE cinematic's copy of the fallen
# boss rig) as this shadow's body. The copied rig uses the same part names, so every
# pose and animation this script drives works on it. Falls back safely (returns false)
# when the rig is missing parts; the shadow keeps the body setup() built.
func adopt_rig(rig_md: Dictionary) -> bool:
	if rig_md == null or not rig_md.has("root"):
		return false
	var rig_root = rig_md["root"]
	if rig_root == null or not is_instance_valid(rig_root) or not (rig_root is Node3D):
		return false
	for k in ["hips", "leg_l", "leg_r", "arm_l", "arm_r"]:
		if not rig_md.has(k) or rig_md[k] == null or not is_instance_valid(rig_md[k]):
			return false
	var rn: Node3D = rig_root
	rotation.y = rn.global_rotation.y
	var keep_scale: Vector3 = rn.scale
	var par: Node = rn.get_parent()
	if par != null:
		par.remove_child(rn)
	add_child(rn)
	rn.position = Vector3.ZERO
	rn.rotation = Vector3.ZERO
	rn.scale = keep_scale
	var old_root = model.get("root")
	if old_root != null and is_instance_valid(old_root):
		(old_root as Node3D).visible = false
		(old_root as Node3D).queue_free()
	rig_md["root"] = rn
	if not rig_md.has("mats"):
		rig_md["mats"] = []
	model = rig_md
	hips_base = (model["hips"] as Node3D).position
	can_lean = model["hips"] != model["leg_l"]
	can_legs = model["leg_l"] != model["hips"]
	var h_v: float = float(model.get("height", 1.7))
	if mark_node != null and is_instance_valid(mark_node):
		mark_node.position = Vector3(0, h_v + 0.3, 0)
	# 6.4: the copied rig keeps its own true size and draws no blob
	_grab_blob()
	_show_blob(false)
	measure_size()
	return true

# 6.4: measure the real visual height and footprint radius of the body from the built meshes
# (hips subtree, weapon and blob left out), after every tier / evolution / variant / record
# scale is already on root.scale. The pool circle and the rise/sink depths read these numbers
# so the big shadows fit their circle and come out of / go back under the ground cleanly.
func measure_size() -> void:
	if typeof(model) != TYPE_DICTIONARY:
		return
	var r = model.get("root")
	if r == null or not is_instance_valid(r) or not (r is Node3D):
		return
	var root3: Node3D = r
	var anchor: Node3D = root3
	var av = model.get("hips", null)
	if av != null and is_instance_valid(av) and av is Node3D and av != root3:
		anchor = av
	var weapon: Node3D = null
	var wv = model.get("weapon", null)
	if wv != null and is_instance_valid(wv) and wv is Node3D:
		weapon = wv
	# local transform of the anchor relative to root (walk up the parent chain)
	var anchor_rel: Transform3D = Transform3D.IDENTITY
	var cur: Node = anchor
	while cur != null and cur != root3:
		if cur is Node3D:
			anchor_rel = (cur as Node3D).transform * anchor_rel
		cur = cur.get_parent()
	var mn: Vector3 = Vector3(1e9, 1e9, 1e9)
	var mx: Vector3 = Vector3(-1e9, -1e9, -1e9)
	var got: bool = false
	var stack: Array = [[anchor, anchor_rel]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var nd = item[0]
		var rel: Transform3D = item[1]
		if nd == null or not is_instance_valid(nd):
			continue
		if nd is MeshInstance3D:
			var mi: MeshInstance3D = nd
			if mi.mesh != null and mi.visible:
				var is_w: bool = false
				if weapon != null and (nd == weapon or weapon.is_ancestor_of(nd)):
					is_w = true
				if not is_w:
					var ab: AABB = mi.get_aabb()
					for ci in range(8):
						var cor: Vector3 = ab.position + Vector3(
							ab.size.x if (ci & 1) != 0 else 0.0,
							ab.size.y if (ci & 2) != 0 else 0.0,
							ab.size.z if (ci & 4) != 0 else 0.0)
						var p: Vector3 = rel * cor
						mn = Vector3(min(mn.x, p.x), min(mn.y, p.y), min(mn.z, p.z))
						mx = Vector3(max(mx.x, p.x), max(mx.y, p.y), max(mx.z, p.z))
					got = true
		for ch in nd.get_children():
			if ch is Node3D:
				stack.append([ch, rel * (ch as Node3D).transform])
	if not got:
		return
	var sc: Vector3 = root3.scale.abs()
	var ex: float = (mx.x - mn.x) * sc.x
	var ey: float = (mx.y - mn.y) * sc.y
	var ez: float = (mx.z - mn.z) * sc.z
	vis_height = max(ey, 0.2)
	vis_foot_r = max(max(ex, ez) * 0.5, 0.15)
	pool_rise_depth = max(POOL_RISE_DEPTH, vis_height * 0.24)
	dismiss_sink_depth = max(DISMISS_SINK_DEPTH, vis_height * 0.30)

# 6.3: every summoned shadow draws no blob of its own while it is out (the hunter's pool is
# the one shadow for the whole squad); restored on free / exit.
func _grab_blob() -> void:
	blob_mesh = null
	if typeof(model) != TYPE_DICTIONARY:
		return
	var b = model.get("blob", null)
	if b != null and is_instance_valid(b) and b is Node3D:
		blob_mesh = b

func _show_blob(on: bool) -> void:
	if blob_mesh != null and is_instance_valid(blob_mesh) and blob_mesh is Node3D:
		(blob_mesh as Node3D).visible = on

func _exit_tree() -> void:
	_show_blob(true)

func facing_vec() -> Vector3:
	return Vector3(sin(rotation.y), 0.0, cos(rotation.y))

func take_damage(dmg: float, from_pos: Vector3) -> void:
	if not alive or dismissing or pool_rising:
		return
	if shield_hp > 0.0:
		var absb: float = min(shield_hp, dmg * 0.7)
		shield_hp -= absb
		dmg -= absb
	hp -= dmg
	hit_flash = 0.4
	var kd: Vector3 = global_position - from_pos
	kd.y = 0.0
	if kd.length() > 0.05:
		knock += kd.normalized() * 3.5
	if hp <= 0.0:
		hp = 0.0
		alive = false
		main.on_shadow_died(self)
		queue_free()

func issue_command(tgt, dur: float, mult: float) -> void:
	if not alive or rising or dismissing or pool_rising:
		return
	command_t = dur
	atk_mult = mult
	glow_t = 1.0
	leap_cd = 0.0
	attack_cd = 0.0
	if tgt != null and is_instance_valid(tgt):
		_start_leap(tgt)

func _start_leap(e) -> void:
	if e == null or not is_instance_valid(e) or not alive or rising:
		return
	var to: Vector3 = e.global_position - global_position
	to.y = 0.0
	var d: float = to.length()
	if d < 1.5:
		return
	var dir: Vector3 = to.normalized()
	var land: Vector3 = e.global_position - dir * 1.7
	var lp: Vector3 = Vector3(land.x, 0.0, land.z)
	if Vector2(lp.x, lp.z).length() > 14.0:
		var n: Vector3 = Vector3(lp.x, 0, lp.z).normalized() * 14.0
		lp = Vector3(n.x, 0, n.z)
	leap_from = global_position
	leap_to = lp
	leap_target = e
	leap_t = 0.34
	leap_cd = 3.4
	attack_cd = max(attack_cd, 0.55)
	rotation.y = atan2(dir.x, dir.z)
	vel = Vector3.ZERO
	if main != null:
		main.bump_event("shadow_leap")
		main.shadow_leap_fx(self)

func _process(delta: float) -> void:
	anim_t += delta
	if dismissing:
		_dismiss_tick(delta)
		return
	if pool_rising:
		_pool_rise_tick(delta)
		return
	if rising:
		rise_t -= delta
		var r: Node3D = model["root"]
		var rp: float = clamp(1.0 - rise_t / 0.9, 0.0, 1.0)
		var ease_in: float = 1.0 - pow(1.0 - rp, 3.0)
		r.position.y = lerpf(-2.4, 0.0, ease_in)
		r.rotation.y = sin(anim_t * 9.0) * 0.07 * (1.0 - rp)
		# arms spread upward as the soldier claws out of the ground
		var spread: float = sin(rp * PI)
		(model["arm_l"] as Node3D).rotation = Vector3(-0.25 - 1.25 * spread, 0.0, 0.3 + 0.5 * spread)
		(model["arm_r"] as Node3D).rotation = Vector3(-0.25 - 1.25 * spread, 0.0, -0.3 - 0.5 * spread)
		if model.has("head"):
			var hd: Node3D = model["head"]
			if hd != model["hips"]:
				hd.rotation = Vector3(-0.35 * (1.0 - rp), 0.0, 0.0)
		if rise_t <= 0.0:
			rising = false
			r.position.y = 0.0
			r.rotation.y = 0.0
			if main != null and main.gate.has("accent"):
				Fx.ring_pulse(main.world, global_position, main.gate["accent"], 2.2, 0.45)
			main.on_shadow_ready(self)
		return
	command_t = max(0.0, command_t - delta)
	if command_t <= 0.0:
		atk_mult = 1.0
	glow_t = max(0.0, glow_t - delta)
	if cast_anim > 0.0:
		cast_anim = max(0.0, cast_anim - delta)
	if evo > 0:
		aura_t -= delta
		if aura_t <= 0.0:
			aura_t = 1.7 if evo == 1 else 1.15
			if main != null and main.world != null and not main.test_mode:
				Fx.ring_pulse(main.world, global_position, Color(1.0, 0.84, 0.45), 1.5 + 0.5 * float(evo), 0.5)
	leap_cd = max(0.0, leap_cd - delta)
	attack_cd = max(0.0, attack_cd - delta)
	if hit_flash > 0.0:
		hit_flash = max(0.0, hit_flash - delta)
		Models.set_hit_tint(model["mats"], clamp(hit_flash / 0.4, 0.0, 1.0) * 0.6)
	if leap_t > 0.0:
		_leap_tick(delta)
		_animate(delta)
		return
	var speed_now: float = speed * (1.35 if command_t > 0.0 else 1.0)
	var vel_dir: Vector3 = Vector3.ZERO
	target = main.get_shadow_target(self)
	if target != null and is_instance_valid(target):
		var to: Vector3 = target.global_position - global_position
		to.y = 0.0
		var dist: float = to.length()
		var dir: Vector3 = to.normalized() if dist > 0.01 else Vector3.ZERO
		if dist > 0.01:
			rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(12.0 * delta, 0.0, 1.0))
			# 3.3: the squad flanks the target instead of stacking on one line
			var flank: float = 0.0
			var sidx: int = int(slot_idx)
			if sidx == 1:
				flank = 0.62
			elif sidx == 2:
				flank = -0.62
			var info: Dictionary = Combat.SHADOW_CLASS_INFO.get(sclass, Combat.SHADOW_CLASS_INFO["knight"])
			var rpref: float = float(info.get("range", 2.0))
			if sclass == "mage" or sclass == "ranger":
				# 4.0: ranged shadows hold their distance and attack from afar
				if dist < rpref - 1.4:
					vel_dir = -dir * speed_now
				elif dist > rpref + 1.4:
					vel_dir = dir * speed_now
				else:
					vel_dir = Vector3(-dir.z, 0.0, dir.x) * speed_now * 0.35
				if attack_cd <= 0.0 and dist < 13.5:
					attack_cd = float(info.get("delay", 1.6))
					attack_fx_done = true
					cast_anim = 0.44
					if main != null and main.has_method("shadow_cast"):
						main.shadow_cast(self, target, atk * atk_mult * (1.15 if sclass == "mage" else 0.95), sclass)
			else:
				var near_t: float = clamp(1.0 - (dist - 2.4) / 3.0, 0.0, 1.0)
				var aim: Vector3 = dir.rotated(Vector3.UP, flank * near_t)
				var goal: Vector3 = target.global_position - aim * 1.85
				var tog: Vector3 = goal - global_position
				tog.y = 0.0
				if tog.length() > 0.25 and dist > 1.55:
					vel_dir = tog.normalized() * speed_now
				if sclass == "assassin":
					if dist > 2.0 and dist < 10.0 and leap_cd <= 0.0 and attack_cd <= 0.0:
						_start_leap(target)
						leap_cd = 1.8
					elif dist < 2.4 and attack_cd <= 0.0:
						attack_cd = 0.7
						attack_anim = 0.3
						attack_fx_done = false
						if main != null:
							main.shadow_hit(self, target, atk * atk_mult * 1.12, true)
				else:
					if dist > 3.1 and dist < 9.5 and leap_cd <= 0.0 and attack_cd <= 0.0:
						_start_leap(target)
					elif dist < 2.4 and attack_cd <= 0.0:
						attack_cd = 1.1
						attack_anim = 0.3
						attack_fx_done = false
						if main != null:
							main.shadow_hit(self, target, atk * atk_mult * 0.9)
	else:
		# 3.3: no enemy near the hunter - hold formation around the player
		var slot: Vector3 = main.shadow_slot_pos(self)
		var tos: Vector3 = slot - global_position
		tos.y = 0.0
		var ds: float = tos.length()
		if ds > 0.40:
			var sdir: Vector3 = tos.normalized()
			vel_dir = sdir * speed_now * (1.25 if ds > 3.0 else 0.95)
			rotation.y = lerp_angle(rotation.y, atan2(sdir.x, sdir.z), clamp(10.0 * delta, 0.0, 1.0))
			if not follow_marked and ds > 2.0:
				follow_marked = true
				_dbg("[GATES] SHADOW_FOLLOW")
		elif main.player != null and is_instance_valid(main.player):
			rotation.y = lerp_angle(rotation.y, main.player.rotation.y, clamp(5.0 * delta, 0.0, 1.0))
	vel = vel.lerp(vel_dir, clamp(9.0 * delta, 0.0, 1.0))
	global_position += (vel + knock) * delta
	knock = knock.lerp(Vector3.ZERO, clamp(7.0 * delta, 0.0, 1.0))
	# soft separation so the shadows don't stand inside each other
	for o in main.shadows:
		if o == self or not is_instance_valid(o) or not o.alive or o.rising:
			continue
		if float(o.leap_t) > 0.0:
			continue
		var dv: Vector3 = global_position - o.global_position
		dv.y = 0.0
		var dl: float = dv.length()
		if dl > 0.01 and dl < 1.2:
			global_position += dv / dl * (1.2 - dl) * 0.35
	var p: Vector3 = global_position
	p.y = 0.0
	if Vector2(p.x, p.z).length() > 14.0:
		var n: Vector3 = Vector3(p.x, 0, p.z).normalized() * 14.0
		global_position = Vector3(n.x, 0, n.z)
	_animate(delta)

func _leap_tick(delta: float) -> void:
	leap_t -= delta
	var r: Node3D = model["root"]
	var p: float = clamp(1.0 - leap_t / 0.34, 0.0, 1.0)
	var horiz: Vector3 = leap_from.lerp(leap_to, p)
	global_position = Vector3(horiz.x, 0.0, horiz.z)
	r.position.y = sin(p * PI) * 1.5
	var arm_r: Node3D = model["arm_r"]
	var arm_l: Node3D = model["arm_l"]
	arm_r.rotation = Vector3(0.9, 0.0, -0.45)
	arm_l.rotation = Vector3(0.6, 0.0, 0.4)
	if can_legs:
		(model["leg_l"] as Node3D).rotation = Vector3(-0.55, 0.0, 0.0)
		(model["leg_r"] as Node3D).rotation = Vector3(0.75, 0.0, 0.0)
	if leap_t <= 0.0:
		leap_t = 0.0
		global_position = leap_to
		r.position.y = 0.0
		attack_anim = 0.3
		attack_fx_done = false
		var tgt = leap_target
		if tgt != null and is_instance_valid(tgt) and tgt.alive:
			main.shadow_hit(self, tgt, atk * atk_mult)
		if main != null:
			main.shadow_leap_land(self, tgt)

func _animate(delta: float) -> void:
	var arm_r: Node3D = model["arm_r"]
	var arm_l: Node3D = model["arm_l"]
	var leg_l: Node3D = model["leg_l"]
	var leg_r: Node3D = model["leg_r"]
	var hips: Node3D = model["hips"]
	var head: Node3D = model["head"] if model.has("head") else null
	if leap_t > 0.0:
		return
	if cast_anim > 0.0:
		Anim.shadow_cast(model, 1.0 - clamp(cast_anim / 0.44, 0.0, 1.0), sclass)
		return
	var moving: float = clamp(vel.length() / max(speed, 0.1), 0.0, 1.0)
	if attack_anim > 0.0:
		attack_anim -= delta
		var ap: float = 1.0 - clamp(attack_anim / 0.3, 0.0, 1.0)
		var ant: float = clamp(ap / 0.3, 0.0, 1.0)
		var hitp: float = clamp((ap - 0.3) / 0.4, 0.0, 1.0)
		var follow: float = clamp((ap - 0.7) / 0.3, 0.0, 1.0)
		if not attack_fx_done and ap >= 0.38:
			attack_fx_done = true
			if main != null:
				Fx.slash_arc(main.world, global_position + Vector3(0, 1.0, 0), facing_vec(), Color(0.62, 0.95, 1.0), 2.0, 115.0, 0.22, 0.0)
		var swp: float = (0.85 - 2.9 * hitp) if ap >= 0.3 else (0.85 + 0.55 * ant)
		arm_r.rotation = Vector3(swp, 0.0, -0.3)
		arm_l.rotation = Vector3(0.45 - 0.25 * hitp, 0.0, 0.24)
		if can_legs:
			leg_l.rotation = Vector3(0.34 * hitp, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.34 * hitp, 0.0, 0.0)
		if can_lean:
			hips.rotation = Vector3(-0.12 * ant + 0.24 * hitp * (1.0 - follow * 0.7), 0.0, 0.0)
		hips.position = Vector3(hips_base.x, hips_base.y + 0.02 * hitp - 0.03 * follow, hips_base.z)
		if head != null and head != hips:
			head.rotation = Vector3(-0.12 + 0.2 * hitp, 0.0, 0.0)
	else:
		var stride: float = anim_t * (10.0 + 4.5 * moving) * (1.15 if command_t > 0.0 else 1.0)
		var sw: float = sin(stride) * 0.7 * moving
		if can_legs:
			leg_l.rotation = Vector3(sw, 0.0, 0.0)
			leg_r.rotation = Vector3(-sw, 0.0, 0.0)
		var breathe: float = sin(anim_t * 2.1)
		if command_t > 0.0:
			arm_l.rotation = Vector3(-0.3 + 0.08 * breathe, 0.0, 0.42)
			arm_r.rotation = Vector3(-0.55 + 0.08 * breathe, 0.0, -0.38)
		else:
			arm_l.rotation = Vector3(-sw * 0.8 + 0.04 * breathe, 0.0, 0.08)
			arm_r.rotation = Vector3(sw * 0.5 - 0.25 + 0.04 * breathe, 0.0, -0.08)
		if moving > 0.2:
			var side: Vector3 = Vector3(facing_vec().z, 0.0, -facing_vec().x)
			bank = lerpf(bank, clamp(vel.dot(side) / max(speed, 0.1), -1.0, 1.0) * 0.14, clamp(8.0 * delta, 0.0, 1.0))
		else:
			bank = lerpf(bank, 0.0, clamp(6.0 * delta, 0.0, 1.0))
		if can_lean:
			hips.rotation = Vector3(-0.09 * moving, 0.0, bank)
		var bob: float = absf(sin(stride)) * 0.06 * moving + breathe * 0.025
		hips.position = Vector3(hips_base.x, hips_base.y + bob, hips_base.z)
		if head != null and head != hips:
			var scan: float = 0.0
			if moving < 0.15:
				scan = sin(anim_t * 0.9) * 0.32
			head.rotation = Vector3(0.04 * moving - 0.02 * breathe, scan, -bank * 0.5)
	if mark_node != null:
		var gs: float = 1.0 + (0.45 * sin(anim_t * 11.0) if command_t > 0.0 else 0.0)
		mark_node.scale = Vector3(gs, gs, gs)
		if evo > 0 and command_t <= 0.0:
			var es: float = gs + (0.16 * float(evo)) * sin(anim_t * 3.4)
			mark_node.scale = Vector3(es, es, es)
	if glow_t > 0.0 and mark_node != null:
		mark_node.scale = Vector3.ONE * (1.0 + glow_t * 0.8)

# 6.1: the squad dismiss animation - kneel (5.3 pose, shin_l / shin_r knees) then sink
# into the hunter's shadow pool. Soft ease, no flash; the node frees itself at the end.
func begin_pool_rise(delay: float = 0.0) -> void:
	if not alive:
		return
	pool_rising = true
	pool_rise_t = -max(delay, 0.0)
	rising = false
	rise_t = 0.0
	var r: Node3D = model["root"]
	pool_rise_base = r.scale
	r.position.y = -pool_rise_depth
	r.scale = pool_rise_base * POOL_RISE_SCALE

func _pool_rise_tick(delta: float) -> void:
	pool_rise_t += delta
	if pool_rise_t < 0.0:
		return
	var k: float = clampf(pool_rise_t / POOL_RISE_TIME, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - k, 3.0)
	var r: Node3D = model["root"]
	r.position.y = lerpf(-pool_rise_depth, 0.0, e)
	r.scale = pool_rise_base * lerpf(POOL_RISE_SCALE, 1.0, e)
	if k >= 1.0:
		pool_rising = false
		r.position.y = 0.0
		r.scale = pool_rise_base
		if main != null and main.gate.has("accent"):
			Fx.ring_pulse(main.world, global_position, main.gate["accent"], 2.2, 0.45)
		main.on_shadow_ready(self)

func begin_dismiss(delay: float = 0.0) -> void:
	if not alive:
		return
	dismissing = true
	dismiss_t = -max(delay, 0.0)
	var r0: Node3D = model["root"]
	dismiss_base = r0.scale
	attack_anim = 0.0
	cast_anim = 0.0
	leap_t = 0.0
	command_t = 0.0
	atk_mult = 1.0
	vel = Vector3.ZERO
	knock = Vector3.ZERO
	target = null

func _dismiss_tick(delta: float) -> void:
	dismiss_t += delta
	if dismiss_t < 0.0:
		return
	var kt: float = clampf(dismiss_t / DISMISS_KNEEL_TIME, 0.0, 1.0)
	_pose_kneel(1.0 - pow(1.0 - kt, 2.0))
	if dismiss_t > DISMISS_KNEEL_TIME:
		var st: float = clampf((dismiss_t - DISMISS_KNEEL_TIME) / DISMISS_SINK_TIME, 0.0, 1.0)
		var e: float = st * st * (3.0 - 2.0 * st)
		var r: Node3D = model["root"]
		r.position.y = -dismiss_sink_depth * e
		r.scale = dismiss_base * lerpf(1.0, DISMISS_SINK_SCALE, e)
		if st >= 1.0:
			dismissing = false
			alive = false
			queue_free()

func _pose_kneel(p: float) -> void:
	var hips: Node3D = model.get("hips")
	if hips == null or not is_instance_valid(hips):
		return
	if not hips.has_meta("stand_y"):
		hips.set_meta("stand_y", hips.position.y)
	var stand_y: float = float(hips.get_meta("stand_y"))
	var q: float = clampf(p, 0.0, 1.0)
	var qs: float = sqrt(q)
	hips.position.y = stand_y - KNEEL_HIP_DROP * q * q
	hips.rotation.x = KNEEL_HIP_TILT * q
	var leg_l: Node3D = model.get("leg_l")
	var leg_r: Node3D = model.get("leg_r")
	var shin_l: Node3D = model.get("shin_l")
	var shin_r: Node3D = model.get("shin_r")
	if leg_l != null and is_instance_valid(leg_l):
		leg_l.rotation.x = KNEEL_LEG_L * q
	if shin_l != null and is_instance_valid(shin_l):
		shin_l.rotation.x = KNEEL_SHIN_L * qs
	if leg_r != null and is_instance_valid(leg_r):
		leg_r.rotation.x = KNEEL_LEG_R * q
	if shin_r != null and is_instance_valid(shin_r):
		shin_r.rotation.x = KNEEL_SHIN_R * qs
	var arm_l: Node3D = model.get("arm_l")
	if arm_l != null and is_instance_valid(arm_l):
		arm_l.rotation.x = 0.75 * q
	var arm_r: Node3D = model.get("arm_r")
	if arm_r != null and is_instance_valid(arm_r):
		arm_r.rotation.x = 0.35 * q
	var head: Node3D = model.get("head")
	if head != null and is_instance_valid(head):
		head.rotation.x = 0.45 * q

func _dbg(line: String) -> void:
	if OS.is_debug_build():
		print(line)
