extends Node3D

const Models = preload("res://scripts/Models.gd")
const Fx = preload("res://scripts/Fx.gd")
const Combat = preload("res://scripts/Combat.gd")

# 7.5: hooded magi trial nerf (slower, weaker, shorter-range bolts with spread)
const MAGI_SHOOT_CD_INIT := 2.6
const MAGI_SHOOT_CD := 3.2
const MAGI_FIRE_RANGE := 10.0
const MAGI_BOLT_SPEED := 7.0
const MAGI_BOLT_SPEED_TEST := 5.0
const MAGI_BOLT_DMG := 0.5
const MAGI_BOLT_LIFE := 2.0
const MAGI_BOLT_SPREAD := 0.12

var main = null
var kind: String = "melee"
var mp_frozen: bool = false
var mp_net_id: int = 0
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
var blink_cd: float = 2.4
var boss_skill_cd: float = 5.0
var hp_bar: Node3D = null
var hp_fill: MeshInstance3D = null
var dead_t: float = 0.0
var hips_base: Vector3 = Vector3(0, 0.92, 0)
var can_lean: bool = true
var status_pose: bool = false
var name_str: String = ""
var boss_kind: String = "chief"
# 7.0: true for the knight puppets summoned by the trial magi (no XP, no bonus points)
var puppet: bool = false
var charge_wind: float = 0.0
var charge_t: float = 0.0
var charge_dir: Vector3 = Vector3.ZERO
var charge_hit: bool = false
var add_cd: float = 8.0
var enraged: bool = false
var recoil_t: float = 0.0
var cast_style: String = ""
var is_elite: bool = false
var passive: bool = false
var phase: int = 1
var elite_ring: MeshInstance3D = null
var slam_t: float = 0.0
var slam_radius: float = 0.0
var slam_dmg: float = 0.0
var stun_t: float = 0.0
# 3.5: elite affixes
var affix: String = ""
var shield_hp: float = 0.0
var vamp: bool = false
# 3.9: elites rage at 35% hp; shielded elites regen their shield when left alone
var elite_rage: bool = false
var shield_max: float = 0.0
# 4.8: hidden elites stay veiled until PER finds them or they strike
var veiled: bool = false
# 4.0: element, break gauge and status effects
var element: String = "none"
var weak_el: String = ""
var resist_el: String = ""
var brk_max: float = 0.0
var brk_val: float = 0.0
var broken_t: float = 0.0
var air_t: float = 0.0
var kd_t: float = 0.0
var burn_t: float = 0.0
var burn_dps: float = 0.0
var burn_tick: float = 0.0
var death_prompt_done: bool = false
var collapse_prompt_done: bool = false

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
		boss_kind = str(main.gate.get("boss_kind", "chief"))
		model = Models.build_boss_variant(boss_kind, glow)
		Models.add_outlines(model["root"], 0.02)
		name_str = str(main.gate.get("boss", "Gate Boss"))
	elif kind == "ranged":
		var robe_col: Color = main.gate.get("enemy_robe", Color(0.35, 0.2, 0.55))
		model = Models.build_shaman(robe_col, accent, "caster")
		name_str = "Gate Shaman"
	elif kind == "caster":
		var robe_c: Color = main.gate.get("enemy_robe", Color(0.35, 0.2, 0.55))
		model = Models.build_shaman(robe_c.lightened(0.3), accent, "seer")
		name_str = "Gate Caster"
	elif kind == "brute":
		var skin_b: Color = main.gate.get("enemy_skin", Color(0.28, 0.55, 0.3))
		model = Models.build_goblin(skin_b.darkened(0.12), Color(1.0, 0.45, 0.2), "brute")
		name_str = "Gate Brute"
		model["root"].scale = Vector3(1.55, 1.55, 1.55)
		model["height"] = float(model.get("height", 1.3)) * 1.55
	elif kind == "assassin":
		var skin_a: Color = main.gate.get("enemy_skin", Color(0.28, 0.55, 0.3)).darkened(0.72)
		model = Models.build_goblin(skin_a, Color(1.0, 0.2, 0.28), "assassin")
		name_str = "Shadow Assassin"
		model["root"].scale = Vector3(0.86, 0.86, 0.86)
		model["height"] = float(model.get("height", 1.3)) * 0.86
	elif kind == "wraith":
		var robe_w: Color = main.gate.get("enemy_robe", Color(0.35, 0.2, 0.55)).lightened(0.55)
		model = Models.build_shaman(robe_w, Color(0.75, 0.95, 1.0), "wraith")
		name_str = "Storm Wraith"
		model["root"].scale = Vector3(1.08, 1.08, 1.08)
		model["height"] = float(model.get("height", 1.3)) * 1.08
	elif kind == "knight":
		var skin_k: Color = main.gate.get("enemy_skin", Color(0.28, 0.55, 0.3)).darkened(0.45)
		model = Models.build_goblin(skin_k, Color(1.0, 0.85, 0.3), "knight")
		name_str = "Gate Knight"
		model["root"].scale = Vector3(1.28, 1.28, 1.28)
		model["height"] = float(model.get("height", 1.3)) * 1.28
	elif kind == "specter":
		var robe_s: Color = main.gate.get("enemy_robe", Color(0.35, 0.2, 0.55)).darkened(0.4)
		model = Models.build_shaman(robe_s, Color(0.85, 0.75, 1.0), "specter")
		name_str = "Gate Specter"
		model["root"].scale = Vector3(0.95, 0.95, 0.95)
		model["height"] = float(model.get("height", 1.3)) * 0.95
	elif kind == "seer":
		var robe_e: Color = main.gate.get("enemy_robe", Color(0.35, 0.2, 0.55)).lightened(0.18)
		model = Models.build_shaman(robe_e, Color(0.55, 0.95, 1.0), "seer")
		name_str = "Gate Seer"
	elif kind == "summoner":
		var robe_u: Color = main.gate.get("enemy_robe", Color(0.35, 0.2, 0.55)).darkened(0.08)
		model = Models.build_shaman(robe_u, Color(1.0, 0.55, 0.25), "summoner")
		name_str = "Gate Summoner"
		model["root"].scale = Vector3(1.12, 1.12, 1.12)
		model["height"] = float(model.get("height", 1.3)) * 1.12
	elif kind == "magi":
		# 7.0: the hooded magi of the job change trial (dark hood, red sigil)
		var robe_m: Color = Color(0.09, 0.08, 0.13)
		model = Models.build_shaman(robe_m, Color(0.85, 0.25, 0.22), "magi")
		name_str = "Hooded Magus"
		model["root"].scale = Vector3(1.02, 1.02, 1.02)
		model["height"] = float(model.get("height", 1.3)) * 1.02
	elif kind == "serpent":
		model = Models.build_boss_variant("serpent", Color(0.5, 0.95, 0.35))
		name_str = "Giant Serpent"
		model["root"].scale = Vector3(0.85, 0.85, 0.85)
		model["height"] = 1.85 * 0.85
	elif kind == "wyvern":
		model = Models.build_boss_variant("wyvern", Color(0.72, 0.5, 1.0))
		name_str = "Wyvern"
		model["root"].scale = Vector3(0.8, 0.8, 0.8)
		model["height"] = 1.85 * 0.8
	elif kind == "reaper":
		var robe_r: Color = main.gate.get("enemy_robe", Color(0.35, 0.2, 0.55)).darkened(0.62)
		model = Models.build_shaman(robe_r, Color(0.88, 0.35, 0.4), "reaper")
		name_str = "Gate Reaper"
		model["root"].scale = Vector3(1.02, 1.02, 1.02)
		model["height"] = float(model.get("height", 1.3)) * 1.02
	else:
		var skin: Color = main.gate.get("enemy_skin", Color(0.28, 0.55, 0.3))
		model = Models.build_goblin(skin, Color(1.0, 0.32, 0.22), "scout")
		name_str = "Goblin Scout"
	add_child(model["root"])
	# 5.4: slight per-instance colour/roughness jitter so a wave isn't identical clones
	if model.has("mats"):
		Models.jitter_mats(model["mats"], randf(), 0.08)
	var hips: Node3D = model["hips"]
	hips_base = hips.position
	can_lean = hips != model["leg_l"]

	# 3.5: tower floors scale through endless_scale only, not the gate index
	var stat_gate: int = gate_idx
	if main != null and bool(main.get("tower")):
		stat_gate = 0
	# 3.8: difficulty comes from enemy strength as you progress, not wave count
	var gm: float = 1.0 + float(stat_gate) * 0.45 + 0.022 * float(stat_gate * stat_gate)
	if boss:
		max_hp = 230.0 + float(stat_gate) * 100.0 + 4.0 * float(stat_gate * stat_gate)
		atk = 18.0 + float(stat_gate) * 5.5 + 0.2 * float(stat_gate * stat_gate)
		speed = 2.7
		reach = 2.9
		boss_skill_cd = 4.5
		if boss_kind == "behemoth":
			max_hp *= 1.25
			speed = 2.2
			reach = 3.1
		elif boss_kind == "igris":
			# 7.0: Blood-Red Commander Igris - fast greatsword knight
			max_hp *= 1.15
			speed = 3.1
			reach = 3.0
		elif boss_kind == "echo":
			max_hp *= 0.9
			speed = 3.1
		elif boss_kind == "monarch":
			max_hp *= 1.2
			speed = 2.9
		elif boss_kind == "emperor":
			max_hp *= 1.5
			speed = 3.0
			reach = 3.1
		elif boss_kind == "cardinal":
			max_hp *= 1.15
			speed = 2.8
			reach = 3.0
		elif boss_kind == "colossus":
			max_hp *= 1.35
			speed = 2.1
			reach = 3.2
		elif boss_kind == "tyrant":
			max_hp *= 1.2
			speed = 3.1
			reach = 3.1
		elif boss_kind == "seraph":
			max_hp *= 1.1
			speed = 3.3
			reach = 2.9
		elif boss_kind == "architect":
			max_hp *= 1.3
			speed = 3.0
			reach = 3.0
		elif boss_kind == "absolute":
			max_hp *= 1.6
			speed = 3.2
			reach = 3.1
		elif boss_kind == "serpent":
			max_hp *= 1.25
			speed = 3.4
			reach = 3.0
		elif boss_kind == "wyvern":
			max_hp *= 0.95
			speed = 3.8
			reach = 3.0
		elif boss_kind == "stone_colossus":
			max_hp *= 1.35
			speed = 2.1
			reach = 3.2
	elif kind == "ranged":
		max_hp = 46.0 * gm
		atk = 7.0 * gm
		speed = 2.7
		reach = 7.0
		shoot_cd = 1.6
	elif kind == "caster":
		max_hp = 40.0 * gm
		atk = 8.0 * gm
		speed = 2.5
		reach = 8.0
		shoot_cd = 1.9
	elif kind == "brute":
		max_hp = 105.0 * gm
		atk = 13.0 * gm
		speed = 2.3
		reach = 2.4
	elif kind == "assassin":
		max_hp = 34.0 * gm
		atk = 14.0 * gm
		speed = 4.5 + float(stat_gate) * 0.08
		reach = 1.8
	elif kind == "wraith":
		max_hp = 38.0 * gm
		atk = 10.0 * gm
		speed = 3.4 + float(stat_gate) * 0.06
		reach = 7.5
		shoot_cd = 1.5
	elif kind == "knight":
		max_hp = 135.0 * gm
		atk = 15.0 * gm
		speed = 2.4
		reach = 2.3
	elif kind == "specter":
		max_hp = 42.0 * gm
		atk = 15.0 * gm
		speed = 4.7 + float(stat_gate) * 0.07
		reach = 1.8
	elif kind == "seer":
		max_hp = 50.0 * gm
		atk = 9.0 * gm
		speed = 2.6
		reach = 8.0
		shoot_cd = 1.6
	elif kind == "summoner":
		max_hp = 72.0 * gm
		atk = 8.0 * gm
		speed = 2.3
		reach = 7.5
		shoot_cd = 2.2
	elif kind == "magi":
		max_hp = 95.0 * gm
		atk = 9.0 * gm
		speed = 2.1
		reach = 8.0
		shoot_cd = MAGI_SHOOT_CD_INIT
	elif kind == "serpent":
		max_hp = 120.0 * gm
		atk = 14.0 * gm
		speed = 3.0
		reach = 2.4
		shoot_cd = 2.4
	elif kind == "wyvern":
		max_hp = 74.0 * gm
		atk = 12.0 * gm
		speed = 3.6 + float(stat_gate) * 0.05
		reach = 7.0
		shoot_cd = 1.9
	elif kind == "reaper":
		max_hp = 46.0 * gm
		atk = 16.0 * gm
		speed = 5.0 + float(stat_gate) * 0.09
		reach = 1.8
		blink_cd = 2.0
	else:
		max_hp = 55.0 * gm
		atk = 8.0 * gm
		speed = 3.3 + float(stat_gate) * 0.1
		reach = 1.9
	max_hp *= 1.55
	atk *= 1.32
	speed *= 1.08 * (1.0 + 0.02 * float(stat_gate))
	if main != null:
		var dh: float = 1.0
		var da: float = 1.0
		if main.has_method("difficulty_hp_mult"):
			dh = float(main.difficulty_hp_mult())
			da = float(main.difficulty_atk_mult())
		max_hp *= dh
		atk *= da
		if main.has_method("challenge_ehp"):
			max_hp *= float(main.challenge_ehp())
			atk *= float(main.challenge_eatk())
			speed *= float(main.challenge_espd())
		if main.endless or bool(main.get("tower")):
			var em: float = float(main.endless_scale())
			max_hp *= em
			atk *= lerpf(1.0, em, 0.6)
			speed *= lerpf(1.0, em, 0.25)
		if bool(main.get("tower")) and boss:
			max_hp *= 1.0 + 0.006 * float(int(main.get("tower_cur")))
	if main != null and main.has_method("endless_curse_id"):
		var cid: String = main.endless_curse_id()
		if cid == "frenzy":
			speed *= 1.18
		if cid == "onslaught" and boss:
			boss_skill_cd *= 0.8
	if main != null and main.test_mode:
		max_hp *= 0.45
		atk *= 0.32
		speed *= 0.75
		if (kind == "ranged" or kind == "caster" or kind == "wraith" or kind == "seer" or kind == "summoner" or kind == "magi") and not boss:
			reach = 2.0
	hp = max_hp
	element = Combat.gate_element(gate_idx)
	weak_el = Combat.weak_of(element)
	resist_el = Combat.resist_of(element)
	if boss:
		brk_max = 100.0 + float(stat_gate) * 14.0

	if not boss:
		hp_bar = Node3D.new()
		hp_bar.position = Vector3(0, float(model["height"]) + 0.35, 0)
		add_child(hp_bar)
		var bgm: StandardMaterial3D = Models.mat(Color(0.02, 0.02, 0.03, 1), Color(0, 0, 0), 0.0, 1.0, 0.0, 0.85, true)
		bgm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		var ehp_col: Color = Color(0.95, 0.25, 0.25, 1)
		if main != null and main.has_method("acc_enemy_hp_color"):
			ehp_col = main.acc_enemy_hp_color()
		var fgm: StandardMaterial3D = Models.mat(ehp_col, Color(ehp_col.r * 0.9, ehp_col.g * 0.6, ehp_col.b * 0.6), 1.4, 1.0, 0.0, 1.0, true)
		fgm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		Models.add_quad(hp_bar, Vector2(0.98, 0.12), bgm, Vector3.ZERO)
		hp_fill = Models.add_quad(hp_bar, Vector2(0.92, 0.08), fgm, Vector3(0, 0, 0.01))
		hp_fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func make_elite() -> void:
	if boss or is_elite:
		return
	is_elite = true
	brk_max = 70.0
	max_hp *= 1.6
	atk *= 1.3
	hp = max_hp
	speed *= 1.05
	# 3.5: one of three elite affixes - each changes how the fight plays
	var ring_col: Color = Color(1.0, 0.82, 0.32)
	var roll: float = randf()
	if roll < 0.34:
		affix = "fierce"
		atk *= 1.12
		speed *= 1.22
		name_str = "Fierce " + name_str
		ring_col = Color(1.0, 0.48, 0.22)
	elif roll < 0.67:
		affix = "vampiric"
		vamp = true
		name_str = "Vampiric " + name_str
		ring_col = Color(0.92, 0.3, 0.55)
	else:
		affix = "shielded"
		shield_hp = max_hp * 0.35
		shield_max = shield_hp
		name_str = "Shielded " + name_str
		ring_col = Color(0.45, 0.85, 1.0)
	var r: Node3D = model["root"]
	r.scale = Vector3(r.scale.x * 1.15, r.scale.y * 1.15, r.scale.z * 1.15)
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = 0.32
	tm.outer_radius = 0.5
	tm.rings = 18
	tm.ring_segments = 8
	elite_ring = MeshInstance3D.new()
	elite_ring.mesh = tm
	elite_ring.material_override = Models.mat(ring_col, ring_col, 2.2, 0.35, 0.5, 1.0, true)
	elite_ring.position = Vector3(0, float(model["height"]) * 1.15 + 0.55, 0)
	elite_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(elite_ring)
	if hp_bar != null:
		hp_bar.position = Vector3(0, float(model["height"]) * 1.15 + 0.35, 0)

