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
var attack_dur: float = 0.36
var attack_style: int = 0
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
var dodge_anim: float = 0.0
var chill_t: float = 0.0
var alpha_target: float = 1.0
var alpha_shown: float = 1.0
var step_t: float = 0.0
var ghost_t: float = 0.0
var ult_pose_t: float = 0.0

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
	attack_anim = 0.36
	attack_dur = 0.36
	attack_style = combo
	if main != null and main.has_method("auto_face_nearest"):
		main.auto_face_nearest(self, 3.7)
	main.on_player_attack(self)
	return true

func try_dodge() -> void:
	if not alive or dodge_cd > 0.0 or dodge_t > 0.0:
		return
	dodge_cd = 0.8
	dodge_t = 0.2
	dodge_anim = 0.24
	invuln = max(invuln, 0.30)
	var mv: Vector2 = main.get_move_input()
	if mv.length() > 0.25:
		dodge_dir = Vector3(mv.x, 0.0, mv.y).normalized()
	else:
		dodge_dir = facing()
	main.on_player_dodge(self)

func start_stealth(dur: float) -> void:
	stealth_t = dur
	alpha_target = 0.26
	alpha_shown = alpha_now

func take_damage(amount: float, from_pos: Vector3) -> bool:
	if not alive:
		return false
	if invuln > 0.0 or dodge_t > 0.0:
		return false
	var amp: float = 1.2 if (main != null and main.has_method("endless_curse_id") and main.endless_curse_id() == "fragile") else 1.0
	var dmg: float = max(1.0, amount * amp * (1.0 - clamp(defense, 0.0, 0.78)))
	hp -= dmg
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
			alpha_target = 1.0
	if absf(alpha_now - alpha_target) > 0.004:
		alpha_now = lerpf(alpha_now, alpha_target, clamp(7.0 * delta, 0.0, 1.0))
		if absf(alpha_now - alpha_target) < 0.01:
			alpha_now = alpha_target
		Models.set_alpha(model["mats"] + [model["glow"]], alpha_now)
	if bloodlust_t > 0.0:
		bloodlust_t -= delta
	if chill_t > 0.0:
		chill_t = max(0.0, chill_t - delta)

	var mv: Vector2 = main.get_move_input()
	var dir: Vector3 = Vector3(mv.x, 0.0, mv.y)
	var dodging_now: bool = dodge_t > 0.0
	if dodge_t > 0.0:
		dodge_t -= delta
		vel = dodge_dir * 22.0
		var before: Vector3 = global_position
		global_position += vel * delta
		moved_total += before.distance_to(global_position)
		ghost_t -= delta
		if ghost_t <= 0.0:
			ghost_t = 0.05
			if main != null:
				main.fx_dodge_trail(Vector3(global_position.x, 0.55, global_position.z))
	else:
		if dir.length() > 0.15:
			dir = dir.normalized()
			var spd: float = speed * (1.25 if bloodlust_t > 0.0 else 1.0) * (0.72 if chill_t > 0.0 else 1.0)
			vel = vel.lerp(dir * spd, clamp(12.0 * delta, 0.0, 1.0))
			rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(14.0 * delta, 0.0, 1.0))
		else:
			vel = vel.lerp(Vector3.ZERO, clamp(10.0 * delta, 0.0, 1.0))
		var before2: Vector3 = global_position
		global_position += (vel + knock) * delta
		moved_total += before2.distance_to(global_position)
	knock = knock.lerp(Vector3.ZERO, clamp(7.0 * delta, 0.0, 1.0))
	if dodging_now and dodge_t <= 0.0 and main != null:
		main.fx_dodge_land(Vector3(global_position.x, 0.05, global_position.z))
	if dodge_t <= 0.0 and vel.length() > speed * 0.45 and main != null:
		step_t -= delta
		if step_t <= 0.0:
			step_t = 0.3
			main.fx_footstep(global_position)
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
	var head: Node3D = model["head"]
	if ult_pose_t > 0.0:
		ult_pose_t -= delta
		var up: float = clamp(1.0 - ult_pose_t / 1.25, 0.0, 1.0)
		var rise: float = sin(clamp(up * 1.65, 0.0, 1.0) * PI * 0.5)
		# Monarch's Wrath pose: crouch into it, then both arms drive the blade skyward
		hips.rotation = Vector3(-0.3 * rise, 0.0, 0.0)
		hips.position = Vector3(0, 0.92 - 0.17 * rise + 0.09 * sin(up * PI), 0)
		arm_r.rotation = Vector3(-2.8 * rise, 0.0, -0.1 - 0.4 * rise)
		arm_l.rotation = Vector3(-1.2 * rise, 0.0, 0.1 + 0.85 * rise)
		leg_l.rotation = Vector3(0.44 * rise, 0.0, 0.0)
		leg_r.rotation = Vector3(-0.44 * rise, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.38 * rise, 0.0, 0.0)
		return
	if dodge_anim > 0.0:
		dodge_anim -= delta
		var dp: float = 1.0 - clamp(dodge_anim / 0.24, 0.0, 1.0)
		var tuck: float = sin(dp * PI)
		hips.rotation = Vector3(-0.85 * tuck, 0.0, 0.0)
		hips.position = Vector3(0, 0.92 - 0.26 * tuck, 0)
		leg_l.rotation = Vector3(0.9 * tuck, 0.0, 0.0)
		leg_r.rotation = Vector3(0.9 * tuck, 0.0, 0.0)
		arm_l.rotation = Vector3(-0.75 * tuck, 0.0, 0.28 * tuck)
		arm_r.rotation = Vector3(-0.95 * tuck, 0.0, -0.28 * tuck)
		if head != null:
			head.rotation = Vector3(0.25 * tuck, 0.0, 0.0)
		return
	if attack_anim > 0.0:
		attack_anim -= delta
		var p: float = 1.0 - clamp(attack_anim / attack_dur, 0.0, 1.0)
		# phases: anticipation (0..0.22), strike (0.22..0.55), follow-through (0.55..1.0)
		var ant: float = 0.0
		var hitp: float = 0.0
		var follow: float = 0.0
		if p < 0.22:
			ant = p / 0.22
		elif p < 0.55:
			hitp = (p - 0.22) / 0.33
		else:
			hitp = 1.0
			follow = (p - 0.55) / 0.45
		var hit_arc: float = sin(hitp * PI)
		if attack_style == 1:
			# horizontal right-to-left sweep
			var sweep: float = lerpf(-0.5, 1.2, ant) if p < 0.22 else lerpf(1.2, -1.4, hitp)
			arm_r.rotation = Vector3(0.3 - 0.9 * hit_arc, sweep * 0.42, -1.15 + 0.35 * hit_arc)
			arm_l.rotation = Vector3(0.25, 0.0, 0.6 - 0.2 * hit_arc)
			hips.rotation = Vector3(-0.09, (0.4 * ant - 0.85 * hitp) * (1.0 - 0.45 * follow), 0.0)
			hips.position = Vector3(0, 0.92 + 0.02 * hit_arc, 0)
			leg_l.rotation = Vector3(0.34 * hitp, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.34 * hitp, 0.0, 0.0)
		elif attack_style == 2:
			# rising diagonal slash with a light hop
			var sw2: float = lerpf(0.4, -2.4, ant) if p < 0.22 else lerpf(-2.4, 1.15, hitp)
			arm_r.rotation = Vector3(sw2, 0.0, -0.35 - 0.3 * hit_arc)
			arm_l.rotation = Vector3(0.45 - 0.7 * hitp, 0.0, 0.35 + 0.25 * hit_arc)
			hips.rotation = Vector3(-0.2 * hit_arc + 0.1 * hitp * (1.0 - follow), (0.3 * ant - 0.75 * hitp) * (1.0 - 0.5 * follow), 0.0)
			hips.position = Vector3(0, 0.92 + 0.22 * hit_arc * (1.0 - follow * 0.7), 0)
			leg_l.rotation = Vector3(0.45 * hit_arc, 0.0, 0.0)
			leg_r.rotation = Vector3(0.45 * hit_arc, 0.0, 0.0)
		else:
			# overhead chop: wind up high, slam down
			var sw3: float = lerpf(0.3, -2.25, ant) if p < 0.22 else lerpf(-2.25, 1.25, hitp)
			arm_r.rotation = Vector3(sw3, 0.0, -0.2)
			arm_l.rotation = Vector3(0.55 - 0.45 * hitp, 0.0, 0.32)
			hips.rotation = Vector3(-0.22 * ant + 0.3 * hitp * (1.0 - follow * 0.65), 0.0, 0.0)
			hips.position = Vector3(0, 0.92 - 0.07 * hitp + 0.05 * ant, 0)
			leg_l.rotation = Vector3(0.34 * hitp, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.46 * hitp, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.1 + 0.16 * hitp, 0.0, 0.0)
		return
	# locomotion + idle breathing
	var stride: float = anim_t * (7.5 + 4.2 * run)
	var sw: float = sin(stride) * 0.74 * run
	if leg_l != hips:
		leg_l.rotation = Vector3(sw, 0.0, 0.0)
		leg_r.rotation = Vector3(-sw, 0.0, 0.0)
	var breathe: float = sin(anim_t * 1.9)
	var arm_sw: float = cos(anim_t * (7.5 + 4.2 * run)) * 0.5 * run
	arm_l.rotation = Vector3(arm_sw + breathe * 0.035, 0.0, 0.09 + breathe * 0.02)
	arm_r.rotation = Vector3(-arm_sw * 0.7 - 0.28 + breathe * 0.035, 0.0, -0.1 - breathe * 0.02)
	var bob: float = absf(sin(stride)) * 0.075 * run + breathe * 0.014
	var lean: float = -0.15 * run - 0.02 * breathe
	var bank: float = 0.0
	if run > 0.2:
		var side: Vector3 = Vector3(facing().z, 0.0, -facing().x)
		bank = clamp(vel.dot(side) / max(speed, 0.1), -1.0, 1.0) * 0.13
	hips.rotation = Vector3(lean, 0.0, bank)
	hips.position = Vector3(0, 0.92 + bob, 0)
	if head != null:
		head.rotation = Vector3(0.05 * run - 0.025 * breathe, 0.0, -bank * 0.55)
