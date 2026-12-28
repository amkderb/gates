extends Node3D

# 5.9: THE OFFER - the three class cards as in-world holograms in front of the hunter.
# Instinct's numbers (issue #3, 15:09Z): each card 1.2 m tall and 0.85 m wide, on an arc 2.2 m
# in front of the player centred on the player's facing, spaced 1.15 m apart along the arc,
# tilted 8 degrees inward and billboarding to the camera, hanging at eye height.
# Additive unshaded material, alpha 0.75, the shared scanline + corner bracket shader
# (Holo.gd, the same one the ARISE hologram uses). No backing panel, no dark fill.
# Look at a card -> brackets brighten. Tap -> select (lifts 0.15 m, others dim to 0.35).
# Second tap on the same card -> confirm (brackets solid), the chosen card dissolves into a
# projector cone rising from the floor and the other two fade out over 0.3 s.
# Nothing above 2 Hz, no full-screen brightness change, no red.

const ClassTable = preload("res://scripts/ClassTable.gd")
const Holo = preload("res://scripts/Holo.gd")
const Lang = preload("res://scripts/Lang.gd")

const CARD_W: float = 0.85
const CARD_H: float = 1.2
const ARC_R: float = 2.2
const ARC_GAP: float = 1.15
const TILT_DEG: float = 8.0
const EYE_Y: float = 1.55
const LIFT: float = 0.15
const DIM: float = 0.35
const BASE_ALPHA: float = 0.75

var main = null
var cards: Array = []
var pick: String = ""
var confirmed: bool = false
var finished: bool = false
var appear_t: float = 0.0
var aim_id: String = ""
var dissolve_t: float = 0.0
var cone_node: MeshInstance3D = null
var cone_mat: StandardMaterial3D = null

func build(main_ref) -> void:
	main = main_ref
	var fwd: Vector3 = Vector3(0.0, 0.0, 1.0)
	var base: Vector3 = Vector3.ZERO
	var p = main.player
	if p != null and is_instance_valid(p):
		fwd = p.facing()
		base = p.global_position
	# 6.7: each card previews the stage the player would get right now from their bonus points
	var bp: int = 0
	if main_ref != null and main_ref.has_method("bonus_points"):
		bp = int(main_ref.bonus_points())
	for i in range(ClassTable.IDS.size()):
		var id: String = str(ClassTable.IDS[i])
		var st: int = ClassTable.stage_for(id, bp)
		var d: Dictionary = ClassTable.def(id, st)
		var k: float = float(i) - 1.0
		var ang: float = k * ARC_GAP / ARC_R
		var dir: Vector3 = fwd.rotated(Vector3.UP, ang)
		var root: Node3D = Node3D.new()
		add_child(root)
		root.position = Vector3(base.x + dir.x * ARC_R, EYE_Y, base.z + dir.z * ARC_R)
		var pane: MeshInstance3D = MeshInstance3D.new()
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(CARD_W, CARD_H)
		pane.mesh = qm
		var mat: ShaderMaterial = Holo.pane_material(Holo.SYSTEM)
		pane.material_override = mat
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(pane)
		var path_txt: String = "%s  -  TIER %d / %d" % [ClassTable.path_name(id), st + 1, ClassTable.STAGE_COUNT]
		var nk: int = ClassTable.kills_to_next(id, bp)
		var prog_txt: String = ""
		if nk > 0:
			prog_txt = "BONUS %d  -  %d MORE KILLS TO %s" % [bp, nk, ClassTable.stage_name(id, st + 1)]
		else:
			prog_txt = "BONUS %d  -  FINAL TIER" % bp
		var l_path: Label3D = _mk_label(root, path_txt, 0.53, 17, 0.0013, 0.0, Holo.GOLD)
		var l_name: Label3D = _mk_label(root, str(d.get("name", "")), 0.34, 40, 0.0017, 0.0, Color(0.88, 0.96, 1.0))
		var l_line: Label3D = _mk_label(root, str(d.get("line", "")), 0.02, 26, 0.0010, 660.0, Color(0.74, 0.9, 1.0))
		var l_num: Label3D = _mk_label(root, str(d.get("number", "")), -0.38, 18, 0.0011, 0.0, Holo.GOLD)
		var l_prog: Label3D = _mk_label(root, prog_txt, -0.52, 16, 0.0011, 0.0, Color(0.7, 0.95, 1.0))
		cards.append({"id": id, "root": root, "k": k, "mat": mat, "path": l_path, "name": l_name, "line": l_line, "num": l_num, "prog": l_prog, "base_y": EYE_Y, "lift": 0.0, "alpha": 0.0, "brk": 1.0, "col_path": l_path.modulate, "col_name": l_name.modulate, "col_line": l_line.modulate, "col_num": l_num.modulate, "col_prog": l_prog.modulate})
	appear_t = 0.0

func _mk_label(parent: Node3D, txt: String, y: float, fs: int, px: float, wrap_px: float, col: Color) -> Label3D:
	var lab: Label3D = Label3D.new()
	lab.text = Lang.t(txt)
	lab.font = Lang.serif_font()
	lab.font_size = fs
	lab.pixel_size = px
	lab.modulate = col
	lab.outline_size = 0
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lab.no_depth_test = false
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap_px > 0.0:
		lab.width = wrap_px
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lab.position = Vector3(0.0, y, 0.02)
	parent.add_child(lab)
	return lab

