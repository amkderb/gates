extends Node3D
# ============================================================================
# Gates 4.1 - ARISE cinematic
#
# Drop at scripts/AriseCine.gd. Self-contained: no other file changes.
#
# Wire it in Main.gd where a shadow is raised today:
#
#     var cine := preload("res://scripts/AriseCine.gd").new()
#     add_child(cine)
#     cine.setup(enemy.model["root"], player, enemy.model)
#     cine.finished.connect(func(): ...)   # add the shadow to the squad here
#
# The read: the body stays where it fell. Its shape lifts off it as a ghost,
# the loose motes of the soul gather into that shape, the ghost crosses to a
# point in front of the hunter, and it resolves into the shadow, which kneels.
#
# The shadow is the same creature - the body's own rig copied mesh for mesh,
# materials swapped for shadow ones, glowing parts still glowing.
#
# 4.1 version bump: project.godot config/version="4.1"; export_presets.cfg
# version/name="4.1" and version/code=33.
# ============================================================================

signal finished

const RISE_TIME := 0.75
const TRAVEL_TIME := 0.85
const FORM_TIME := 0.50
const KNEEL_TIME := 0.55
const STAND_TIME := 0.45

const SOUL_COLOR := Color(0.42, 0.90, 1.00)
const MOTE_COUNT := 10
const MOTE_RADIUS := 0.13
const SUMMON_OFFSET := 1.15
const GHOST_ALPHA := 0.55

enum Phase { RISE, TRAVEL, FORM, KNEEL, STAND, DONE }

var _phase: int = Phase.RISE
var _t: float = 0.0
var _clock: float = 0.0
var _body: Node3D = null
var _player: Node3D = null
var _body_model: Dictionary = {}
var _map: Dictionary = {}
var _motes: Array = []
var _ghost: Node3D = null
var _ghost_mat: StandardMaterial3D = null
var _ghost_lift: Node3D = null
var _shadow: Dictionary = {}
var _shadow_root: Node3D = null
var _from: Vector3 = Vector3.ZERO
var _to: Vector3 = Vector3.ZERO
var _base_scale: Vector3 = Vector3.ONE
var _shadow_mats: Array = []

func setup(body_root: Node3D, player: Node3D, body_model: Dictionary = {}) -> void:
	_body = body_root
	_player = player
	_body_model = body_model
	_from = _body.global_position if _body != null and is_instance_valid(_body) else global_position
	if _body != null and is_instance_valid(_body):
		_base_scale = _body.global_transform.basis.get_scale()
	if _base_scale.x < 0.01 or _base_scale.y < 0.01 or _base_scale.z < 0.01:
		_base_scale = Vector3.ONE
	_to = _summon_point()
	_build_ghost()
	_build_motes()
	_phase = Phase.RISE
	_t = 0.0

func _summon_point() -> Vector3:
	if _player == null or not is_instance_valid(_player):
		return global_position + Vector3(0.0, 0.0, -SUMMON_OFFSET)
	var fwd: Vector3 = -_player.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length() < 0.01:
		fwd = Vector3(0.0, 0.0, -1.0)
	fwd = fwd.normalized()
	var p: Vector3 = _player.global_position + fwd * SUMMON_OFFSET
	p.y = _player.global_position.y
	return p

# ---- the ghost: a translucent copy of the body's own meshes ----
func _ghost_material() -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(SOUL_COLOR.r, SOUL_COLOR.g, SOUL_COLOR.b, GHOST_ALPHA)
	m.emission_enabled = true
	m.emission = SOUL_COLOR
	m.emission_energy_multiplier = 2.4
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _build_ghost() -> void:
	if _body == null or not is_instance_valid(_body):
		return
	_ghost_mat = _ghost_material()
	_ghost = Node3D.new()
	add_child(_ghost)
	_ghost.global_transform = _body.global_transform
	_ghost_lift = Node3D.new()
	_ghost.add_child(_ghost_lift)
	_copy_meshes(_body, _ghost_lift)

func _copy_meshes(src: Node, dst: Node) -> void:
	for child in src.get_children():
		if child is MeshInstance3D:
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.mesh = (child as MeshInstance3D).mesh
			mi.material_override = _ghost_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.transform = (child as Node3D).transform
			dst.add_child(mi)
		elif child is Node3D:
			var holder: Node3D = Node3D.new()
			holder.transform = (child as Node3D).transform
			dst.add_child(holder)
			_copy_meshes(child, holder)

