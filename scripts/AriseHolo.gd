extends Node3D

# 5.9: the boss ARISE presentation as an in-world hologram in front of the fallen boss
# (replaces the 2D full-screen cine). Same language as the 5.8 in-world prompt and the
# class cards: a floating additive pane with scanlines and corner brackets (Holo.gd),
# the ARISE word and the fallen boss's name with JOINS YOUR SHADOW ARMY, the 5.8 monarch
# silhouette as an outline only (no dark fill), two projector beams up from a soft base
# ellipse on the floor. Timing: 0.18 s in, hold, 0.22 s out. Pulse capped at 2 percent and
# 1.1 Hz; static under Reduce Motion. Nothing flickers, no full-screen wash, no red.

const Holo = preload("res://scripts/Holo.gd")
const Lang = preload("res://scripts/Lang.gd")

const PANE_W: float = 2.3
const PANE_H: float = 1.5
const PANE_Y: float = 1.5
const FADE_IN: float = 0.18
const FADE_OUT: float = 0.22
const SIL_SCALE: float = 0.0017
const SIL_CX: float = -0.58
const SIL_CY: float = 1.5

var total: float = 3.15
var t: float = 0.0
var reduce_motion: bool = false
var accent: Color = Holo.GATE
var pane_mat: ShaderMaterial = null
var out_mat: StandardMaterial3D = null
var fill_mat: StandardMaterial3D = null
var eye_mat: StandardMaterial3D = null
var beam_mat: StandardMaterial3D = null
var base_mat: StandardMaterial3D = null
var l_title: Label3D = null
var l_name: Label3D = null
var l_sub: Label3D = null

func _add_mat(col: Color, a: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, a)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _p2(v: Vector2, z: float = 0.0) -> Vector3:
	return Vector3(SIL_CX + v.x * SIL_SCALE, SIL_CY - v.y * SIL_SCALE, z)

func _ol_loop(m: ImmediateMesh, pts: Array, closed: bool = true) -> void:
	var n: int = pts.size()
	if n < 2:
		return
	var cnt: int = n if closed else n - 1
	for i in range(cnt):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		m.surface_add_vertex(_p2(a))
		m.surface_add_vertex(_p2(b))

func _tri(m: ImmediateMesh, a: Vector2, b: Vector2, c: Vector2) -> void:
	m.surface_add_vertex(_p2(a))
	m.surface_add_vertex(_p2(b))
	m.surface_add_vertex(_p2(c))

func _quad(m: ImmediateMesh, a: Vector2, b: Vector2) -> void:
	_tri(m, Vector2(a.x, a.y), Vector2(b.x, a.y), Vector2(b.x, b.y))
	_tri(m, Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(a.x, b.y))

func _mk_label(txt: String, pos_v: Vector3, fs: int, px: float, col: Color, wrap_px: float = 0.0) -> Label3D:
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
	if wrap_px > 0.0:
		lab.width = wrap_px
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lab.position = pos_v
	add_child(lab)
	return lab

