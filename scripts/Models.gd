extends RefCounted

# Original low-poly art built from primitives. Every character builds its own materials.

static func mat(col: Color, emis: Color = Color(0, 0, 0), emis_e: float = 0.0, rough: float = 0.85, metal: float = 0.0, alpha: float = 1.0, unshaded: bool = false) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, col.a * alpha)
	if alpha < 1.0 or col.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emis_e > 0.0:
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = emis_e
	m.roughness = rough
	m.metallic = metal
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.set_meta("base_emis_e", emis_e)
	m.set_meta("base_emis_c", emis)
	return m

# Soft hit tint: a slow, low-energy warm glow (never a harsh white/red flash).
# amount runs 0.0 (normal) to 1.0 (full tint). Callers fade it out gently.
static func set_hit_tint(mats: Array, amount: float) -> void:
	var a: float = clamp(amount, 0.0, 1.0)
	for m in mats:
		if m == null or not is_instance_valid(m):
			continue
		var mm: StandardMaterial3D = m
		var e: float = float(mm.get_meta("base_emis_e", 0.0))
		var base_c: Color = mm.get_meta("base_emis_c", Color(0, 0, 0))
		if a > 0.01:
			mm.emission_enabled = true
			mm.emission = base_c.lerp(Color(1.0, 0.94, 0.86), 0.45)
			mm.emission_energy_multiplier = e + 0.3 * a
		else:
			mm.emission_enabled = e > 0.0
			mm.emission = base_c
			mm.emission_energy_multiplier = e

static func set_flash(mats: Array, on: bool) -> void:
	set_hit_tint(mats, 0.3 if on else 0.0)

static func set_alpha(mats: Array, alpha: float) -> void:
	for m in mats:
		if m == null or not is_instance_valid(m):
			continue
		var mm: StandardMaterial3D = m
		if alpha < 0.999:
			mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		else:
			mm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		var c: Color = mm.albedo_color
		c.a = alpha
		mm.albedo_color = c

static func _attach(parent: Node3D, mesh: Mesh, m: Material, pos: Vector3) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi

