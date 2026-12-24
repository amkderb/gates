extends Node3D

const SaveData = preload("res://scripts/SaveData.gd")
const Eggs = preload("res://scripts/Eggs.gd")
const Models = preload("res://scripts/Models.gd")
const Fx = preload("res://scripts/Fx.gd")
const UIScript = preload("res://scripts/UI.gd")
const PlayerScript = preload("res://scripts/Player.gd")
const EnemyScript = preload("res://scripts/Enemy.gd")
const ShadowScript = preload("res://scripts/Shadow.gd")
const ProjectileScript = preload("res://scripts/Projectile.gd")
const PickupScript = preload("res://scripts/Pickup.gd")

const SKILL_IDS: Array = ["ruler", "stealth", "dash", "bloodlust", "rush", "domain"]
const SKILL_INFO: Dictionary = {
	"ruler": {"name": "Ruler's Hand", "short": "HAND", "cd": 12.0, "desc": "Pulls every enemy within 11m toward you and deals damage."},
	"stealth": {"name": "Stealth", "short": "VEIL", "cd": 18.0, "desc": "Vanish for 4s. Enemies lose track of you."},
	"dash": {"name": "Dash", "short": "DASH", "cd": 6.0, "desc": "Blink 6.5m forward, untouchable, cutting enemies in the path."},
	"bloodlust": {"name": "Bloodlust", "short": "RAGE", "cd": 16.0, "desc": "For 6s enemies flee in fear, slow down and take +25% damage."},
	"rush": {"name": "Dagger Rush", "short": "RUSH", "cd": 10.0, "desc": "Hurl a fan of 6 flying daggers."},
	"domain": {"name": "Monarch's Domain", "short": "DOMAIN", "cd": 25.0, "desc": "A dark field for 6s that slows and burns enemies inside."}
}
const RARITY_NAMES: Array = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]

var GATES: Array = [
	{"name": "E-RANK GOBLIN GATE", "rank": "E", "boss": "Goblin Chief",
		"accent": Color(0.3, 0.9, 0.7), "floor": Color(0.07, 0.11, 0.09),
		"enemy_skin": Color(0.28, 0.55, 0.3), "enemy_robe": Color(0.3, 0.25, 0.5), "fog": Color(0.04, 0.1, 0.08),
		"waves": [[3, 0], [2, 1], [2, 2]], "reward_gold": 70, "reward_xp": 90},
	{"name": "D-RANK ICE GATE", "rank": "D", "boss": "Frost Warden",
		"accent": Color(0.45, 0.8, 1.0), "floor": Color(0.08, 0.1, 0.14),
		"enemy_skin": Color(0.35, 0.5, 0.6), "enemy_robe": Color(0.25, 0.4, 0.65), "fog": Color(0.04, 0.07, 0.11),
		"waves": [[4, 1], [2, 2], [3, 2]], "reward_gold": 110, "reward_xp": 150},
	{"name": "C-RANK FIRE GATE", "rank": "C", "boss": "Flame Behemoth",
		"accent": Color(1.0, 0.55, 0.25), "floor": Color(0.12, 0.08, 0.07),
		"enemy_skin": Color(0.55, 0.32, 0.2), "enemy_robe": Color(0.6, 0.25, 0.15), "fog": Color(0.12, 0.05, 0.03),
		"waves": [[4, 1], [3, 2], [2, 3]], "reward_gold": 160, "reward_xp": 220},
	{"name": "B-RANK SHADOW GATE", "rank": "B", "boss": "Shadow Monarch's Echo",
		"accent": Color(0.75, 0.45, 1.0), "floor": Color(0.08, 0.06, 0.12),
		"enemy_skin": Color(0.3, 0.25, 0.45), "enemy_robe": Color(0.35, 0.2, 0.5), "fog": Color(0.06, 0.03, 0.1),
		"waves": [[4, 2], [3, 2], [3, 3]], "reward_gold": 230, "reward_xp": 320}
]

var save: Dictionary = {}
var eggs_all: Array = []
var state: String = "boot"
var selected_gate: int = 0
var test_mode: bool = false
var world: Node3D = null
var player = null
var camera: Camera3D = null
var dir_light: DirectionalLight3D = null
var env_node: WorldEnvironment = null
var ui = null
var enemies: Array = []
var shadows: Array = []
var projectiles: Array = []
var pickups: Array = []
var gate: Dictionary = {}
var wave_idx: int = 0
var wave_active: bool = false
var wave_delay: float = 0.0
var boss = null
var boss_spawned: bool = false
var gate_cleared: bool = false
var arise_pending: bool = false
var arise_timer: float = 0.0
var arise_pos: Vector3 = Vector3.ZERO
var result_pending: bool = false
var cam_shake: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var clock_t: float = 0.0
var skill_cds: Dictionary = {}
var joy_vec: Vector2 = Vector2.ZERO
var hub_model: Dictionary = {}
var domain_node: Node3D = null
var domain_timer: float = 0.0
var domain_tick: float = 0.0
var base_time_scale: float = 1.0
var prune_t: float = 0.0
var kill_marked: bool = false
var attack_marked: bool = false
var move_marked: bool = false
var last_boss_name: String = "Boss Shadow"
var last_boss_gate: int = 0
var sid_counter: int = 1
var temp_queue: Array = []
var temp_shadows: Array = []
var temp_ready_marked: bool = false

func _ready() -> void:
	rng.randomize()
	save = SaveData.load_data()
	selected_gate = int(clamp(int(save.get("selected_gate", 0)), 0, 3))
	save["selected_gate"] = selected_gate
	if typeof(save["counters"]) != TYPE_DICTIONARY:
		save["counters"] = {}
	if typeof(save["eggs"]) != TYPE_DICTIONARY:
		save["eggs"] = {}
	if typeof(save["gear"]) != TYPE_DICTIONARY:
		save["gear"] = {"weapon": {}, "armor": {}, "accessory": {}}
	if typeof(save["clears"]) != TYPE_ARRAY:
		save["clears"] = [0, 0, 0, 0]
	if typeof(save["shadows"]) != TYPE_ARRAY:
		save["shadows"] = []
	for _slot in ["weapon", "armor", "accessory"]:
		if not save["gear"].has(_slot) or typeof(save["gear"][_slot]) != TYPE_DICTIONARY:
			save["gear"][_slot] = {}
	eggs_all = Eggs.build()
	var model_name: String = OS.get_model_name().to_lower()
	test_mode = model_name.begins_with("sdk_gphone") or model_name.find("emulator") >= 0 or OS.has_environment("GATES_TEST") or DisplayServer.get_name() == "headless"
	_build_base()
	apply_graphics()
	ui = UIScript.new()
	add_child(ui)
	ui.setup(self)
	print("[GATES] BOOT v%s test_mode=%s eggs=%d" % [SaveData.VERSION, str(test_mode), eggs_all.size()])
	show_menu()

func _build_base() -> void:
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	env_node = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.018, 0.035)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.52, 0.7)
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color(0.03, 0.05, 0.09)
	env.fog_density = 0.012
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.glow_bloom = 0.1
	env.glow_hdr_threshold = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	if test_mode:
		env.glow_enabled = false
		env.fog_enabled = false
	env_node.environment = env
	add_child(env_node)
	dir_light = DirectionalLight3D.new()
	dir_light.rotation_degrees = Vector3(-52, -35, 0)
	dir_light.light_color = Color(0.75, 0.85, 1.0)
	dir_light.light_energy = 0.85
	dir_light.shadow_enabled = not test_mode
	add_child(dir_light)
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.near = 0.1
	camera.far = 140.0
	camera.position = Vector3(0, 5.6, 12.0)
	add_child(camera)
	camera.current = true
	if test_mode:
		get_viewport().scaling_3d_scale = 0.6

func _clear_world() -> void:
	for c in world.get_children():
		c.queue_free()
	enemies.clear()
	shadows.clear()
	projectiles.clear()
	pickups.clear()
	player = null
	boss = null
	hub_model = {}
	domain_node = null
	temp_queue.clear()
	temp_shadows.clear()
	temp_ready_marked = false