# ---- loose motes that gather into the ghost ----
func _build_motes() -> void:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = SOUL_COLOR
	m.emission_enabled = true
	m.emission = SOUL_COLOR
	m.emission_energy_multiplier = 3.4
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	for i in range(MOTE_COUNT):
		var mi: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		var r: float = MOTE_RADIUS * (0.45 + 0.55 * float(i % 4) / 3.0)
		sm.radius = r
		sm.height = r * 2.0
		sm.radial_segments = 8
		sm.rings = 4
		mi.mesh = sm
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_motes.append(mi)

# ---- driver ----
func _process(delta: float) -> void:
	if _phase == Phase.DONE:
		return
	_t += delta
	_clock += delta
	match _phase:
		Phase.RISE:
			_do_rise(_t / RISE_TIME)
			if _t >= RISE_TIME:
				_next(Phase.TRAVEL)
		Phase.TRAVEL:
			_do_travel(_t / TRAVEL_TIME)
			if _t >= TRAVEL_TIME:
				_next(Phase.FORM)
		Phase.FORM:
			_do_form(_t / FORM_TIME)
			if _t >= FORM_TIME:
				_next(Phase.KNEEL)
		Phase.KNEEL:
			_pose_kneel(_ease_out(_t / KNEEL_TIME))
			if _t >= KNEEL_TIME:
				print("[GATES] ARISE_KNEEL_KNEE ", _shadow.has("shin_l"), " ", _shadow.has("shin_r"))
				_next(Phase.STAND)
		Phase.STAND:
			_pose_stand(_ease_out(_t / STAND_TIME))
			if _t >= STAND_TIME:
				_phase = Phase.DONE
				_clear_soul()
				finished.emit()

func _next(p: int) -> void:
	_phase = p
	_t = 0.0
	if p == Phase.FORM:
		_spawn_shadow()

# The body's shape lifts off the corpse and stands up.
func _do_rise(p: float) -> void:
	var k: float = _ease_out(p)
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.global_position = _from + Vector3(0.0, 0.95 * k, 0.0)
		# the corpse is lying down; the ghost rotates up to standing
		var lying: float = _body.global_rotation.x if _body != null and is_instance_valid(_body) else 0.0
		_ghost.global_rotation = Vector3(lerpf(lying, 0.0, k), _ghost.global_rotation.y, 0.0)
		if _ghost_mat != null:
			_ghost_mat.albedo_color.a = GHOST_ALPHA * k
	_motes_gather(k, _from + Vector3(0.0, 0.95 * k, 0.0), 1.0)

func _do_travel(p: float) -> void:
	var k: float = _ease_in_out(p)
	var arc: float = sin(k * PI) * 0.45
	var base: Vector3 = _from.lerp(_to, k)
	base.y = _from.y + 0.95 + arc
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.global_position = base
		var face: Vector3 = _to - base
		face.y = 0.0
		if face.length() > 0.01:
			_ghost.global_rotation = Vector3(0.0, atan2(face.x, face.z), 0.0)
	_motes_gather(k, base, 0.75)

func _do_form(p: float) -> void:
	var k: float = _ease_out(p)
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.global_position = _to + Vector3(0.0, 0.95 * (1.0 - k), 0.0)
		if _ghost_mat != null:
			_ghost_mat.albedo_color.a = GHOST_ALPHA * (1.0 - k)
	if _shadow_root != null and is_instance_valid(_shadow_root):
		var vis: float = clampf(k * 1.7, 0.0, 1.0)
		_shadow_root.scale = Vector3(_base_scale.x, _base_scale.y * (0.55 + 0.45 * vis), _base_scale.z)
		(_shadow_root as Node3D).visible = true
	for i in range(_motes.size()):
		var s: float = maxf(0.02, 1.0 - k)
		_motes[i].scale = Vector3(s, s, s)

func _motes_gather(k: float, centre: Vector3, tight: float) -> void:
	for i in range(_motes.size()):
		var a: float = TAU * float(i) / float(max(1, _motes.size()))
		var spread: float = 0.42 * (1.0 - 0.80 * k) * tight
		_motes[i].global_position = centre + Vector3(
			cos(a + _clock * 2.1) * spread,
			0.35 * (1.0 - k) + sin(a * 2.0 + _clock * 3.0) * 0.07,
			sin(a + _clock * 2.1) * spread)