func make_hidden_elite() -> void:
	# 4.8: an elite that stays invisible until PER detects it or it strikes
	if not is_elite or veiled:
		return
	veiled = true
	var r: Node3D = model["root"]
	if is_instance_valid(r):
		r.visible = false
	if elite_ring != null and is_instance_valid(elite_ring):
		elite_ring.visible = false
	if hp_bar != null and is_instance_valid(hp_bar):
		hp_bar.visible = false

func unveil(reason: String = "strike") -> void:
	if not veiled:
		return
	veiled = false
	var r: Node3D = model["root"]
	if is_instance_valid(r):
		r.visible = true
	if elite_ring != null and is_instance_valid(elite_ring):
		elite_ring.visible = true
	if hp_bar != null and is_instance_valid(hp_bar) and alive:
		hp_bar.visible = true
	if main != null and main.world != null:
		Fx.ring_pulse(main.world, global_position, Color(0.6, 0.9, 1.0), 2.0, 0.35)
	_dbg("[GATES] HIDDEN_UNVEIL %s" % reason)

func _lead_mult() -> float:
	if main != null and main.has_method("perception_lead_mult"):
		return float(main.perception_lead_mult())
	return 1.0

func _update_hp_bar() -> void:
	if hp_fill == null or not is_instance_valid(hp_fill):
		return
	var ratio: float = clamp(hp / max_hp, 0.0, 1.0)
	hp_fill.scale.x = max(ratio, 0.001)
	hp_fill.position.x = -(1.0 - ratio) * 0.46

