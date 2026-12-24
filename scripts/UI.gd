extends CanvasLayer

const BarScript = preload("res://scripts/Bar.gd")
const HudCanvasScript = preload("res://scripts/HudCanvas.gd")

const CYAN: Color = Color(0.35, 0.85, 1.0)
const GOLD: Color = Color(1.0, 0.84, 0.45)
const TEXT_MAIN: Color = Color(0.88, 0.96, 1.0)
const TEXT_DIM: Color = Color(0.62, 0.78, 0.9)

var main = null
var hud_root: Control = null
var hud_canvas: Control = null
var menu_root: Control = null
var panels: Dictionary = {}
var settings_views: Array = []

var hp_bar = null
var xp_bar = null
var boss_bar = null
var boss_label: Label = null
var level_label: Label = null
var gate_label: Label = null
var gold_label: Label = null
var wave_label: Label = null
var toast_label: Label = null
var banner_t: float = 0.0
var toast_t: float = 0.0

var vig_layer: CanvasLayer = null
var vig_mat: ShaderMaterial = null
var vig_damage: float = 0.0

var title_btn: Button = null
var rank_btn: Button = null
var gate_btns: Array = []
var gate_info_label: Label = null
var daily_line: Label = null
var streak_line: Label = null
var hint_line: Label = null
var egg_btn: Button = null
var enter_btn: Button = null
var level_menu_label: Label = null

var stat_label: Label = null
var gear_label: Label = null
var stat_pts_label: Label = null
var stat_btns: Dictionary = {}
var shadows_label: Label = null
var skills_label: Label = null
var eggs_label: Label = null
var eggs_count_label: Label = null
var reset_btn: Button = null
var reset_armed: bool = false

var pause_root: Control = null
var pause_panel: Control = null
var pause_settings_panel: Control = null
var result_root: Control = null
var result_body: Label = null
var defeat_root: Control = null

var joy_id: int = -1
var joy_origin: Vector2 = Vector2.ZERO
var joy_knob: Vector2 = Vector2.ZERO

func setup(main_ref) -> void:
	main = main_ref
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_vignette()
	_build_hud()
	_build_menu()
	_build_overlays()
	show_menu()

func _build_vignette() -> void:
	vig_layer = CanvasLayer.new()
	vig_layer.layer = 9
	add_child(vig_layer)
	var rect: ColorRect = ColorRect.new()
	rect.position = Vector2.ZERO
	rect.size = Vector2(1280, 720)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: Shader = Shader.new()
	sh.code = "shader_type canvas_item;\nuniform float damage = 0.0;\nvoid fragment() {\n\tvec2 uv = UV - vec2(0.5);\n\tfloat d = length(uv * vec2(1.04, 1.12));\n\tfloat edge = smoothstep(0.30, 0.80, d);\n\tfloat a = edge * (0.20 + damage * 0.55);\n\tCOLOR = vec4(0.04 + 0.16 * damage, 0.0, 0.0, a);\n}\n"
	vig_mat = ShaderMaterial.new()
	vig_mat.shader = sh
	vig_mat.set_shader_parameter("damage", 0.0)
	rect.material = vig_mat
	vig_layer.add_child(rect)
	vig_layer.visible = false

func _mk_root(parent_node: Node) -> Control:
	var c: Control = Control.new()
	c.position = Vector2.ZERO
	c.size = Vector2(1280, 720)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_node.add_child(c)
	return c

func _gloss(p: Control, sz: Vector2) -> void:
	var g: ColorRect = ColorRect.new()
	g.position = Vector2(4, 4)
	g.size = Vector2(sz.x - 8, max(18.0, sz.y * 0.3))
	g.color = Color(1.0, 1.0, 1.0, 0.035)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(g)
	var line: ColorRect = ColorRect.new()
	line.position = Vector2(16, sz.y - 6)
	line.size = Vector2(sz.x - 32, 2)
	line.color = Color(CYAN.r, CYAN.g, CYAN.b, 0.28)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(line)

func _mk_panel(parent: Control, pos: Vector2, sz: Vector2, alpha: float = 0.94, border: Color = Color(0.3, 0.8, 1.0, 0.8)) -> Panel:
	var p: Panel = Panel.new()
	p.position = pos
	p.size = sz
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.045, 0.085, alpha)
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.shadow_color = Color(0.05, 0.25, 0.4, 0.35)
	sb.shadow_size = 12
	p.add_theme_stylebox_override("panel", sb)
	parent.add_child(p)
	_gloss(p, sz)
	return p

