extends Node3D

const Models = preload("res://scripts/Models.gd")

var main = null
var kind: String = "xp"
var value: int = 0
var gear_item: Dictionary = {}
var t: float = 0.0
var collected: bool = false
var mesh_node: MeshInstance3D = null
var base_x: float = 0.0
var base_z: float = 0.0

func setup(main_ref, kind_str: String, value_v: int, gear: Dictionary, pos: Vector3) -> void:
	main = main_ref
	kind = kind_str
	value = value_v
	gear_item = gear
	global_position = Vector3(pos.x, 0.0, pos.z)
	base_x = pos.x
	base_z = pos.z
	var m: StandardMaterial3D = null
	if kind == "heartstone":
		# 7.1: the heartstone - a red crystal at rest; walking onto it picks it up into the inventory (never auto-used)
		m = Models.mat(Color(0.75, 0.12, 0.12), Color(1.0, 0.25, 0.2), 2.2, 0.3, 0.2, 1.0, true)
		mesh_node = Models.add_sphere(self, 0.26, m, Vector3(0, 0.9, 0))
		mesh_node.scale = Vector3(0.8, 1.5, 0.8)
		var hm: StandardMaterial3D = Models.mat(Color(0.7, 0.1, 0.1, 0.2), Color(1.0, 0.25, 0.2), 1.2, 0.3, 0.0, 0.2, true)
		hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		hm.cull_mode = BaseMaterial3D.CULL_DISABLED
		var hbeam: MeshInstance3D = Models.add_cyl(self, 0.08, 0.2, 3.4, hm, Vector3(0, 1.8, 0))
		hbeam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif kind == "potion":
		# 7.1: magi potion drop - a small glowing vial, magnetised like gold and xp
		var pkey: String = str(gear_item.get("potion", "heal"))
		var pcol: Color = Color(0.95, 0.32, 0.3)
		if pkey == "great":
			pcol = Color(1.0, 0.5, 0.72)
		elif pkey == "stamina":
			pcol = Color(0.5, 0.92, 0.6)
		elif pkey == "mana":
			pcol = Color(0.45, 0.7, 1.0)
		m = Models.mat(pcol, pcol, 1.9, 0.3, 0.1, 1.0, true)
		mesh_node = Models.add_sphere(self, 0.17, m, Vector3(0, 0.82, 0))
		var pneck: MeshInstance3D = Models.add_cyl(self, 0.045, 0.06, 0.14, Models.mat(pcol, pcol, 1.5, 0.3, 0.0, 0.95, true), Vector3(0, 1.04, 0))
		pneck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif kind == "xp":
		m = Models.mat(Color(0.3, 0.85, 1.0), Color(0.3, 0.85, 1.0), 2.4, 0.2, 0.0, 1.0, true)
		mesh_node = Models.add_sphere(self, 0.17, m, Vector3(0, 0.8, 0))
	elif kind == "gold":
		m = Models.mat(Color(1.0, 0.82, 0.25), Color(1.0, 0.75, 0.2), 2.0, 0.3, 0.5)
		mesh_node = Models.add_cyl(self, 0.18, 0.18, 0.08, m, Vector3(0, 0.8, 0))
		mesh_node.rotation_degrees = Vector3(90, 0, 0)
	else:
		var col: Color = main.rarity_color(int(gear_item.get("rarity", 0)))
		m = Models.mat(col, col, 1.9, 0.3, 0.4)
		mesh_node = Models.add_box(self, Vector3(0.32, 0.32, 0.32), m, Vector3(0, 0.8, 0))
	if mesh_node != null:
		mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if kind == "gear":
		var gc: Color = main.rarity_color(int(gear_item.get("rarity", 0)))
		var bm: StandardMaterial3D = Models.mat(Color(gc.r, gc.g, gc.b, 0.22), gc, 1.2, 0.3, 0.0, 0.22, true)
		bm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		bm.cull_mode = BaseMaterial3D.CULL_DISABLED
		var beam: MeshInstance3D = Models.add_cyl(self, 0.1, 0.22, 4.6, bm, Vector3(0, 2.3, 0))
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh_node = mesh_node if mesh_node != null else beam

func _process(delta: float) -> void:
	t += delta
	if mesh_node != null:
		mesh_node.rotation.y += delta * 2.6
		mesh_node.position.y = 0.8 + sin(t * 3.0) * 0.12
	if main == null or main.player == null:
		return
	if not main.player.alive:
		return
	var ppos: Vector3 = main.player.global_position
	var to: Vector3 = Vector3(ppos.x - global_position.x, 0.0, ppos.z - global_position.z)
	var dist: float = to.length()
	if kind == "heartstone":
		# 7.1: the heartstone never magnetises - walking onto it collects it into the inventory
		if dist < 1.15:
			main.collect_pickup(self)
			queue_free()
		return
	if collected or dist < 6.0:
		collected = true
		var step: float = min(1.0, delta * (6.0 + (6.0 - min(dist, 6.0)) * 1.8))
		global_position = Vector3(lerp(global_position.x, ppos.x, step), 0.0, lerp(global_position.z, ppos.z, step))
		if dist < 0.85 or Vector2(global_position.x - ppos.x, global_position.z - ppos.z).length() < 0.6:
			main.collect_pickup(self)
			queue_free()
	else:
		var want: Vector3 = Vector3(base_x, 0.0, base_z)
		global_position = global_position.lerp(want, clamp(delta * 4.0, 0.0, 1.0))