func build(floor_pos: Vector3, nm: String, accent_col: Color, dur: float, rm: bool) -> void:
	accent = accent_col
	total = max(dur, 0.4)
	reduce_motion = rm
	position = Vector3(floor_pos.x, 0.0, floor_pos.z)
	t = 0.0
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
	out_mat = _add_mat(accent, 0.55)
	fill_mat = _add_mat(accent, 0.25)
	eye_mat = _add_mat(Color(0.95, 0.97, 1.0), 1.0)
	beam_mat = _add_mat(accent, 0.10)
	base_mat = _add_mat(accent, 0.07)
	# 5.8 monarch silhouette points as outlines only (no dark fill anywhere)
	var ol: ImmediateMesh = ImmediateMesh.new()
	ol.surface_begin(Mesh.PRIMITIVE_LINES)
	_ol_loop(ol, [Vector2(-180, 330), Vector2(-110, 100), Vector2(-50, 20), Vector2(50, 20), Vector2(110, 100), Vector2(180, 330)])
	_ol_loop(ol, [Vector2(-96, 40), Vector2(-150, -26), Vector2(-70, 18)])
	_ol_loop(ol, [Vector2(96, 40), Vector2(150, -26), Vector2(70, 18)])
	var head: Array = []
	for i in range(17):
		var a2: float = float(i) / 16.0 * TAU
		head.append(Vector2(cos(a2) * 46.0, -6.0 + sin(a2) * 46.0))
	_ol_loop(ol, head)
	ol.surface_end()
	var sil: MeshInstance3D = MeshInstance3D.new()
	sil.mesh = ol
	sil.material_override = out_mat
	sil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sil.position = Vector3(0.0, 0.0, 0.015)
	add_child(sil)
	# crown and wings: filled at alpha 0.25; eyes: two bright bars at full alpha
	var fl: ImmediateMesh = ImmediateMesh.new()
	fl.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_tri(fl, Vector2(-40, -36), Vector2(0, -120), Vector2(40, -36))
	_tri(fl, Vector2(-74, -30), Vector2(-92, -84), Vector2(-44, -40))
	_tri(fl, Vector2(74, -30), Vector2(92, -84), Vector2(44, -40))
	fl.surface_end()
	var fil: MeshInstance3D = MeshInstance3D.new()
	fil.mesh = fl
	fil.material_override = fill_mat
	fil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fil.position = Vector3(0.0, 0.0, 0.02)
	add_child(fil)
	var ey: ImmediateMesh = ImmediateMesh.new()
	ey.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(ey, Vector2(-30, -12), Vector2(-10, -6))
	_quad(ey, Vector2(10, -12), Vector2(30, -6))
	ey.surface_end()
	var eyi: MeshInstance3D = MeshInstance3D.new()
	eyi.mesh = ey
	eyi.material_override = eye_mat
	eyi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eyi.position = Vector3(0.0, 0.0, 0.025)
	add_child(eyi)
	# projector: two faint beams from the base ellipse on the floor up to the pane's lower corners
	var bm: ImmediateMesh = ImmediateMesh.new()
	bm.surface_begin(Mesh.PRIMITIVE_LINES)
	bm.surface_add_vertex(Vector3(-0.22, 0.04, 0.0))
	bm.surface_add_vertex(Vector3(-0.92, PANE_Y - 0.62, 0.0))
	bm.surface_add_vertex(Vector3(0.22, 0.04, 0.0))
	bm.surface_add_vertex(Vector3(0.92, PANE_Y - 0.62, 0.0))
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
	# words: the ARISE word, the boss name, the line under it (no panel around them)
	l_title = _mk_label("ARISE", Vector3(0.42, 1.84, 0.03), 120, 0.0018, Color(0.94, 0.98, 1.0, 1.0))
	l_title.outline_size = 16
	l_title.outline_modulate = Color(0.18, 0.4, 0.52, 0.45)
	l_name = _mk_label(nm, Vector3(0.42, 1.45, 0.03), 40, 0.0016, Color(0.55, 0.9, 1.0, 1.0), 640.0)
	l_sub = _mk_label("JOINS YOUR SHADOW ARMY", Vector3(0.42, 1.22, 0.03), 26, 0.0014, Color(0.45, 0.85, 1.0, 1.0))
	_apply(0.0)

func _apply(a: float) -> void:
	pane_mat.set_shader_parameter("k", 0.75 * a)
	var cols: Array = [out_mat, fill_mat, eye_mat, beam_mat, base_mat]
	var bases: Array = [0.55, 0.25, 1.0, 0.10, 0.07]
	for i in range(cols.size()):
		var m: StandardMaterial3D = cols[i]
		var bc: Color = accent if i != 2 else Color(0.95, 0.97, 1.0)
		m.albedo_color = Color(bc.r, bc.g, bc.b, float(bases[i]) * a)
	if l_title != null:
		l_title.modulate = Color(0.94, 0.98, 1.0, 0.95 * a)
		l_title.outline_modulate = Color(0.18, 0.4, 0.52, 0.45 * a)
	if l_name != null:
		l_name.modulate = Color(0.55, 0.9, 1.0, 0.9 * a)
	if l_sub != null:
		l_sub.modulate = Color(0.45, 0.85, 1.0, 0.85 * a)

func tick(delta: float, cam: Camera3D) -> void:
	t += delta
	if cam != null:
		var to_c: Vector3 = cam.global_position - global_position
		rotation.y = atan2(to_c.x, to_c.z)
	var fi: float = clamp(t / FADE_IN, 0.0, 1.0)
	var fo: float = clamp((total - t) / FADE_OUT, 0.0, 1.0)
	var a: float = min(fi, fo)
	a = a * a * (3.0 - 2.0 * a)
	var pulse: float = 1.0
	if not reduce_motion:
		pulse = 1.0 + 0.02 * sin(t * TAU * 1.1)
	scale = Vector3(pulse, 1.0, pulse)
	_apply(a)