func take_damage(dmg: float, crit: bool, from_pos: Vector3, source: String = "player") -> void:
	if not alive:
		return
	if veiled:
		unveil("hit")
	if broken_t > 0.0:
		dmg *= 1.5
	if air_t > 0.0:
		dmg *= 1.15
	if shield_hp > 0.0:
		var absorbed: float = min(shield_hp, dmg)
		shield_hp -= absorbed
		dmg -= absorbed
		if shield_hp <= 0.0:
			hit_flash = 0.32
			if main != null and main.world != null:
				Fx.ring_pulse(main.world, global_position + Vector3(0, 1.0, 0), Color(0.5, 0.86, 1.0), 2.4, 0.4)
			_dbg("[GATES] SHIELD_BREAK")
		if dmg <= 0.0:
			_update_hp_bar()
			return
	hp -= dmg
	hit_flash = 0.4
	recoil_t = 0.16
	var kd: Vector3 = global_position - from_pos
	kd.y = 0.0
	if kd.length() > 0.05:
		knock += kd.normalized() * (1.4 if boss else 4.5)
	_update_hp_bar()
	if boss and hp > 0.0:
		if phase == 1 and hp <= max_hp * 0.66:
			phase = 2
			_enrage()
		elif phase == 2 and hp <= max_hp * 0.33:
			phase = 3
			_phase3()
	main.on_enemy_hit(self, dmg, crit, source)
	if hp > 0.0 and not boss and not passive and not death_prompt_done and hp <= max_hp * 0.18 and main != null and main.has_method("open_counter"):
		death_prompt_done = true
		main.open_counter(self, 0.85, "death")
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

func apply_burn(dur: float, dps: float) -> void:
	if burn_t <= 0.0:
		burn_tick = 0.25
	burn_t = max(burn_t, dur)
	burn_dps = max(burn_dps, dps)

func apply_stun(dur: float) -> void:
	if boss:
		dur *= 0.45
	stun_t = max(stun_t, dur)
	if stun_t >= 0.75 and not collapse_prompt_done and main != null and main.has_method("open_counter"):
		collapse_prompt_done = true
		main.open_counter(self, 0.85, "collapse")

func apply_air(dur: float) -> void:
	if boss:
		dur *= 0.4
	air_t = max(air_t, dur)
	stun_t = max(stun_t, air_t)

func apply_knockdown(dur: float) -> void:
	if boss:
		dur *= 0.45
	kd_t = max(kd_t, dur)
	stun_t = max(stun_t, kd_t)

func add_break(amount: float) -> void:
	if brk_max <= 0.0 or not alive or broken_t > 0.0:
		return
	brk_val += amount
	if brk_val >= brk_max:
		brk_val = 0.0
		broken_t = 2.6
		stun_t = max(stun_t, 2.6)
		cancel_heavy()
		if main != null and main.has_method("on_enemy_break"):
			main.on_enemy_break(self)

func cancel_heavy() -> void:
	# 3.3: a QTE counter breaks the telegraphed heavy attack before it lands
	slam_t = 0.0
	slam_radius = 0.0
	slam_dmg = 0.0
	charge_wind = 0.0
	charge_t = 0.0
	charge_hit = false
	windup_t = 0.0
	attack_anim = 0.0
	attack_cd = max(attack_cd, 1.8)
	boss_skill_cd = max(boss_skill_cd, 3.2)

