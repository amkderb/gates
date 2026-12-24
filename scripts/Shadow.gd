extends Node3D

const Models = preload("res://scripts/Models.gd")
const Fx = preload("res://scripts/Fx.gd")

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

func setup(main_ref, tier_v: int, atk_v: float, nm: String, kind_str: String = "shadow", variant_v: int = 0) -> void:
	main = main_ref
	tier = tier_v
	atk = atk_v
	name_str = nm
	kind = kind_str
	var gl: Color = Color(0.35, 0.9, 1.0)
	if main != null and main.gate.has("accent"):
		gl = main.gate["accent"]
	if kind == "ranged":
		model = Models.build_shaman(Color(0.07, 0.06, 0.14), gl)
	elif kind == "melee":
		model = Models.build_goblin(Color(0.08, 0.07, 0.15), gl)
	else:
		model = Models.build_shadow(gl, variant_v, tier_v)
	add_child(model["root"])
	model["root"].position = Vector3(0, -2.4, 0)
	hips_base = (model["hips"] as Node3D).position
	can_lean = model["hips"] != model["leg_l"]
	can_legs = model["leg_l"] != model["hips"]
	max_hp = 55.0 + float(tier) * 25.0
	if is_temp:
		max_hp = 38.0 + float(tier) * 12.0
	hp = max_hp
	# subtle blue rim: add a small glow orb above to mark it as a shadow
	var gm: StandardMaterial3D = Models.mat(gl, gl, 1.6, 0.3, 0.0, 1.0, true)
	var mark: MeshInstance3D = Models.add_sphere(self, 0.09, gm, Vector3(0, float(model.get("height", 1.6)) + 0.3, 0))
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func take_damage(dmg: float, from_pos: Vector3) -> void:
	if not alive:
		return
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

func _process(delta: float) -> void:
	anim_t += delta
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
	attack_cd = max(0.0, attack_cd - delta)
	if hit_flash > 0.0:
		hit_flash = max(0.0, hit_flash - delta)
		Models.set_hit_tint(model["mats"], clamp(hit_flash / 0.4, 0.0, 1.0) * 0.6)
	var vel_dir: Vector3 = Vector3.ZERO
	target = main.get_shadow_target(self)
	if target != null and is_instance_valid(target):
		var to: Vector3 = target.global_position - global_position
		to.y = 0.0
		var dist: float = to.length()
		var dir: Vector3 = to.normalized() if dist > 0.01 else Vector3.ZERO
		if dist > 1.9:
			vel_dir = dir * speed
		if dist > 0.01:
			rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(12.0 * delta, 0.0, 1.0))
		if dist < 2.4 and attack_cd <= 0.0:
			attack_cd = 1.05
			attack_anim = 0.3
			main.shadow_hit(self, target, atk)
	vel = vel.lerp(vel_dir, clamp(9.0 * delta, 0.0, 1.0))
	global_position += (vel + knock) * delta
	knock = knock.lerp(Vector3.ZERO, clamp(7.0 * delta, 0.0, 1.0))
	var p: Vector3 = global_position
	p.y = 0.0
	if Vector2(p.x, p.z).length() > 14.0:
		var n: Vector3 = Vector3(p.x, 0, p.z).normalized() * 14.0
		global_position = Vector3(n.x, 0, n.z)
	_animate(delta)

func _animate(delta: float) -> void:
	var arm_r: Node3D = model["arm_r"]
	var arm_l: Node3D = model["arm_l"]
	var leg_l: Node3D = model["leg_l"]
	var leg_r: Node3D = model["leg_r"]
	var hips: Node3D = model["hips"]
	var moving: float = clamp(vel.length() / max(speed, 0.1), 0.0, 1.0)
	if attack_anim > 0.0:
		attack_anim -= delta
		var p: float = 1.0 - clamp(attack_anim / 0.3, 0.0, 1.0)
		arm_r.rotation = Vector3(0.7 - p * 3.0, 0.0, -0.25)
		arm_l.rotation = Vector3(0.4, 0.0, 0.2)
		if can_lean:
			hips.rotation = Vector3(-0.1 * sin(p * PI), 0.0, 0.0)
	else:
		var sw: float = sin(anim_t * 12.0) * 0.65 * moving
		if can_legs:
			leg_l.rotation = Vector3(sw, 0.0, 0.0)
			leg_r.rotation = Vector3(-sw, 0.0, 0.0)
		arm_l.rotation = Vector3(-sw * 0.8, 0.0, 0.08)
		arm_r.rotation = Vector3(sw * 0.5 - 0.25, 0.0, -0.08)
		if can_lean:
			hips.rotation = Vector3(-0.06 * moving, 0.0, 0.0)
	var bob: float = absf(sin(anim_t * 12.0)) * 0.06 * moving + sin(anim_t * 3.0) * 0.04
	hips.position = Vector3(hips_base.x, hips_base.y + bob, hips_base.z)
