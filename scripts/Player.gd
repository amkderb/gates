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
var atk_lunge: Vector3 = Vector3.ZERO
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
var trail_prev: Vector3 = Vector3.ZERO
var ghost_flip: bool = false
var ult_pose_t: float = 0.0
# 3.2: cast wind-up, ultimate finisher pose and sequence lock
var cast_t: float = 0.0
var cast_dur: float = 0.26
var cast_style: String = ""
var ult_finish_t: float = 0.0
var ult_finish_dur: float = 0.72
var ult_lock: bool = false

func setup(main_ref) -> void:
	main = main_ref
	var wk: String = "worn"
	if main != null and main.has_method("weapon_visual_kind"):
		wk = str(main.weapon_visual_kind())
	model = Models.build_hunter(Color(0.35, 0.9, 1.0), wk)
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
	if not alive or ult_lock or attack_cd > 0.0 or dodge_t > 0.0:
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
	# small forward lunge on the strike (combo 2 lunges furthest)
	atk_lunge = facing() * (3.6 + 1.7 * float(combo))
	main.on_player_attack(self)
	return true

func try_dodge() -> void:
	if not alive or ult_lock or dodge_cd > 0.0 or dodge_t > 0.0:
		return
	dodge_cd = 0.8
	dodge_t = 0.2
	dodge_anim = 0.24
	invuln = max(invuln, 0.30)
	trail_prev = global_position
	ghost_t = 0.0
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
	if cast_t > 0.0:
		cast_t = max(0.0, cast_t - delta)
	if ult_finish_t > 0.0:
		ult_finish_t = max(0.0, ult_finish_t - delta)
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
	if ult_lock:
		mv = Vector2.ZERO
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
				var gp: Vector3 = Vector3(global_position.x, 0.55, global_position.z)
				var tp: Vector3 = Vector3(trail_prev.x, 0.55, trail_prev.z)
				main.fx_dodge_trail(gp, tp)
				trail_prev = global_position
				ghost_flip = not ghost_flip
				if ghost_flip:
					main.fx_dodge_ghost(global_position, rotation.y)
	else:
		if dir.length() > 0.15 and not ult_lock:
			dir = dir.normalized()
			var spd: float = speed * (1.25 if bloodlust_t > 0.0 else 1.0) * (0.72 if chill_t > 0.0 else 1.0) * (0.35 if cast_t > 0.0 else 1.0)
			vel = vel.lerp(dir * spd, clamp(12.0 * delta, 0.0, 1.0))
			rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(14.0 * delta, 0.0, 1.0))
		else:
			vel = vel.lerp(Vector3.ZERO, clamp(10.0 * delta, 0.0, 1.0))
		var before2: Vector3 = global_position
		global_position += (vel + knock + atk_lunge) * delta
		moved_total += before2.distance_to(global_position)
	atk_lunge = atk_lunge.lerp(Vector3.ZERO, clamp(11.0 * delta, 0.0, 1.0))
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

func _ease_out(t: float) -> float:
	var c: float = clamp(t, 0.0, 1.0)
	return 1.0 - (1.0 - c) * (1.0 - c) * (1.0 - c)

func _ease_in(t: float) -> float:
	var c: float = clamp(t, 0.0, 1.0)
	return c * c * c

func _smooth(t: float) -> float:
	var c: float = clamp(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)