func _build_arena(accent: Color, floor_col: Color, fog_col: Color) -> void:
	var floor_mesh: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 15.0
	cyl.bottom_radius = 15.0
	cyl.height = 0.4
	cyl.radial_segments = 36
	floor_mesh.mesh = cyl
	floor_mesh.material_override = Models.mat(floor_col, Color(0, 0, 0), 0.0, 0.55, 0.25)
	floor_mesh.position = Vector3(0, -0.2, 0)
	world.add_child(floor_mesh)
	for rr in [3.6, 7.5, 11.5]:
		var ring: MeshInstance3D = MeshInstance3D.new()
		var tm: TorusMesh = TorusMesh.new()
		tm.inner_radius = float(rr) - 0.07
		tm.outer_radius = float(rr) + 0.07
		tm.rings = 40
		tm.ring_segments = 4
		ring.mesh = tm
		ring.material_override = Models.mat(accent, accent, 1.5, 0.3, 0.0, 0.85, true)
		ring.position = Vector3(0, 0.02, 0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(ring)
	var pillar_mat: StandardMaterial3D = Models.mat(Color(0.05, 0.07, 0.11), Color(0, 0, 0), 0.0, 0.7, 0.3)
	var glow_mat: StandardMaterial3D = Models.mat(accent, accent, 1.8, 0.3, 0.0, 0.95, true)
	for i in range(14):
		var ang: float = float(i) / 14.0 * TAU
		var px: float = cos(ang) * 15.6
		var pz: float = sin(ang) * 15.6
		if absf(px) < 3.0 and pz < -13.0:
			continue
		Models.add_box(world, Vector3(1.2, 5.0, 1.2), pillar_mat, Vector3(px, 2.5, pz))
		Models.add_box(world, Vector3(0.16, 3.6, 0.16), glow_mat, Vector3(px * 0.94, 2.4, pz * 0.94))
	var portal_node: Node3D = Node3D.new()
	portal_node.position = Vector3(0, 3.6, -14.0)
	world.add_child(portal_node)
	var ring_mesh: MeshInstance3D = Models.add_torus(portal_node, 2.5, 3.2, glow_mat, Vector3.ZERO)
	ring_mesh.rotation_degrees = Vector3(90, 0, 0)
	ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm: StandardMaterial3D = Models.mat(Color(accent.r, accent.g, accent.b, 0.28), accent, 1.2, 0.3, 0.0, 0.28, true)
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var disc: MeshInstance3D = Models.add_cyl(portal_node, 2.45, 2.45, 0.12, pm, Vector3.ZERO)
	disc.rotation_degrees = Vector3(90, 0, 0)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l1: OmniLight3D = OmniLight3D.new()
	l1.position = Vector3(0, 4.0, -11.0)
	l1.light_color = accent
	l1.light_energy = 1.4
	l1.omni_range = 16.0
	world.add_child(l1)
	if not test_mode:
		var l2: OmniLight3D = OmniLight3D.new()
		l2.position = Vector3(-9, 3.0, 6)
		l2.light_color = accent
		l2.light_energy = 0.8
		l2.omni_range = 14.0
		world.add_child(l2)
	for i in range(8):
		var ca: float = float(i) / 8.0 * TAU + 0.4
		var cr: float = 9.0 + float(i % 3) * 1.8
		var cr_mesh: MeshInstance3D = Models.add_sphere(world, 0.35 + 0.1 * float(i % 2), glow_mat, Vector3(cos(ca) * cr, 2.2 + float(i % 3) * 0.7, sin(ca) * cr))
		cr_mesh.scale = Vector3(0.7, 1.6, 0.7)
		cr_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# floor sigil: two steady accent rings at the center
	var sig: StandardMaterial3D = Models.mat(Color(accent.r, accent.g, accent.b, 0.35), accent, 0.9, 0.4, 0.0, 0.4, true)
	for sr in [2.1, 2.7]:
		var sm: MeshInstance3D = Models.add_torus(world, float(sr) - 0.05, float(sr) + 0.05, sig, Vector3(0, 0.015, 0))
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# four obelisk pylons on the diagonals
	for k in range(4):
		var ka: float = float(k) / 4.0 * TAU + PI * 0.25
		var kp: Vector3 = Vector3(cos(ka) * 6.2, 0, sin(ka) * 6.2)
		Models.add_box(world, Vector3(0.5, 1.7, 0.5), pillar_mat, kp + Vector3(0, 0.85, 0))
		Models.add_box(world, Vector3(0.16, 1.2, 0.16), glow_mat, kp + Vector3(0, 1.0, 0))
	if not test_mode:
		var p: CPUParticles3D = CPUParticles3D.new()
		p.amount = 26
		p.lifetime = 6.0
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(12, 3.0, 12)
		p.direction = Vector3(0, 1, 0)
		p.spread = 40.0
		p.gravity = Vector3(0, 0.25, 0)
		p.initial_velocity_min = 0.2
		p.initial_velocity_max = 0.7
		p.scale_amount_min = 0.5
		p.scale_amount_max = 1.0
		p.mesh = Fx._particle_mesh(Color(accent.r, accent.g, accent.b, 0.7), 0.14)
		p.position = Vector3(0, 2.5, 0)
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(p)
		p.emitting = true
	if env_node != null and env_node.environment != null:
		env_node.environment.fog_light_color = fog_col

func _build_hub_world() -> void:
	_clear_world()
	_build_arena(Color(0.35, 0.9, 1.0), Color(0.035, 0.05, 0.08), Color(0.02, 0.04, 0.07))
	# dais under the hunter
	var dais_m: StandardMaterial3D = Models.mat(Color(0.05, 0.08, 0.12), Color(0, 0, 0), 0.0, 0.5, 0.3)
	var dais: MeshInstance3D = Models.add_cyl(world, 2.6, 2.8, 0.24, dais_m, Vector3(0, 0.12, 3.5))
	dais.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dais_r: StandardMaterial3D = Models.mat(Color(0.4, 0.9, 1.0), Color(0.4, 0.9, 1.0), 1.4, 0.3, 0.0, 0.9, true)
	var dr: MeshInstance3D = Models.add_torus(world, 2.55, 2.75, dais_r, Vector3(0, 0.25, 3.5))
	dr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# four gate rings behind the hunter, one per gate colour
	var ring_pos: Array = [Vector3(-5.4, 1.6, 0.6), Vector3(-2.0, 1.6, -2.2), Vector3(2.0, 1.6, -2.2), Vector3(5.4, 1.6, 0.6)]
	for gi in range(4):
		var gc: Color = GATES[gi]["accent"]
		var gm: StandardMaterial3D = Models.mat(gc, gc, 1.5, 0.3, 0.0, 0.95, true)
		var gr: MeshInstance3D = Models.add_torus(world, 0.82, 1.0, gm, ring_pos[gi])
		gr.rotation_degrees = Vector3(90, 0, 0)
		gr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var gm2: StandardMaterial3D = Models.mat(Color(gc.r, gc.g, gc.b, 0.2), gc, 1.0, 0.3, 0.0, 0.22, true)
		gm2.cull_mode = BaseMaterial3D.CULL_DISABLED
		var gd: MeshInstance3D = Models.add_cyl(world, 0.8, 0.8, 0.06, gm2, ring_pos[gi])
		gd.rotation_degrees = Vector3(90, 0, 0)
		gd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Models.add_box(world, Vector3(0.36, 0.5, 0.36), Models.mat(Color(0.05, 0.06, 0.1), Color(0, 0, 0), 0.0, 0.6, 0.3), ring_pos[gi] + Vector3(0, -1.35, 0))
	hub_model = Models.build_hunter()
	world.add_child(hub_model["root"])
	hub_model["root"].position = Vector3(0, 0.24, 3.5)
	hub_model["root"].rotation.y = 0.0

func show_menu() -> void:
	state = "menu"
	get_tree().paused = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	_build_hub_world()
	ensure_daily()
	ui.show_menu()
	SaveData.save_data(save)
	print("[GATES] MENU")

func start_gate(idx: int) -> void:
	if state == "gate":
		return
	selected_gate = int(clamp(idx, 0, 3))
	save["selected_gate"] = selected_gate
	gate = GATES[selected_gate]
	get_tree().paused = false
	_clear_world()
	state = "gate"
	_build_arena(gate["accent"], gate["floor"], gate["fog"])
	player = PlayerScript.new()
	world.add_child(player)
	player.setup(self)
	player.global_position = Vector3(0, 0, 5.0)
	ui.show_hud()
	wave_idx = 0
	wave_active = false
	wave_delay = 1.0
	boss = null
	boss_spawned = false
	gate_cleared = false
	arise_pending = false
	arise_timer = 0.0
	result_pending = false
	cam_shake = 0.0
	domain_node = null
	domain_timer = 0.0
	skill_cds = {}
	for id in SKILL_IDS:
		skill_cds[id] = 0.0
	kill_marked = false
	attack_marked = false
	move_marked = false
	temp_queue.clear()
	temp_shadows.clear()
	temp_ready_marked = false
	prune_t = 1.0
	joy_vec = Vector2.ZERO
	apply_player_stats(true)
	_spawn_active_shadows_at_start()
	apply_camera_mode()
	SaveData.save_data(save)
	print("[GATES] GATE_START %d %s" % [selected_gate, str(gate["name"])])

func _spawn_active_shadows_at_start() -> void:
	var actives: Array = _active_shadow_records()
	if actives.is_empty() or player == null:
		return
	var offs: Array = [Vector3(-2.4, 0, 0), Vector3(2.4, 0, 0), Vector3(0, 0, -2.4)]
	for i in range(min(actives.size(), 3)):
		spawn_shadow_node(actives[i], player.global_position + offs[i], false)

func apply_player_stats(heal: bool) -> void:
	if player == null:
		return
	var st: Dictionary = derived_stats()
	player.apply_stats(float(st["max_hp"]), float(st["atk"]), float(st["crit"]), float(st["speed"]), float(st["defense"]), heal)

func derived_stats() -> Dictionary:
	var s: Dictionary = save
	var ghp: float = 0.0
	var gatk: float = 0.0
	var gdef: float = 0.0
	var gcrit: float = 0.0
	for slot in ["weapon", "armor", "accessory"]:
		var it: Dictionary = save["gear"].get(slot, {})
		if it != null and it.size() > 0:
			ghp += float(it.get("hp", 0.0))
			gatk += float(it.get("atk", 0.0))
			gdef += float(it.get("def", 0.0))
			gcrit += float(it.get("crit", 0.0))
	var vit: float = float(save["vit"])
	var strv: float = float(save["str"])
	var agi: float = float(save["agi"])
	var def_raw: float = vit * 1.2 + gdef
	return {
		"max_hp": 100.0 + vit * 12.0 + ghp,
		"atk": 14.0 + strv * 3.0 + gatk,
		"crit": 0.08 + agi * 0.004 + gcrit,
		"speed": 6.3 + agi * 0.05,
		"defense": def_raw / (def_raw + 60.0),
		"power": 1.0 + float(save["int"]) * 0.03
	}

func xp_needed(lv: int) -> int:
	return 60 + (lv - 1) * 40

func add_xp(amount: int) -> int:
	var ups: int = 0
	save["xp"] = int(save["xp"]) + amount
	while int(save["xp"]) >= xp_needed(int(save["level"])):
		save["xp"] = int(save["xp"]) - xp_needed(int(save["level"]))
		save["level"] = int(save["level"]) + 1
		save["stat_points"] = int(save["stat_points"]) + 1
		ups += 1
		print("[GATES] LEVELUP %d" % int(save["level"]))
		set_event_value("level_up", int(save["level"]))
	if ups > 0:
		apply_player_stats(true)
		if ui != null:
			ui.banner("LEVEL UP - LEVEL %d" % int(save["level"]), Color(1.0, 0.85, 0.4), 1.8)
	return ups

func get_move_input() -> Vector2:
	if player == null or not player.alive:
		return Vector2.ZERO
	return joy_vec

func set_joy(v: Vector2) -> void:
	joy_vec = v.limit_length(1.0)

func rank_letter() -> String:
	var lv: int = int(save["level"])
	var clears: int = 0
	for c in save["clears"]:
		clears += int(c)
	var pts: int = lv * 3 + clears * 4
	if pts >= 120:
		return "S"
	if pts >= 80:
		return "A"
	if pts >= 50:
		return "B"
	if pts >= 28:
		return "C"
	if pts >= 12:
		return "D"
	return "E"

func skill_short(id: String) -> String:
	if SKILL_INFO.has(id):
		return str(SKILL_INFO[id]["short"])
	return id

func rarity_color(r: int) -> Color:
	if r <= 0:
		return Color(0.8, 0.84, 0.88)
	if r == 1:
		return Color(0.4, 0.9, 0.5)
	if r == 2:
		return Color(0.4, 0.7, 1.0)
	if r == 3:
		return Color(0.75, 0.45, 1.0)
	return Color(1.0, 0.82, 0.3)

func _roll_gear(min_rarity: int) -> Dictionary:
	var roll: float = rng.randf()
	var rarity: int = 0
	if min_rarity <= 0:
		if roll < 0.5:
			rarity = 0
		elif roll < 0.8:
			rarity = 1
		elif roll < 0.94:
			rarity = 2
		elif roll < 0.99:
			rarity = 3
		else:
			rarity = 4
	else:
		if roll < 0.55:
			rarity = min_rarity
		elif roll < 0.85:
			rarity = min_rarity + 1
		elif roll < 0.97:
			rarity = min_rarity + 2
		else:
			rarity = min_rarity + 3
	rarity = clamp(rarity, 0, 4)
	var slots: Array = ["weapon", "armor", "accessory"]
	var slot: String = str(slots[rng.randi_range(0, 2)])
	var names: Array = []
	if slot == "weapon":
		names = ["Iron Blade", "Hunter Edge", "Shadow Fang", "Moonlight Blade", "Monarch's Judgment"]
	elif slot == "armor":
		names = ["Leather Vest", "Chain Guard", "Night Armor", "Dragonhide", "Monarch's Mantle"]
	else:
		names = ["Copper Ring", "Agate Charm", "Ghost Pendant", "Star Earring", "Monarch's Seal"]
	var lvl: float = float(save["level"])
	var item: Dictionary = {"slot": slot, "rarity": rarity, "name": str(names[rarity]), "atk": 0.0, "def": 0.0, "hp": 0.0, "crit": 0.0}
	if slot == "weapon":
		item["atk"] = roundf((3.0 + lvl * 0.8) * (1.0 + float(rarity) * 0.5))
	elif slot == "armor":
		item["def"] = roundf((2.0 + lvl * 0.5) * (1.0 + float(rarity) * 0.5))
		item["hp"] = roundf((15.0 + lvl * 2.0) * (1.0 + float(rarity) * 0.4))
	else:
		item["crit"] = 0.02 + float(rarity) * 0.015
		item["atk"] = roundf(1.0 + float(rarity) * 1.5)
	return item

func _gear_score(it: Dictionary) -> float:
	return float(it.get("atk", 0.0)) * 2.0 + float(it.get("def", 0.0)) * 2.0 + float(it.get("hp", 0.0)) * 0.5 + float(it.get("crit", 0.0)) * 120.0

func _apply_gear(item: Dictionary) -> void:
	if item.is_empty():
		return
	var slot: String = str(item.get("slot", "weapon"))
	var cur: Dictionary = save["gear"].get(slot, {})
	if cur == null:
		cur = {}
	var sold: int = 0
	if cur.is_empty() or _gear_score(item) > _gear_score(cur):
		if not cur.is_empty():
			sold = (int(cur.get("rarity", 0)) + 1) * 18
			save["gold"] = int(save["gold"]) + sold
			save["total_gold_earned"] = int(save["total_gold_earned"]) + sold
			bump_event("sell_gear")
		save["gear"][slot] = item
		ui.toast("%s equipped: %s" % [slot.to_upper(), str(item["name"])], rarity_color(int(item["rarity"])))
		print("[GATES] LOOT %s %s" % [slot, str(item["name"])])
	else:
		sold = (int(item.get("rarity", 0)) + 1) * 18
		save["gold"] = int(save["gold"]) + sold
		save["total_gold_earned"] = int(save["total_gold_earned"]) + sold
		bump_event("sell_gear")
		ui.toast("Sold %s (+%d gold)" % [str(item["name"]), sold], Color(0.8, 0.85, 0.9))
	apply_player_stats(false)

func _spawn_pickup(kind: String, value: int, gear_item: Dictionary, pos: Vector3) -> void:
	var pk = PickupScript.new()
	world.add_child(pk)
	pk.setup(self, kind, value, gear_item, pos)
	pickups.append(pk)

func collect_pickup(pk) -> void:
	if state != "gate" or pk == null:
		return
	if pk.kind == "xp":
		add_xp(int(pk.value))
		bump_event("xp")
	elif pk.kind == "gold":
		save["gold"] = int(save["gold"]) + int(pk.value)
		save["total_gold_earned"] = int(save["total_gold_earned"]) + int(pk.value)
		set_event_value("gold", int(save["total_gold_earned"]))
		Fx.damage_number(world, pk.global_position + Vector3(0, 0.9, 0), "+%d GOLD" % int(pk.value), Color(1.0, 0.85, 0.35), false)
	else:
		_apply_gear(pk.gear_item)

# ---------------- Waves & enemies ----------------

func wave_total() -> int:
	if gate.has("waves"):
		return (gate["waves"] as Array).size()
	return 0

func _spawn_wave() -> void:
	wave_active = true
	var w: Array = (gate["waves"] as Array)[wave_idx]
	var melee_n: int = int(w[0])
	var ranged_n: int = int(w[1])
	var count: int = melee_n + ranged_n
	var offset: float = rng.randf() * TAU
	for i in range(count):
		var kind: String = "melee"
		if i >= melee_n:
			kind = "ranged"
		var ang: float = offset + float(i) / float(max(count, 1)) * TAU
		var rad: float = 7.5 + rng.randf_range(0.0, 2.5)
		_spawn_enemy(kind, Vector3(cos(ang) * rad, 0, sin(ang) * rad - 1.0), false)
	ui.banner("WAVE %d" % (wave_idx + 1), Color(0.65, 0.95, 1.0), 1.4)
	print("[GATES] WAVE %d" % (wave_idx + 1))

func _spawn_enemy(kind: String, pos: Vector3, is_boss: bool) -> Node3D:
	if is_boss:
		kind = "boss"
	var e = EnemyScript.new()
	world.add_child(e)
	e.setup(self, kind, selected_gate, is_boss)
	e.global_position = Vector3(pos.x, 0.0, pos.z)
	e.rotation.y = rng.randf() * TAU
	enemies.append(e)
	if is_boss:
		boss = e
		ui.banner("BOSS - %s" % str(gate["boss"]).to_upper(), Color(1.0, 0.45, 0.35), 2.0)
		Fx.ring_pulse(world, pos, gate["accent"], 9.0, 0.9)
		print("[GATES] BOSS")
	return e

func get_enemy_target(e) -> Node3D:
	var best: Node3D = null
	var best_d: float = 9999.0
	if player != null and player.alive and player.stealth_t <= 0.0:
		var d: float = e.global_position.distance_to(player.global_position)
		if d < best_d:
			best_d = d
			best = player
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			var d2: float = e.global_position.distance_to(s.global_position)
			if d2 < best_d:
				best_d = d2
				best = s
	return best

func get_shadow_target(s) -> Node3D:
	var best = null
	var best_d: float = 9999.0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			var d: float = s.global_position.distance_to(e.global_position)
			if d < best_d:
				best_d = d
				best = e
	return best

func enemy_melee_hit(e, reach: float, atk_v: float) -> void:
	if player != null and player.alive:
		if e.global_position.distance_to(player.global_position) <= reach:
			player.take_damage(atk_v, e.global_position)
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			if e.global_position.distance_to(s.global_position) <= reach:
				s.take_damage(atk_v * 0.8, e.global_position)

func do_boss_slam(e, radius: float, dmg: float) -> void:
	Fx.ring_pulse(world, e.global_position, Color(1.0, 0.4, 0.25), radius * 1.25, 0.55)
	cam_shake = max(cam_shake, 0.9)
	hitstop(0.05)
	if player != null and player.alive:
		if e.global_position.distance_to(player.global_position) <= radius:
			player.take_damage(dmg, e.global_position)
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			if e.global_position.distance_to(s.global_position) <= radius:
				s.take_damage(dmg * 0.8, e.global_position)

func damage_enemy(e, dmg: float, crit: bool, from_pos: Vector3, source: String, bonus: bool) -> void:
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	var final_dmg: float = dmg
	if bonus and e.fear_t > 0.0:
		final_dmg *= 1.25
	e.take_damage(final_dmg, crit, from_pos, source)

func on_enemy_hit(e, dmg: float, crit: bool, source: String) -> void:
	if e == null or not is_instance_valid(e) or not e.model.has("height"):
		return
	var pos: Vector3 = e.global_position + Vector3(0, float(e.model["height"]) * 0.72, 0)
	if crit:
		Fx.damage_number(world, pos, "%d!" % int(round(dmg)), Color(1.0, 0.85, 0.3), true)
		bump_event("crit")
	else:
		Fx.damage_number(world, pos, str(int(round(dmg))), Color(1, 1, 1), false)
	if not test_mode:
		Fx.burst(world, e.global_position + Vector3(0, 1.0, 0), Color(0.6, 0.9, 1.0, 1.0), 5, 1.5, 4.0, 1.6, 0.3, -4.0)
	cam_shake = max(cam_shake, 0.16)
	hitstop(0.02)

func on_enemy_died(e, source: String) -> void:
	if state != "gate":
		return
	save["total_kills"] = int(save["total_kills"]) + 1
	bump_event("kills")
	if source == "shadow":
		bump_event("shadow_kill")
	Fx.burst(world, e.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.5, 0.2, 1.0), 14, 2.0, 6.0, 2.4, 0.55, -3.0)
	Fx.ring_pulse(world, e.global_position, Color(1.0, 0.6, 0.3), 3.0, 0.4)
	if not e.boss:
		if not kill_marked:
			kill_marked = true
			print("[GATES] KILL")
		var pos: Vector3 = e.global_position
		_spawn_pickup("xp", 10 + selected_gate * 6, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
		if rng.randf() < 0.85:
			_spawn_pickup("gold", 4 + selected_gate * 3 + rng.randi_range(0, 4), {}, pos + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5)))
		if rng.randf() < 0.16:
			_spawn_pickup("gear", 0, _roll_gear(0), pos)
		temp_queue.append({"kind": str(e.kind), "pos": Vector3(pos.x, 0.0, pos.z)})
		if temp_queue.size() > 6:
			temp_queue.pop_front()
		if not temp_ready_marked:
			temp_ready_marked = true
			print("[GATES] TEMP_READY")
	else:
		save["bosses"] = int(save["bosses"]) + 1
		bump_event("boss_kill")
		last_boss_name = str(e.name_str) + " Shadow"
		last_boss_gate = selected_gate
		var bpos: Vector3 = e.global_position
		_spawn_pickup("xp", 60 + selected_gate * 30, {}, bpos)
		_spawn_pickup("gold", 30 + selected_gate * 20, {}, bpos + Vector3(0.5, 0, 0.3))
		_spawn_pickup("gear", 0, _roll_gear(2), bpos + Vector3(-0.5, 0, 0.3))
		boss = null
		arise_pending = true
		arise_timer = 7.0
		arise_pos = bpos
		ui.banner("BOSS DOWN", Color(1.0, 0.85, 0.4), 1.8)
		cam_shake = 0.8
		slow_motion(0.4, 0.5)
		print("[GATES] BOSS_DOWN")
		print("[GATES] ARISE_SHOWN")