# The shadow is the same creature: the body's rig copied mesh for mesh, with
# every material swapped for a shadow one. Parts that glowed (eyes, runes) keep
# glowing, so the silhouette and the read are identical to the living version.
func _spawn_shadow() -> void:
	if _body == null or not is_instance_valid(_body):
		return
	_map.clear()
	_shadow_mats = []
	_shadow_root = Node3D.new()
	add_child(_shadow_root)
	_copy_rig(_body, _shadow_root)
	_shadow_root.global_position = _to
	_shadow_root.rotation = Vector3.ZERO
	_shadow_root.scale = Vector3(_base_scale.x, _base_scale.y * 0.55, _base_scale.z)
	_shadow_root.visible = false
	var face: Vector3 = Vector3.ZERO
	if _player != null and is_instance_valid(_player):
		face = _player.global_position - _to
		face.y = 0.0
	if face.length() > 0.01:
		_shadow_root.rotation.y = atan2(face.x, face.z)
	# map the parts the poses drive, through the same node-for-node copy
	for k in ["hips", "leg_l", "leg_r", "arm_l", "arm_r", "head", "shin_l", "shin_r"]:
		if _body_model.has(k) and _map.has(_body_model[k]):
			_shadow[k] = _map[_body_model[k]]
	_shadow["root"] = _shadow_root

func _shadow_material(src_mat: Material) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var glows: bool = false
	if src_mat is StandardMaterial3D:
		var s: StandardMaterial3D = src_mat
		glows = s.emission_enabled and s.emission_energy_multiplier > 0.6
	elif src_mat is ShaderMaterial:
		var sv: Variant = (src_mat as ShaderMaterial).get_shader_parameter("emis_e")
		if sv != null:
			glows = float(sv) > 0.6
	if glows:
		m.albedo_color = SOUL_COLOR
		m.emission_enabled = true
		m.emission = SOUL_COLOR
		m.emission_energy_multiplier = 2.6
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		m.albedo_color = Color(0.035, 0.040, 0.060)
		m.roughness = 0.45
		m.metallic = 0.25
		m.rim_enabled = true
		m.rim = 1.0
		m.rim_tint = 0.7
	return m

func _copy_rig(src: Node, dst: Node) -> void:
	for child in src.get_children():
		if _body_model.has("blob") and _body_model["blob"] == child:
			# 6.3: the risen shadow draws no blob of its own (the hunter's pool is the one shadow)
			continue
		if child is MeshInstance3D:
			var smi: MeshInstance3D = child
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.mesh = smi.mesh
			var src_mat: Material = smi.material_override
			if src_mat == null and smi.mesh != null and smi.mesh.get_surface_count() > 0:
				src_mat = smi.mesh.surface_get_material(0)
			mi.material_override = _shadow_material(src_mat)
			_shadow_mats.append(mi.material_override)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.transform = smi.transform
			dst.add_child(mi)
			_map[child] = mi
		elif child is Node3D:
			var holder: Node3D = Node3D.new()
			holder.transform = (child as Node3D).transform
			dst.add_child(holder)
			_map[child] = holder
			_copy_rig(child, holder)

func _clear_soul() -> void:
	for s in _motes:
		if s != null and is_instance_valid(s):
			s.queue_free()
	_motes.clear()
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.queue_free()
	_ghost = null

func shadow_root() -> Node3D:
	return _shadow_root

# 4.1: the copied rig as a model Dictionary the squad's Shadow script can drive
# (same part names the game's rigs use, plus its shadow materials).
func shadow_model() -> Dictionary:
	var md: Dictionary = _shadow.duplicate()
	md["mats"] = _shadow_mats
	return md

# ---- poses on the shadow rig (same part names the rest of the game uses) ----
# 5.3: the 4.2 rig has knees (shin_l / shin_r under leg_l / leg_r), so the kneel
# and the rise fold the lower legs as well as driving the hips. The back leg's
# shin lies back along the floor behind the knee; the front leg's shin goes down
# under the body, so the feet stay planted instead of sinking through the floor.
# Rigs without shin nodes (older models) skip the knee lines safely.
const KNEEL_HIP_DROP := 0.33
const KNEEL_HIP_TILT := -0.22
const KNEEL_LEG_L := 0.32
const KNEEL_SHIN_L := 1.47
const KNEEL_LEG_R := -1.28
const KNEEL_SHIN_R := 1.60