func _process(delta: float) -> void:
	if mp_frozen:
		return
	anim_t += delta
	if elite_ring != null and is_instance_valid(elite_ring):
		elite_ring.rotation.y += delta * 2.4
	if veiled and alive and main != null and main.player != null and is_instance_valid(main.player):
		var vd: float = 1.5
		if main.has_method("perception_detect_radius"):
			vd = float(main.perception_detect_radius())
		if global_position.distance_to(main.player.global_position) <= vd:
			unveil("per")
	if boss and main != null and float(main.boss_intro_t) > 0.0 and alive:
		_animate(delta)
		return
	if dead:
		dead_t += delta
		var r: Node3D = model["root"]
		r.rotation_degrees.x = move_toward(r.rotation_degrees.x, -84.0, 280.0 * delta)
		# 4.1: a fallen boss is kept on the ground until ARISE has raised its shadow
		var held: bool = false
		if boss and main != null and main.has_method("holds_boss_corpse"):
			held = bool(main.holds_boss_corpse(self))
		if dead_t > 0.8 and not held:
			r.position.y = move_toward(r.position.y, -1.8, 1.8 * delta)
		if dead_t > 1.5 and not held:
			queue_free()
		return
	attack_cd = max(0.0, attack_cd - delta)
	shoot_cd = max(0.0, shoot_cd - delta)
	blink_cd = max(0.0, blink_cd - delta)
	boss_skill_cd = max(0.0, boss_skill_cd - delta)
	if kind == "summoner" and not boss:
		add_cd = max(0.0, add_cd - delta)
	if boss:
		if charge_wind > 0.0:
			charge_wind = max(0.0, charge_wind - delta)
			if charge_wind <= 0.0:
				charge_t = 0.6
				charge_hit = false
				if target != null and is_instance_valid(target):
					var td: Vector3 = target.global_position - global_position
					td.y = 0.0
					charge_dir = td.normalized() if td.length() > 0.01 else Vector3(0, 0, -1)
				else:
					charge_dir = Vector3(sin(rotation.y), 0.0, cos(rotation.y))
		if slam_t > 0.0:
			slam_t = max(0.0, slam_t - delta)
			if slam_t <= 0.0 and alive and main != null:
				main.do_boss_slam(self, slam_radius, slam_dmg)
				if main.audio != null:
					main.audio.play("slam", 0.95, 0.95)
		add_cd = max(0.0, add_cd - delta)
	if slow_t > 0.0:
		slow_t -= delta
	if fear_t > 0.0:
		fear_t -= delta
	if burn_t > 0.0 and alive:
		burn_t -= delta
		burn_tick -= delta
		if burn_tick <= 0.0:
			burn_tick = 0.45
			if main != null:
				main.damage_enemy(self, burn_dps * 0.45, false, global_position, "burn", false)
	if broken_t > 0.0:
		broken_t = max(0.0, broken_t - delta)
	if air_t > 0.0:
		air_t = max(0.0, air_t - delta)
	if kd_t > 0.0:
		kd_t = max(0.0, kd_t - delta)
		if kd_t <= 0.0 and not collapse_prompt_done and main != null and main.has_method("open_counter"):
			collapse_prompt_done = true
			main.open_counter(self, 0.9, "collapse")
	if hit_flash > 0.0:
		hit_flash = max(0.0, hit_flash - delta)
		Models.set_hit_tint(model["mats"], clamp(hit_flash / 0.4, 0.0, 1.0) * 0.6)
	if vamp and alive and hp < max_hp and hit_flash <= 0.0:
		hp = min(max_hp, hp + max_hp * 0.02 * delta)
		_update_hp_bar()
	if is_elite and alive and not elite_rage and hp <= max_hp * 0.35:
		# 3.9: cornered elite enrages
		elite_rage = true
		speed *= 1.2
		atk *= 1.18
		if main != null and main.world != null:
			Fx.ring_pulse(main.world, global_position, Color(1.0, 0.5, 0.3), 3.0, 0.45)
			Fx.ground_crack(main.world, global_position, Color(1.0, 0.55, 0.3), 2.4, 0.5)
		if elite_ring != null and is_instance_valid(elite_ring):
			elite_ring.material_override = Models.mat(Color(1.0, 0.45, 0.25), Color(1.0, 0.45, 0.25), 2.6, 0.35, 0.5, 1.0, true)
		_dbg("[GATES] ELITE_RAGE")
	if shield_max > 0.0 and alive and shield_hp < shield_max and hit_flash <= 0.0:
		shield_hp = min(shield_max, shield_hp + max_hp * 0.025 * delta)
	if recoil_t > 0.0:
		recoil_t = max(0.0, recoil_t - delta)
	if passive and alive:
		vel = Vector3.ZERO
		knock = knock.lerp(Vector3.ZERO, clamp(6.0 * delta, 0.0, 1.0))
		_animate(delta)
		return
	if stun_t > 0.0 or air_t > 0.0 or kd_t > 0.0:
		# staggered, airborne or knocked down: no AI, just slide to a stop
		stun_t = max(0.0, stun_t - delta)
		vel = vel.lerp(Vector3.ZERO, clamp(8.0 * delta, 0.0, 1.0))
		global_position += (vel + knock) * delta
		knock = knock.lerp(Vector3.ZERO, clamp(6.0 * delta, 0.0, 1.0))
		_animate(delta)
		return

	var vel_dir: Vector3 = Vector3.ZERO
	target = main.get_enemy_target(self)
	if target != null and is_instance_valid(target):
		var to: Vector3 = target.global_position - global_position
		to.y = 0.0
		var dist: float = to.length()
		var dir: Vector3 = to.normalized() if dist > 0.01 else Vector3.ZERO
		var spd: float = speed * (0.45 if slow_t > 0.0 else 1.0)
		if veiled and dist <= reach + 1.2:
			unveil("strike")
		if windup_t > 0.0:
			windup_t -= delta
			if windup_t <= 0.0 and alive:
				var hit_r: float = reach + (1.35 if kind == "brute" else (1.2 if kind == "knight" else (0.55 if kind == "assassin" else (0.7 if kind == "reaper" else 0.9))))
				main.enemy_melee_hit(self, hit_r, atk)
				if main != null and main.world != null:
					var swdir: Vector3 = Vector3(sin(rotation.y), 0.0, cos(rotation.y))
					Fx.slash_arc(main.world, global_position + swdir * 0.5, swdir, Color(1.0, 0.55, 0.32) if boss else Color(1.0, 0.42, 0.3), hit_r + 0.2, 135.0, 0.22, -0.25)
				if (kind == "brute" or kind == "knight") and main != null and main.world != null:
					Fx.ground_crack(main.world, global_position, Color(1.0, 0.5, 0.25), reach + 0.8, 0.5)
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
				shoot_cd = 1.6
				cast_style = "nova"
				attack_anim = 0.35
				var pspeed: float = 12.0
				if main.test_mode:
					pspeed = 7.0
				main.spawn_enemy_projectile(global_position + Vector3(0, 1.2, 0) + dir * 0.7, dir * pspeed, atk, self)
		elif kind == "caster" and not boss:
			if dist > reach + 1.0:
				vel_dir = dir * spd
			elif dist < reach - 3.0:
				vel_dir = -dir * spd
			else:
				vel_dir = Vector3(-dir.z, 0.0, dir.x) * spd * 0.7
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(10.0 * delta, 0.0, 1.0))
			if shoot_cd <= 0.0 and dist < 13.0:
				shoot_cd = 1.9
				cast_style = "nova"
				attack_anim = 0.4
				var cspeed: float = 11.0
				if main.test_mode:
					cspeed = 7.0
				for kc in range(3):
					var ca: float = (float(kc) - 1.0) * 0.22
					var cdir: Vector3 = dir.rotated(Vector3.UP, ca)
					main.spawn_enemy_projectile(global_position + Vector3(0, 1.2, 0) + cdir * 0.7, cdir * cspeed, atk * 0.8, self)
		elif kind == "wraith" and not boss:
			if dist > reach + 0.5:
				vel_dir = dir * spd
			elif dist < reach - 2.5:
				vel_dir = -dir * spd
			else:
				vel_dir = Vector3(-dir.z, 0.0, dir.x) * spd * 0.75
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(12.0 * delta, 0.0, 1.0))
			if shoot_cd <= 0.0 and dist < 13.5:
				shoot_cd = 1.15
				cast_style = "nova"
				attack_anim = 0.3
				var wspeed: float = 13.0
				if main.test_mode:
					wspeed = 7.0
				main.spawn_enemy_projectile(global_position + Vector3(0, 1.2, 0) + dir * 0.7, dir * wspeed, atk, self)
		elif kind == "specter" and not boss:
			if dist > reach - 0.3:
				vel_dir = dir * spd
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(12.0 * delta, 0.0, 1.0))
			if blink_cd <= 0.0 and dist > 3.0 and dist < 13.0:
				blink_cd = 3.8
				var sba: float = randf() * TAU
				var snp: Vector3 = target.global_position + Vector3(cos(sba), 0.0, sin(sba)) * 2.4
				if Vector2(snp.x, snp.z).length() > 13.5:
					var snb: Vector3 = Vector3(snp.x, 0.0, snp.z).normalized() * 13.5
					snp = snb
				if main.world != null:
					Fx.smoke_rise(main.world, global_position, 10)
				global_position = Vector3(snp.x, 0.0, snp.z)
				if main.world != null:
					Fx.smoke_rise(main.world, global_position, 10)
				if main.audio != null:
					main.audio.play("dash", 0.65)
		elif kind == "reaper" and not boss:
			if dist > reach - 0.3:
				vel_dir = dir * spd
			elif dist < reach - 1.5:
				vel_dir = -dir * spd * 0.45
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(13.0 * delta, 0.0, 1.0))
			if blink_cd <= 0.0 and dist > 2.6 and dist < 11.0 and windup_t <= 0.0:
				blink_cd = 3.2
				var rba: float = randf() * TAU
				var rnp: Vector3 = target.global_position + Vector3(cos(rba), 0.0, sin(rba)) * 2.0
				if Vector2(rnp.x, rnp.z).length() > 13.5:
					var rnb: Vector3 = Vector3(rnp.x, 0.0, rnp.z).normalized() * 13.5
					rnp = Vector3(rnb.x, 0.0, rnb.z)
				if main.world != null:
					Fx.smoke_rise(main.world, global_position, 8)
				global_position = Vector3(rnp.x, 0.0, rnp.z)
				if main.world != null:
					Fx.smoke_rise(main.world, global_position, 8)
					Fx.star_flash(main.world, global_position + Vector3(0, 1.0, 0), Color(0.75, 0.3, 0.4), 0.7, 0.24)
				if main.audio != null:
					main.audio.play("dash", 0.55)
		elif kind == "seer" and not boss:
			if dist > reach + 1.0:
				vel_dir = dir * spd
			elif dist < reach - 3.0:
				vel_dir = -dir * spd
			else:
				vel_dir = Vector3(-dir.z, 0.0, dir.x) * spd * 0.7
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(10.0 * delta, 0.0, 1.0))
			if shoot_cd <= 0.0 and dist < 13.0:
				shoot_cd = 1.7
				cast_style = "nova"
				attack_anim = 0.38
				var espeed: float = 11.5
				if main.test_mode:
					espeed = 7.0
				for ke in range(4):
					var ea2: float = (float(ke) - 1.5) * 0.2
					var edir: Vector3 = dir.rotated(Vector3.UP, ea2)
					main.spawn_enemy_projectile(global_position + Vector3(0, 1.2, 0) + edir * 0.7, edir * espeed, atk * 0.62, self)
		elif kind == "magi" and not boss:
			# 7.0: the magi hold the back line and fire dark bolts while their puppets hold the front
			if dist > reach + 1.5:
				vel_dir = dir * spd
			elif dist < reach - 3.0:
				vel_dir = -dir * spd
			else:
				vel_dir = Vector3(-dir.z, 0.0, dir.x) * spd * 0.6
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(10.0 * delta, 0.0, 1.0))
			if shoot_cd <= 0.0 and dist < MAGI_FIRE_RANGE:
				shoot_cd = MAGI_SHOOT_CD
				cast_style = "nova"
				attack_anim = 0.4
				var mspeed: float = MAGI_BOLT_SPEED
				if main.test_mode:
					mspeed = MAGI_BOLT_SPEED_TEST
				var maim: float = randf_range(-MAGI_BOLT_SPREAD, MAGI_BOLT_SPREAD)
				var mdir: Vector3 = dir.rotated(Vector3.UP, maim)
				main.spawn_enemy_projectile(global_position + Vector3(0, 1.2, 0) + dir * 0.7, mdir * mspeed, atk * MAGI_BOLT_DMG, self, MAGI_BOLT_LIFE)
		elif kind == "serpent" and not boss:
			if dist > reach - 0.3:
				vel_dir = dir * spd
			elif dist < reach - 1.6:
				vel_dir = -dir * spd * 0.5
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(10.0 * delta, 0.0, 1.0))
			if shoot_cd <= 0.0 and dist < 11.0:
				shoot_cd = 2.0
				cast_style = "nova"
				attack_anim = 0.35
				var spd_v: float = 10.0
				if main.test_mode:
					spd_v = 6.5
				for ks in range(2):
					var sa2: float = (float(ks) - 0.5) * 0.3
					var sd2: Vector3 = dir.rotated(Vector3.UP, sa2)
					main.spawn_enemy_projectile(global_position + Vector3(0, 1.1, 0) + sd2 * 0.7, sd2 * spd_v, atk * 0.7, self)
		elif kind == "wyvern" and not boss:
			if dist > reach:
				vel_dir = dir * spd
			elif dist < reach - 2.5:
				vel_dir = -dir * spd
			else:
				vel_dir = Vector3(-dir.z, 0.0, dir.x) * spd * 0.6
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(10.0 * delta, 0.0, 1.0))
			if shoot_cd <= 0.0 and dist < 12.5:
				shoot_cd = 1.7
				cast_style = "nova"
				attack_anim = 0.35
				var wv_speed: float = 11.5
				if main.test_mode:
					wv_speed = 7.0
				for kw in range(3):
					var wa: float = (float(kw) - 1.0) * 0.2
					var wd: Vector3 = dir.rotated(Vector3.UP, wa)
					main.spawn_enemy_projectile(global_position + Vector3(0, 1.3, 0) + wd * 0.7, wd * wv_speed, atk * 0.75, self)
		elif kind == "summoner" and not boss:
			if dist > reach + 1.0:
				vel_dir = dir * spd
			elif dist < reach - 3.0:
				vel_dir = -dir * spd
			else:
				vel_dir = Vector3(-dir.z, 0.0, dir.x) * spd * 0.5
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(10.0 * delta, 0.0, 1.0))
			if add_cd <= 0.0 and dist < 14.0:
				add_cd = 9.5
				cast_style = "summon"
				attack_anim = 0.5
				for ku in range(2):
					var ua: float = float(ku) * PI + rotation.y
					var upos: Vector3 = global_position + Vector3(cos(ua) * 1.8, 0.0, sin(ua) * 1.8)
					main._spawn_enemy("melee", upos, false)
				if main.world != null:
					Fx.smoke_rise(main.world, global_position, 10)
				if main.audio != null:
					main.audio.play("arise", 1.3, 0.5)
				main.bump_event("summon")
		elif boss and charge_t > 0.0:
			charge_t -= delta
			vel_dir = charge_dir * 16.0
			if not charge_hit and dist < 2.2:
				charge_hit = true
				main.enemy_melee_hit(self, 2.5, atk * 1.35)
				main.cam_shake = max(main.cam_shake, 0.5)
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(charge_dir.x, charge_dir.z), clamp(14.0 * delta, 0.0, 1.0))
		elif boss and charge_wind > 0.0:
			vel_dir = Vector3.ZERO
		elif boss and slam_t > 0.0:
			vel_dir = Vector3.ZERO
			if dist > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(9.0 * delta, 0.0, 1.0))
		else:
			if boss and boss_skill_cd <= 0.0 and dist < 12.5 and windup_t <= 0.0 and slam_t <= 0.0:
				_boss_cast(dist, dir)
				if dist > reach - 0.35 and charge_wind <= 0.0 and charge_t <= 0.0:
					vel_dir = dir * spd * 0.55
			elif dist > reach - 0.35:
				vel_dir = dir * spd
			else:
				vel_dir = Vector3.ZERO
				if attack_cd <= 0.0 and windup_t <= 0.0:
					attack_cd = 1.5 if boss else (1.7 if kind == "brute" else (1.6 if kind == "knight" else (0.85 if kind == "assassin" or kind == "specter" else (0.95 if kind == "reaper" else 1.35))))
					windup_t = 0.52 if kind == "brute" else (0.5 if kind == "knight" else (0.24 if kind == "assassin" or kind == "specter" else (0.22 if kind == "reaper" else 0.42)))
					if boss:
						windup_t = 0.62
					# 4.8: PER stretches the lead time before the strike lands
					windup_t = windup_t * _lead_mult()
					attack_anim = 0.5
					cast_style = "melee"
					if main != null and main.has_method("notify_enemy_windup"):
						main.notify_enemy_windup(self, windup_t + 0.02)
					# 3.3: heavy melee swings open the QTE counter window
					if main != null and main.has_method("open_counter"):
						if boss:
							main.open_counter(self, max(windup_t - 0.06, 0.2), "melee")
						elif kind == "brute" or kind == "knight" or kind == "reaper" or is_elite:
							main.open_counter(self, max(windup_t - 0.04, 0.2), "melee")
					if main != null and main.world != null:
						var teg_r: float = reach + (1.35 if kind == "brute" else (1.2 if kind == "knight" else (0.55 if kind == "assassin" or kind == "specter" else (0.7 if kind == "reaper" else 0.9))))
						Fx.telegraph(main.world, global_position, teg_r, Color(1.0, 0.45, 0.3) if boss else Color(1.0, 0.52, 0.34), windup_t + 0.06)
						var tdir: Vector3 = Vector3(sin(rotation.y), 0.0, cos(rotation.y))
						Fx.telegraph_arc(main.world, global_position, tdir, teg_r, 120.0, Color(1.0, 0.45, 0.3) if boss else Color(1.0, 0.52, 0.34), windup_t + 0.04)
						if boss:
							Fx.telegraph(main.world, global_position, teg_r * 0.6, Color(1.0, 0.6, 0.35), windup_t + 0.02)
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

