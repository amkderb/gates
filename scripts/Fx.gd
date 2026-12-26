extends RefCounted

const Models = preload("res://scripts/Models.gd")
const Lang = preload("res://scripts/Lang.gd")

# Scale for particle counts (set by Main from the quality setting). 0 means skip.
static var fx_scale: float = 1.0
static var show_numbers: bool = true
static var _num_ms: int = 0
static var _num_count: int = 0

static func damage_number(world: Node3D, pos: Vector3, txt: String, col: Color, big: bool) -> void:
	if not show_numbers:
		return
	if world == null or not is_instance_valid(world):
		return
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _num_ms > 200:
		_num_ms = now_ms
		_num_count = 0
	_num_count += 1
	if not big and _num_count > 14:
		return
	var l: Label3D = Label3D.new()
	l.text = txt
	l.font = Lang.serif_font(true)
	l.font_size = 84 if big else 62
	l.pixel_size = 0.011
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.outline_size = 18
	l.outline_modulate = Color(0, 0, 0, 0.95)
	l.modulate = col
	l.position = pos + Vector3(randf_range(-0.5, 0.5), randf_range(0.0, 0.5), randf_range(-0.5, 0.5))
	world.add_child(l)
	var tw: Tween = l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y + 1.8, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.3)
	tw.tween_property(l, "outline_modulate:a", 0.0, 0.9).set_delay(0.3)
	tw.chain().tween_callback(Callable(l, "queue_free"))

static func _particle_mesh(col: Color, size: float) -> QuadMesh:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.emission_enabled = true
	m.emission = Color(col.r, col.g, col.b)
	m.emission_energy_multiplier = 1.2
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = m
	return q

static func burst(world: Node3D, pos: Vector3, col: Color, amount: int, vmin: float, vmax: float, size: float, lifetime: float, grav: float = -3.0) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var amt: int = clampi(int(round(float(amount) * fx_scale)), 1, 26)
	var p: CPUParticles3D = CPUParticles3D.new()
	p.one_shot = true
	p.amount = amt
	p.lifetime = lifetime
	p.explosiveness = 0.9
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.gravity = Vector3(0, grav, 0)
	p.initial_velocity_min = vmin
	p.initial_velocity_max = vmax
	p.scale_amount_min = size * 0.55
	p.scale_amount_max = size * 1.25
	p.damping_min = 2.0
	p.damping_max = 4.0
	p.mesh = _particle_mesh(col, 0.16)
	p.position = pos
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(p)
	p.emitting = true
	var tree: SceneTree = world.get_tree()
	if tree != null:
		tree.create_timer(lifetime + 0.6).timeout.connect(_free_node_later.bind(p))

static func smoke_rise(world: Node3D, pos: Vector3, amount: int = 36) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var amt: int = clampi(int(round(float(amount) * fx_scale)), 2, 40)
	var p: CPUParticles3D = CPUParticles3D.new()
	p.one_shot = true
	p.amount = amt
	p.lifetime = 1.6
	p.explosiveness = 0.6
	p.direction = Vector3(0, 1, 0)
	p.spread = 35.0
	p.gravity = Vector3(0, 2.0, 0)
	p.initial_velocity_min = 0.9
	p.initial_velocity_max = 2.4
	p.scale_amount_min = 0.9
	p.scale_amount_max = 2.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.8
	p.mesh = _particle_mesh(Color(0.05, 0.03, 0.12, 0.85), 0.5)
	p.position = pos + Vector3(0, 0.4, 0)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(p)
	p.emitting = true
	burst(world, pos + Vector3(0, 0.6, 0), Color(0.3, 0.85, 1.0, 1.0), 20, 1.5, 4.5, 2.8, 0.9, 4.0)
	var tree: SceneTree = world.get_tree()
	if tree != null:
		tree.create_timer(2.4).timeout.connect(_free_node_later.bind(p))

