extends Node3D

const Models = preload("res://scripts/Models.gd")

var main = null
var model: Dictionary = {}
var hp: float = 200.0
var max_hp: float = 200.0
var atk: float = 30.0
var crit: float = 0.08
var speed: float = 6.4
var defense: float = 0.0
var alive: bool = true
var vel: Vector3 = Vector3.ZERO
var knock: Vector3 = Vector3.ZERO
var attack_cd: float = 0.0
var attack_anim: float = 0.0
var combo: int = 0
var combo_t: float = 0.0
var dodge_cd: float = 0.0
var dodge_t: float = 0.0
var dodge_dir: Vector3 = Vector3(0, 0, -1)
var invuln: float = 0.0
var stealth_t: float = 0.0
var bloodlust_t: float = 0.0
var hit_flash: float = 0.0
var anim_t: float = 0.0
var alpha_now: float = 1.0
var moved_total: float = 0.0
var dead_t: float = 0.0

func setup(main_ref) -> void:
	main = main_ref
	model = Models.build_hunter()
	add_child(model["root"])
	model["root"].position = Vector3.ZERO

func apply_stats(max_hp_v: float, atk_v: float, crit_v: float, speed_v: float, defense_v: float, heal: bool) -> void:
	max_hp = max_hp_v
	atk = atk_v
	crit = crit_v
	speed = speed_v
	defense = defense_v
	if heal or hp > max_hp:
		hp = max_hp

func facing() -> Vector3:
	return Vector3(sin(rotation.y), 0.0, cos(rotation.y))

func eye_pos() -> Vector3:
	return global_position + Vector3(0.0, 1.58, 0.0)

func heal_full() -> void:
	hp = max_hp

func try_attack() -> bool:
	if not alive or attack_cd > 0.0 or dodge_t > 0.0:
		return false
	if combo_t > 0.0:
		combo = (combo + 1) % 3
	else:
		combo = 0
	combo_t = 1.05
	attack_cd = 0.3
	attack_anim = 0.34
	main.on_player_attack(self)
	return true

func try_dodge() -> void:
	if not alive or dodge_cd > 0.0 or dodge_t > 0.0:
		return
	dodge_cd = 0.85
	dodge_t = 0.2
	invuln = max(invuln, 0.34)
	var mv: Vector2 = main.get_move_input()
	if mv.length() > 0.25:
		dodge_dir = Vector3(mv.x, 0.0, mv.y).normalized()
	else:
		dodge_dir = facing()
	main.on_player_dodge(self)

func start_stealth(dur: float) -> void:
	stealth_t = dur
	alpha_now = 0.32
	Models.set_alpha(model["mats"] + [model["glow"]], alpha_now)

func take_damage(amount: float, from_pos: Vector3) -> bool:
	if not alive:
		return false
	if invuln > 0.0 or dodge_t > 0.0:
		return false
	var dmg: float = max(1.0, amount * (1.0 - clamp(defense, 0.0, 0.78)))
	hp -= dmg
	invuln = 0.35
	hit_flash = 0.45
	var kd: Vector3 = global_position - from_pos
	kd.y = 0.0
	if kd.length() > 0.05:
		knock += kd.normalized() * 5.5
	main.on_player_hit(self, dmg)
	if hp <= 0.0:
		hp = 0.0
		alive = false
		main.on_player_dead()
	return true

func _process(delta: float) -> void:
	anim_t += delta
	if not alive:
		dead_t += delta
		var r: Node3D = model["root"]
		r.rotation_degrees.x = move_toward(r.rotation_degrees.x, -84.0, 260.0 * delta)
		return
	attack_cd = max(0.0, attack_cd - delta)
	combo_t = max(0.0, combo_t - delta)
	dodge_cd = max(0.0, dodge_cd - delta)
	invuln = max(0.0, invuln - delta)
	if hit_flash > 0.0:
		hit_flash = max(0.0, hit_flash - delta)
		Models.set_hit_tint(model["mats"], clamp(hit_flash / 0.45, 0.0, 1.0) * 0.6)
	if stealth_t > 0.0:
		stealth_t -= delta
		if stealth_t <= 0.0:
			alpha_now = 1.0
			Models.set_alpha(model["mats"] + [model["glow"]], 1.0)
	if bloodlust_t > 0.0:
		bloodlust_t -= delta

	var mv: Vector2 = main.get_move_input()
	var dir: Vector3 = Vector3(mv.x, 0.0, mv.y)
	if dodge_t > 0.0:
		dodge_t -= delta
		vel = dodge_dir * 22.0
		var before: Vector3 = global_position
		global_position += vel * delta
		moved_total += before.distance_to(global_position)
	else:
		if dir.length() > 0.15:
			dir = dir.normalized()
			var spd: float = speed * (1.25 if bloodlust_t > 0.0 else 1.0)
			vel = vel.lerp(dir * spd, clamp(12.0 * delta, 0.0, 1.0))
			rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(14.0 * delta, 0.0, 1.0))
		else:
			vel = vel.lerp(Vector3.ZERO, clamp(10.0 * delta, 0.0, 1.0))
		var before2: Vector3 = global_position
		global_position += (vel + knock) * delta
		moved_total += before2.distance_to(global_position)
	knock = knock.lerp(Vector3.ZERO, clamp(7.0 * delta, 0.0, 1.0))
	# keep inside the arena
	var p3: Vector3 = global_position
	p3.y = 0.0
	if Vector2(p3.x, p3.z).length() > 14.0:
		var n: Vector3 = Vector3(p3.x, 0, p3.z).normalized() * 14.0
		p3 = Vector3(n.x, 0.0, n.z)
	global_position = p3
	_animate(delta)

func _animate(delta: float) -> void:
	var run: float = clamp(vel.length() / max(speed, 0.1), 0.0, 1.0)
	var arm_r: Node3D = model["arm_r"]
	var arm_l: Node3D = model["arm_l"]
	var leg_l: Node3D = model["leg_l"]
	var leg_r: Node3D = model["leg_r"]
	var hips: Node3D = model["hips"]
	if attack_anim > 0.0:
		attack_anim -= delta
		var p: float = 1.0 - clamp(attack_anim / 0.34, 0.0, 1.0)
		var sw: float = sin(p * PI)
		arm_r.rotation = Vector3(0.7 - p * 3.0, 0.0, -0.25 - sw * 0.3)
		arm_l.rotation = Vector3(0.5, 0.0, 0.25)
		hips.rotation = Vector3(-0.12 * sw, 0.0, 0.0)
		hips.position = Vector3(0, 0.92, 0)
		leg_l.rotation = Vector3(0.0, 0, 0)
		leg_r.rotation = Vector3(0.0, 0, 0)
	else:
		var sw2: float = sin(anim_t * 11.0) * 0.65 * run
		leg_l.rotation = Vector3(sw2, 0.0, 0.0)
		leg_r.rotation = Vector3(-sw2, 0.0, 0.0)
		arm_l.rotation = Vector3(-sw2 * 0.8, 0.0, 0.08)
		arm_r.rotation = Vector3(sw2 * 0.5 - 0.25, 0.0, -0.08)
		var bob: float = absf(sin(anim_t * 11.0)) * 0.055 * run + sin(anim_t * 2.3) * 0.015
		hips.position = Vector3(0, 0.92 + bob, 0)
		hips.rotation = Vector3(-0.09 * run, 0.0, 0.0)
