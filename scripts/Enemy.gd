extends Node3D

const Models = preload("res://scripts/Models.gd")

var main = null
var kind: String = "melee"
var gate_idx: int = 0
var boss: bool = false
var hp: float = 50.0
var max_hp: float = 50.0
var atk: float = 10.0
var speed: float = 3.2
var reach: float = 1.9
var alive: bool = true
var dead: bool = false
var model: Dictionary = {}
var vel: Vector3 = Vector3.ZERO
var knock: Vector3 = Vector3.ZERO
var attack_cd: float = 0.0
var attack_anim: float = 0.0
var hit_flash: float = 0.0
var anim_t: float = 0.0
var slow_t: float = 0.0
var fear_t: float = 0.0
var windup_t: float = 0.0
var target = null
var shoot_cd: float = 0.0
var boss_skill_cd: float = 5.0
var hp_bar: Node3D = null
var hp_fill: MeshInstance3D = null
var dead_t: float = 0.0
var hips_base: Vector3 = Vector3(0, 0.92, 0)
var can_lean: bool = true
var name_str: String = ""

func setup(main_ref, kind_str: String, gate: int, is_boss: bool) -> void:
	main = main_ref
	kind = kind_str
	gate_idx = gate
	boss = is_boss
	var accent: Color = Color(0.35, 0.9, 1.0)
	if main != null and main.gate.has("accent"):
		accent = main.gate["accent"]
	if boss:
		var glow: Color = accent
		if gate_idx == 0:
			glow = Color(1.0, 0.32, 0.22)
		model = Models.build_boss(glow)
		name_str = str(main.gate.get("boss", "Gate Boss"))
	elif kind == "ranged":
		var robe_col: Color = main.gate.get("enemy_robe", Color(0.35, 0.2, 0.55))
		model = Models.build_shaman(robe_col, accent)
		name_str = "Gate Shaman"
	else:
		var skin: Color = main.gate.get("enemy_skin", Color(0.28, 0.55, 0.3))
		model = Models.build_goblin(skin, Color(1.0, 0.32, 0.22))
		name_str = "Goblin Scout"
	add_child(model["root"])
	var hips: Node3D = model["hips"]
	hips_base = hips.position
	can_lean = hips != model["leg_l"]

	var gm: float = 1.0 + float(gate_idx) * 0.4
	if boss:
		max_hp = 230.0 + float(gate_idx) * 90.0
		atk = 18.0 + float(gate_idx) * 5.0
		speed = 2.7
		reach = 2.9
		boss_skill_cd = 4.5
	elif kind == "ranged":
		max_hp = 46.0 * gm
		atk = 7.0 * gm
		speed = 2.7
		reach = 7.0
		shoot_cd = 1.6
	else:
		max_hp = 55.0 * gm
		atk = 8.0 * gm
		speed = 3.3 + float(gate_idx) * 0.1
		reach = 1.9
	if main != null and main.test_mode:
		max_hp *= 0.45
		atk *= 0.32
		speed *= 0.75
		if kind == "ranged" and not boss:
			reach = 2.0
	hp = max_hp

	if not boss:
		hp_bar = Node3D.new()
		hp_bar.position = Vector3(0, float(model["height"]) + 0.35, 0)
		add_child(hp_bar)
		var bgm: StandardMaterial3D = Models.mat(Color(0.02, 0.02, 0.03, 1), Color(0, 0, 0), 0.0, 1.0, 0.0, 0.85, true)
		bgm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		var fgm: StandardMaterial3D = Models.mat(Color(0.95, 0.25, 0.25, 1), Color(0.9, 0.15, 0.15), 1.4, 1.0, 0.0, 1.0, true)
		fgm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		Models.add_quad(hp_bar, Vector2(0.98, 0.12), bgm, Vector3.ZERO)
		hp_fill = Models.add_quad(hp_bar, Vector2(0.92, 0.08), fgm, Vector3(0, 0, 0.01))
		hp_fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _update_hp_bar() -> void:
	if hp_fill == null or not is_instance_valid(hp_fill):
		return
	var ratio: float = clamp(hp / max_hp, 0.0, 1.0)
	hp_fill.scale.x = max(ratio, 0.001)
	hp_fill.position.x = -(1.0 - ratio) * 0.46

func take_damage(dmg: float, crit: bool, from_pos: Vector3, source: String = "player") -> void:
	if not alive:
		return
	hp -= dmg
	hit_flash = 0.12
	Models.set_flash(model["mats"], true)
	var kd: Vector3 = global_position - from_pos
	kd.y = 0.0
	if kd.length() > 0.05:
		knock += kd.normalized() * (1.4 if boss else 4.5)
	_update_hp_bar()
	main.on_enemy_hit(self, dmg, crit, source)
	if hp <= 0.0:
		hp = 0.0
		alive = false
		dead = true
		dead_t = 0.0
		if hp_bar != null:
			hp_bar.visible = false
		main.on_enemy_died(self, source)