static func ring_pulse(world: Node3D, pos: Vector3, col: Color, target_scale: float, duration: float = 0.55) -> void:
	if world == null or not is_instance_valid(world):
		return
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0, 0.12, 0)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.85)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = Color(col.r, col.g, col.b)
	m.emission_energy_multiplier = 1.3
	var mesh: TorusMesh = TorusMesh.new()
	mesh.inner_radius = 0.82
	mesh.outer_radius = 1.0
	mesh.rings = 32
	mesh.ring_segments = 6
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	root.scale = Vector3(0.3, 0.3, 0.3)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(target_scale, 1.0, target_scale), duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "albedo_color:a", 0.0, duration)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func spark_burst(world: Node3D, pos: Vector3, col: Color, dir: Vector3, amount: int = 10, power: float = 1.0) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var amt: int = clampi(int(round(float(amount) * fx_scale)), 2, 30)
	var p: CPUParticles3D = CPUParticles3D.new()
	p.one_shot = true
	p.amount = amt
	p.lifetime = 0.38
	p.explosiveness = 0.95
	var d: Vector3 = dir
	if d.length() < 0.01:
		d = Vector3(0, 1, 0)
	p.direction = d.normalized()
	p.spread = 55.0
	p.gravity = Vector3(0, -4.5, 0)
	p.initial_velocity_min = 3.5 * power
	p.initial_velocity_max = 8.5 * power
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	p.damping_min = 2.0
	p.damping_max = 4.0
	p.mesh = _particle_mesh(col, 0.13)
	p.position = pos
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(p)
	p.emitting = true
	var tree: SceneTree = world.get_tree()
	if tree != null:
		tree.create_timer(0.95).timeout.connect(_free_node_later.bind(p))

static func _free_node_later(node) -> void:
	if node != null and is_instance_valid(node):
		node.queue_free()

# --- 1.4 animation VFX: slash arcs, ground cracks, pillars, wind-up telegraphs ---

static func slash_arc(world: Node3D, pos: Vector3, dir: Vector3, col: Color, radius: float = 2.4, arc_deg: float = 150.0, dur: float = 0.24, tilt: float = 0.0) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0, 1.05, 0)
	world.add_child(root)
	var d: Vector3 = Vector3(dir.x, 0.0, dir.z)
	if d.length() < 0.01:
		d = Vector3(0, 0, 1)
	d = d.normalized()
	root.rotation.y = atan2(d.x, d.z)
	root.rotation.z = tilt
	var mesh: ArrayMesh = ArrayMesh.new()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 18
	var half: float = deg_to_rad(arc_deg) * 0.5
	var inner: float = radius * 0.42
	for i in range(segs):
		var f0: float = float(i) / float(segs)
		var f1: float = float(i + 1) / float(segs)
		var a0: float = lerpf(-half, half, f0)
		var a1: float = lerpf(-half, half, f1)
		var r_in0: float = lerpf(radius, inner, sin(f0 * PI))
		var r_in1: float = lerpf(radius, inner, sin(f1 * PI))
		var p00: Vector3 = Vector3(sin(a0) * r_in0, 0.0, cos(a0) * r_in0)
		var p01: Vector3 = Vector3(sin(a0) * radius, 0.0, cos(a0) * radius)
		var p10: Vector3 = Vector3(sin(a1) * r_in1, 0.0, cos(a1) * r_in1)
		var p11: Vector3 = Vector3(sin(a1) * radius, 0.0, cos(a1) * radius)
		st.add_vertex(p00)
		st.add_vertex(p01)
		st.add_vertex(p11)
		st.add_vertex(p00)
		st.add_vertex(p11)
		st.add_vertex(p10)
	st.commit(mesh)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.85)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = Color(col.r, col.g, col.b)
	m.emission_energy_multiplier = 1.5
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	root.scale = Vector3(0.82, 1.0, 0.82)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(1.12, 1.0, 1.12), dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func ground_crack(world: Node3D, pos: Vector3, col: Color, radius: float = 3.0, dur: float = 0.9) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	ring_pulse(world, pos, col, radius, dur)
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0, 0.06, 0)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.9)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = Color(col.r, col.g, col.b)
	m.emission_energy_multiplier = 1.4
	for i in range(7):
		var ang: float = float(i) / 7.0 * TAU + 0.35
		var ln: float = radius * (0.62 + 0.3 * float(i % 3) / 2.0)
		var seg: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.09, 0.03, ln)
		seg.mesh = bm
		seg.material_override = m
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		seg.position = Vector3(sin(ang) * ln * 0.5, 0.0, cos(ang) * ln * 0.5)
		seg.rotation.y = ang
		root.add_child(seg)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_delay(dur * 0.25)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func pillar_burst(world: Node3D, pos: Vector3, col: Color, radius: float = 1.4, height: float = 6.0, dur: float = 0.8) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = pos
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.45)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = Color(col.r, col.g, col.b)
	m.emission_energy_multiplier = 1.3
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = radius * 0.8
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 16
	cyl.cap_top = false
	cyl.cap_bottom = false
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = cyl
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0, height * 0.5, 0)
	root.add_child(mi)
	root.scale = Vector3(0.55, 0.05, 0.55)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(1.0, 1.0, 1.0), dur * 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN).set_delay(dur * 0.3)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func telegraph(world: Node3D, pos: Vector3, radius: float, col: Color, dur: float = 0.38) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0, 0.05, 0)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.55)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var mesh: TorusMesh = TorusMesh.new()
	mesh.inner_radius = 0.88
	mesh.outer_radius = 1.0
	mesh.rings = 28
	mesh.ring_segments = 4
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	root.scale = Vector3(0.15, 1.0, 0.15)
	var tw: Tween = root.create_tween()
	tw.tween_property(root, "scale", Vector3(radius, 1.0, radius), dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.14)
	tw.chain().tween_callback(Callable(root, "queue_free"))