# ---------------- Player events ----------------

func on_player_attack(p) -> void:
	bump_event("attack")
	if not attack_marked:
		attack_marked = true
		print("[GATES] ATTACK")
	var power: float = float(derived_stats()["power"])
	var mult: float = 1.0
	if p.combo == 1:
		mult = 1.05
	elif p.combo == 2:
		mult = 1.5
	var is_crit: bool = rng.randf() < p.crit
	var dmg: float = p.atk * mult * power
	if is_crit:
		dmg *= 1.6
	var hit_any: bool = false
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var to: Vector3 = e.global_position - p.global_position
		to.y = 0.0
		var d: float = to.length()
		if d > 3.0 + (0.5 if e.boss else 0.0):
			continue
		if d > 0.1:
			var dotv: float = to.normalized().dot(p.facing())
			if dotv < -0.25:
				continue
		damage_enemy(e, dmg, is_crit, p.global_position, "player", true)
		hit_any = true
	if hit_any:
		cam_shake = max(cam_shake, 0.35)
		hitstop(0.035)
		Fx.ring_pulse(world, p.global_position + p.facing() * 1.2, gate["accent"], 2.2, 0.25)

func on_player_dodge(p) -> void:
	bump_event("dodge")
	Fx.ring_pulse(world, p.global_position, Color(0.5, 0.9, 1.0), 1.8, 0.25)
	print("[GATES] DODGE")