func _pose_kneel(p: float) -> void:
	if _shadow.is_empty():
		return
	var md: Dictionary = _shadow
	var hips: Node3D = md.get("hips")
	if hips == null or not is_instance_valid(hips):
		return
	if not hips.has_meta("stand_y"):
		hips.set_meta("stand_y", hips.position.y)
	var stand_y: float = float(hips.get_meta("stand_y"))
	var q: float = clampf(p, 0.0, 1.0)
	# the shins tuck in first and the hips settle after, so the feet stay on the floor the whole way down
	var qs: float = sqrt(q)
	hips.position.y = stand_y - KNEEL_HIP_DROP * q * q
	hips.rotation.x = KNEEL_HIP_TILT * q
	var leg_l: Node3D = md.get("leg_l")
	var leg_r: Node3D = md.get("leg_r")
	var shin_l: Node3D = md.get("shin_l")
	var shin_r: Node3D = md.get("shin_r")
	if leg_l != null and is_instance_valid(leg_l):
		leg_l.rotation.x = KNEEL_LEG_L * q
	if shin_l != null and is_instance_valid(shin_l):
		shin_l.rotation.x = KNEEL_SHIN_L * qs
	if leg_r != null and is_instance_valid(leg_r):
		leg_r.rotation.x = KNEEL_LEG_R * q
	if shin_r != null and is_instance_valid(shin_r):
		shin_r.rotation.x = KNEEL_SHIN_R * qs
	var arm_l: Node3D = md.get("arm_l")
	if arm_l != null and is_instance_valid(arm_l):
		arm_l.rotation.x = 0.75 * q
	var arm_r: Node3D = md.get("arm_r")
	if arm_r != null and is_instance_valid(arm_r):
		arm_r.rotation.x = 0.35 * q
	var head: Node3D = md.get("head")
	if head != null and is_instance_valid(head):
		head.rotation.x = 0.45 * q

func _pose_stand(p: float) -> void:
	if _shadow.is_empty():
		return
	var md: Dictionary = _shadow
	var hips: Node3D = md.get("hips")
	if hips == null or not is_instance_valid(hips):
		return
	if not hips.has_meta("stand_y"):
		hips.set_meta("stand_y", hips.position.y + KNEEL_HIP_DROP)
	var stand_y: float = float(hips.get_meta("stand_y"))
	# overshoot past standing, then settle: that's what stops it feeling mechanical
	var over: float = p * p * (3.0 - 2.0 * p)
	var kick: float = sin(clampf(p, 0.0, 1.0) * PI) * 0.035
	var q: float = clampf(1.0 - over, 0.0, 1.0)
	var qs: float = sqrt(q)
	hips.position.y = stand_y - KNEEL_HIP_DROP * q * q + kick
	hips.rotation.x = KNEEL_HIP_TILT * q
	var leg_l: Node3D = md.get("leg_l")
	var leg_r: Node3D = md.get("leg_r")
	var shin_l: Node3D = md.get("shin_l")
	var shin_r: Node3D = md.get("shin_r")
	if leg_l != null and is_instance_valid(leg_l):
		leg_l.rotation.x = KNEEL_LEG_L * q
	if shin_l != null and is_instance_valid(shin_l):
		shin_l.rotation.x = KNEEL_SHIN_L * qs
	if leg_r != null and is_instance_valid(leg_r):
		leg_r.rotation.x = KNEEL_LEG_R * q
	if shin_r != null and is_instance_valid(shin_r):
		shin_r.rotation.x = KNEEL_SHIN_R * qs
	var arm_l: Node3D = md.get("arm_l")
	if arm_l != null and is_instance_valid(arm_l):
		arm_l.rotation.x = 0.75 * q
	var arm_r: Node3D = md.get("arm_r")
	if arm_r != null and is_instance_valid(arm_r):
		arm_r.rotation.x = 0.35 * q
	var head: Node3D = md.get("head")
	if head != null and is_instance_valid(head):
		head.rotation.x = 0.45 * q - 0.12 * kick / 0.035

static func _ease_out(t: float) -> float:
	var c: float = clampf(t, 0.0, 1.0)
	return 1.0 - (1.0 - c) * (1.0 - c)

static func _ease_in_out(t: float) -> float:
	var c: float = clampf(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)