func _animate(delta: float) -> void:
	var run: float = clamp(vel.length() / max(speed, 0.1), 0.0, 1.0)
	var arm_r: Node3D = model["arm_r"]
	var arm_l: Node3D = model["arm_l"]
	var leg_l: Node3D = model["leg_l"]
	var leg_r: Node3D = model["leg_r"]
	var hips: Node3D = model["hips"]
	var head: Node3D = model["head"]
	if ult_finish_t > 0.0:
		# finisher: lift off with both hands on the blade, then crash it down
		var up: float = 1.0 - clamp(ult_finish_t / max(ult_finish_dur, 0.01), 0.0, 1.0)
		if up < 0.42:
			var w: float = _ease_out(up / 0.42)
			hips.rotation = Vector3(-0.34 * w, 0.0, 0.0)
			hips.position = Vector3(0.0, 0.92 + 0.16 * w, 0.0)
			arm_r.rotation = Vector3(-2.75 * w, 0.0, -0.15 - 0.35 * w)
			arm_l.rotation = Vector3(-2.3 * w, 0.0, 0.25 + 0.45 * w)
			leg_l.rotation = Vector3(0.55 * w, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.35 * w, 0.0, 0.0)
			if head != null:
				head.rotation = Vector3(-0.36 * w, 0.0, 0.0)
		else:
			var st: float = clamp((up - 0.42) / 0.22, 0.0, 1.0)
			var hold: float = clamp((up - 0.64) / 0.36, 0.0, 1.0)
			var down: float = _ease_in(st)
			var settle: float = _smooth(hold)
			hips.rotation = Vector3(lerpf(-0.34, 0.42, down) * (1.0 - 0.35 * settle), 0.0, 0.0)
			hips.position = Vector3(0.0, 0.92 + 0.16 * (1.0 - down) - 0.2 * down, 0.0)
			arm_r.rotation = Vector3(lerpf(-2.75, 1.28, down) + 0.04 * settle, 0.0, -0.15 - 0.2 * down)
			arm_l.rotation = Vector3(lerpf(-2.3, 1.05, down), 0.0, 0.25 + 0.2 * down)
			leg_l.rotation = Vector3(lerpf(0.55, 0.62, down), 0.0, 0.0)
			leg_r.rotation = Vector3(lerpf(-0.35, -0.5, down), 0.0, 0.0)
			if head != null:
				head.rotation = Vector3(lerpf(-0.36, 0.3, down), 0.0, 0.0)
		return
	if cast_t > 0.0:
		# skill wind-up: coil back with the blade, then punch it forward as the skill fires
		var cp: float = 1.0 - clamp(cast_t / max(cast_dur, 0.01), 0.0, 1.0)
		if cp < 0.55:
			var w2: float = _ease_out(cp / 0.55)
			hips.rotation = Vector3(0.14 * w2, 0.32 * w2, 0.0)
			hips.position = Vector3(0.0, 0.92 - 0.08 * w2, 0.0)
			arm_r.rotation = Vector3(0.55 * w2, 0.4 * w2, -0.75 * w2 - 0.15)
			arm_l.rotation = Vector3(-1.25 * w2, 0.0, 0.55 * w2 + 0.1)
			leg_l.rotation = Vector3(0.22 * w2, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.3 * w2, 0.0, 0.0)
			if head != null:
				head.rotation = Vector3(-0.12 * w2, -0.25 * w2, 0.0)
		else:
			var r2: float = _ease_out((cp - 0.55) / 0.45)
			hips.rotation = Vector3(0.14 - 0.36 * r2, 0.32 - 0.7 * r2, 0.0)
			hips.position = Vector3(0.0, 0.92 - 0.08 + 0.04 * r2, 0.0)
			arm_r.rotation = Vector3(0.55 - 2.2 * r2, 0.4 - 0.6 * r2, -0.75 + 0.55 * r2)
			arm_l.rotation = Vector3(-1.25 + 1.75 * r2, 0.0, 0.55 - 0.3 * r2)
			leg_l.rotation = Vector3(0.22 + 0.2 * r2, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.3 - 0.14 * r2, 0.0, 0.0)
			if head != null:
				head.rotation = Vector3(-0.12 + 0.16 * r2, -0.25 + 0.5 * r2, 0.0)
		return
	if ult_pose_t > 0.0:
		ult_pose_t -= delta
		var up2: float = clamp(1.0 - ult_pose_t / 1.25, 0.0, 1.0)
		var rise: float = sin(clamp(up2 * 1.65, 0.0, 1.0) * PI * 0.5)
		hips.rotation = Vector3(-0.3 * rise, 0.0, 0.0)
		hips.position = Vector3(0, 0.92 - 0.17 * rise + 0.09 * sin(up2 * PI), 0)
		arm_r.rotation = Vector3(-2.8 * rise, 0.0, -0.1 - 0.4 * rise)
		arm_l.rotation = Vector3(-1.2 * rise, 0.0, 0.1 + 0.85 * rise)
		leg_l.rotation = Vector3(0.44 * rise, 0.0, 0.0)
		leg_r.rotation = Vector3(-0.44 * rise, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.38 * rise, 0.0, 0.0)
		return
	if dodge_anim > 0.0:
		# full forward roll with a tight tuck
		dodge_anim -= delta
		var dp: float = clamp(1.0 - dodge_anim / 0.24, 0.0, 1.0)
		var roll: float = _smooth(dp)
		var tuck: float = sin(dp * PI)
		hips.rotation = Vector3(-TAU * roll, 0.0, 0.0)
		hips.position = Vector3(0.0, 0.92 + 0.24 * tuck, 0.0)
		leg_l.rotation = Vector3(1.15 * tuck, 0.0, 0.0)
		leg_r.rotation = Vector3(1.15 * tuck, 0.0, 0.0)
		arm_l.rotation = Vector3(-0.9 * tuck, 0.0, 0.32 * tuck)
		arm_r.rotation = Vector3(-1.0 * tuck, 0.0, -0.32 * tuck)
		if head != null:
			head.rotation = Vector3(0.35 * tuck, 0.0, 0.0)
		return
	if attack_anim > 0.0:
		attack_anim -= delta
		var p: float = 1.0 - clamp(attack_anim / max(attack_dur, 0.01), 0.0, 1.0)
		# phases: anticipation (0..0.2), strike (0.2..0.55), follow-through (0.55..1.0)
		var ant: float = 0.0
		var hitp: float = 0.0
		var follow: float = 0.0
		if p < 0.2:
			ant = _ease_out(p / 0.2)
		elif p < 0.55:
			hitp = _ease_out((p - 0.2) / 0.35)
		else:
			hitp = 1.0
			follow = _smooth((p - 0.55) / 0.45)
		var hit_arc: float = sin(clamp(hitp, 0.0, 1.0) * PI)
		if attack_style == 1:
			# horizontal right-to-left sweep
			var sweep: float = lerpf(-0.55, 1.25, ant) if p < 0.2 else lerpf(1.25, -1.5, hitp)
			arm_r.rotation = Vector3(0.3 - 0.95 * hit_arc, sweep * 0.44, -1.15 + 0.35 * hit_arc)
			arm_l.rotation = Vector3(0.25, 0.0, 0.6 - 0.2 * hit_arc)
			hips.rotation = Vector3(-0.1 * hit_arc + 0.04 * follow, (0.42 * ant - 0.9 * hitp) * (1.0 - 0.45 * follow), 0.0)
			hips.position = Vector3(0, 0.92 + 0.02 * hit_arc - 0.05 * follow, 0)
			leg_l.rotation = Vector3(0.36 * hitp, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.36 * hitp, 0.0, 0.0)
		elif attack_style == 2:
			# rising diagonal slash with a light hop
			var sw2: float = lerpf(0.45, -2.45, ant) if p < 0.2 else lerpf(-2.45, 1.2, hitp)
			arm_r.rotation = Vector3(sw2, 0.0, -0.35 - 0.3 * hit_arc)
			arm_l.rotation = Vector3(0.45 - 0.75 * hitp, 0.0, 0.35 + 0.25 * hit_arc)
			hips.rotation = Vector3(-0.22 * hit_arc + 0.1 * hitp * (1.0 - follow), (0.32 * ant - 0.8 * hitp) * (1.0 - 0.5 * follow), 0.0)
			hips.position = Vector3(0, 0.92 + 0.24 * hit_arc * (1.0 - follow * 0.7) - 0.04 * follow, 0)
			leg_l.rotation = Vector3(0.48 * hit_arc, 0.0, 0.0)
			leg_r.rotation = Vector3(0.48 * hit_arc, 0.0, 0.0)
		else:
			# overhead chop: wind up high, slam down
			var sw3: float = lerpf(0.35, -2.3, ant) if p < 0.2 else lerpf(-2.3, 1.3, hitp)
			arm_r.rotation = Vector3(sw3, 0.0, -0.2 - 0.12 * hit_arc)
			arm_l.rotation = Vector3(0.55 - 0.5 * hitp, 0.0, 0.32)
			hips.rotation = Vector3(-0.24 * ant + 0.32 * hitp * (1.0 - follow * 0.65), -0.16 * ant + 0.2 * hitp, 0.0)
			hips.position = Vector3(0, 0.92 - 0.09 * hitp + 0.06 * ant + 0.03 * follow, 0)
			leg_l.rotation = Vector3(0.36 * hitp, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.48 * hitp, 0.0, 0.0)
		if head != null:
			head.rotation = Vector3(-0.1 + 0.18 * hitp - 0.05 * follow, 0.0, 0.0)
		return
	# locomotion + idle breathing
	var stride: float = anim_t * (7.5 + 4.2 * run)
	var sw: float = sin(stride) * 0.74 * run
	if leg_l != hips:
		leg_l.rotation = Vector3(sw, 0.0, 0.0)
		leg_r.rotation = Vector3(-sw, 0.0, 0.0)
	var breathe: float = sin(anim_t * 1.9)
	var arm_sw: float = cos(stride) * 0.55 * run
	arm_l.rotation = Vector3(arm_sw + breathe * 0.035, 0.0, 0.09 + breathe * 0.02)
	arm_r.rotation = Vector3(-arm_sw * 0.7 - 0.28 + breathe * 0.035, 0.0, -0.1 - breathe * 0.02)
	var bob: float = absf(sin(stride)) * 0.075 * run + breathe * 0.014
	var lean: float = -0.15 * run - 0.02 * breathe
	var bank: float = 0.0
	if run > 0.2:
		var side: Vector3 = Vector3(facing().z, 0.0, -facing().x)
		bank = clamp(vel.dot(side) / max(speed, 0.1), -1.0, 1.0) * 0.13
	hips.rotation = Vector3(lean, sin(stride) * 0.07 * run, bank + sin(anim_t * 0.7) * 0.015 * (1.0 - run))
	hips.position = Vector3(0, 0.92 + bob, 0)
	if head != null:
		head.rotation = Vector3(0.05 * run - 0.025 * breathe, sin(anim_t * 0.45) * 0.12 * (1.0 - run), -bank * 0.55)