func on_player_hit(p, dmg: float) -> void:
	ui.damage_vignette()
	Fx.damage_number(world, p.global_position + Vector3(0, 1.9, 0), "-%d" % int(round(dmg)), Color(1.0, 0.3, 0.3), false)
	cam_shake = max(cam_shake, 0.4)
	print("[GATES] PLAYER_HIT %d" % int(round(dmg)))

func on_player_dead() -> void:
	set_joy(Vector2.ZERO)
	print("[GATES] DEFEAT")
	if ui != null:
		ui.show_defeat()

# ---------------- Skills ----------------

func use_skill(id: String) -> void:
	if state != "gate" or player == null or not player.alive:
		return
	if not SKILL_INFO.has(id):
		return
	if float(skill_cds.get(id, 0.0)) > 0.0:
		return
	var cdr: float = clamp(float(save["int"]) * 0.008, 0.0, 0.3)
	skill_cds[id] = float(SKILL_INFO[id]["cd"]) * (1.0 - cdr)
	var power: float = float(derived_stats()["power"])
	var ip: float = float(save["int"])
	match id:
		"ruler":
			cam_shake = 0.4
			Fx.ring_pulse(world, player.global_position, Color(0.4, 0.85, 1.0), 11.0, 0.5)
			for e in enemies:
				if is_instance_valid(e) and e.alive:
					var to: Vector3 = player.global_position - e.global_position
					to.y = 0.0
					var d: float = to.length()
					if d < 11.0 and d > 0.5:
						e.knock += to.normalized() * 16.0
						damage_enemy(e, (18.0 + ip * 1.5) * power, false, player.global_position, "skill", true)
			print("[GATES] SKILL ruler")
		"stealth":
			player.start_stealth(4.0)
			Fx.smoke_rise(world, player.global_position, 14)
			print("[GATES] SKILL stealth")
		"dash":
			var dir: Vector3 = player.facing()
			var from: Vector3 = player.global_position
			var to_pos: Vector3 = from + dir * 6.5
			if Vector2(to_pos.x, to_pos.z).length() > 14.0:
				var n: Vector3 = Vector3(to_pos.x, 0, to_pos.z).normalized() * 14.0
				to_pos = Vector3(n.x, 0, n.z)
			player.global_position = Vector3(to_pos.x, 0.0, to_pos.z)
			player.invuln = max(player.invuln, 0.55)
			for e in enemies:
				if is_instance_valid(e) and e.alive:
					var rel: Vector3 = e.global_position - from
					rel.y = 0.0
					var along: float = rel.dot(dir)
					var perp: float = (rel - dir * along).length()
					if along > -1.0 and along < 7.5 and perp < 2.2:
						damage_enemy(e, player.atk * 0.8 * power, false, from, "skill", true)
			Fx.ring_pulse(world, from, Color(0.4, 0.9, 1.0), 2.4, 0.3)
			Fx.ring_pulse(world, player.global_position, Color(0.4, 0.9, 1.0), 2.4, 0.3)
			print("[GATES] SKILL dash")
		"bloodlust":
			player.bloodlust_t = 6.0
			for e in enemies:
				if is_instance_valid(e) and e.alive:
					e.apply_fear(6.0)
			Fx.ring_pulse(world, player.global_position, Color(1.0, 0.2, 0.25), 8.0, 0.5)
			print("[GATES] SKILL bloodlust")
		"rush":
			var base_dir: Vector3 = player.facing()
			for i in range(6):
				var ang: float = (float(i) - 2.5) * 0.16
				var d2: Vector3 = base_dir.rotated(Vector3.UP, ang)
				spawn_player_projectile(player.global_position + Vector3(0, 1.1, 0) + d2 * 0.8, d2 * 24.0, player.atk * 0.7 * power, d2)
			print("[GATES] SKILL rush")
		"domain":
			if domain_node != null and is_instance_valid(domain_node):
				domain_node.queue_free()
			domain_node = _make_domain_visual()
			domain_timer = 6.0
			domain_tick = 0.0
			print("[GATES] SKILL domain")
	bump_event("skill_" + id)