func _mk_label(parent: Control, txt: String, pos: Vector2, sz: Vector2, fs: int, col: Color, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l: Label = Label.new()
	l.text = txt
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func _style_btn(b: Button, bg: Color, border: Color, bw: int = 2) -> void:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(border.r, border.g, border.b, 0.14)
	sb.shadow_size = 6
	b.add_theme_stylebox_override("normal", sb)
	var sbp: StyleBoxFlat = StyleBoxFlat.new()
	sbp.bg_color = Color(min(1.0, bg.r + 0.08), min(1.0, bg.g + 0.12), min(1.0, bg.b + 0.14), bg.a)
	sbp.border_color = Color(min(1.0, border.r + 0.25), min(1.0, border.g + 0.25), min(1.0, border.b + 0.25), 0.95)
	sbp.set_border_width_all(bw)
	sbp.set_corner_radius_all(10)
	b.add_theme_stylebox_override("pressed", sbp)
	b.add_theme_stylebox_override("hover", sbp)
	var sbd: StyleBoxFlat = StyleBoxFlat.new()
	sbd.bg_color = Color(0.05, 0.07, 0.1, 0.8)
	sbd.border_color = Color(0.2, 0.3, 0.36, 0.7)
	sbd.set_border_width_all(2)
	sbd.set_corner_radius_all(10)
	b.add_theme_stylebox_override("disabled", sbd)

func _mk_button(parent: Control, txt: String, pos: Vector2, sz: Vector2, fs: int, cb: Callable, col: Color = Color(0.07, 0.16, 0.26, 0.95), ghost: bool = false) -> Button:
	var b: Button = Button.new()
	b.text = txt
	b.position = pos
	b.size = sz
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_color_override("font_color", Color(0.86, 0.97, 1.0))
	b.add_theme_color_override("font_pressed_color", Color(0.65, 0.95, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.55, 0.6))
	if ghost:
		_style_btn(b, Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0)
	else:
		_style_btn(b, col, Color(0.32, 0.82, 1.0, 0.8), 2)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if cb.is_valid():
		b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _mk_bar(parent: Control, pos: Vector2, sz: Vector2, col: Color):
	var b = Control.new()
	b.set_script(BarScript)
	b.position = pos
	b.size = sz
	b.set("fill_col", col)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(b)
	return b

func _build_hud() -> void:
	hud_root = _mk_root(self)
	hud_root.visible = false
	hud_canvas = Control.new()
	hud_canvas.set_script(HudCanvasScript)
	hud_canvas.position = Vector2.ZERO
	hud_canvas.size = Vector2(1280, 720)
	hud_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(hud_canvas)
	hud_canvas.set("main", main)
	hp_bar = _mk_bar(hud_root, Vector2(24, 18), Vector2(360, 44), Color(0.85, 0.18, 0.22))
	xp_bar = _mk_bar(hud_root, Vector2(24, 68), Vector2(360, 16), Color(0.2, 0.8, 1.0))
	level_label = _mk_label(hud_root, "LV 1", Vector2(24, 88), Vector2(520, 26), 18, Color(0.8, 0.95, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	gate_label = _mk_label(hud_root, "", Vector2(340, 14), Vector2(600, 30), 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER)
	gold_label = _mk_label(hud_root, "GOLD 0", Vector2(880, 18), Vector2(300, 28), 20, Color(1.0, 0.85, 0.4), HORIZONTAL_ALIGNMENT_RIGHT)
	_mk_button(hud_root, "II", Vector2(1214, 14), Vector2(48, 46), 20, Callable(self, "_on_pause"))
	boss_bar = _mk_bar(hud_root, Vector2(340, 54), Vector2(600, 30), Color(0.9, 0.25, 0.2))
	boss_bar.visible = false
	boss_label = _mk_label(hud_root, "", Vector2(340, 84), Vector2(600, 26), 18, Color(1, 0.8, 0.7), HORIZONTAL_ALIGNMENT_CENTER)
	boss_label.visible = false
	wave_label = _mk_label(hud_root, "", Vector2(240, 200), Vector2(800, 90), 54, Color(0.6, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	wave_label.modulate.a = 0.0
	toast_label = _mk_label(hud_root, "", Vector2(300, 650), Vector2(680, 34), 20, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER)
	toast_label.modulate.a = 0.0

func _build_menu() -> void:
	menu_root = _mk_root(self)
	title_btn = _mk_button(menu_root, "GATES", Vector2(340, 18), Vector2(600, 128), 100, Callable(self, "_on_title"), Color(0, 0, 0), true)
	title_btn.add_theme_color_override("font_color", Color(0.68, 0.95, 1.0))
	title_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.45))
	var tl: ColorRect = ColorRect.new()
	tl.position = Vector2(360, 146)
	tl.size = Vector2(150, 2)
	tl.color = Color(CYAN.r, CYAN.g, CYAN.b, 0.5)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(tl)
	var tr: ColorRect = ColorRect.new()
	tr.position = Vector2(770, 146)
	tr.size = Vector2(150, 2)
	tr.color = Color(CYAN.r, CYAN.g, CYAN.b, 0.5)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(tr)
	_mk_label(menu_root, "SHADOW MONARCH SYSTEM", Vector2(340, 152), Vector2(600, 26), 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	rank_btn = _mk_button(menu_root, "RANK E", Vector2(1020, 26), Vector2(230, 56), 30, Callable(self, "_on_rank"), Color(0, 0, 0), true)
	rank_btn.add_theme_color_override("font_color", GOLD)
	level_menu_label = _mk_label(menu_root, "LV 1", Vector2(1020, 82), Vector2(230, 26), 18, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)

	var gate_names: Array = ["E  GOBLIN", "D  ICE", "C  FIRE", "B  SHADOW"]
	for i in range(4):
		var gb: Button = _mk_button(menu_root, str(gate_names[i]), Vector2(60 + i * 227, 250), Vector2(215, 76), 20, Callable(self, "_on_gate_select").bind(i))
		gate_btns.append(gb)
	gate_info_label = _mk_label(menu_root, "", Vector2(60, 332), Vector2(900, 24), 16, Color(0.75, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	enter_btn = _mk_button(menu_root, "ENTER GATE", Vector2(490, 372), Vector2(300, 88), 32, Callable(self, "_on_enter"), Color(0.05, 0.22, 0.34, 0.96))
	enter_btn.add_theme_color_override("font_color", Color(0.78, 0.97, 1.0))
	enter_btn.add_theme_color_override("font_pressed_color", GOLD)

	_mk_button(menu_root, "CHARACTER", Vector2(1000, 250), Vector2(240, 50), 18, Callable(self, "_open_panel").bind("character"))
	_mk_button(menu_root, "SHADOW ARMY", Vector2(1000, 310), Vector2(240, 50), 18, Callable(self, "_open_panel").bind("shadows"))
	_mk_button(menu_root, "SKILLS", Vector2(1000, 370), Vector2(240, 50), 18, Callable(self, "_open_panel").bind("skills"))
	_mk_button(menu_root, "SETTINGS", Vector2(1000, 430), Vector2(240, 50), 18, Callable(self, "_open_panel").bind("settings"))

	var dp: Panel = _mk_panel(menu_root, Vector2(40, 468), Vector2(420, 204), 0.82)
	_mk_label(dp, "DAILY QUEST", Vector2(18, 10), Vector2(380, 26), 19, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	daily_line = _mk_label(dp, "", Vector2(18, 40), Vector2(390, 28), 18, Color(0.9, 0.98, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	streak_line = _mk_label(dp, "", Vector2(18, 72), Vector2(390, 24), 16, Color(0.7, 0.95, 0.8), HORIZONTAL_ALIGNMENT_LEFT)
	hint_line = _mk_label(dp, "", Vector2(18, 104), Vector2(388, 84), 14, Color(0.75, 0.85, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
	hint_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_line.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	_mk_button(menu_root, "CREDITS", Vector2(1000, 606), Vector2(240, 40), 16, Callable(self, "_open_credits"))
	egg_btn = _mk_button(menu_root, "EGGS 0/172", Vector2(1000, 654), Vector2(240, 40), 16, Callable(self, "_open_eggs"))
	_mk_label(menu_root, "v1.1", Vector2(16, 686), Vector2(300, 24), 16, Color(0.5, 0.7, 0.8), HORIZONTAL_ALIGNMENT_LEFT)

	# --- panels ---
	var p_char: Panel = _mk_panel(menu_root, Vector2(150, 70), Vector2(980, 580), 0.98)
	p_char.visible = false
	panels["character"] = p_char
	_mk_label(p_char, "HUNTER", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_char, "X", Vector2(924, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	stat_pts_label = _mk_label(p_char, "", Vector2(540, 18), Vector2(360, 30), 20, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	stat_label = _mk_label(p_char, "", Vector2(32, 72), Vector2(480, 340), 20, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	stat_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	gear_label = _mk_label(p_char, "", Vector2(32, 420), Vector2(916, 140), 18, Color(0.8, 0.9, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	gear_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var stat_names: Array = ["str", "agi", "vit", "int"]
	var stat_caps: Array = ["+ STR", "+ AGI", "+ VIT", "+ INT"]
	for i in range(4):
		var sb: Button = _mk_button(p_char, str(stat_caps[i]), Vector2(590, 90 + i * 62), Vector2(200, 48), 20, Callable(self, "_on_add_stat").bind(str(stat_names[i])))
		stat_btns[str(stat_names[i])] = sb

	var p_sh: Panel = _mk_panel(menu_root, Vector2(150, 70), Vector2(980, 580), 0.98)
	p_sh.visible = false
	panels["shadows"] = p_sh
	_mk_label(p_sh, "SHADOW ARMY", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_sh, "X", Vector2(924, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	shadows_label = _mk_label(p_sh, "", Vector2(32, 72), Vector2(620, 440), 19, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	shadows_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_mk_button(p_sh, "UPGRADE STRONGEST", Vector2(670, 90), Vector2(270, 52), 18, Callable(self, "_on_upgrade_shadow"))
	_mk_label(p_sh, "Up to 3 shadows fight beside you.\nNew extractions replace the weakest active one.", Vector2(670, 160), Vector2(280, 120), 15, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	shadows_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var p_sk: Panel = _mk_panel(menu_root, Vector2(150, 70), Vector2(980, 580), 0.98)
	p_sk.visible = false
	panels["skills"] = p_sk
	_mk_label(p_sk, "SKILLS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_sk, "X", Vector2(924, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	skills_label = _mk_label(p_sk, "", Vector2(32, 68), Vector2(916, 490), 18, Color(0.88, 0.95, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	skills_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	skills_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var p_st: Panel = _mk_panel(menu_root, Vector2(150, 70), Vector2(980, 580), 0.98)
	p_st.visible = false
	panels["settings"] = p_st
	_mk_label(p_st, "SETTINGS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_st, "X", Vector2(924, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	settings_views.append(_build_settings_view(p_st, 78, true))

	var p_eg: Panel = _mk_panel(menu_root, Vector2(150, 70), Vector2(980, 580), 0.98)
	p_eg.visible = false
	panels["egglog"] = p_eg
	eggs_count_label = _mk_label(p_eg, "EGG LOG 0/172", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_eg, "X", Vector2(924, 12), Vector2(44, 42), 20, Callable(self, "_open_panel").bind("settings"))
	var sc: ScrollContainer = ScrollContainer.new()
	sc.position = Vector2(30, 66)
	sc.size = Vector2(920, 490)
	p_eg.add_child(sc)
	eggs_label = _mk_label(sc, "", Vector2(0, 0), Vector2(880, 400), 15, Color(0.85, 0.94, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	eggs_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	var p_cr: Panel = _mk_panel(menu_root, Vector2(150, 70), Vector2(980, 580), 0.98)
	p_cr.visible = false
	panels["credits"] = p_cr
	_mk_label(p_cr, "CREDITS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_cr, "X", Vector2(924, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	var crt: Label = _mk_label(p_cr, "GATES - a Solo Leveling inspired 3D action roguelite.\n\nCode, world, characters, effects and UI art are original and built from Godot 4 primitives.\n\nEngine: Godot 4.8 (GL Compatibility renderer).\nNo third-party art, audio or assets are bundled.\n\nBuilt for Ace.", Vector2(50, 90), Vector2(880, 420), 20, Color(0.88, 0.95, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	crt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	crt.vertical_alignment = VERTICAL_ALIGNMENT_TOP

func _build_settings_view(p_parent: Control, top: float, extras: bool) -> Dictionary:
	var w: Dictionary = {}
	var qbtns: Dictionary = {}
	_mk_label(p_parent, "GRAPHICS & CONTROLS", Vector2(40, top), Vector2(560, 34), 24, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "QUALITY PRESET", Vector2(40, top + 52), Vector2(250, 46), 18, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	var qs: Array = ["LOW", "MEDIUM", "HIGH"]
	for i in range(3):
		var qbtn: Button = _mk_button(p_parent, str(qs[i]), Vector2(300 + i * 186, top + 48), Vector2(170, 52), 18, Callable(self, "_on_quality").bind(str(qs[i])))
		qbtns[str(qs[i])] = qbtn
	w["quality"] = qbtns
	_mk_label(p_parent, "LOW: glow, shadows and particles off, 65% resolution - for low-end phones.", Vector2(300, top + 102), Vector2(640, 24), 14, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "EFFECTS", Vector2(40, top + 146), Vector2(250, 44), 18, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	w["glow"] = _mk_button(p_parent, "GLOW: ON", Vector2(300, top + 142), Vector2(170, 46), 17, Callable(self, "_on_toggle").bind("glow"))
	w["shadows"] = _mk_button(p_parent, "SHADOWS: ON", Vector2(486, top + 142), Vector2(170, 46), 17, Callable(self, "_on_toggle").bind("shadows"))
	w["particles"] = _mk_button(p_parent, "PARTICLES: ON", Vector2(672, top + 142), Vector2(170, 46), 17, Callable(self, "_on_toggle").bind("particles"))
	_mk_label(p_parent, "RESOLUTION", Vector2(40, top + 210), Vector2(250, 44), 18, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_parent, "-", Vector2(300, top + 206), Vector2(64, 46), 24, Callable(self, "_on_res").bind(-1))
	w["res_label"] = _mk_label(p_parent, "85%", Vector2(372, top + 206), Vector2(120, 46), 20, Color(0.92, 0.98, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(p_parent, "+", Vector2(500, top + 206), Vector2(64, 46), 24, Callable(self, "_on_res").bind(1))
	_mk_label(p_parent, "CAMERA", Vector2(40, top + 274), Vector2(250, 44), 18, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	w["cam_btn"] = _mk_button(p_parent, "THIRD PERSON", Vector2(300, top + 270), Vector2(340, 46), 18, Callable(self, "_on_toggle").bind("camera"))
	_mk_label(p_parent, "FIELD OF VIEW", Vector2(40, top + 338), Vector2(250, 44), 18, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_parent, "-", Vector2(300, top + 334), Vector2(64, 46), 24, Callable(self, "_on_fov").bind(-1))
	w["fov_label"] = _mk_label(p_parent, "62", Vector2(372, top + 334), Vector2(120, 46), 20, Color(0.92, 0.98, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(p_parent, "+", Vector2(500, top + 334), Vector2(64, 46), 24, Callable(self, "_on_fov").bind(1))
	if extras:
		_mk_button(p_parent, "EGG LOG", Vector2(680, top + 206), Vector2(260, 50), 18, Callable(self, "_open_panel").bind("egglog"))
		reset_btn = _mk_button(p_parent, "RESET SAVE", Vector2(680, top + 270), Vector2(260, 50), 18, Callable(self, "_on_reset"))
	w["info"] = _mk_label(p_parent, "GATES v1.1   Changes save to your phone the moment you tap them.", Vector2(40, top + 408), Vector2(900, 30), 15, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	return w

func _build_overlays() -> void:
	# pause overlay: pause box + settings
	pause_root = _mk_root(self)
	pause_root.visible = false
	pause_panel = _mk_panel(pause_root, Vector2(400, 140), Vector2(480, 430), 0.97)
	_mk_label(pause_root, "PAUSED", Vector2(400, 158), Vector2(480, 54), 36, Color(0.65, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_mk_label(pause_root, "The gate waits for you.", Vector2(400, 208), Vector2(480, 24), 15, TEXT_DIM, HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(pause_root, "RESUME", Vector2(490, 256), Vector2(300, 64), 24, Callable(self, "_on_resume"), Color(0.05, 0.22, 0.34, 0.96))
	_mk_button(pause_root, "SETTINGS", Vector2(490, 336), Vector2(300, 54), 20, Callable(self, "_on_pause_settings"))
	_mk_button(pause_root, "ABANDON GATE", Vector2(490, 406), Vector2(300, 54), 20, Callable(self, "_on_abandon"), Color(0.2, 0.07, 0.09, 0.95))
	_mk_label(pause_root, "Abandoning returns you to the hub with no rewards.", Vector2(400, 478), Vector2(480, 30), 15, TEXT_DIM, HORIZONTAL_ALIGNMENT_CENTER)
	pause_settings_panel = _mk_panel(pause_root, Vector2(150, 70), Vector2(980, 580), 0.98)
	pause_settings_panel.visible = false
	_mk_label(pause_settings_panel, "SETTINGS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(pause_settings_panel, "X", Vector2(924, 12), Vector2(44, 42), 20, Callable(self, "_close_pause_settings"))
	settings_views.append(_build_settings_view(pause_settings_panel, 78, false))

	# result
	result_root = _mk_root(self)
	result_root.visible = false
	var rp: Panel = _mk_panel(result_root, Vector2(340, 110), Vector2(600, 500), 0.97)
	_mk_label(rp, "GATE CLEARED", Vector2(20, 18), Vector2(560, 60), 44, Color(0.65, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	result_body = _mk_label(rp, "", Vector2(40, 96), Vector2(520, 300), 20, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	result_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_mk_button(rp, "RETURN TO HUB", Vector2(140, 400), Vector2(320, 68), 24, Callable(self, "_on_return_hub"), Color(0.05, 0.22, 0.34, 0.96))

	# defeat
	defeat_root = _mk_root(self)
	defeat_root.visible = false
	var dp: Panel = _mk_panel(defeat_root, Vector2(340, 150), Vector2(600, 420), 0.97)
	_mk_label(dp, "YOU FELL", Vector2(20, 22), Vector2(560, 64), 46, Color(1.0, 0.5, 0.42), HORIZONTAL_ALIGNMENT_CENTER)
	_mk_label(dp, "The gate pushed you back.\nGear and level are safe.", Vector2(40, 120), Vector2(520, 110), 20, Color(0.9, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(dp, "RETURN TO HUB", Vector2(140, 300), Vector2(320, 68), 24, Callable(self, "_on_return_hub"), Color(0.05, 0.22, 0.34, 0.96))

func show_menu() -> void:
	hud_root.visible = false
	vig_layer.visible = false
	menu_root.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false
	result_root.visible = false
	defeat_root.visible = false
	_close_panels()
	refresh_menu()
	refresh_settings()

func show_hud() -> void:
	menu_root.visible = false
	hud_root.visible = true
	vig_layer.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false
	result_root.visible = false
	defeat_root.visible = false
	joy_id = -1
	joy_knob = Vector2.ZERO
	vig_damage = 0.0
	if vig_mat != null:
		vig_mat.set_shader_parameter("damage", 0.0)

func refresh_menu() -> void:
	if main == null:
		return
	var s: Dictionary = main.save
	rank_btn.text = "RANK %s" % main.rank_letter()
	level_menu_label.text = "LV %d  GOLD %d" % [int(s["level"]), int(s["gold"])]
	for i in range(gate_btns.size()):
		var b: Button = gate_btns[i]
		var acc: Color = main.GATES[i]["accent"]
		var sel: bool = i == main.selected_gate
		var bg: Color = Color(acc.r * 0.24, acc.g * 0.24, acc.b * 0.24, 0.96) if sel else Color(0.035, 0.06, 0.1, 0.94)
		var bd: Color = Color(acc.r, acc.g, acc.b, 0.95) if sel else Color(acc.r, acc.g, acc.b, 0.42)
		_style_btn(b, bg, bd, 3 if sel else 2)
		b.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55) if sel else Color(acc.r * 0.65 + 0.35, acc.g * 0.65 + 0.35, acc.b * 0.65 + 0.35))
		b.add_theme_color_override("font_pressed_color", Color(1.0, 0.9, 0.55))
	var g: Dictionary = main.GATES[main.selected_gate]
	var clears: Array = s["clears"]
	gate_info_label.text = "%s  |  boss: %s  |  cleared %d times" % [str(g["name"]), str(g["boss"]), int(clears[main.selected_gate])]
	daily_line.text = main.daily_quest_text()
	streak_line.text = "STREAK: %d day(s)" % int(s["streak"])
	hint_line.text = "Daily hint: " + main.daily_hint()
	var found: int = main.egg_count()
	egg_btn.text = "EGGS %d/%d" % [found, main.eggs_all.size()]
	refresh_settings()

func _fmt_toggle(b: Button, label: String, on: bool) -> void:
	b.text = "%s: %s" % [label, "ON" if on else "OFF"]
	var col: Color = Color(1.0, 0.88, 0.5) if on else Color(0.62, 0.72, 0.82)
	b.add_theme_color_override("font_color", col)
	b.add_theme_color_override("font_pressed_color", col)
	_style_btn(b, Color(0.05, 0.13, 0.19, 0.95) if on else Color(0.04, 0.055, 0.075, 0.95), Color(0.32, 0.82, 1.0, 0.85) if on else Color(0.3, 0.4, 0.48, 0.6), 2)

func refresh_settings() -> void:
	if main == null:
		return
	var st: Dictionary = main.settings()
	var q: String = str(st.get("quality", "MEDIUM"))
	var low: bool = q == "LOW"
	for w in settings_views:
		var wd: Dictionary = w
		var qb: Dictionary = wd["quality"]
		for k in qb.keys():
			var b: Button = qb[k]
			var sel: bool = str(k) == q
			if sel:
				_style_btn(b, Color(0.2, 0.16, 0.06, 0.96), Color(1.0, 0.84, 0.45, 0.95), 3)
			else:
				_style_btn(b, Color(0.05, 0.12, 0.18, 0.94), Color(0.32, 0.82, 1.0, 0.55), 2)
			var c: Color = GOLD if sel else Color(0.82, 0.94, 1.0)
			b.add_theme_color_override("font_color", c)
			b.add_theme_color_override("font_pressed_color", c)
		_fmt_toggle(wd["glow"], "GLOW", bool(st.get("glow", true)) and not low)
		_fmt_toggle(wd["shadows"], "SHADOWS", bool(st.get("shadows", true)) and not low)
		_fmt_toggle(wd["particles"], "PARTICLES", bool(st.get("particles", true)) and not low)
		(wd["res_label"] as Label).text = "%d%%" % int(st.get("res_scale", 85))
		var first: bool = str(st.get("camera", "third")) == "first"
		(wd["cam_btn"] as Button).text = "FIRST PERSON" if first else "THIRD PERSON"
		(wd["cam_btn"] as Button).add_theme_color_override("font_color", GOLD if first else Color(0.86, 0.97, 1.0))
		(wd["fov_label"] as Label).text = "%d" % int(st.get("fov", 62))

func refresh_panels() -> void:
	if main == null:
		return
	var s: Dictionary = main.save
	stat_pts_label.text = "STAT POINTS: %d" % int(s["stat_points"])
	stat_label.text = main.character_text()
	gear_label.text = main.gear_text()
	shadows_label.text = main.shadows_text()
	skills_label.text = main.skills_text()
	var pts: int = int(s["stat_points"])
	for k in stat_btns.keys():
		(stat_btns[k] as Button).disabled = pts <= 0
	eggs_count_label.text = "EGG LOG %d/%d" % [main.egg_count(), main.eggs_all.size()]
	var lines: Array = []
	for e in main.eggs_all:
		var key: String = "e%d" % int(e["id"])
		if s["eggs"].has(key):
			lines.append("[FOUND] %s - %s" % [str(e["name"]), str(e["hint"])])
		else:
			lines.append("[ ??? ] %s" % str(e["hint"]))
	eggs_label.text = "\n".join(lines)
	eggs_label.custom_minimum_size = Vector2(880, 30 * lines.size() + 40)
	eggs_label.size = Vector2(880, 30 * lines.size() + 40)
	refresh_settings()

func _open_panel(name_key: String) -> void:
	if main == null:
		return
	if main.state != "menu":
		return
	for k in panels.keys():
		(panels[k] as Control).visible = (k == name_key)
	refresh_panels()
	if name_key == "settings":
		main.bump_event("settings_open")
	elif name_key == "character":
		main.bump_event("panel_character")
	elif name_key == "shadows":
		main.bump_event("panel_shadows")
	elif name_key == "skills":
		main.bump_event("panel_skills")

func _close_panels() -> void:
	for k in panels.keys():
		(panels[k] as Control).visible = false

func _open_eggs() -> void:
	main.bump_event("tap_egg_counter")
	main.bump_event("tap_egg_counter")
	_open_panel("egglog")

func _open_credits() -> void:
	main.bump_event("tap_credits")
	_open_panel("credits")

func _on_title() -> void:
	main.bump_event("tap_title")

func _on_rank() -> void:
	main.bump_event("tap_rank")

func _on_gate_select(i: int) -> void:
	main.selected_gate = i
	main.save["selected_gate"] = i
	refresh_menu()

func _on_enter() -> void:
	main.start_gate(main.selected_gate)

func _on_add_stat(stat: String) -> void:
	if main.spend_stat(stat):
		refresh_panels()

func _on_upgrade_shadow() -> void:
	if main.upgrade_shadow():
		refresh_panels()

func _on_quality(q: String) -> void:
	if main != null:
		main.bump_event("settings_touch")
		main.set_quality(q)

func _on_toggle(key: String) -> void:
	if main != null:
		main.bump_event("settings_touch")
		main.toggle_setting(key)

func _on_res(d: int) -> void:
	if main != null:
		main.bump_event("settings_touch")
		main.adjust_res(d)

func _on_fov(d: int) -> void:
	if main != null:
		main.bump_event("settings_touch")
		main.adjust_fov(d)

func _on_reset() -> void:
	if not reset_armed:
		reset_armed = true
		reset_btn.text = "TAP AGAIN TO RESET"
	else:
		reset_armed = false
		reset_btn.text = "RESET SAVE"
		main.reset_save()
		refresh_panels()
		refresh_menu()

func _on_pause() -> void:
	if main == null or main.state != "gate":
		return
	if result_root.visible or defeat_root.visible:
		return
	main.pause_game()
	pause_root.visible = true
	pause_panel.visible = true
	pause_settings_panel.visible = false
	joy_id = -1
	joy_knob = Vector2.ZERO
	main.set_joy(Vector2.ZERO)

func _on_pause_settings() -> void:
	pause_panel.visible = false
	pause_settings_panel.visible = true
	refresh_settings()

func _close_pause_settings() -> void:
	pause_settings_panel.visible = false
	pause_panel.visible = true

func _on_resume() -> void:
	if pause_settings_panel.visible:
		pause_settings_panel.visible = false
		pause_panel.visible = true
		return
	pause_root.visible = false
	pause_panel.visible = true
	main.resume_game()

func _on_abandon() -> void:
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false
	main.abandon_gate()

func _on_return_hub() -> void:
	main.return_to_hub()

func handle_back() -> bool:
	if main == null:
		return false
	if main.state == "gate":
		if result_root.visible or defeat_root.visible:
			main.return_to_hub()
			return true
		if pause_root.visible:
			if pause_settings_panel.visible:
				_close_pause_settings()
			else:
				_on_resume()
			return true
		_on_pause()
		return true
	for k in panels.keys():
		if (panels[k] as Control).visible:
			_close_panels()
			return true
	return false

func show_result(txt: String) -> void:
	result_body.text = txt
	result_root.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false

func show_defeat() -> void:
	defeat_root.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false

func damage_vignette() -> void:
	vig_damage = min(1.0, vig_damage + 0.55)

func flash_damage() -> void:
	damage_vignette()

func banner(txt: String, col: Color = Color(0.6, 0.95, 1.0), dur: float = 1.6) -> void:
	wave_label.text = txt
	wave_label.add_theme_color_override("font_color", col)
	wave_label.modulate.a = 1.0
	banner_t = dur

func toast(txt: String, col: Color = Color(1, 1, 1)) -> void:
	toast_label.text = txt
	toast_label.add_theme_color_override("font_color", col)
	toast_label.modulate.a = 1.0
	toast_t = 2.2

func _process(delta: float) -> void:
	if main == null:
		return
	if banner_t > 0.0:
		banner_t -= delta
		wave_label.modulate.a = clamp(banner_t / 0.5, 0.0, 1.0)
	if toast_t > 0.0:
		toast_t -= delta
		toast_label.modulate.a = clamp(toast_t / 0.6, 0.0, 1.0)
	if vig_damage > 0.0:
		vig_damage = max(0.0, vig_damage - delta * 0.6)
		if vig_mat != null:
			vig_mat.set_shader_parameter("damage", vig_damage)
	if hud_root.visible and main.player != null:
		var p = main.player
		hp_bar.set_values(p.hp, p.max_hp, "HP %d / %d" % [int(ceil(p.hp)), int(ceil(p.max_hp))])
		var lv: int = int(main.save["level"])
		xp_bar.set_values(float(main.save["xp"]), float(main.xp_needed(lv)), "")
		level_label.text = "LV %d  RANK %s  STR %d AGI %d VIT %d INT %d  SP %d" % [lv, main.rank_letter(), int(main.save["str"]), int(main.save["agi"]), int(main.save["vit"]), int(main.save["int"]), int(main.save["stat_points"])]
		gold_label.text = "GOLD %d" % int(main.save["gold"])
		var gname: String = str(main.gate.get("name", ""))
		if main.boss != null and is_instance_valid(main.boss) and main.boss.alive:
			gate_label.text = "%s  BOSS" % gname
			boss_bar.visible = true
			boss_label.visible = true
			boss_bar.set_values(main.boss.hp, main.boss.max_hp, "")
			boss_label.text = str(main.boss.name_str).to_upper()
		else:
			boss_bar.visible = false
			boss_label.visible = false
			gate_label.text = "%s  WAVE %d/%d" % [gname, min(main.wave_idx + 1, main.wave_total()), main.wave_total()]
		hud_canvas.queue_redraw()

func _logical(pos: Vector2) -> Vector2:
	if pos.x > 1300.0 or pos.y > 740.0 or pos.x < -20.0 or pos.y < -20.0:
		var win: Vector2 = Vector2(get_viewport().get_window().size)
		var sc: float = min(win.x / 1280.0, win.y / 720.0)
		if sc > 0.01:
			var off: Vector2 = (win - Vector2(1280, 720) * sc) * 0.5
			return (pos - off) / sc
	return pos

func _input(event: InputEvent) -> void:
	if main == null or main.state != "gate":
		return
	if not hud_root.visible:
		return
	if result_root.visible or defeat_root.visible or pause_root.visible:
		joy_id = -1
		main.set_joy(Vector2.ZERO)
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		var pos: Vector2 = _logical(st.position)
		if st.pressed:
			_touch_down(st.index, pos)
		else:
			_touch_up(st.index)
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		var pos2: Vector2 = _logical(sd.position)
		_touch_drag(sd.index, pos2)

func _touch_down(index: int, pos: Vector2) -> void:
	if main.arise_pending and pos.x >= 430.0 and pos.x <= 850.0 and pos.y >= 260.0 and pos.y <= 400.0:
		main.on_arise_tapped()
		return
	if main.temp_arise_available() and pos.distance_to(Vector2(1120, 452)) < 64.0:
		main.on_temp_arise_tapped()
		return
	if joy_id == -1 and pos.x < 380.0 and pos.y > 390.0:
		joy_id = index
		joy_origin = pos
		joy_knob = Vector2.ZERO
		main.set_joy(Vector2.ZERO)
		return
	if main.player == null or not main.player.alive:
		return
	if pos.distance_to(Vector2(1120, 600)) < 96.0:
		main.player.try_attack()
		return
	if pos.distance_to(Vector2(928, 640)) < 60.0:
		main.player.try_dodge()
		return
	for i in range(main.SKILL_IDS.size()):
		var r: Rect2 = Rect2(330 + i * 82, 620, 74, 74)
		if r.has_point(pos):
			main.use_skill(str(main.SKILL_IDS[i]))
			return

func _touch_drag(index: int, pos: Vector2) -> void:
	if index == joy_id:
		var d: Vector2 = pos - joy_origin
		if d.length() > 78.0:
			d = d.normalized() * 78.0
		joy_knob = d
		main.set_joy(Vector2(d.x, d.y) / 78.0)

func _touch_up(index: int) -> void:
	if index == joy_id:
		joy_id = -1
		joy_knob = Vector2.ZERO
		main.set_joy(Vector2.ZERO)