# --- 3.2 VFX: shadow afterimages, pentagram glyph, cast wind-up ring ---

static func afterimage(world: Node3D, pos: Vector3, ry: float, col: Color, dur: float = 0.55) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = Vector3(pos.x, 0.02, pos.z)
	root.rotation.y = ry
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r * 0.42, col.g * 0.3, col.b * 0.85, 0.55)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 0.85
	var defs: Array = [
		[Vector3(0.62, 0.86, 0.34), Vector3(0.0, 1.26, 0.0), Vector3.ZERO],
		[Vector3(0.38, 0.38, 0.38), Vector3(0.0, 1.82, 0.0), Vector3.ZERO],
		[Vector3(0.15, 0.52, 0.15), Vector3(-0.43, 1.32, 0.0), Vector3(0.0, 0.0, 0.18)],
		[Vector3(0.15, 0.52, 0.15), Vector3(0.43, 1.32, 0.0), Vector3(0.0, 0.0, -0.18)],
		[Vector3(0.2, 0.8, 0.22), Vector3(-0.17, 0.44, 0.0), Vector3.ZERO],
		[Vector3(0.2, 0.8, 0.22), Vector3(0.17, 0.44, 0.0), Vector3.ZERO],
		[Vector3(0.07, 0.07, 1.35), Vector3(0.5, 1.02, 0.5), Vector3(0.95, 0.0, -0.1)]
	]
	for dsc in defs:
		var bm: BoxMesh = BoxMesh.new()
		bm.size = dsc[0]
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = m
		mi.position = dsc[1]
		mi.rotation = dsc[2]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "emission_energy_multiplier", 0.0, dur)
	tw.tween_property(root, "position:y", 0.45, dur).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func star_glyph(world: Node3D, center: Vector3, radius: float, col: Color, dur: float = 1.0) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = Vector3(center.x, 0.07, center.z)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.75)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.4
	var pts: Array = []
	for k in range(5):
		var ang: float = -PI * 0.5 + float(k) * TAU / 5.0 - 0.3
		pts.append(Vector3(cos(ang) * radius, 0.0, sin(ang) * radius))
	for k in range(5):
		var p0: Vector3 = pts[k]
		var p1: Vector3 = pts[(k + 2) % 5]
		var mid: Vector3 = (p0 + p1) * 0.5
		var seg: Vector3 = p1 - p0
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.075, 0.02, seg.length())
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = m
		mi.position = mid
		mi.rotation.y = atan2(seg.x, seg.z)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	root.scale = Vector3(0.6, 1.0, 0.6)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(1.0, 1.0, 1.0), dur * 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(m, "albedo_color:a", 0.0, dur * 0.55).set_delay(dur * 0.45).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func cast_windup(world: Node3D, pos: Vector3, col: Color, radius: float = 2.0, dur: float = 0.24) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = Vector3(pos.x, 0.1, pos.z)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.8)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.3
	var mesh: TorusMesh = TorusMesh.new()
	mesh.inner_radius = 0.86
	mesh.outer_radius = 1.0
	mesh.rings = 28
	mesh.ring_segments = 4
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	root.scale = Vector3(radius, 1.0, radius)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(radius * 0.35, 1.0, radius * 0.35), dur).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "albedo_color:a", 0.25, dur * 0.7)
	tw.chain().tween_property(m, "albedo_color:a", 0.0, 0.12)
	tw.chain().tween_callback(Callable(root, "queue_free"))