func _make_domain_visual() -> Node3D:
	var root: Node3D = Node3D.new()
	world.add_child(root)
	root.global_position = Vector3(player.global_position.x, 0.08, player.global_position.z)
	var m: StandardMaterial3D = Models.mat(Color(0.25, 0.1, 0.42, 0.32), Color(0.55, 0.3, 0.95), 1.4, 0.4, 0.0, 0.32, true)
	var disc: MeshInstance3D = Models.add_cyl(root, 7.0, 7.0, 0.08, m, Vector3.ZERO)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rm: StandardMaterial3D = Models.mat(Color(0.65, 0.4, 1.0), Color(0.65, 0.4, 1.0), 2.0, 0.3, 0.0, 0.9, true)
	var ring: MeshInstance3D = Models.add_torus(root, 6.8, 7.1, rm, Vector3.ZERO)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root

func _domain_pulse() -> void:
	if player == null:
		return
	Fx.ring_pulse(world, player.global_position, Color(0.7, 0.4, 1.0), 7.0, 0.45)
	var dmg: float = 20.0 * float(derived_stats()["power"])
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			if e.global_position.distance_to(player.global_position) < 7.2:
				e.apply_slow(0.8)
				damage_enemy(e, dmg, false, player.global_position, "skill", true)

# ---------------- Shadows ----------------

func _active_shadow_records() -> Array:
	var out: Array = []
	for rec in save["shadows"]:
		if int(rec.get("active", 0)) == 1:
			out.append(rec)
	return out

func spawn_shadow_node(rec: Dictionary, pos: Vector3, rising: bool) -> void:
	var sh = ShadowScript.new()
	world.add_child(sh)
	sh.setup(self, int(rec.get("tier", 1)), float(rec.get("atk", 12.0)), str(rec.get("name", "Shadow Soldier")))
	sh.sid = int(rec.get("sid", 0))
	sh.global_position = Vector3(pos.x, 0.0, pos.z)
	if not rising:
		sh.rising = false
		sh.rise_t = 0.0
		sh.model["root"].position.y = 0.0
	shadows.append(sh)

func _normalize_shadows() -> void:
	var arr: Array = save["shadows"]
	var actives: Array = []
	for i in range(arr.size()):
		if int(arr[i].get("active", 0)) == 1:
			actives.append(i)
	if actives.size() > 3:
		actives.sort_custom(func(a, b): return float(arr[a]["atk"]) < float(arr[b]["atk"]))
		while actives.size() > 3:
			var idx: int = int(actives.pop_front())
			if idx >= 0 and idx < arr.size():
				arr[idx]["active"] = 0