static func add_box(parent: Node3D, size: Vector3, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	return _attach(parent, mesh, m, pos)

static func add_sphere(parent: Node3D, radius: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	return _attach(parent, mesh, m, pos)

static func add_cyl(parent: Node3D, top_r: float, bot_r: float, height: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bot_r
	mesh.height = height
	mesh.radial_segments = 12
	return _attach(parent, mesh, m, pos)

static func add_cone(parent: Node3D, radius: float, height: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	return _attach(parent, mesh, m, pos)

static func add_quad(parent: Node3D, size: Vector2, m: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size
	var mi: MeshInstance3D = _attach(parent, mesh, m, pos)
	mi.rotation_degrees = rot_deg
	return mi

static func add_torus(parent: Node3D, inner_r: float, outer_r: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: TorusMesh = TorusMesh.new()
	mesh.inner_radius = inner_r
	mesh.outer_radius = outer_r
	mesh.rings = 24
	mesh.ring_segments = 8
	return _attach(parent, mesh, m, pos)

static func sprite_core_add(hips: Node3D, m_glow: Material) -> void:
	add_sphere(hips, 0.055, m_glow, Vector3(0, 0.12, 0.18))

static func add_blob(root: Node3D, size: float = 1.5, alpha: float = 0.42) -> MeshInstance3D:
	var m: StandardMaterial3D = mat(Color(0, 0, 0, 1), Color(0, 0, 0), 0.0, 1.0, 0.0, alpha, true)
	m.no_depth_test = false
	var mi: MeshInstance3D = add_quad(root, Vector2(size, size), m, Vector3(0, 0.04, 0), Vector3(-90, 0, 0))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

# Generic armored humanoid (hunter / shadow / boss base).
static func _humanoid(body_col: Color, armor_col: Color, glow_col: Color, cape_col: Color, glow_e: float, blob: bool) -> Dictionary:
	var root: Node3D = Node3D.new()
	var m_body: StandardMaterial3D = mat(body_col, Color(0, 0, 0), 0.0, 0.9)
	var m_armor: StandardMaterial3D = mat(armor_col, Color(0, 0, 0), 0.0, 0.45, 0.45)
	var m_dark: StandardMaterial3D = mat(Color(0.05, 0.06, 0.09), Color(0, 0, 0), 0.0, 0.8)
	var m_cape: StandardMaterial3D = mat(cape_col, Color(0, 0, 0), 0.0, 0.95)
	var m_glow: StandardMaterial3D = mat(glow_col, glow_col, glow_e, 0.25, 0.0, 1.0, true)
	var m_blade: StandardMaterial3D = mat(Color(0.72, 0.82, 0.94), glow_col, 1.2, 0.25, 0.7)
	var mats: Array = [m_body, m_armor, m_dark, m_cape, m_blade]

	var hips: Node3D = Node3D.new()
	hips.position = Vector3(0, 0.92, 0)
	root.add_child(hips)

	add_box(hips, Vector3(0.62, 0.58, 0.34), m_armor, Vector3(0, 0.32, 0))
	add_box(hips, Vector3(0.12, 0.32, 0.03), m_glow, Vector3(0, 0.36, 0.18))
	add_box(hips, Vector3(0.66, 0.1, 0.37), m_dark, Vector3(0, 0.03, 0))
	add_box(hips, Vector3(0.22, 0.15, 0.32), m_armor, Vector3(-0.43, 0.56, 0))
	add_box(hips, Vector3(0.22, 0.15, 0.32), m_armor, Vector3(0.43, 0.56, 0))
	add_box(hips, Vector3(0.62, 0.86, 0.04), m_cape, Vector3(0, 0.2, -0.21))
	add_box(hips, Vector3(0.3, 0.14, 0.12), m_dark, Vector3(0, 0.62, 0.14))
	sprite_core_add(hips, m_glow)
	add_box(hips, Vector3(0.2, 0.045, 0.2), m_glow, Vector3(-0.43, 0.645, 0))
	add_box(hips, Vector3(0.2, 0.045, 0.2), m_glow, Vector3(0.43, 0.645, 0))

	var head: Node3D = Node3D.new()
	head.position = Vector3(0, 0.64, 0)
	hips.add_child(head)
	add_sphere(head, 0.19, m_body, Vector3(0, 0.06, 0))
	var hair: MeshInstance3D = add_sphere(head, 0.205, m_dark, Vector3(0, 0.14, -0.02))
	hair.scale = Vector3(1.0, 0.72, 1.0)
	add_box(head, Vector3(0.055, 0.035, 0.03), m_glow, Vector3(-0.075, 0.07, 0.17))
	add_box(head, Vector3(0.055, 0.035, 0.03), m_glow, Vector3(0.075, 0.07, 0.17))

	var arm_l: Node3D = Node3D.new()
	arm_l.position = Vector3(-0.44, 0.5, 0)
	hips.add_child(arm_l)
	add_box(arm_l, Vector3(0.15, 0.48, 0.15), m_body, Vector3(0, -0.24, 0))
	add_box(arm_l, Vector3(0.13, 0.12, 0.13), m_dark, Vector3(0, -0.5, 0))

	var arm_r: Node3D = Node3D.new()
	arm_r.position = Vector3(0.44, 0.5, 0)
	hips.add_child(arm_r)
	add_box(arm_r, Vector3(0.15, 0.48, 0.15), m_body, Vector3(0, -0.24, 0))
	add_box(arm_r, Vector3(0.13, 0.12, 0.13), m_dark, Vector3(0, -0.5, 0))

	var weapon: Node3D = Node3D.new()
	weapon.position = Vector3(0, -0.5, 0.05)
	weapon.rotation_degrees = Vector3(-55, 0, 0)
	arm_r.add_child(weapon)
	add_box(weapon, Vector3(0.06, 0.1, 1.05), m_blade, Vector3(0, 0, 0.52))
	add_box(weapon, Vector3(0.025, 0.12, 1.0), m_glow, Vector3(0, 0, 0.52))
	add_box(weapon, Vector3(0.3, 0.08, 0.07), m_dark, Vector3(0, 0, 0.02))
	add_box(weapon, Vector3(0.07, 0.07, 0.26), m_dark, Vector3(0, 0, -0.12))

	var leg_l: Node3D = Node3D.new()
	leg_l.position = Vector3(-0.17, 0, 0)
	hips.add_child(leg_l)
	add_box(leg_l, Vector3(0.2, 0.82, 0.22), m_dark, Vector3(0, -0.42, 0))
	add_box(leg_l, Vector3(0.22, 0.12, 0.3), m_body, Vector3(0, -0.86, 0.04))

	var leg_r: Node3D = Node3D.new()
	leg_r.position = Vector3(0.17, 0, 0)
	hips.add_child(leg_r)
	add_box(leg_r, Vector3(0.2, 0.82, 0.22), m_dark, Vector3(0, -0.42, 0))
	add_box(leg_r, Vector3(0.22, 0.12, 0.3), m_body, Vector3(0, -0.86, 0.04))

	if blob:
		add_blob(root, 1.5, 0.42)

	return {
		"root": root, "hips": hips, "head": head,
		"arm_l": arm_l, "arm_r": arm_r, "leg_l": leg_l, "leg_r": leg_r,
		"weapon": weapon, "mats": mats, "glow": m_glow,
		"height": 1.85
	}

static func build_hunter(glow_col: Color = Color(0.35, 0.9, 1.0)) -> Dictionary:
	return _humanoid(Color(0.72, 0.62, 0.54), Color(0.1, 0.13, 0.2), glow_col, Color(0.06, 0.08, 0.14), 2.2, true)

static func build_shadow(glow_col: Color = Color(0.3, 0.85, 1.0)) -> Dictionary:
	var d: Dictionary = _humanoid(Color(0.06, 0.05, 0.1), Color(0.09, 0.07, 0.14), glow_col, Color(0.02, 0.02, 0.04), 2.6, true)
	return d

static func build_boss(glow_col: Color = Color(1.0, 0.25, 0.2)) -> Dictionary:
	var d: Dictionary = _humanoid(Color(0.16, 0.14, 0.18), Color(0.2, 0.08, 0.08), glow_col, Color(0.25, 0.03, 0.05), 2.6, true)
	var root: Node3D = d["root"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var m_horn: StandardMaterial3D = mat(Color(0.1, 0.08, 0.1), Color(0, 0, 0), 0.0, 0.5, 0.5)
	(d["mats"] as Array).append(m_horn)
	var horn_l: MeshInstance3D = add_cone(head, 0.09, 0.45, m_horn, Vector3(-0.22, 0.32, 0))
	horn_l.rotation_degrees = Vector3(0, 0, 28)
	var horn_r: MeshInstance3D = add_cone(head, 0.09, 0.45, m_horn, Vector3(0.22, 0.32, 0))
	horn_r.rotation_degrees = Vector3(0, 0, -28)
	var m_core: StandardMaterial3D = mat(glow_col, glow_col, 3.0, 0.2, 0.0, 1.0, true)
	add_sphere(hips, 0.14, m_core, Vector3(0, 0.4, 0.2))
	var sp_l: MeshInstance3D = add_cone(hips, 0.1, 0.32, m_horn, Vector3(-0.5, 0.72, 0))
	sp_l.rotation_degrees = Vector3(0, 0, 30)
	var sp_r: MeshInstance3D = add_cone(hips, 0.1, 0.32, m_horn, Vector3(0.5, 0.72, 0))
	sp_r.rotation_degrees = Vector3(0, 0, -30)
	var weapon: Node3D = d["weapon"]
	weapon.scale = Vector3(1.5, 1.5, 1.5)
	root.scale = Vector3(1.55, 1.55, 1.55)
	d["height"] = 1.85 * 1.55
	return d

static func build_goblin(skin_col: Color = Color(0.28, 0.55, 0.3), eye_col: Color = Color(1.0, 0.3, 0.2)) -> Dictionary:
	var root: Node3D = Node3D.new()
	var m_skin: StandardMaterial3D = mat(skin_col, Color(0, 0, 0), 0.0, 0.9)
	var m_cloth: StandardMaterial3D = mat(Color(0.22, 0.16, 0.12), Color(0, 0, 0), 0.0, 0.95)
	var m_wood: StandardMaterial3D = mat(Color(0.35, 0.22, 0.12), Color(0, 0, 0), 0.0, 0.9)
	var m_eye: StandardMaterial3D = mat(eye_col, eye_col, 2.6, 0.2, 0.0, 1.0, true)
	var mats: Array = [m_skin, m_cloth, m_wood]

	var hips: Node3D = Node3D.new()
	hips.position = Vector3(0, 0.62, 0)
	root.add_child(hips)
	add_box(hips, Vector3(0.62, 0.52, 0.42), m_skin, Vector3(0, 0.26, 0))
	add_box(hips, Vector3(0.68, 0.24, 0.46), m_cloth, Vector3(0, 0.02, 0))

	var head: Node3D = Node3D.new()
	head.position = Vector3(0, 0.56, 0)
	hips.add_child(head)
	add_sphere(head, 0.27, m_skin, Vector3(0, 0.2, 0))
	var ear_l: MeshInstance3D = add_cone(head, 0.1, 0.36, m_skin, Vector3(-0.36, 0.26, 0))
	ear_l.rotation_degrees = Vector3(0, 0, 70)
	var ear_r: MeshInstance3D = add_cone(head, 0.1, 0.36, m_skin, Vector3(0.36, 0.26, 0))
	ear_r.rotation_degrees = Vector3(0, 0, -70)
	add_sphere(head, 0.05, m_eye, Vector3(-0.1, 0.24, 0.23))
	add_sphere(head, 0.05, m_eye, Vector3(0.1, 0.24, 0.23))
	add_box(head, Vector3(0.16, 0.04, 0.04), m_cloth, Vector3(0, 0.06, 0.25))

	var arm_l: Node3D = Node3D.new()
	arm_l.position = Vector3(-0.4, 0.42, 0)
	hips.add_child(arm_l)
	add_box(arm_l, Vector3(0.14, 0.42, 0.14), m_skin, Vector3(0, -0.2, 0))

	var arm_r: Node3D = Node3D.new()
	arm_r.position = Vector3(0.4, 0.42, 0)
	hips.add_child(arm_r)
	add_box(arm_r, Vector3(0.14, 0.42, 0.14), m_skin, Vector3(0, -0.2, 0))
	var weapon: Node3D = Node3D.new()
	weapon.position = Vector3(0, -0.4, 0.04)
	weapon.rotation_degrees = Vector3(-50, 0, 0)
	arm_r.add_child(weapon)
	add_box(weapon, Vector3(0.1, 0.1, 0.5), m_wood, Vector3(0, 0, 0.25))
	add_box(weapon, Vector3(0.24, 0.24, 0.24), m_wood, Vector3(0, 0, 0.56))

	var leg_l: Node3D = Node3D.new()
	leg_l.position = Vector3(-0.17, 0, 0)
	hips.add_child(leg_l)
	add_box(leg_l, Vector3(0.2, 0.5, 0.22), m_skin, Vector3(0, -0.27, 0))
	var leg_r: Node3D = Node3D.new()
	leg_r.position = Vector3(0.17, 0, 0)
	hips.add_child(leg_r)
	add_box(leg_r, Vector3(0.2, 0.5, 0.22), m_skin, Vector3(0, -0.27, 0))

	add_blob(root, 1.2, 0.4)
	return {
		"root": root, "hips": hips, "head": head,
		"arm_l": arm_l, "arm_r": arm_r, "leg_l": leg_l, "leg_r": leg_r,
		"weapon": weapon, "mats": mats, "glow": m_eye,
		"height": 1.3
	}

static func build_shaman(robe_col: Color = Color(0.35, 0.2, 0.55), glow_col: Color = Color(0.4, 0.8, 1.0)) -> Dictionary:
	var root: Node3D = Node3D.new()
	var m_robe: StandardMaterial3D = mat(robe_col, Color(0, 0, 0), 0.0, 0.9)
	var m_trim: StandardMaterial3D = mat(Color(0.08, 0.07, 0.12), Color(0, 0, 0), 0.0, 0.8)
	var m_skin: StandardMaterial3D = mat(Color(0.55, 0.6, 0.7), Color(0, 0, 0), 0.0, 0.9)
	var m_wood: StandardMaterial3D = mat(Color(0.28, 0.2, 0.14), Color(0, 0, 0), 0.0, 0.9)
	var m_eye: StandardMaterial3D = mat(glow_col, glow_col, 2.8, 0.2, 0.0, 1.0, true)
	var mats: Array = [m_robe, m_trim, m_skin, m_wood]

	var hips: Node3D = Node3D.new()
	hips.position = Vector3(0, 0.0, 0)
	root.add_child(hips)
	add_cyl(hips, 0.16, 0.42, 1.05, m_robe, Vector3(0, 0.53, 0))
	add_cyl(hips, 0.42, 0.44, 0.1, m_trim, Vector3(0, 0.05, 0))
	add_sphere(hips, 0.2, m_skin, Vector3(0, 1.22, 0))
	var hood: MeshInstance3D = add_sphere(hips, 0.24, m_trim, Vector3(0, 1.28, -0.03))
	hood.scale = Vector3(1.0, 0.85, 1.0)
	add_sphere(hips, 0.045, m_eye, Vector3(-0.078, 1.23, 0.17))
	add_sphere(hips, 0.045, m_eye, Vector3(0.078, 1.23, 0.17))
	add_box(hips, Vector3(0.3, 0.14, 0.3), m_robe, Vector3(0, 0.92, 0))
	add_box(hips, Vector3(0.22, 0.12, 0.2), m_trim, Vector3(0, 1.06, 0))

	var arm_l: Node3D = Node3D.new()
	arm_l.position = Vector3(-0.28, 0.9, 0)
	hips.add_child(arm_l)
	add_box(arm_l, Vector3(0.12, 0.42, 0.12), m_robe, Vector3(0, -0.2, 0))

	var arm_r: Node3D = Node3D.new()
	arm_r.position = Vector3(0.28, 0.9, 0)
	hips.add_child(arm_r)
	add_box(arm_r, Vector3(0.12, 0.42, 0.12), m_robe, Vector3(0, -0.2, 0))
	var weapon: Node3D = Node3D.new()
	weapon.position = Vector3(0, -0.4, 0.05)
	weapon.rotation_degrees = Vector3(-15, 0, 0)
	arm_r.add_child(weapon)
	add_cyl(weapon, 0.035, 0.035, 1.5, m_wood, Vector3(0, 0.3, 0))
	add_sphere(weapon, 0.12, m_eye, Vector3(0, 1.1, 0))
	var ring: MeshInstance3D = add_torus(weapon, 0.13, 0.17, m_eye, Vector3(0, 1.1, 0))
	ring.rotation_degrees = Vector3(90, 0, 0)

	add_blob(root, 1.2, 0.4)
	return {
		"root": root, "hips": hips, "head": hips,
		"arm_l": arm_l, "arm_r": arm_r, "leg_l": hips, "leg_r": hips,
		"weapon": weapon, "mats": mats, "glow": m_eye,
		"height": 1.6
	}