# --- 3.3 VFX: dash ribbons, QTE counter flash ---

static func dash_ribbon(world: Node3D, from: Vector3, to: Vector3, col: Color, dur: float = 0.26) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var seg: Vector3 = to - from
	seg.y = 0.0
	var ln: float = seg.length()
	if ln < 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = (from + to) * 0.5 + Vector3(0.0, 0.95, 0.0)
	root.rotation.y = atan2(seg.x, seg.z)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.62)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.5
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.34, 0.08, ln)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	var bm2: BoxMesh = BoxMesh.new()
	bm2.size = Vector3(0.1, 0.42, ln)
	var mi2: MeshInstance3D = MeshInstance3D.new()
	mi2.mesh = bm2
	mi2.material_override = m
	mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi2)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN)
	tw.tween_property(m, "emission_energy_multiplier", 0.0, dur)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func counter_flash(world: Node3D, pos: Vector3, col: Color) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	ring_pulse(world, pos, col, 3.4, 0.32)
	ring_pulse(world, pos, Color(1.0, 0.92, 0.6), 1.9, 0.24)
	ground_crack(world, pos, col, 2.6, 0.5)
	spark_burst(world, pos + Vector3(0, 1.1, 0), Color(1.0, 0.9, 0.55), Vector3(0, 1, 0), 18, 1.5)
	slash_arc(world, pos, Vector3(1, 0, 0.35), Color(0.85, 0.97, 1.0), 2.6, 150.0, 0.26, 0.5)
	slash_arc(world, pos, Vector3(-0.7, 0, 0.7), col, 2.4, 160.0, 0.26, -0.6)


# --- 3.9 VFX: impact stars, blade trails, wind lines, shockwaves, dust, star flashes, frost, auras, arc telegraphs ---

static func impact_star(world: Node3D, pos: Vector3, col: Color, size: float = 1.0, dur: float = 0.18) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = pos
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.95)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.9
	for k in range(2):
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.12 * size, 1.55 * size, 0.02 * size)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = m
		if k == 0:
			mi.rotation = Vector3(0.0, 0.0, 0.78)
		else:
			mi.rotation = Vector3(0.0, 1.5708, -0.78)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(1.9 * size, 1.9 * size, 1.9 * size), dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func blade_trail(world: Node3D, a: Vector3, b: Vector3, col: Color, width: float = 0.5, dur: float = 0.2) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var seg: Vector3 = b - a
	if seg.length() < 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = (a + b) * 0.5 + Vector3(0.0, 1.1, 0.0)
	world.add_child(root)
	var horiz: Vector3 = Vector3(seg.x, 0.0, seg.z)
	if horiz.length() < 0.01:
		horiz = Vector3(1, 0, 0)
	horiz = horiz.normalized()
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.72)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.6
	var mesh: ArrayMesh = ArrayMesh.new()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p0: Vector3 = a - root.position + Vector3(0.0, 0.55, 0.0)
	var p1: Vector3 = b - root.position + Vector3(0.0, 0.55, 0.0)
	var p2: Vector3 = b - root.position - Vector3(0.0, 0.5, 0.0)
	var p3: Vector3 = a - root.position - Vector3(0.0, 0.15, 0.0)
	var nrm: Vector3 = horiz.cross(Vector3(0, 1, 0)).normalized()
	st.set_normal(nrm)
	st.add_vertex(p0)
	st.add_vertex(p1)
	st.add_vertex(p2)
	st.add_vertex(p0)
	st.add_vertex(p2)
	st.add_vertex(p3)
	st.commit(mesh)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	var widen: float = clamp(width / 0.5, 0.6, 2.0)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN)
	tw.tween_property(root, "scale", Vector3(1.06 * widen, 1.0, 1.06 * widen), dur)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func wind_lines(world: Node3D, pos: Vector3, dir: Vector3, col: Color, dur: float = 0.26, count: int = 4) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var d: Vector3 = Vector3(dir.x, 0.0, dir.z)
	if d.length() < 0.01:
		d = Vector3(0, 0, 1)
	d = d.normalized()
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0.0, 1.0, 0.0)
	root.rotation.y = atan2(d.x, d.z)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.6)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.4
	var n: int = max(1, int(round(float(count) * max(fx_scale, 0.35))))
	for i in range(n):
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.05, 0.05, 1.5 + 0.5 * float(i % 2))
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = m
		mi.position = Vector3((float(i) - float(n - 1) * 0.5) * 0.42, (float(i % 3) - 1.0) * 0.35, -1.2)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "position", root.position + d * 2.2, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func shockwave(world: Node3D, pos: Vector3, col: Color, radius: float = 5.0, dur: float = 0.5) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	ring_pulse(world, pos, col, radius, dur)
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0.0, 0.1, 0.0)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.8)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.5
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = 0.5
	tm.outer_radius = 1.0
	tm.rings = 28
	tm.ring_segments = 4
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = tm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	root.scale = Vector3(radius * 0.4, 0.45, radius * 0.4)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(radius * 1.05, 0.9, radius * 1.05), dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func dust_puff(world: Node3D, pos: Vector3, amount: int = 8, col: Color = Color(0.62, 0.68, 0.78, 0.55)) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var amt: int = clampi(int(round(float(amount) * fx_scale)), 1, 16)
	var p: CPUParticles3D = CPUParticles3D.new()
	p.one_shot = true
	p.amount = amt
	p.lifetime = 0.5
	p.explosiveness = 0.85
	p.direction = Vector3(0, 1, 0)
	p.spread = 75.0
	p.gravity = Vector3(0, 0.7, 0)
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.5
	p.scale_amount_min = 0.45
	p.scale_amount_max = 1.0
	p.damping_min = 2.0
	p.damping_max = 3.5
	p.mesh = _particle_mesh(col, 0.22)
	p.position = pos + Vector3(0, 0.12, 0)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(p)
	p.emitting = true
	var tree: SceneTree = world.get_tree()
	if tree != null:
		tree.create_timer(1.1).timeout.connect(_free_node_later.bind(p))