func _extract_shadow_at(pos: Vector3) -> void:
	var tier: int = 1 + selected_gate
	var atk_v: float = 14.0 + float(selected_gate) * 6.0 + float(save["level"]) * 1.2
	sid_counter = int(Time.get_ticks_msec() % 100000) + sid_counter
	var rec: Dictionary = {"sid": sid_counter, "name": last_boss_name, "tier": tier, "atk": atk_v, "gate": selected_gate, "active": 1}
	var arr: Array = save["shadows"]
	arr.append(rec)
	_normalize_shadows()
	SaveData.save_data(save)
	# remove any shadow nodes no longer active
	var active_ids: Array = []
	for a in _active_shadow_records():
		active_ids.append(int(a.get("sid", 0)))
	for s in shadows:
		if is_instance_valid(s) and not s.is_temp:
			if not active_ids.has(int(s.sid)):
				Fx.smoke_rise(world, s.global_position, 12)
				s.queue_free()
	# new soldier rises where the boss fell
	var still_active: bool = false
	for a in _active_shadow_records():
		if int(a.get("sid", 0)) == int(rec["sid"]):
			still_active = true
	if still_active:
		spawn_shadow_node(rec, pos, true)
		Fx.smoke_rise(world, pos, 26)

func on_shadow_ready(s) -> void:
	print("[GATES] SHADOW_READY")

func on_shadow_died(s) -> void:
	Fx.smoke_rise(world, s.global_position, 12)
	print("[GATES] SHADOW_DOWN")

func shadow_hit(s, e, atk_v: float) -> void:
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	damage_enemy(e, atk_v * (1.0 + float(save["int"]) * 0.02), false, s.global_position, "shadow", true)

func upgrade_shadow() -> bool:
	var arr: Array = save["shadows"]
	if arr.is_empty():
		return false
	var best: int = -1
	var best_atk: float = -1.0
	for i in range(arr.size()):
		if int(arr[i].get("active", 0)) == 1 and float(arr[i].get("atk", 0.0)) > best_atk:
			best_atk = float(arr[i].get("atk", 0.0))
			best = i
	if best < 0:
		for i in range(arr.size()):
			if float(arr[i].get("atk", 0.0)) > best_atk:
				best_atk = float(arr[i].get("atk", 0.0))
				best = i
	if best < 0:
		return false
	var cost: int = 100 * int(arr[best].get("tier", 1))
	if int(save["gold"]) < cost:
		if ui != null:
			ui.toast("Need %d gold to upgrade" % cost, Color(1.0, 0.6, 0.5))
		return false
	save["gold"] = int(save["gold"]) - cost
	arr[best]["tier"] = int(arr[best].get("tier", 1)) + 1
	arr[best]["atk"] = float(arr[best].get("atk", 10.0)) + 6.0
	bump_event("upgrade_shadow")
	SaveData.save_data(save)
	ui.refresh_menu()
	return true

# ---------------- Projectiles ----------------

func spawn_enemy_projectile(pos: Vector3, vel: Vector3, atk_v: float, owner_node) -> void:
	var p = ProjectileScript.new()
	world.add_child(p)
	var col: Color = Color(0.4, 0.8, 1.0)
	if gate.has("accent"):
		col = gate["accent"]
	p.setup(self, "enemy", atk_v, vel, col, owner_node)
	p.global_position = pos
	projectiles.append(p)

func spawn_player_projectile(pos: Vector3, vel: Vector3, dmg: float, dir: Vector3) -> void:
	var p = ProjectileScript.new()
	world.add_child(p)
	p.setup(self, "player", dmg, vel, Color(0.5, 0.95, 1.0), player)
	p.global_position = pos
	projectiles.append(p)

func projectile_hits_player(dmg: float, pos: Vector3) -> bool:
	if player == null or not player.alive:
		return false
	var d: float = Vector2(player.global_position.x - pos.x, player.global_position.z - pos.z).length()
	if d < 0.9:
		return player.take_damage(dmg, pos)
	return false

func projectile_hits_shadows(dmg: float, pos: Vector3) -> bool:
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			var d: float = Vector2(s.global_position.x - pos.x, s.global_position.z - pos.z).length()
			if d < 0.95:
				s.take_damage(dmg, pos)
				return true
	return false

func projectile_find_enemy(pos: Vector3):
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			var d: float = Vector2(e.global_position.x - pos.x, e.global_position.z - pos.z).length()
			var rad: float = 1.0
			if e.boss:
				rad = 1.7
			if d < rad:
				return e
	return null

func damage_enemy_with_projectile(e, dmg: float, pos: Vector3) -> void:
	damage_enemy(e, dmg, false, pos, "player", true)

# ---------------- ARISE & gate completion ----------------

func on_arise_tapped() -> void:
	if not arise_pending:
		return
	arise_pending = false
	arise_timer = 0.0
	_extract_shadow_at(arise_pos)
	bump_event("arise")
	print("[GATES] ARISE_DONE")
	await get_tree().create_timer(1.7).timeout
	if state == "gate" and not result_pending and not gate_cleared and player != null and player.alive:
		_complete_gate(true)

func temp_arise_available() -> bool:
	if state != "gate" or temp_queue.is_empty():
		return false
	if player == null or not player.alive:
		return false
	if result_pending or gate_cleared:
		return false
	if get_tree().paused:
		return false
	return true

func temp_arise_count() -> int:
	return temp_queue.size()

func on_temp_arise_tapped() -> void:
	if not temp_arise_available():
		return
	var rec: Dictionary = temp_queue.pop_back()
	var pos: Vector3 = rec["pos"]
	var kind_s: String = str(rec.get("kind", "melee"))
	var sh = ShadowScript.new()
	sh.is_temp = true
	world.add_child(sh)
	var atk_v: float = 11.0 + float(selected_gate) * 5.0 + float(save["level"]) * 0.9
	var nm: String = "Risen Shaman" if kind_s == "ranged" else "Risen Goblin"
	sh.setup(self, 1 + selected_gate, atk_v, nm, kind_s)
	sh.sid = -1 - int(temp_shadows.size())
	sh.global_position = Vector3(pos.x, 0.0, pos.z)
	shadows.append(sh)
	temp_shadows.append(sh)
	var live: Array = []
	for t2 in temp_shadows:
		if is_instance_valid(t2) and t2.alive:
			live.append(t2)
	temp_shadows = live
	while temp_shadows.size() > 2:
		var old = temp_shadows.pop_front()
		if is_instance_valid(old):
			Fx.smoke_rise(world, old.global_position, 8)
			old.queue_free()
	Fx.smoke_rise(world, pos, 18)
	bump_event("temp_arise")
	print("[GATES] TEMP_ARISE")

func _complete_gate(with_shadow: bool) -> void:
	if gate_cleared or state != "gate":
		return
	gate_cleared = true
	result_pending = true
	get_tree().paused = false
	set_joy(Vector2.ZERO)
	var g: Dictionary = gate
	var gold_gain: int = int(g["reward_gold"])
	var xp_gain: int = int(g["reward_xp"])
	var clears: Array = save["clears"]
	clears[selected_gate] = int(clears[selected_gate]) + 1
	save["gold"] = int(save["gold"]) + gold_gain
	save["total_gold_earned"] = int(save["total_gold_earned"]) + gold_gain
	set_event_value("gold", int(save["total_gold_earned"]))
	bump_event("gate_clear")
	ensure_daily()
	if not bool(save["quest_done"]):
		save["quest_done"] = true
		var today: String = Time.get_date_string_from_system()
		var last: String = str(save["last_daily"])
		var yday: String = Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
		if last == yday:
			save["streak"] = int(save["streak"]) + 1
		else:
			save["streak"] = 1
		save["last_daily"] = today
		save["gold"] = int(save["gold"]) + 100
		save["total_gold_earned"] = int(save["total_gold_earned"]) + 100
		gold_gain += 100
		xp_gain += 50
	var lvls: int = add_xp(xp_gain)
	var shadow_msg: String = "No shadow extracted."
	if with_shadow:
		shadow_msg = "Shadow extracted: %s" % last_boss_name
	var txt: String = "Rewards\n+%d gold\n+%d EXP\n%d level up(s)\n%s\n\nGold: %d   Level: %d" % [gold_gain, xp_gain, lvls, shadow_msg, int(save["gold"]), int(save["level"])]
	apply_player_stats(false)
	SaveData.save_data(save)
	ui.show_result(txt)
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	print("[GATES] GATE_CLEAR")