func apply_slow(t: float) -> void:
	slow_t = max(slow_t, t)

func apply_fear(t: float) -> void:
	fear_t = max(fear_t, t)

func _process(delta: float) -> void:
	anim_t += delta
	if dead:
		dead_t += delta
		var r: Node3D = model["root"]
		r.rotation_degrees.x = move_toward(r.rotation_degrees.x, -84.0, 280.0 * delta)
		if dead_t > 0.8:
			r.position.y = move_toward(r.position.y, -1.8, 1.8 * delta)
		if dead_t > 1.5:
			queue_free()
		return
	attack_cd = max(0.0, attack_cd - delta)
	shoot_cd = max(0.0, shoot_cd - delta)
	boss_skill_cd = max(0.0, boss_skill_cd - delta)
	if slow_t > 0.0:
		slow_t -= delta
	if fear_t > 0.0:
		fear_t -= delta
	if hit_flash > 0.0:
		hit_flash -= delta
		if hit_flash <= 0.0:
			Models.set_flash(model["mats"], false)

	var vel_dir: Vector3 = Vector3.ZERO
	target = main.get_enemy_target(self)
	if target != null and is_instance_valid(target):
		var to: Vector3 = target.global_position - global_position
		to.y = 0.0
		var dist: float = to.length()
		var dir: Vector3 = to.normalized() if dist > 0.01 else Vector3.ZERO
		var spd: float = speed * (0.45 if slow_t > 0.0 else 1.0)
		if windup_t > 0.0:
			windup_t -= delta
			if windup_t <= 0.0 and alive:
				main.enemy_melee_hit(self, reach + 0.9, atk)
		elif fear_t > 0.0:
			vel_dir = -dir * spd * 0.85
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), clamp(10.0 * delta, 0.0, 1.0))
		elif kind == "ranged" and not boss:
			if dist > reach + 0.8:
				vel_dir = dir * spd
			elif dist < reach - 2.0:
				vel_dir = -dir * spd
			else:
				vel_dir = Vector3(-dir.z, 0.0, dir.x) * spd * 0.6
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(10.0 * delta, 0.0, 1.0))
			if shoot_cd <= 0.0 and dist < 12.0:
				shoot_cd = 2.2
				attack_anim = 0.35
				var pspeed: float = 12.0
				if main.test_mode:
					pspeed = 7.0
				main.spawn_enemy_projectile(global_position + Vector3(0, 1.2, 0) + dir * 0.7, dir * pspeed, atk, self)
		else:
			if boss and boss_skill_cd <= 0.0 and dist < 8.5:
				boss_skill_cd = 6.5
				attack_anim = 0.85
				main.do_boss_slam(self, 4.3, atk * 1.3)
			elif dist > reach - 0.35:
				vel_dir = dir * spd
			else:
				vel_dir = Vector3.ZERO
				if attack_cd <= 0.0 and windup_t <= 0.0:
					attack_cd = 2.1 if boss else 1.7
					windup_t = 0.38
					attack_anim = 0.5
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(12.0 * delta, 0.0, 1.0))

	vel = vel.lerp(vel_dir, clamp(8.0 * delta, 0.0, 1.0))
	global_position += (vel + knock) * delta
	knock = knock.lerp(Vector3.ZERO, clamp(6.0 * delta, 0.0, 1.0))
	var p: Vector3 = global_position
	p.y = 0.0
	if Vector2(p.x, p.z).length() > 14.4:
		var n: Vector3 = Vector3(p.x, 0, p.z).normalized() * 14.4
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
		var p: float = 1.0 - clamp(attack_anim / 0.5, 0.0, 1.0)
		arm_r.rotation = Vector3(0.8 - p * 3.2, 0.0, -0.2)
		arm_l.rotation = Vector3(0.4, 0.0, 0.2)
		if can_lean:
			hips.rotation = Vector3(-0.14 * sin(p * PI), 0.0, 0.0)
	else:
		var sw: float = sin(anim_t * 9.0) * 0.55 * moving
		if leg_l != hips:
			leg_l.rotation = Vector3(sw, 0.0, 0.0)
			leg_r.rotation = Vector3(-sw, 0.0, 0.0)
		arm_l.rotation = Vector3(-sw * 0.7, 0.0, 0.05)
		arm_r.rotation = Vector3(sw * 0.5 - 0.15, 0.0, -0.05)
		if can_lean:
			hips.rotation = Vector3(-0.07 * moving, 0.0, 0.0)
	var bob: float = absf(sin(anim_t * 9.0)) * 0.05 * moving + sin(anim_t * 2.1) * 0.02
	hips.position = Vector3(hips_base.x, hips_base.y + bob, hips_base.z)