func tick(delta: float, cam: Camera3D) -> void:
	if cam == null:
		return
	appear_t += delta
	if confirmed:
		dissolve_t += delta
		if cone_node != null and is_instance_valid(cone_node) and cone_mat != null:
			var ck: float = clamp(dissolve_t / 0.45, 0.0, 1.0)
			var cc: Color = cone_mat.albedo_color
			cone_mat.albedo_color = Color(cc.r, cc.g, cc.b, 0.16 * (1.0 - ck))
			cone_node.scale = Vector3(0.5 + 0.5 * ck, 0.15 + 0.85 * ck, 0.5 + 0.5 * ck)
		if dissolve_t >= 0.5 and not finished:
			finished = true
	var ap: float = clamp(appear_t / 0.45, 0.0, 1.0)
	ap = ap * ap * (3.0 - 2.0 * ap)
	for c in cards:
		var card: Dictionary = c
		var root: Node3D = card["root"]
		var kk: float = float(card["k"])
		var cid: String = str(card["id"])
		var to_c: Vector3 = cam.global_position - root.global_position
		root.rotation.y = atan2(to_c.x, to_c.z) - kk * deg_to_rad(TILT_DEG)
		var sel: bool = pick != "" and pick == cid
		var lift_want: float = LIFT if sel else 0.0
		card["lift"] = lerpf(float(card["lift"]), lift_want, clamp(delta * 10.0, 0.0, 1.0))
		root.position.y = float(card["base_y"]) + float(card["lift"])
		var a_want: float = 1.0
		if confirmed:
			if sel:
				a_want = clamp(1.0 - dissolve_t / 0.45, 0.0, 1.0)
			else:
				a_want = clamp(1.0 - dissolve_t / 0.3, 0.0, 1.0)
		elif pick != "":
			a_want = 1.0 if sel else DIM
		card["alpha"] = lerpf(float(card["alpha"]), a_want * ap, clamp(delta * 8.0, 0.0, 1.0))
		var a: float = float(card["alpha"])
		var brk_want: float = 0.8
		if confirmed and sel:
			brk_want = 2.0
		elif sel:
			brk_want = 1.55
		elif aim_id == cid:
			brk_want = 1.25
		card["brk"] = lerpf(float(card["brk"]), brk_want, clamp(delta * 10.0, 0.0, 1.0))
		var mat: ShaderMaterial = card["mat"]
		mat.set_shader_parameter("k", BASE_ALPHA * a)
		mat.set_shader_parameter("brk", float(card["brk"]))
		var cp: Color = card["col_path"]
		var cn: Color = card["col_name"]
		var cl: Color = card["col_line"]
		var cm: Color = card["col_num"]
		var cq: Color = card["col_prog"]
		(card["path"] as Label3D).modulate = Color(cp.r, cp.g, cp.b, 0.9 * a)
		(card["name"] as Label3D).modulate = Color(cn.r, cn.g, cn.b, 0.88 * a)
		(card["line"] as Label3D).modulate = Color(cl.r, cl.g, cl.b, 0.85 * a)
		(card["num"] as Label3D).modulate = Color(cm.r, cm.g, cm.b, 0.9 * a)
		(card["prog"] as Label3D).modulate = Color(cq.r, cq.g, cq.b, 0.85 * a)
		if confirmed and sel and cone_node == null:
			_make_cone(root)

func _make_cone(card_root: Node3D) -> void:
	var cmm: CylinderMesh = CylinderMesh.new()
	cmm.top_radius = 0.42
	cmm.bottom_radius = 0.1
	cmm.height = 1.25
	cmm.radial_segments = 18
	cmm.rings = 1
	cone_mat = StandardMaterial3D.new()
	cone_mat.albedo_color = Color(Holo.SYSTEM.r, Holo.SYSTEM.g, Holo.SYSTEM.b, 0.16)
	cone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cone_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	cone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cone_node = MeshInstance3D.new()
	cone_node.mesh = cmm
	cone_node.material_override = cone_mat
	cone_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cone_node.position = Vector3(card_root.position.x, 0.62, card_root.position.z)
	add_child(cone_node)

func _to_design(p: Vector2, ui) -> Vector2:
	if ui != null and ui.has_method("to_design"):
		return ui.to_design(p)
	return p

func _hit(pos: Vector2, cam: Camera3D, ui) -> String:
	var best: String = ""
	var best_d: float = 99999.0
	for c in cards:
		var card: Dictionary = c
		var root: Node3D = card["root"]
		if cam.is_position_behind(root.global_position):
			continue
		var center: Vector2 = _to_design(cam.unproject_position(root.global_position), ui)
		var top: Vector2 = _to_design(cam.unproject_position(root.global_position + Vector3(0.0, CARD_H * 0.5, 0.0)), ui)
		var hh: float = center.distance_to(top)
		var hw: float = hh * (CARD_W / CARD_H)
		if absf(pos.x - center.x) <= hw and absf(pos.y - center.y) <= hh:
			var dd: float = pos.distance_to(center)
			if dd < best_d:
				best_d = dd
				best = str(card["id"])
	return best

func set_aim(pos: Vector2, cam: Camera3D, ui) -> void:
	if confirmed:
		return
	aim_id = _hit(pos, cam, ui)

func tap(pos: Vector2, cam: Camera3D, ui) -> String:
	if confirmed:
		return ""
	var id: String = _hit(pos, cam, ui)
	if id == "":
		return ""
	if pick == id:
		confirmed = true
		dissolve_t = 0.0
		return "confirm"
	pick = id
	return "select"