# 2-plane 5-point star flash with a bright core (never a full-screen flash).
static func star_flash(world: Node3D, pos: Vector3, col: Color, size: float = 1.0, dur: float = 0.3) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = pos
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.9)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 2.0
	for plane in range(2):
		var pn: Node3D = Node3D.new()
		pn.rotation.y = 0.0 if plane == 0 else PI * 0.5
		root.add_child(pn)
		for k in range(5):
			var ang: float = -PI * 0.5 + float(k) * TAU / 5.0
			var dir2: Vector2 = Vector2(cos(ang), sin(ang))
			var bm: BoxMesh = BoxMesh.new()
			bm.size = Vector3(0.07 * size, 1.05 * size, 0.04 * size)
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.mesh = bm
			mi.material_override = m
			mi.position = Vector3(dir2.x, dir2.y, 0.0) * (0.72 * size)
			mi.rotation.z = ang - PI * 0.5
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pn.add_child(mi)
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.16 * size
	sm.height = 0.32 * size
	sm.radial_segments = 10
	sm.rings = 5
	var core: MeshInstance3D = MeshInstance3D.new()
	core.mesh = sm
	core.material_override = m
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(core)
	root.scale = Vector3(0.35, 0.35, 0.35)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(1.15, 1.15, 1.15), dur * 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(root, "rotation:y", 0.9, dur)
	tw.tween_property(m, "albedo_color:a", 0.0, dur * 0.65).set_delay(dur * 0.35).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func frost_burst(world: Node3D, pos: Vector3, radius: float = 4.0, dur: float = 0.6, col: Color = Color(0.6, 0.88, 1.0)) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	ring_pulse(world, pos, col, radius, dur)
	ring_pulse(world, pos, Color(0.9, 0.98, 1.0), radius * 0.62, dur * 0.8)
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0.0, 0.08, 0.0)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.85)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.6
	var shards: int = 12
	for i in range(shards):
		var ang: float = float(i) / float(shards) * TAU + 0.2
		var rr: float = radius * (0.45 + 0.45 * (float(i % 3) / 2.0))
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.24
		cm.height = 1.1 + 0.5 * float(i % 2)
		cm.radial_segments = 5
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = m
		mi.position = Vector3(cos(ang) * rr, cm.height * 0.42, sin(ang) * rr)
		mi.rotation = Vector3(0.0, ang, (0.25 if i % 2 == 0 else -0.25))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	burst(world, pos + Vector3(0.0, 0.6, 0.0), Color(0.72, 0.93, 1.0, 1.0), 28, 1.5, 5.0, 1.9, 0.8, -2.0)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(1.12, 1.15, 1.12), dur * 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(m, "albedo_color:a", 0.0, dur * 0.7).set_delay(dur * 0.3).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func aura_ring(world: Node3D, pos: Vector3, col: Color, radius: float = 1.6, dur: float = 0.5) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0.0, 0.15, 0.0)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.85)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.6
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = 0.88
	tm.outer_radius = 1.0
	tm.rings = 30
	tm.ring_segments = 4
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = tm
	mi.material_override = m
	mi.rotation_degrees = Vector3(90, 0, 0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	root.scale = Vector3(radius * 0.4, radius * 0.4, 1.0)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(radius, radius, 1.0), dur * 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(root, "position:y", root.position.y + 1.5, dur).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_delay(dur * 0.2).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(Callable(root, "queue_free"))

static func telegraph_arc(world: Node3D, pos: Vector3, dir: Vector3, radius: float, arc_deg: float = 120.0, col: Color = Color(1.0, 0.5, 0.3), dur: float = 0.42) -> void:
	if world == null or not is_instance_valid(world):
		return
	if fx_scale <= 0.05:
		return
	var d: Vector3 = Vector3(dir.x, 0.0, dir.z)
	if d.length() < 0.01:
		d = Vector3(0, 0, 1)
	d = d.normalized()
	var root: Node3D = Node3D.new()
	root.position = pos + Vector3(0.0, 0.06, 0.0)
	root.rotation.y = atan2(d.x, d.z)
	world.add_child(root)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, 0.6)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.3
	var segs: int = 14
	var half: float = deg_to_rad(arc_deg) * 0.5
	var r: float = max(radius, 0.6)
	for i in range(segs):
		var f: float = (float(i) + 0.5) / float(segs)
		var ang: float = lerpf(-half, half, f)
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.09, 0.03, r * 0.14 + 0.16)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = m
		mi.position = Vector3(sin(ang) * r * 0.92, 0.0, cos(ang) * r * 0.92)
		mi.rotation.y = ang
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	root.scale = Vector3(1.25, 1.0, 1.25)
	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(0.92, 1.0, 0.92), dur).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	var fade_dur: float = max(dur * 0.35, 0.05)
	tw.tween_property(m, "albedo_color:a", 0.0, fade_dur).set_delay(max(dur - fade_dur, 0.0))
	tw.chain().tween_callback(Callable(root, "queue_free"))

