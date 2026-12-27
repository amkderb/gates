extends Node3D

# 6.0: the gate exit hologram button in the middle of the gate room.
# After the boss ARISE confirm the gate no longer closes on its own: a floating
# in-world pane in the shared Holo.gd language (scanlines + corner brackets, additive
# unshaded, no backing panel, no dark fill) hangs over the arena centre and asks
# LEAVE GATE / TAP TO LEAVE. It billboards to the camera, rises from a soft projector
# base on the floor (the same language as the ARISE hologram), fades in over 0.18 s,
# fades out over 0.22 s when tapped. Gentle pulse capped at 2 percent and 1.1 Hz,
# static under Reduce Motion. Nothing flickers, nothing above 2 Hz, no full-screen
# brightness change, no red.

const Holo = preload("res://scripts/Holo.gd")
const Lang = preload("res://scripts/Lang.gd")

const PANE_W: float = 1.9
const PANE_H: float = 0.86
const PANE_Y: float = 1.45
const FADE_IN: float = 0.18
const FADE_OUT: float = 0.22
const HIT_PAD: float = 1.3
const HIT_MIN: float = 52.0

var reduce_motion: bool = false
var accent: Color = Holo.SYSTEM
var pane_mat: ShaderMaterial = null
var beam_mat: StandardMaterial3D = null
var base_mat: StandardMaterial3D = null
var l_main: Label3D = null
var l_sub: Label3D = null
var t: float = 0.0
var pressed: bool = false
var press_t: float = 0.0
var finished: bool = false

func _add_mat(col: Color, a: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, a)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _mk_label(txt: String, y: float, fs: int, px: float, col: Color) -> Label3D:
	var lab: Label3D = Label3D.new()
	lab.text = Lang.t(txt)
	lab.font = Lang.serif_font()
	lab.font_size = fs
	lab.pixel_size = px
	lab.modulate = col
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lab.no_depth_test = false
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.outline_size = 0
	lab.position = Vector3(0.0, y, 0.03)
	add_child(lab)
	return lab

func build(floor_pos: Vector3, accent_col: Color, rm: bool) -> void:
	accent = accent_col
	reduce_motion = rm
	position = Vector3(floor_pos.x, 0.0, floor_pos.z)
	t = 0.0
	pressed = false
	press_t = 0.0
	finished = false
	# pane
	var pane: MeshInstance3D = MeshInstance3D.new()
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(PANE_W, PANE_H)
	pane.mesh = qm
	pane_mat = Holo.pane_material(Holo.SYSTEM)
	pane.material_override = pane_mat
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pane.position = Vector3(0.0, PANE_Y, 0.0)
	add_child(pane)
	# projector: two faint beams from the base on the floor up to the pane's lower corners
	beam_mat = _add_mat(accent, 0.10)
	base_mat = _add_mat(accent, 0.07)
	var bm: ImmediateMesh = ImmediateMesh.new()
	bm.surface_begin(Mesh.PRIMITIVE_LINES)
	bm.surface_add_vertex(Vector3(-0.22, 0.04, 0.0))
	bm.surface_add_vertex(Vector3(-PANE_W * 0.42, PANE_Y - PANE_H * 0.42, 0.0))
	bm.surface_add_vertex(Vector3(0.22, 0.04, 0.0))
	bm.surface_add_vertex(Vector3(PANE_W * 0.42, PANE_Y - PANE_H * 0.42, 0.0))
	bm.surface_end()
	var bmi: MeshInstance3D = MeshInstance3D.new()
	bmi.mesh = bm
	bmi.material_override = beam_mat
	bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bmi)
	# soft ellipse where the beams meet the floor
	var disc: MeshInstance3D = MeshInstance3D.new()
	var cmesh: CylinderMesh = CylinderMesh.new()
	cmesh.top_radius = 0.52
	cmesh.bottom_radius = 0.52
	cmesh.height = 0.01
	cmesh.radial_segments = 24
	disc.mesh = cmesh
	disc.material_override = base_mat
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.position = Vector3(0.0, 0.03, 0.0)
	disc.scale = Vector3(1.0, 1.0, 0.42)
	add_child(disc)
	# words: LEAVE GATE and the line under it (no panel around them)
	l_main = _mk_label("LEAVE GATE", PANE_Y + 0.17, 56, 0.0016, Color(0.88, 0.96, 1.0, 1.0))
	l_sub = _mk_label("TAP TO LEAVE", PANE_Y - 0.2, 26, 0.0014, Color(0.55, 0.9, 1.0, 1.0))
	_apply(0.0)

func _apply(a: float) -> void:
	pane_mat.set_shader_parameter("k", 0.75 * a)
	beam_mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.10 * a)
	base_mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.07 * a)
	if l_main != null:
		l_main.modulate = Color(0.88, 0.96, 1.0, 0.92 * a)
	if l_sub != null:
		l_sub.modulate = Color(0.55, 0.9, 1.0, 0.85 * a)

func press() -> void:
	if pressed:
		return
	pressed = true
	press_t = 0.0

func tick(delta: float, cam: Camera3D) -> void:
	t += delta
	if cam != null:
		var to_c: Vector3 = cam.global_position - global_position
		rotation.y = atan2(to_c.x, to_c.z)
	if pressed:
		press_t += delta
		var k: float = clamp(1.0 - press_t / FADE_OUT, 0.0, 1.0)
		_apply(k * k * (3.0 - 2.0 * k))
		scale = Vector3.ONE
		if press_t >= FADE_OUT and not finished:
			finished = true
		return
	var fi: float = clamp(t / FADE_IN, 0.0, 1.0)
	var a: float = fi * fi * (3.0 - 2.0 * fi)
	var pulse: float = 1.0
	if not reduce_motion:
		pulse = 1.0 + 0.02 * sin(t * TAU * 1.1)
	scale = Vector3(pulse, 1.0, pulse)
	_apply(a)

func _to_design(p: Vector2, ui) -> Vector2:
	if ui != null and ui.has_method("to_design"):
		return ui.to_design(p)
	return p

func hit(pos: Vector2, cam: Camera3D, ui) -> bool:
	if pressed or cam == null:
		return false
	var center_w: Vector3 = Vector3(global_position.x, PANE_Y, global_position.z)
	if cam.is_position_behind(center_w):
		return false
	var c: Vector2 = _to_design(cam.unproject_position(center_w), ui)
	var top: Vector2 = _to_design(cam.unproject_position(center_w + Vector3(0.0, PANE_H * 0.5, 0.0)), ui)
	var hh: float = max(c.distance_to(top) * HIT_PAD, HIT_MIN)
	var hw: float = max(hh * (PANE_W / PANE_H), HIT_MIN * 1.5)
	return absf(pos.x - c.x) <= hw and absf(pos.y - c.y) <= hh