func _enrage() -> void:
	enraged = true
	speed *= 1.22
	boss_skill_cd = min(boss_skill_cd, 1.2)
	for m in model["mats"]:
		if m != null and is_instance_valid(m):
			if m is ShaderMaterial:
				var sh: ShaderMaterial = m
				var es: float = float(sh.get_meta("base_emis_e", 0.0))
				if es > 0.0:
					sh.set_meta("emis_scale", 1.45)
					sh.set_shader_parameter("emis_e", es * 1.45)
				continue
			if not (m is StandardMaterial3D):
				continue
			var mm: StandardMaterial3D = m
			var e: float = float(mm.get_meta("base_emis_e", 0.0))
			if e > 0.0:
				mm.set_meta("emis_scale", 1.45)
				mm.emission_energy_multiplier = e * 1.45
	if main != null:
		main.on_boss_enrage(self)

func _phase3() -> void:
	enraged = true
	speed *= 1.18
	boss_skill_cd = min(boss_skill_cd, 0.8)
	attack_cd = min(attack_cd, 0.6)
	for m in model["mats"]:
		if m != null and is_instance_valid(m):
			if m is ShaderMaterial:
				var sh2: ShaderMaterial = m
				var es2: float = float(sh2.get_meta("base_emis_e", 0.0))
				if es2 > 0.0:
					sh2.set_meta("emis_scale", 1.8)
					sh2.set_shader_parameter("emis_e", es2 * 1.8)
				continue
			if not (m is StandardMaterial3D):
				continue
			var mm: StandardMaterial3D = m
			var e2: float = float(mm.get_meta("base_emis_e", 0.0))
			if e2 > 0.0:
				mm.set_meta("emis_scale", 1.8)
				mm.emission_energy_multiplier = e2 * 1.8
	if main != null and main.has_method("on_boss_phase"):
		main.on_boss_phase(self, 3)

func _ring_cast(count: int, speed_v: float, dmg_v: float, col: Color) -> void:
	var base: float = randf() * TAU
	for i in range(count):
		var ang: float = base + float(i) / float(count) * TAU
		var dir_i: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		main.spawn_enemy_projectile(global_position + Vector3(0, 1.2, 0) + dir_i * 0.9, dir_i * speed_v, dmg_v, self)
	Fx.ring_pulse(main.world, global_position, col, 6.0, 0.5)