# 4.0: perfect dash burst, break shatter, elemental burst
static func perfect_dash_burst(world: Node3D, pos: Vector3, col: Color) -> void:
	if world == null:
		return
	ring_pulse(world, pos, col, 2.6, 0.3)
	ring_pulse(world, Vector3(pos.x, 0.1, pos.z), Color(0.9, 0.98, 1.0), 1.9, 0.22)
	star_flash(world, pos + Vector3(0.0, 1.0, 0.0), col, 0.7, 0.2)
	wind_lines(world, pos, Vector3(0.0, 0.0, -1.0), col, 0.24, 6)

static func break_shatter(world: Node3D, pos: Vector3, col: Color, radius: float = 3.0) -> void:
	if world == null:
		return
	ring_pulse(world, pos, col, radius, 0.42)
	ring_pulse(world, pos, Color(1.0, 0.96, 0.8), radius * 0.6, 0.3)
	burst(world, pos, Color(col.r, col.g, col.b, 1.0), 18, 2.0, 6.5, 2.2, 0.5, -5.0)
	star_flash(world, pos, col, 1.1, 0.26)

static func element_burst(world: Node3D, pos: Vector3, col: Color, radius: float = 2.4) -> void:
	if world == null:
		return
	ring_pulse(world, pos, col, radius, 0.38)
	ring_pulse(world, Vector3(pos.x, 0.1, pos.z), Color(col.r, col.g, col.b, 0.8), radius * 0.8, 0.3)
	burst(world, pos, Color(col.r, col.g, col.b, 1.0), 10, 1.4, 4.5, 1.8, 0.4, -3.0)
