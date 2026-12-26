extends Node3D

const Models = preload("res://scripts/Models.gd")

var main = null
var velocity: Vector3 = Vector3.ZERO
var dmg: float = 10.0
var kind: String = "enemy"
var life: float = 3.2
var owner_ref = null
var spent: bool = false
var element: String = ""

func setup(main_ref, kind_str: String, dmg_v: float, vel: Vector3, col: Color, owner_node) -> void:
	main = main_ref
	kind = kind_str
	dmg = dmg_v
	velocity = vel
	owner_ref = owner_node
	var m: StandardMaterial3D = Models.mat(col, col, 2.6, 0.2, 0.0, 1.0, true)
	var m2: StandardMaterial3D = Models.mat(Color(col.r, col.g, col.b, 0.35), col, 1.5, 0.2, 0.0, 0.35, true)
	var mi: MeshInstance3D = Models.add_sphere(self, 0.22, m, Vector3.ZERO)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo: MeshInstance3D = Models.add_sphere(self, 0.36, m2, Vector3.ZERO)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(delta: float) -> void:
	if spent:
		return
	life -= delta
	if life <= 0.0:
		spent = true
		queue_free()
		return
	global_position += velocity * delta
	global_position.y = 1.1
	if Vector2(global_position.x, global_position.z).length() > 17.0:
		spent = true
		queue_free()
		return
	if kind == "enemy":
		if main.projectile_hits_player(dmg, global_position):
			spent = true
			queue_free()
			return
		if main.projectile_hits_shadows(dmg, global_position):
			spent = true
			queue_free()
			return
	else:
		var en = main.projectile_find_enemy(global_position)
		if en != null:
			main.damage_enemy_with_projectile(en, dmg, global_position, element)
			spent = true
			queue_free()
			return