func return_to_hub() -> void:
	if state != "gate":
		return
	state = "menu"
	get_tree().paused = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	result_pending = false
	arise_pending = false
	gate_cleared = false
	_build_hub_world()
	ensure_daily()
	ui.show_menu()
	SaveData.save_data(save)
	print("[GATES] MENU")

func abandon_gate() -> void:
	if state != "gate":
		return
	state = "menu"
	get_tree().paused = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	result_pending = false
	arise_pending = false
	gate_cleared = false
	_build_hub_world()
	ensure_daily()
	ui.show_menu()
	SaveData.save_data(save)
	print("[GATES] MENU")

# ---------------- Save / daily / eggs ----------------

func ensure_daily() -> void:
	var today: String = Time.get_date_string_from_system()
	if str(save.get("quest_date", "")) != today:
		save["quest_date"] = today
		save["quest_done"] = false
		var last: String = str(save.get("last_daily", ""))
		var yday: String = Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
		if last != "" and last != yday and last != today:
			save["streak"] = 0

func daily_quest_text() -> String:
	var done: bool = bool(save.get("quest_done", false))
	if done:
		return "Clear 1 gate  -  DONE (+100 gold)"
	return "Clear 1 gate  -  open (+100 gold, +50 EXP)"

func daily_hint() -> String:
	var unfound: Array = []
	for e in eggs_all:
		if not save["eggs"].has("e%d" % int(e["id"])):
			unfound.append(e)
	if unfound.is_empty():
		return "All eggs found."
	var day: int = int(Time.get_unix_time_from_system() / 86400.0)
	var e2: Dictionary = unfound[day % unfound.size()]
	return str(e2["hint"])

func egg_count() -> int:
	var c: int = 0
	for k in save["eggs"].keys():
		c += 1
	return c

func bump_event(ev: String, amount: int = 1) -> void:
	var c: Dictionary = save["counters"]
	var cur: int = int(c.get(ev, 0)) + amount
	c[ev] = cur
	_check_eggs(ev, cur)

func set_event_value(ev: String, val: int) -> void:
	var c: Dictionary = save["counters"]
	var cur: int = max(int(c.get(ev, 0)), val)
	c[ev] = cur
	_check_eggs(ev, cur)

func _check_eggs(ev: String, value: int) -> void:
	var changed: bool = false
	for e in eggs_all:
		if str(e["ev"]) == ev and int(e["n"]) <= value:
			var key: String = "e%d" % int(e["id"])
			if not save["eggs"].has(key):
				save["eggs"][key] = 1
				changed = true
	if changed:
		print("[GATES] EGGS %d" % egg_count())
		if state == "menu" and ui != null:
			ui.refresh_menu()
			ui.refresh_panels()

func spend_stat(stat: String) -> bool:
	if int(save["stat_points"]) <= 0:
		return false
	if not ["str", "agi", "vit", "int"].has(stat):
		return false
	save["stat_points"] = int(save["stat_points"]) - 1
	save[stat] = int(save[stat]) + 1
	bump_event("stat_point")
	apply_player_stats(false)
	SaveData.save_data(save)
	ui.refresh_menu()
	return true

func reset_save() -> void:
	save = SaveData.default_data()
	selected_gate = 0
	SaveData.save_data(save)
	ensure_daily()
	apply_graphics()
	ui.refresh_menu()

# ---------------- Text helpers ----------------

func character_text() -> String:
	var st: Dictionary = derived_stats()
	var s: Dictionary = save
	return "LEVEL %d   RANK %s\n\nSTR %d   (attack +%d)\nAGI %d   (speed, crit)\nVIT %d   (health, armor)\nINT %d   (skill power, cooldown)\n\nHP  %d\nATK %d\nCRIT %d%%\nSPEED %.1f\nDEFENSE %d%%" % [int(s["level"]), rank_letter(), int(s["str"]), int(s["str"]) * 3, int(s["agi"]), int(s["vit"]), int(s["int"]), int(round(float(st["max_hp"]))), int(round(float(st["atk"]))), int(round(float(st["crit"]) * 100.0)), float(st["speed"]), int(round(float(st["defense"]) * 100.0))]

func _item_stat_line(it: Dictionary) -> String:
	var parts: Array = []
	if float(it.get("atk", 0.0)) > 0.0:
		parts.append("ATK +%d" % int(round(float(it["atk"]))))
	if float(it.get("def", 0.0)) > 0.0:
		parts.append("DEF +%d" % int(round(float(it["def"]))))
	if float(it.get("hp", 0.0)) > 0.0:
		parts.append("HP +%d" % int(round(float(it["hp"]))))
	if float(it.get("crit", 0.0)) > 0.0:
		parts.append("CRIT +%d%%" % int(round(float(it["crit"]) * 100.0)))
	return " ".join(parts)

func gear_text() -> String:
	var lines: Array = []
	for slot in ["weapon", "armor", "accessory"]:
		var it: Dictionary = save["gear"].get(slot, {})
		if it == null or it.is_empty():
			lines.append("%s: (empty)" % slot.to_upper())
		else:
			var rar: int = int(it.get("rarity", 0))
			lines.append("%s: %s  [%s]  %s" % [slot.to_upper(), str(it.get("name", "?")), str(RARITY_NAMES[clamp(rar, 0, 4)]), _item_stat_line(it)])
	return "\n".join(lines)

func shadows_text() -> String:
	var arr: Array = save["shadows"]
	if arr.is_empty():
		return "No shadows yet.\nFell a gate boss, then tap ARISE to extract its shadow."
	var lines: Array = []
	for i in range(arr.size()):
		var rec: Dictionary = arr[i]
		var on: bool = int(rec.get("active", 0)) == 1
		var gidx: int = clamp(int(rec.get("gate", 0)), 0, 3)
		lines.append("%s %s\n    rank %s  tier %d  ATK %d" % ["[ACTIVE]" if on else "[RESTING]", str(rec.get("name", "Shadow")), str(GATES[gidx]["rank"]), int(rec.get("tier", 1)), int(round(float(rec.get("atk", 0.0))))])
	return "\n".join(lines)

func skills_text() -> String:
	var lines: Array = []
	for id in SKILL_IDS:
		var info: Dictionary = SKILL_INFO[id]
		lines.append("%s  (%s)  -  cooldown %ds\n%s" % [str(info["name"]), str(info["short"]), int(info["cd"]), str(info["desc"])])
	return "\n\n".join(lines)

# ---------------- Pause / settings / camera ----------------

func pause_game() -> void:
	if state != "gate" or get_tree().paused:
		return
	get_tree().paused = true
	set_joy(Vector2.ZERO)
	bump_event("pause_open")
	print("[GATES] PAUSE")

func resume_game() -> void:
	if not get_tree().paused:
		return
	get_tree().paused = false
	print("[GATES] RESUME")

func settings() -> Dictionary:
	if typeof(save.get("settings")) != TYPE_DICTIONARY:
		save["settings"] = SaveData.default_settings()
	return save["settings"]

func quality_preset(q: String) -> Dictionary:
	if q == "LOW":
		return {"glow": false, "shadows": false, "particles": false, "res_scale": 65}
	if q == "HIGH":
		return {"glow": true, "shadows": true, "particles": true, "res_scale": 100}
	return {"glow": true, "shadows": false, "particles": true, "res_scale": 85}

func set_quality(q: String) -> void:
	q = q.to_upper()
	if not ["LOW", "MEDIUM", "HIGH"].has(q):
		return
	var st: Dictionary = settings()
	st["quality"] = q
	var pre: Dictionary = quality_preset(q)
	for k in pre.keys():
		st[k] = pre[k]
	bump_event("graphics_change")
	if q == "LOW":
		bump_event("quality_low")
	apply_graphics()
	SaveData.save_data(save)
	print("[GATES] QUALITY %s" % q)
	if ui != null:
		ui.refresh_settings()

func toggle_setting(key: String) -> void:
	var st: Dictionary = settings()
	if key == "camera":
		st["camera"] = "first" if str(st.get("camera", "third")) != "first" else "third"
		bump_event("camera_toggle")
		apply_camera_mode()
		print("[GATES] CAMERA %s" % str(st["camera"]))
	else:
		st[key] = not bool(st.get(key, true))
		bump_event("graphics_change")
		apply_graphics()
		print("[GATES] SETTING %s %s" % [key, str(st[key])])
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_settings()