func _ring_cast_gap(count: int, speed_v: float, dmg_v: float, col: Color, gap_ang: float = 0.9) -> void:
	# 3.5: radial volley with a safe lane facing the hunter - move into it or get hit
	var base: float = randf() * TAU
	if main != null and main.player != null and is_instance_valid(main.player):
		var tp: Vector3 = main.player.global_position - global_position
		tp.y = 0.0
		if tp.length() > 0.05:
			base = atan2(tp.z, tp.x)
	var arc: float = TAU - gap_ang
	var n: int = max(count, 2)
	for i in range(n):
		var ang: float = base + gap_ang * 0.5 + float(i) / float(n - 1) * arc
		var dir_i: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		main.spawn_enemy_projectile(global_position + Vector3(0, 1.2, 0) + dir_i * 0.9, dir_i * speed_v, dmg_v, self)
	Fx.ring_pulse(main.world, global_position, col, 6.0, 0.5)

func _boss_cast(dist: float, dir: Vector3) -> void:
	var spd_mult: float = 1.0
	if main != null and main.test_mode:
		spd_mult = 0.62
	var accent: Color = Color(0.4, 0.8, 1.0)
	if main != null and main.gate.has("accent"):
		accent = main.gate["accent"]
	if boss_kind == "warden":
		boss_skill_cd = 7.0
		attack_anim = 0.7
		cast_style = "nova"
		Fx.telegraph(main.world, global_position, 5.6, accent, 0.45 * _lead_mult())
		_ring_cast(14, 9.0 * spd_mult, atk * 0.75, accent)
		main.audio.play("skill", 0.85)
		main.bump_event("boss_nova")
		_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "behemoth":
		if dist > 2.4 and dist < 12.0:
			boss_skill_cd = 7.5
			attack_anim = 0.6
			charge_wind = 0.55 * _lead_mult()
			cast_style = "charge"
			if main != null and main.has_method("open_counter"):
				main.open_counter(self, 0.5 * _lead_mult(), "charge")
			Fx.ring_pulse(main.world, global_position, Color(1.0, 0.5, 0.25), 3.0, 0.45)
			Fx.telegraph(main.world, global_position, 6.0, Color(1.0, 0.5, 0.25), 0.55 * _lead_mult())
			main.bump_event("boss_charge")
			_dbg("[GATES] BOSS_CHARGE")
			main.audio.play("skill", 0.6)
		else:
			boss_skill_cd = 6.0
			_start_slam(5.0, atk * 1.35)
	elif boss_kind == "echo":
		if add_cd <= 0.0:
			add_cd = 10.0
			boss_skill_cd = 5.0
			attack_anim = 0.6
			cast_style = "summon"
			for k in range(2):
				var sa: float = float(k) * PI + rotation.y
				var ap: Vector3 = global_position + Vector3(cos(sa) * 2.4, 0.0, sin(sa) * 2.4)
				main._spawn_enemy("melee", ap, false)
			Fx.smoke_rise(main.world, global_position, 14)
			main.audio.play("arise", 1.25, 0.7)
			main.bump_event("boss_adds")
			_dbg("[GATES] BOSS_ADDS")
		else:
			boss_skill_cd = 5.5
			cast_style = "blink"
			var ppos: Vector3 = global_position
			if main != null and main.player != null:
				ppos = main.player.global_position
			var ba: float = randf() * TAU
			var np: Vector3 = ppos + Vector3(cos(ba), 0.0, sin(ba)) * 4.6
			if Vector2(np.x, np.z).length() > 13.0:
				var nb: Vector3 = Vector3(np.x, 0.0, np.z).normalized() * 13.0
				np = nb
			Fx.smoke_rise(main.world, global_position, 14)
			global_position = Vector3(np.x, 0.0, np.z)
			Fx.smoke_rise(main.world, global_position, 14)
			main.audio.play("dash", 0.7)
			main.bump_event("boss_blink")
			_dbg("[GATES] BOSS_BLINK")
	elif boss_kind == "sovereign":
		boss_skill_cd = 6.0
		attack_anim = 0.75
		cast_style = "nova"
		Fx.telegraph(main.world, global_position, 7.8, Color(1.0, 0.85, 0.45), 0.5 * _lead_mult())
		_ring_cast(9, 11.0 * spd_mult, atk * 0.8, accent)
		_start_slam(3.4, atk * 1.1)
		main.audio.play("skill", 1.3)
		main.bump_event("boss_nova")
		_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "monarch":
		boss_skill_cd = 5.5
		attack_anim = 0.8
		cast_style = "nova"
		Fx.telegraph(main.world, global_position, 7.2, accent, 0.5 * _lead_mult())
		_ring_cast(12, 8.5 * spd_mult, atk * 0.8, accent)
		_start_slam(4.8, atk * 1.25)
		main.bump_event("boss_nova")
		_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "emperor":
		if add_cd <= 0.0:
			add_cd = 11.0
			boss_skill_cd = 5.5
			attack_anim = 0.7
			cast_style = "summon"
			for k in range(2):
				var ea: float = float(k) * PI + rotation.y
				var ep: Vector3 = global_position + Vector3(cos(ea) * 2.6, 0.0, sin(ea) * 2.6)
				main._spawn_enemy("brute" if k == 0 else "caster", ep, false)
			Fx.smoke_rise(main.world, global_position, 14)
			main.audio.play("arise", 1.25, 0.7)
			main.bump_event("boss_adds")
			_dbg("[GATES] BOSS_ADDS")
		else:
			boss_skill_cd = 6.0
			attack_anim = 0.8
			cast_style = "nova"
			Fx.telegraph(main.world, global_position, 7.0, accent, 0.5 * _lead_mult())
			_ring_cast(10, 9.0 * spd_mult, atk * 0.75, accent)
			_start_slam(4.6, atk * 1.15)
			main.bump_event("boss_nova")
			_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "cardinal":
		boss_skill_cd = 6.2
		attack_anim = 0.75
		cast_style = "nova"
		Fx.telegraph(main.world, global_position, 7.4, accent, 0.5 * _lead_mult())
		_ring_cast_gap(16, 9.5 * spd_mult, atk * 0.7, accent, 0.9)
		if add_cd <= 0.0:
			add_cd = 12.0
			main._spawn_enemy("seer", global_position + Vector3(2.4, 0.0, 0.0), false)
			main._spawn_enemy("seer", global_position + Vector3(-2.4, 0.0, 0.0), false)
			main.bump_event("boss_adds")
			_dbg("[GATES] BOSS_ADDS")
		main.bump_event("boss_nova")
		_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "colossus":
		if dist > 2.6 and dist < 12.0 and charge_wind <= 0.0 and charge_t <= 0.0:
			boss_skill_cd = 7.0
			attack_anim = 0.6
			charge_wind = 0.55 * _lead_mult()
			cast_style = "charge"
			main.open_counter(self, 0.5 * _lead_mult(), "charge")
			Fx.ring_pulse(main.world, global_position, accent, 3.4, 0.45)
			Fx.telegraph(main.world, global_position, 6.4, accent, 0.55 * _lead_mult())
			main.bump_event("boss_charge")
			_dbg("[GATES] BOSS_CHARGE")
		else:
			boss_skill_cd = 5.6
			_start_slam(5.4, atk * 1.45)
	elif boss_kind == "tyrant":
		boss_skill_cd = 5.2
		attack_anim = 0.8
		cast_style = "nova"
		Fx.telegraph(main.world, global_position, 7.6, accent, 0.48 * _lead_mult())
		_ring_cast_gap(16, 10.5 * spd_mult, atk * 0.75, accent, 0.95)
		if add_cd <= 0.0:
			add_cd = 10.0
			main._spawn_enemy("knight", global_position + Vector3(2.6, 0.0, 0.0), false)
			main.bump_event("boss_adds")
			_dbg("[GATES] BOSS_ADDS")
		_start_slam(4.2, atk * 1.15)
		main.bump_event("boss_nova")
		_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "seraph":
		boss_skill_cd = 4.8
		if randf() < 0.4:
			cast_style = "blink"
			attack_anim = 0.55
			var ppos2: Vector3 = global_position
			if main != null and main.player != null:
				ppos2 = main.player.global_position
			var bba: float = randf() * TAU
			var bnp: Vector3 = ppos2 + Vector3(cos(bba), 0.0, sin(bba)) * 5.2
			if Vector2(bnp.x, bnp.z).length() > 13.0:
				var bnb: Vector3 = Vector3(bnp.x, 0.0, bnp.z).normalized() * 13.0
				bnp = bnb
			Fx.smoke_rise(main.world, global_position, 16)
			global_position = Vector3(bnp.x, 0.0, bnp.z)
			Fx.smoke_rise(main.world, global_position, 16)
			main.bump_event("boss_blink")
			_dbg("[GATES] BOSS_BLINK")
		else:
			cast_style = "nova"
			attack_anim = 0.7
			Fx.telegraph(main.world, global_position, 6.8, accent, 0.5 * _lead_mult())
			_ring_cast_gap(18, 8.8 * spd_mult, atk * 0.72, accent, 0.85)
			main.bump_event("boss_nova")
			_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "architect":
		if add_cd <= 0.0:
			add_cd = 10.5
			boss_skill_cd = 6.0
			attack_anim = 0.7
			cast_style = "summon"
			main._spawn_enemy("seer", global_position + Vector3(2.4, 0.0, 0.0), false)
			main._spawn_enemy("knight", global_position + Vector3(-2.4, 0.0, 0.0), false)
			main._spawn_enemy("specter", global_position + Vector3(0.0, 0.0, 2.4), false)
			Fx.smoke_rise(main.world, global_position, 16)
			main.bump_event("boss_adds")
			_dbg("[GATES] BOSS_ADDS")
		else:
			boss_skill_cd = 5.4
			attack_anim = 0.8
			cast_style = "novas"
			Fx.telegraph(main.world, global_position, 7.2, accent, 0.5 * _lead_mult())
			_ring_cast(12, 9.0 * spd_mult, atk * 0.72, accent)
			_start_slam(4.8, atk * 1.2)
			main.bump_event("boss_nova")
			_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "absolute":
		var pick: int = int(randf() * 4.0)
		if pick == 0:
			boss_skill_cd = 6.0
			attack_anim = 0.7
			cast_style = "summon"
			main._spawn_enemy("knight", global_position + Vector3(2.4, 0.0, 0.0), false)
			main._spawn_enemy("summoner", global_position + Vector3(-2.4, 0.0, 0.0), false)
			main._spawn_enemy("specter", global_position + Vector3(0.0, 0.0, 2.4), false)
			Fx.smoke_rise(main.world, global_position, 16)
			main.bump_event("boss_adds")
			_dbg("[GATES] BOSS_ADDS")
		elif pick == 1 and dist > 3.0 and dist < 12.0 and charge_wind <= 0.0 and charge_t <= 0.0:
			boss_skill_cd = 6.5
			attack_anim = 0.6
			charge_wind = 0.5 * _lead_mult()
			cast_style = "charge"
			main.open_counter(self, 0.48 * _lead_mult(), "charge")
			Fx.telegraph(main.world, global_position, 6.6, accent, 0.5 * _lead_mult())
			main.bump_event("boss_charge")
			_dbg("[GATES] BOSS_CHARGE")
		else:
			boss_skill_cd = 5.0
			attack_anim = 0.8
			cast_style = "nova"
			Fx.telegraph(main.world, global_position, 8.2, accent, 0.48 * _lead_mult())
			_ring_cast_gap(20, 10.0 * spd_mult, atk * 0.75, accent, 0.8)
			_start_slam(5.2, atk * 1.3)
			main.bump_event("boss_nova")
			_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "serpent":
		if dist > 2.6 and dist < 11.0 and charge_wind <= 0.0 and charge_t <= 0.0:
			boss_skill_cd = 6.8
			attack_anim = 0.6
			charge_wind = 0.5 * _lead_mult()
			cast_style = "charge"
			main.open_counter(self, 0.46 * _lead_mult(), "charge")
			Fx.telegraph(main.world, global_position, 6.2, accent, 0.5 * _lead_mult())
			main.bump_event("boss_charge")
			_dbg("[GATES] BOSS_CHARGE")
		else:
			boss_skill_cd = 5.6
			attack_anim = 0.7
			cast_style = "nova"
			Fx.telegraph(main.world, global_position, 6.6, accent, 0.45 * _lead_mult())
			_ring_cast_gap(14, 9.6 * spd_mult, atk * 0.72, Color(0.5, 0.95, 0.35), 0.85)
			main.bump_event("boss_nova")
			_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "wyvern":
		if randf() < 0.5:
			boss_skill_cd = 4.6
			attack_anim = 0.55
			cast_style = "blink"
			var pp2: Vector3 = main.player.global_position if (main != null and main.player != null) else global_position
			var bb2: float = randf() * TAU
			var npos: Vector3 = pp2 + Vector3(cos(bb2), 0.0, sin(bb2)) * 5.0
			if Vector2(npos.x, npos.z).length() > 13.0:
				var nb2: Vector3 = Vector3(npos.x, 0.0, npos.z).normalized() * 13.0
				npos = nb2
			Fx.smoke_rise(main.world, global_position, 14)
			global_position = Vector3(npos.x, 0.0, npos.z)
			Fx.smoke_rise(main.world, global_position, 14)
			main.bump_event("boss_blink")
			_dbg("[GATES] BOSS_BLINK")
		else:
			boss_skill_cd = 5.2
			attack_anim = 0.7
			cast_style = "nova"
			Fx.telegraph(main.world, global_position, 7.0, accent, 0.48 * _lead_mult())
			_ring_cast_gap(16, 9.2 * spd_mult, atk * 0.7, accent, 0.9)
			main.bump_event("boss_nova")
			_dbg("[GATES] BOSS_NOVA")
	elif boss_kind == "stone_colossus":
		if dist > 2.8 and dist < 12.0 and charge_wind <= 0.0 and charge_t <= 0.0:
			boss_skill_cd = 7.2
			attack_anim = 0.6
			charge_wind = 0.55 * _lead_mult()
			cast_style = "charge"
			main.open_counter(self, 0.5 * _lead_mult(), "charge")
			Fx.ring_pulse(main.world, global_position, accent, 3.4, 0.45)
			Fx.telegraph(main.world, global_position, 6.4, accent, 0.55 * _lead_mult())
			main.bump_event("boss_charge")
			_dbg("[GATES] BOSS_CHARGE")
		else:
			boss_skill_cd = 5.4
			_start_slam(5.2, atk * 1.4)
	else:
		boss_skill_cd = 6.5
		_start_slam(4.3, atk * 1.3)

