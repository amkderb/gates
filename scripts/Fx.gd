extends RefCounted

const Models = preload("res://scripts/Models.gd")

# Scale for particle counts (set by Main from the quality setting). 0 means skip.
static var fx_scale: float = 1.0

static func damage_number(world: Node3D, pos: Vector3, txt: String, col: Color, big: bool) -> void:
	var l: Label3D = Label3D.new()
	l.text = txt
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
	var amt: int = max(1, int(round(float(amount) * fx_scale)))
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
	var amt: int = max(2, int(round(float(amount) * fx_scale)))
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
	var amt: int = max(2, int(round(float(amount) * fx_scale)))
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