func adjust_res(d: int) -> void:
	var st: Dictionary = settings()
	st["res_scale"] = int(clamp(int(st.get("res_scale", 85)) + 5 * d, 50, 100))
	bump_event("graphics_change")
	apply_graphics()
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_settings()

func adjust_fov(d: int) -> void:
	var st: Dictionary = settings()
	st["fov"] = int(clamp(int(st.get("fov", 62)) + 4 * d, 48, 84))
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_settings()

func apply_graphics() -> void:
	var st: Dictionary = settings()
	var q: String = str(st.get("quality", "MEDIUM"))
	var low: bool = q == "LOW"
	var glow_on: bool = bool(st.get("glow", true)) and not low
	var sh_on: bool = bool(st.get("shadows", true)) and not low
	var pt_on: bool = bool(st.get("particles", true)) and not low
	var rs: int = int(clamp(int(st.get("res_scale", 85)), 50, 100))
	if env_node != null and env_node.environment != null:
		env_node.environment.glow_enabled = glow_on and not test_mode
		env_node.environment.fog_enabled = not low and not test_mode
	if dir_light != null:
		dir_light.shadow_enabled = sh_on and not test_mode
	if pt_on:
		Fx.fx_scale = 0.55 if q == "MEDIUM" else 1.0
	else:
		Fx.fx_scale = 0.0
	var sc: float = float(rs) / 100.0
	if test_mode:
		sc = min(sc, 0.6)
	get_viewport().scaling_3d_scale = sc
	apply_camera_mode()

func apply_camera_mode() -> void:
	if player == null or not is_instance_valid(player):
		return
	var first: bool = str(settings().get("camera", "third")) == "first" and player.alive
	if player.model.has("root") and is_instance_valid(player.model["root"]):
		(player.model["root"] as Node3D).visible = not first

func on_back_pressed() -> void:
	if ui != null and ui.handle_back():
		return
	if state == "menu":
		get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		on_back_pressed()

# ---------------- Time effects ----------------

func hitstop(dur: float) -> void:
	if test_mode:
		return
	Engine.time_scale = 0.1
	var t: SceneTreeTimer = get_tree().create_timer(dur, true, false, true)
	t.timeout.connect(_restore_time)

func _restore_time() -> void:
	Engine.time_scale = base_time_scale

func slow_motion(target: float, real_sec: float) -> void:
	if test_mode:
		return
	base_time_scale = target
	Engine.time_scale = target
	var t: SceneTreeTimer = get_tree().create_timer(real_sec, true, false, true)
	t.timeout.connect(_end_slow)

func _end_slow() -> void:
	base_time_scale = 1.0
	Engine.time_scale = 1.0

# ---------------- Main loop ----------------

func _process(delta: float) -> void:
	clock_t += delta
	_update_camera(delta)
	if state == "menu":
		_animate_hub()
		return
	if state != "gate" or player == null:
		return
	for id in SKILL_IDS:
		if float(skill_cds.get(id, 0.0)) > 0.0:
			skill_cds[id] = max(0.0, float(skill_cds[id]) - delta)
	if domain_node != null and is_instance_valid(domain_node):
		domain_timer -= delta
		domain_tick -= delta
		domain_node.global_position = Vector3(player.global_position.x, 0.08, player.global_position.z)
		if domain_tick <= 0.0 and player.alive:
			domain_tick = 0.45
			_domain_pulse()
		if domain_timer <= 0.0:
			domain_node.queue_free()
			domain_node = null
	if player.alive and not move_marked and player.moved_total > 2.0:
		move_marked = true
		print("[GATES] MOVE")
	if not player.alive:
		return
	prune_t -= delta
	if prune_t <= 0.0:
		prune_t = 1.0
		enemies = enemies.filter(func(x): return is_instance_valid(x))
		shadows = shadows.filter(func(x): return is_instance_valid(x))
		projectiles = projectiles.filter(func(x): return is_instance_valid(x))
		pickups = pickups.filter(func(x): return is_instance_valid(x))
	var alive_count: int = 0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			alive_count += 1
	if not boss_spawned and not gate_cleared:
		if wave_active and alive_count == 0:
			wave_active = false
			wave_idx += 1
			wave_delay = 1.2
		if not wave_active and wave_delay > 0.0:
			wave_delay -= delta
			if wave_delay <= 0.0:
				if wave_idx >= wave_total():
					boss_spawned = true
					_spawn_enemy("boss", Vector3(0, 0, -5.0), true)
				else:
					_spawn_wave()
	elif boss_spawned and not gate_cleared and not result_pending:
		if arise_pending:
			arise_timer -= delta
			if arise_timer <= 0.0:
				arise_pending = false
				_complete_gate(false)
	# soft separation between enemies
	var n: int = enemies.size()
	for i in range(n):
		var a = enemies[i]
		if not is_instance_valid(a) or not a.alive:
			continue
		for j in range(i + 1, n):
			var b = enemies[j]
			if not is_instance_valid(b) or not b.alive:
				continue
			var d: Vector3 = a.global_position - b.global_position
			d.y = 0.0
			var dl: float = d.length()
			if dl > 0.01 and dl < 1.15:
				var push: Vector3 = d.normalized() * (1.15 - dl) * 0.35
				a.global_position += push
				b.global_position -= push
			elif dl <= 0.01:
				a.global_position += Vector3(0.2, 0, 0)

func _update_camera(delta: float) -> void:
	if camera == null:
		return
	var st: Dictionary = settings()
	var want_fov: float = 62.0
	if state != "menu":
		want_fov = float(st.get("fov", 62))
	if absf(camera.fov - want_fov) > 0.05:
		camera.fov = lerp(camera.fov, want_fov, clamp(delta * 6.0, 0.0, 1.0))
	var shake_off: Vector3 = Vector3.ZERO
	if cam_shake > 0.0:
		cam_shake = max(0.0, cam_shake - delta * 2.6)
		shake_off = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), 0.0) * cam_shake * 0.35
	if state == "menu":
		var ang: float = sin(clock_t * 0.22) * 0.22
		camera.position = Vector3(sin(ang) * 11.5, 5.4, cos(ang) * 11.5)
		camera.look_at(Vector3(0, 2.4, -4.5), Vector3.UP)
	elif player != null:
		var first: bool = str(st.get("camera", "third")) == "first" and player.alive
		if player.model.has("root") and is_instance_valid(player.model["root"]):
			(player.model["root"] as Node3D).visible = not first
		if first:
			var fwd: Vector3 = player.facing()
			var eye: Vector3 = player.eye_pos() + fwd * 0.22
			camera.position = camera.position.lerp(eye, clamp(delta * 16.0, 0.0, 1.0)) + shake_off * 0.35
			camera.look_at(eye + fwd * 6.0 + Vector3(0.0, 0.55, 0.0), Vector3.UP)
		else:
			var off_y: float = 10.6
			var off_z: float = 10.2
			if boss != null and is_instance_valid(boss) and boss.alive:
				off_y = 11.8
				off_z = 11.2
			var want: Vector3 = player.global_position + Vector3(0.0, off_y, off_z)
			camera.position = camera.position.lerp(want, clamp(delta * 5.0, 0.0, 1.0)) + shake_off
			camera.look_at(player.global_position + Vector3(0.0, 1.3, -0.8), Vector3.UP)

func _animate_hub() -> void:
	if hub_model.is_empty() or not hub_model.has("hips"):
		return
	var t: float = clock_t
	var hips: Node3D = hub_model["hips"]
	hips.position = Vector3(0, 0.92 + sin(t * 1.8) * 0.02, 0)
	var arm_l: Node3D = hub_model["arm_l"]
	var arm_r: Node3D = hub_model["arm_r"]
	arm_l.rotation = Vector3(sin(t * 1.5) * 0.08, 0.0, 0.1)
	arm_r.rotation = Vector3(-0.3 + sin(t * 1.5) * 0.08, 0.0, -0.1)
	var root: Node3D = hub_model["root"]
	root.rotation.y = sin(t * 0.4) * 0.25