func _start_slam(radius: float, dmg: float) -> void:
	var lead: float = _lead_mult()
	slam_t = 0.66 * lead
	slam_radius = radius
	slam_dmg = dmg
	cast_style = "slam"
	attack_anim = 0.7
	if main != null and main.world != null:
		Fx.telegraph(main.world, global_position, radius, Color(1.0, 0.45, 0.3), 0.62 * lead)
		Fx.telegraph(main.world, global_position, radius * 0.62, Color(0.9, 0.42, 0.3), 0.52 * lead)
		Fx.ring_pulse(main.world, global_position, Color(0.62, 0.3, 0.95), 2.2, 0.3)
	if main != null and main.has_method("notify_enemy_windup"):
		main.notify_enemy_windup(self, 0.6 * lead)
	if main != null and main.has_method("open_counter"):
		main.open_counter(self, 0.58 * lead, "slam")

func _animate(delta: float) -> void:
	var arm_r: Node3D = model["arm_r"]
	var arm_l: Node3D = model["arm_l"]
	var leg_l: Node3D = model["leg_l"]
	var leg_r: Node3D = model["leg_r"]
	var hips: Node3D = model["hips"]
	var head_n = null
	if model.has("head"):
		head_n = model["head"]
	if air_t <= 0.0 and kd_t <= 0.0 and not dead:
		if status_pose:
			var r0: Node3D = model["root"]
			r0.position.y = 0.0
			r0.rotation_degrees.x = 0.0
			status_pose = false
	if air_t > 0.0:
		status_pose = true
		var r_a: Node3D = model["root"]
		r_a.position.y = 0.5 + 0.35 * sin(anim_t * 11.0)
		arm_r.rotation = Vector3(-2.4, 0.0, -0.6)
		arm_l.rotation = Vector3(-2.4, 0.0, 0.6)
		return
	if kd_t > 0.0:
		status_pose = true
		var r_k: Node3D = model["root"]
		r_k.rotation_degrees.x = -78.0
		arm_r.rotation = Vector3(0.6, 0.0, -0.5)
		arm_l.rotation = Vector3(0.5, 0.0, 0.5)
		return
	if stun_t > 0.0:
		var wob: float = sin(anim_t * 8.0)
		if can_lean:
			hips.rotation = Vector3(0.34, wob * 0.3, 0.2 * wob)
		hips.position = Vector3(hips_base.x, hips_base.y - 0.12 + 0.03 * wob, hips_base.z)
		arm_r.rotation = Vector3(0.9, 0.0, -0.5)
		arm_l.rotation = Vector3(0.8, 0.0, 0.5)
		if head_n != null and is_instance_valid(head_n):
			(head_n as Node3D).rotation = Vector3(0.42, wob * 0.2, 0.0)
		return
	var moving: float = clamp(vel.length() / max(speed, 0.1), 0.0, 1.0)
	var bob: float = absf(sin(anim_t * 9.0)) * 0.05 * moving + sin(anim_t * 2.1) * 0.02
	var recoil: float = clamp(recoil_t / 0.16, 0.0, 1.0)
	if windup_t > 0.0:
		# 3.9: a wind-up pose per enemy kind
		var wmax: float = 0.42
		if kind == "brute":
			wmax = 0.52
		elif kind == "knight":
			wmax = 0.5
		elif kind == "reaper":
			wmax = 0.22
		elif kind == "assassin" or kind == "specter":
			wmax = 0.24
		var wu: float = clamp(1.0 - windup_t / wmax, 0.0, 1.0)
		if kind == "brute":
			arm_r.rotation = Vector3(lerpf(0.2, -2.75, wu), 0.0, -0.3 - 0.15 * wu)
			arm_l.rotation = Vector3(lerpf(0.2, -2.55, wu), 0.0, 0.3 + 0.15 * wu)
			if can_lean:
				hips.rotation = Vector3(-0.14 * wu + 0.22 * recoil, 0.0, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y - 0.04 * wu + bob, hips_base.z)
		elif kind == "knight":
			arm_r.rotation = Vector3(lerpf(0.2, -2.25, wu), -0.5 * wu, -0.5 - 0.1 * wu)
			arm_l.rotation = Vector3(0.2, 0.4 * wu, 0.35)
			if can_lean:
				hips.rotation = Vector3(0.1 * wu + 0.22 * recoil, 0.34 * wu, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y - 0.1 * wu + bob, hips_base.z)
		elif kind == "assassin" or kind == "specter" or kind == "reaper":
			arm_r.rotation = Vector3(lerpf(0.2, -2.1, wu), 0.2 * wu, -0.55 - 0.15 * wu)
			arm_l.rotation = Vector3(lerpf(0.2, 0.75, wu), -0.2 * wu, 0.4)
			if can_lean:
				hips.rotation = Vector3(0.26 * wu + 0.22 * recoil, -0.36 * wu, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y - 0.17 * wu + bob, hips_base.z)
		else:
			arm_r.rotation = Vector3(lerpf(0.2, -2.35, wu), 0.0, -0.25 - 0.25 * wu)
			arm_l.rotation = Vector3(0.45 - 0.5 * wu, 0.0, 0.25)
			if can_lean:
				hips.rotation = Vector3(0.13 * wu + 0.22 * recoil, 0.0, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y - 0.05 * wu + bob, hips_base.z)
		if head_n != null and is_instance_valid(head_n):
			(head_n as Node3D).rotation = Vector3(0.24 * wu - 0.34 * recoil, 0.0, 0.0)
		return
	if attack_anim > 0.0:
		attack_anim -= delta
		var p: float = 1.0 - clamp(attack_anim / 0.5, 0.0, 1.0)
		var hitp: float = clamp((p - 0.15) / 0.45, 0.0, 1.0)
		var arc: float = sin(hitp * PI)
		if cast_style == "nova" or cast_style == "summon" or cast_style == "blink":
			# both arms flung wide, with per-caster height variation
			var cast_lift: float = 1.0
			if kind == "seer" or kind == "summoner":
				cast_lift = 1.4
			elif kind == "wyvern":
				cast_lift = 1.2
			arm_r.rotation = Vector3(-0.5 - 1.4 * arc * cast_lift, 0.0, -0.9 - 0.5 * arc)
			arm_l.rotation = Vector3(-0.5 - 1.4 * arc * cast_lift, 0.0, 0.9 + 0.5 * arc)
			if can_lean:
				hips.rotation = Vector3(0.16 * arc + 0.22 * recoil, 0.0, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y + 0.1 * arc * cast_lift + bob, hips_base.z)
		elif kind == "brute":
			# two-fisted overhead slam
			var swb: float = lerpf(-2.8, 1.0, hitp) if p > 0.15 else lerpf(0.4, -2.8, p / 0.15)
			arm_r.rotation = Vector3(swb, 0.0, -0.28)
			arm_l.rotation = Vector3(swb, 0.0, 0.28)
			if can_lean:
				hips.rotation = Vector3(-0.26 * (1.0 - hitp) * arc + 0.34 * hitp * (1.0 - hitp) + 0.22 * recoil, 0.0, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y - 0.12 * hitp + bob, hips_base.z)
		elif kind == "knight":
			# shield-line shoulder swing
			var swk: float = lerpf(-1.9, 1.25, hitp) if p > 0.15 else lerpf(0.4, -1.9, p / 0.15)
			arm_r.rotation = Vector3(swk, 0.35 - 0.7 * hitp, -0.4)
			arm_l.rotation = Vector3(-0.5 - 0.3 * arc, 0.0, 0.65)
			if can_lean:
				hips.rotation = Vector3(0.1 * arc + 0.22 * recoil, 0.45 * (1.0 - hitp) - 0.5 * hitp, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y - 0.06 * hitp + bob, hips_base.z)
		elif kind == "assassin" or kind == "specter" or kind == "reaper":
			# twin low slashes, body spinning through
			var swa: float = lerpf(-2.0, 1.3, hitp) if p > 0.15 else lerpf(0.4, -2.0, p / 0.15)
			arm_r.rotation = Vector3(swa, -0.3 * hitp, -0.45)
			arm_l.rotation = Vector3(swa * 0.75, -0.25 * hitp, 0.5)
			if can_lean:
				hips.rotation = Vector3(0.18 * hitp + 0.22 * recoil, TAU * 0.4 * hitp, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y - 0.08 * hitp + bob, hips_base.z)
		else:
			var sw: float = lerpf(-2.2, 1.15, hitp) if p > 0.15 else lerpf(0.5, -2.2, p / 0.15)
			arm_r.rotation = Vector3(sw, 0.0, -0.22)
			arm_l.rotation = Vector3(0.5 - 0.9 * hitp, 0.0, 0.24)
			if can_lean:
				hips.rotation = Vector3(-0.2 * (1.0 - hitp) * arc + 0.28 * hitp * (1.0 - hitp) + 0.22 * recoil, 0.0, 0.0)
			hips.position = Vector3(hips_base.x, hips_base.y - 0.08 * hitp + bob, hips_base.z)
		if leg_l != hips:
			leg_l.rotation = Vector3(0.3 * hitp, 0.0, 0.0)
			leg_r.rotation = Vector3(-0.3 * hitp, 0.0, 0.0)
		if head_n != null and is_instance_valid(head_n):
			(head_n as Node3D).rotation = Vector3(-0.16 * arc + 0.12 * hitp - 0.3 * recoil, 0.0, 0.0)
		return
	var sw2: float = sin(anim_t * 9.0) * 0.58 * moving
	if leg_l != hips:
		leg_l.rotation = Vector3(sw2, 0.0, 0.0)
		leg_r.rotation = Vector3(-sw2, 0.0, 0.0)
	var breathe: float = sin(anim_t * 1.7)
	arm_l.rotation = Vector3(-sw2 * 0.7 + breathe * 0.03, 0.0, 0.05 + breathe * 0.015)
	arm_r.rotation = Vector3(sw2 * 0.5 - 0.15 + breathe * 0.03, 0.0, -0.05)
	if is_elite and elite_rage:
		# 3.9: ragged heavy breathing while enraged
		arm_r.rotation = Vector3(sw2 * 0.5 - 0.4 + sin(anim_t * 11.0) * 0.08, 0.0, -0.35)
		arm_l.rotation = Vector3(-sw2 * 0.7 - 0.35 - sin(anim_t * 11.0) * 0.08, 0.0, 0.35)
	if can_lean:
		hips.rotation = Vector3(-0.08 * moving + 0.26 * recoil, 0.0, 0.1 * recoil)
	hips.position = Vector3(hips_base.x, hips_base.y + bob - 0.05 * recoil, hips_base.z)
	if head_n != null and is_instance_valid(head_n):
		(head_n as Node3D).rotation = Vector3(0.32 * recoil, 0.0, 0.22 * recoil)

func _dbg(line: String) -> void:
	if OS.is_debug_build():
		print(line)
