extends CanvasLayer

const BarScript = preload("res://scripts/Bar.gd")
const HudCanvasScript = preload("res://scripts/HudCanvas.gd")
const IconScript = preload("res://scripts/Icon.gd")
const Lang = preload("res://scripts/Lang.gd")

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
var bg_layer: CanvasLayer = null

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
var claim_btn: Button = null

var stat_label: Label = null
var gear_label: Label = null
var stat_pts_label: Label = null
var stat_btns: Dictionary = {}
var gear_sum_label: Label = null
var inv_label: Label = null
var gear_sel: int = 0
var shadows_label: Label = null
var squad_sel: int = 0
var skills_label: Label = null
var skill_btns: Dictionary = {}
var ach_label: Label = null
var eggs_label: Label = null
var codex_story: Label = null
var codex_stats: Label = null
var opt_btns: Dictionary = {}
var eggs_count_label: Label = null
var reset_btn: Button = null
var reset_armed: bool = false
var settings_refreshing: bool = false

var pause_root: Control = null
var pause_panel: Control = null
var pause_settings_panel: Control = null
var result_root: Control = null
var result_body: Label = null
var defeat_root: Control = null

var rankup_root: Control = null
var rankup_panel: Panel = null
var rankup_letter_label: Label = null
var rankup_sub_label: Label = null
var rankup_timer: float = 0.0
var rankup_active: bool = false

var quest_root: Control = null
var quest_body: Label = null

var joy_id: int = -1
var joy_origin: Vector2 = Vector2.ZERO
var joy_knob: Vector2 = Vector2.ZERO

var tut_label: Label = null
var diff_btn: Button = null
var endless_btn: Button = null
var rush_btn: Button = null
var ng_btn: Button = null
var ending_root: Control = null
var quest_rows: Array = []
var quest_info_label: Label = null
var quest_claim_btn: Button = null
var skill_row_name: Dictionary = {}
var skill_row_lv: Dictionary = {}
var skill_row_cd: Dictionary = {}
var skill_row_desc: Dictionary = {}
var skill_row_bar: Dictionary = {}
var ach_header: Label = null
var ach_rows: Array = []
var gear_icons: Array = []
var gear_sel_icon = null
var gear_forge_btn: Button = null
var backup_btn: Button = null
var restore_btn: Button = null
var restore_armed: bool = false
var rankup_lock: float = 0.0
var fade_rect: ColorRect = null
var lvl_root: Control = null
var lvl_panel: Control = null
var lvl_label: Label = null
var lvl_sub_label: Label = null
var lvl_tw: Tween = null
var menu_shield: float = 0.0
var ch_daily_btn: Button = null
var ch_weekly_btn: Button = null
var ch_blitz_btn: Button = null
var ch_nohit_btn: Button = null
var ch_label: Label = null
var squad_evo_btn: Button = null
var lang_roots: Array = []

func setup(main_ref) -> void:
	main = main_ref
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_menu_bg()
	_build_vignette()
	_build_hud()
	_build_menu()
	_build_overlays()
	_build_fade()
	lang_roots = [hud_root, menu_root, pause_root, result_root, defeat_root, rankup_root, quest_root, ending_root, lvl_root]
	if Lang.is_ar():
		var th: Theme = Lang.ar_theme()
		for r in lang_roots:
			if r != null:
				(r as Control).theme = th
	show_menu()

func _build_fade() -> void:
	var fl: CanvasLayer = CanvasLayer.new()
	fl.layer = 30
	add_child(fl)
	fade_rect = ColorRect.new()
	fade_rect.position = Vector2.ZERO
	fade_rect.size = Vector2(1280, 720)
	fade_rect.color = Color(0.01, 0.015, 0.03, 0.0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fl.add_child(fade_rect)

func fade_in() -> void:
	if fade_rect == null or not is_instance_valid(fade_rect):
		return
	fade_rect.color.a = 0.92
	var tw: Tween = fade_rect.create_tween()
	tw.tween_property(fade_rect, "color:a", 0.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

func _anim_panel(p: Control) -> void:
	if p == null or not is_instance_valid(p):
		return
	if p.has_meta("anim_tw"):
		var old_tw: Variant = p.get_meta("anim_tw")
		if old_tw != null and old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
	var target: Vector2 = p.get_meta("base_pos", p.position)
	p.set_meta("base_pos", target)
	p.position = target + Vector2(28, 0)
	p.modulate.a = 0.0
	var tw: Tween = p.create_tween()
	tw.set_parallel(true)
	tw.tween_property(p, "position", target, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(p, "modulate:a", 1.0, 0.18)
	p.set_meta("anim_tw", tw)

func show_levelup(level: int) -> void:
	if lvl_root == null or lvl_panel == null:
		return
	if lvl_label != null:
		lvl_label.text = Lang.t("LEVEL %d" % level)
	if lvl_tw != null and lvl_tw.is_valid():
		lvl_tw.kill()
	lvl_root.visible = true
	lvl_root.modulate.a = 0.0
	lvl_panel.position = Vector2(-8, 122)
	lvl_tw = lvl_root.create_tween()
	lvl_tw.set_parallel(true)
	lvl_tw.tween_property(lvl_root, "modulate:a", 1.0, 0.18)
	lvl_tw.tween_property(lvl_panel, "position", Vector2(24, 122), 0.26).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	lvl_tw.chain().tween_interval(1.3)
	lvl_tw.chain().tween_property(lvl_root, "modulate:a", 0.0, 0.4)
	lvl_tw.chain().tween_callback(Callable(self, "_hide_levelup"))

func _hide_levelup() -> void:
	if lvl_root != null:
		lvl_root.visible = false

func _build_menu_bg() -> void:
	bg_layer = CanvasLayer.new()
	bg_layer.layer = 2
	add_child(bg_layer)
	var rect: ColorRect = ColorRect.new()
	rect.position = Vector2.ZERO
	rect.size = Vector2(1280, 720)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: Shader = Shader.new()
	sh.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec2 uv = UV - vec2(0.5);\n\tfloat d = length(uv * vec2(1.0, 1.18));\n\tfloat edge = smoothstep(0.20, 0.80, d);\n\tfloat a = mix(0.16, 0.78, edge);\n\tCOLOR = vec4(0.01, 0.02, 0.05, a);\n}\n"
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	rect.material = m
	bg_layer.add_child(rect)
	bg_layer.visible = true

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

func _add_brackets(p: Control, sz: Vector2, col: Color) -> void:
	var L: float = 18.0
	var t: float = 3.0
	var corners: Array = [[0.0, 0.0, 1.0, 1.0], [sz.x, 0.0, -1.0, 1.0], [0.0, sz.y, 1.0, -1.0], [sz.x, sz.y, -1.0, -1.0]]
	for corner in corners:
		var cx: float = float(corner[0])
		var cy: float = float(corner[1])
		var dx: float = float(corner[2])
		var dy: float = float(corner[3])
		var h: ColorRect = ColorRect.new()
		h.color = col
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.position = Vector2(cx if dx > 0.0 else cx - L, cy if dy > 0.0 else cy - t)
		h.size = Vector2(L, t)
		p.add_child(h)
		var v: ColorRect = ColorRect.new()
		v.color = col
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.position = Vector2(cx if dx > 0.0 else cx - t, cy if dy > 0.0 else cy - L)
		v.size = Vector2(t, L)
		p.add_child(v)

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
	l.set_meta("en", txt)
	l.set_meta("al", align)
	l.text = Lang.t(txt)
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if Lang.is_ar() and align == HORIZONTAL_ALIGNMENT_LEFT:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	elif Lang.is_ar() and align == HORIZONTAL_ALIGNMENT_RIGHT:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	else:
		l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Lang.is_ar():
		l.text_direction = Control.TEXT_DIRECTION_RTL
	parent.add_child(l)
	return l

func _style_btn(b: Button, bg: Color, border: Color, bw: int = 2) -> void:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(border.r, border.g, border.b, 0.14 * border.a)
	sb.shadow_size = 6 if border.a > 0.01 else 0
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

func _play_click() -> void:
	if main != null and main.audio != null:
		main.audio.play("click", 1.0, 0.45)

func _mk_button(parent: Control, txt: String, pos: Vector2, sz: Vector2, fs: int, cb: Callable, col: Color = Color(0.07, 0.16, 0.26, 0.95), ghost: bool = false) -> Button:
	var b: Button = Button.new()
	b.set_meta("en", txt)
	b.text = Lang.t(txt)
	if Lang.is_ar():
		b.text_direction = Control.TEXT_DIRECTION_RTL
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
	b.pressed.connect(Callable(self, "_play_click"))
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

func _mk_slider(parent: Control, pos: Vector2, sz: Vector2, key: String) -> HSlider:
	var s: HSlider = HSlider.new()
	s.position = pos
	s.size = sz
	s.min_value = 0.0
	s.max_value = 100.0
	s.step = 5.0
	s.value = 80.0
	s.focus_mode = Control.FOCUS_NONE
	parent.add_child(s)
	s.value_changed.connect(Callable(self, "_on_vol").bind(key))
	return s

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
	boss_bar.set("segments", 4)
	boss_bar.visible = false
	boss_label = _mk_label(hud_root, "", Vector2(340, 84), Vector2(600, 26), 18, Color(1, 0.8, 0.7), HORIZONTAL_ALIGNMENT_CENTER)
	boss_label.visible = false
	wave_label = _mk_label(hud_root, "", Vector2(240, 200), Vector2(800, 90), 54, Color(0.6, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	wave_label.modulate.a = 0.0
	toast_label = _mk_label(hud_root, "", Vector2(300, 650), Vector2(680, 34), 20, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER)
	toast_label.modulate.a = 0.0
	tut_label = _mk_label(hud_root, "", Vector2(340, 108), Vector2(600, 36), 19, Color(1.0, 0.86, 0.45), HORIZONTAL_ALIGNMENT_CENTER)
	tut_label.visible = false

func _build_menu() -> void:
	menu_root = _mk_root(self)
	# title window: dark glossy panel, corner brackets, cyan glow title
	var tp: Panel = _mk_panel(menu_root, Vector2(340, 10), Vector2(600, 136), 0.66)
	tp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_brackets(tp, Vector2(600, 136), Color(CYAN.r, CYAN.g, CYAN.b, 0.9))
	var title_lbl: Label = _mk_label(menu_root, "GATES", Vector2(340, 6), Vector2(600, 102), 92, Color(0.62, 0.93, 1.0))
	title_lbl.add_theme_color_override("font_shadow_color", Color(0.12, 0.55, 0.9, 0.55))
	title_lbl.add_theme_constant_override("shadow_offset_x", 0)
	title_lbl.add_theme_constant_override("shadow_offset_y", 5)
	title_lbl.add_theme_constant_override("shadow_outline_size", 12)
	title_btn = _mk_button(menu_root, "", Vector2(340, 10), Vector2(600, 136), 10, Callable(self, "_on_title"), Color(0, 0, 0), true)
	title_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.45))
	var tl: ColorRect = ColorRect.new()
	tl.position = Vector2(360, 129)
	tl.size = Vector2(150, 2)
	tl.color = Color(CYAN.r, CYAN.g, CYAN.b, 0.5)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(tl)
	var tr: ColorRect = ColorRect.new()
	tr.position = Vector2(770, 129)
	tr.size = Vector2(150, 2)
	tr.color = Color(CYAN.r, CYAN.g, CYAN.b, 0.5)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(tr)
	_mk_label(menu_root, "SHADOW MONARCH SYSTEM", Vector2(340, 104), Vector2(600, 24), 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	rank_btn = _mk_button(menu_root, "RANK E", Vector2(1010, 20), Vector2(230, 56), 28, Callable(self, "_on_rank"))
	rank_btn.add_theme_color_override("font_color", GOLD)
	rank_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.95, 0.7))
	_style_btn(rank_btn, Color(0.07, 0.055, 0.02, 0.9), Color(1.0, 0.84, 0.45, 0.85), 2)
	level_menu_label = _mk_label(menu_root, "LV 1", Vector2(1010, 78), Vector2(230, 24), 17, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)

	var gate_names: Array = ["E  GOBLIN", "D  ICE", "C  FIRE", "B  SHADOW", "A  STORM", "S  ECLIPSE", "S+ TRIAL"]
	var gn: int = main.GATES.size() if main != null else 4
	for i in range(gn):
		var nm: String = str(gate_names[i]) if i < gate_names.size() else "GATE %d" % (i + 1)
		var gb: Button = _mk_button(menu_root, nm, Vector2(60.0 + float(i) * 133.0, 250), Vector2(126, 72), 15, Callable(self, "_on_gate_select").bind(i))
		gate_btns.append(gb)
	gate_info_label = _mk_label(menu_root, "", Vector2(60, 326), Vector2(900, 22), 15, Color(0.75, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	enter_btn = _mk_button(menu_root, "ENTER GATE", Vector2(490, 356), Vector2(300, 84), 30, Callable(self, "_on_enter"), Color(0.05, 0.22, 0.34, 0.96))
	enter_btn.add_theme_color_override("font_color", Color(0.78, 0.97, 1.0))
	enter_btn.add_theme_color_override("font_pressed_color", GOLD)
	diff_btn = _mk_button(menu_root, "DIFFICULTY: NORMAL", Vector2(120, 378), Vector2(350, 54), 17, Callable(self, "_on_difficulty"))
	endless_btn = _mk_button(menu_root, "ENDLESS: OFF", Vector2(802, 378), Vector2(188, 54), 15, Callable(self, "_on_endless"))
	rush_btn = _mk_button(menu_root, "BOSS RUSH: OFF", Vector2(802, 438), Vector2(188, 48), 14, Callable(self, "_on_rush"))
	ng_btn = _mk_button(menu_root, "NEW GAME+: LOCKED", Vector2(802, 492), Vector2(188, 44), 14, Callable(self, "_on_ng_plus"))

	var side: Array = [["CHARACTER", "character", 250], ["GEAR", "gear", 306], ["SQUAD", "shadows", 362], ["SKILLS", "skills", 418], ["ACHIEVEMENTS", "achievements", 474], ["SETTINGS", "settings", 530]]
	for sd in side:
		_mk_button(menu_root, str(sd[0]), Vector2(1000, int(sd[2])), Vector2(240, 48), 17, Callable(self, "_open_panel").bind(str(sd[1])))

	var dp: Panel = _mk_panel(menu_root, Vector2(36, 452), Vector2(470, 236), 0.86)
	_mk_label(dp, "DAILY QUESTS", Vector2(18, 8), Vector2(330, 26), 18, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(dp, "BOARD >", Vector2(366, 8), Vector2(92, 26), 12, Callable(self, "_open_panel").bind("quests"), Color(0.06, 0.14, 0.22, 0.95))
	daily_line = _mk_label(dp, "", Vector2(18, 34), Vector2(434, 112), 15, Color(0.9, 0.98, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	daily_line.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	daily_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_line = _mk_label(dp, "", Vector2(18, 148), Vector2(434, 42), 13, Color(0.75, 0.85, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
	hint_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_line.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	streak_line = _mk_label(dp, "", Vector2(18, 196), Vector2(270, 26), 14, Color(0.7, 0.95, 0.8), HORIZONTAL_ALIGNMENT_LEFT)
	claim_btn = _mk_button(dp, "CLAIM REWARD", Vector2(296, 190), Vector2(158, 38), 15, Callable(self, "_on_claim"), Color(0.2, 0.16, 0.05, 0.96))
	claim_btn.add_theme_color_override("font_color", GOLD)
	claim_btn.visible = false
	ch_daily_btn = _mk_button(menu_root, "DAILY CHALLENGE", Vector2(520, 452), Vector2(250, 40), 15, Callable(self, "_on_challenge").bind("daily"), Color(0.05, 0.2, 0.26, 0.96))
	ch_weekly_btn = _mk_button(menu_root, "WEEKLY CHALLENGE", Vector2(520, 494), Vector2(250, 40), 15, Callable(self, "_on_challenge").bind("weekly"), Color(0.16, 0.08, 0.24, 0.96))
	ch_blitz_btn = _mk_button(menu_root, "BLITZ CHALLENGE", Vector2(520, 536), Vector2(122, 38), 11, Callable(self, "_on_challenge").bind("blitz"), Color(0.05, 0.2, 0.26, 0.96))
	ch_nohit_btn = _mk_button(menu_root, "NO-HIT CHALLENGE", Vector2(648, 536), Vector2(122, 38), 11, Callable(self, "_on_challenge").bind("nohit"), Color(0.16, 0.08, 0.24, 0.96))
	ch_label = _mk_label(menu_root, "", Vector2(520, 578), Vector2(250, 108), 11, Color(0.75, 0.88, 1.0))
	ch_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	ch_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_mk_button(menu_root, "", Vector2(520, 150), Vector2(240, 92), 10, Callable(self, "_on_portal"), Color(0, 0, 0), true)
	_mk_button(menu_root, "CODEX", Vector2(1000, 194), Vector2(116, 48), 16, Callable(self, "_open_codex"))
	_mk_button(menu_root, "OPTIONS", Vector2(1124, 194), Vector2(116, 48), 16, Callable(self, "_open_panel").bind("options"))
	_mk_button(menu_root, "CREDITS", Vector2(1000, 600), Vector2(240, 40), 16, Callable(self, "_open_credits"))
	egg_btn = _mk_button(menu_root, "EGGS 0/347", Vector2(1000, 646), Vector2(240, 40), 16, Callable(self, "_open_eggs"))
	_mk_label(menu_root, "v2.5", Vector2(540, 692), Vector2(200, 20), 14, Color(0.5, 0.7, 0.8), HORIZONTAL_ALIGNMENT_CENTER)

	# --- panels ---
	var p_char: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_char.visible = false
	panels["character"] = p_char
	_mk_label(p_char, "HUNTER", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_char, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	stat_pts_label = _mk_label(p_char, "", Vector2(520, 18), Vector2(380, 30), 20, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	stat_label = _mk_label(p_char, "", Vector2(32, 70), Vector2(480, 320), 19, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	stat_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	gear_label = _mk_label(p_char, "", Vector2(32, 396), Vector2(916, 150), 16, Color(0.8, 0.9, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	gear_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	gear_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var stat_names: Array = ["str", "agi", "vit", "int"]
	var stat_caps: Array = ["+ STR", "+ AGI", "+ VIT", "+ INT"]
	for i in range(4):
		var sb: Button = _mk_button(p_char, str(stat_caps[i]), Vector2(590, 90 + i * 62), Vector2(200, 48), 20, Callable(self, "_on_add_stat").bind(str(stat_names[i])))
		stat_btns[str(stat_names[i])] = sb

	var p_gear: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_gear.visible = false
	panels["gear"] = p_gear
	_mk_label(p_gear, "GEAR", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_gear, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	gear_sum_label = _mk_label(p_gear, "", Vector2(32, 68), Vector2(520, 170), 17, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	gear_sum_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_mk_label(p_gear, "SPARE GEAR", Vector2(32, 246), Vector2(400, 26), 18, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	inv_label = _mk_label(p_gear, "", Vector2(32, 282), Vector2(916, 300), 15, Color(0.86, 0.94, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	inv_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	inv_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(p_gear, "SELECT NEXT", Vector2(690, 70), Vector2(250, 48), 17, Callable(self, "_on_gear_next"))
	_mk_button(p_gear, "EQUIP SELECTED", Vector2(690, 128), Vector2(250, 48), 17, Callable(self, "_on_gear_equip"))
	_mk_button(p_gear, "SELL SELECTED", Vector2(690, 186), Vector2(250, 48), 17, Callable(self, "_on_gear_sell"))
	gear_forge_btn = _mk_button(p_gear, "FORGE SELECTED", Vector2(690, 244), Vector2(250, 48), 17, Callable(self, "_on_gear_forge"), Color(0.18, 0.13, 0.04, 0.95))
	gear_forge_btn.add_theme_color_override("font_color", GOLD)
	_mk_button(p_gear, "SELL COMMONS", Vector2(690, 588), Vector2(250, 44), 16, Callable(self, "_on_gear_sell_commons"))
	var g_slots: Array = ["weapon", "armor", "accessory"]
	var g_tags: Array = ["WEAPON", "ARMOR", "ACC"]
	for gi in range(3):
		gear_icons.append(_mk_icon(p_gear, Vector2(566, 70 + gi * 44), 40, str(g_slots[gi]), Color(0.3, 0.36, 0.42)))
		_mk_label(p_gear, str(g_tags[gi]), Vector2(612, 70 + gi * 44), Vector2(70, 40), 12, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_gear, "SELECTED", Vector2(560, 222), Vector2(100, 22), 12, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	gear_sel_icon = _mk_icon(p_gear, Vector2(640, 236), 44, "weapon", Color(0.3, 0.36, 0.42))

	var p_sh: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_sh.visible = false
	panels["shadows"] = p_sh
	_mk_label(p_sh, "SHADOW SQUAD", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_sh, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	shadows_label = _mk_label(p_sh, "", Vector2(32, 70), Vector2(620, 520), 17, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	shadows_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	shadows_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(p_sh, "SELECT NEXT", Vector2(670, 74), Vector2(270, 48), 17, Callable(self, "_on_squad_next"))
	_mk_button(p_sh, "UPGRADE SELECTED", Vector2(670, 130), Vector2(270, 48), 17, Callable(self, "_on_squad_upgrade"))
	_mk_button(p_sh, "ACTIVE / REST", Vector2(670, 186), Vector2(270, 48), 17, Callable(self, "_on_squad_toggle"))
	_mk_button(p_sh, "UPGRADE SQUAD", Vector2(670, 242), Vector2(270, 48), 17, Callable(self, "_on_squad_up"))
	squad_evo_btn = _mk_button(p_sh, "EVOLVE SELECTED", Vector2(670, 298), Vector2(270, 48), 17, Callable(self, "_on_squad_evolve"), Color(0.18, 0.13, 0.04, 0.95))
	squad_evo_btn.add_theme_color_override("font_color", GOLD)
	var sh_help: Label = _mk_label(p_sh, "@squad", Vector2(664, 356), Vector2(284, 180), 14, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	sh_help.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	sh_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var p_sk: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_sk.visible = false
	panels["skills"] = p_sk
	_mk_label(p_sk, "SKILLS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_sk, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	_mk_label(p_sk, "[ SYSTEM ]  Skill ledger - upgrade with gold", Vector2(32, 52), Vector2(600, 20), 13, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	if main != null:
		for i in range(main.SKILL_IDS.size()):
			var sid: String = str(main.SKILL_IDS[i])
			var row: Panel = _mk_panel(p_sk, Vector2(26, 76 + i * 79), Vector2(928, 74), 0.72, Color(0.3, 0.8, 1.0, 0.35))
			skill_row_name[sid] = _mk_label(row, "", Vector2(18, 4), Vector2(280, 26), 19, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
			skill_row_lv[sid] = _mk_label(row, "", Vector2(304, 4), Vector2(160, 26), 15, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
			skill_row_cd[sid] = _mk_label(row, "", Vector2(468, 4), Vector2(120, 26), 14, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
			skill_row_bar[sid] = _mk_bar(row, Vector2(304, 38), Vector2(260, 12), Color(0.25, 0.85, 1.0))
			skill_row_desc[sid] = _mk_label(row, "", Vector2(18, 26), Vector2(680, 46), 12, Color(0.78, 0.9, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
			(skill_row_desc[sid] as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			(skill_row_desc[sid] as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
			var ub: Button = _mk_button(row, "UPGRADE", Vector2(746, 9), Vector2(166, 54), 15, Callable(self, "_on_skill_up").bind(sid))
			skill_btns[sid] = ub

	var p_ac: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_ac.visible = false
	panels["achievements"] = p_ac
	_mk_label(p_ac, "ACHIEVEMENTS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_ac, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	ach_header = _mk_label(p_ac, "", Vector2(360, 20), Vector2(540, 32), 18, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var asc: ScrollContainer = ScrollContainer.new()
	asc.position = Vector2(30, 62)
	asc.size = Vector2(920, 558)
	p_ac.add_child(asc)
	var avb: VBoxContainer = VBoxContainer.new()
	avb.custom_minimum_size = Vector2(900, 0)
	avb.add_theme_constant_override("separation", 4)
	asc.add_child(avb)
	if main != null:
		for ai in range(main.ACHIEVEMENTS.size()):
			var al: Label = _mk_label(avb, "", Vector2.ZERO, Vector2(880, 32), 15, Color(0.86, 0.94, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
			al.custom_minimum_size = Vector2(880, 32)
			al.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ach_rows.append(al)

	var p_qu: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_qu.visible = false
	panels["quests"] = p_qu
	_mk_label(p_qu, "DAILY QUESTS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_qu, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	_mk_label(p_qu, "[ SYSTEM ]  Three objectives each day - clear them for the daily reward", Vector2(32, 54), Vector2(900, 22), 13, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	for qi in range(3):
		var qr: Panel = _mk_panel(p_qu, Vector2(32, 88 + qi * 116), Vector2(916, 100), 0.74, Color(0.3, 0.8, 1.0, 0.4))
		var qn: Label = _mk_label(qr, "", Vector2(20, 8), Vector2(560, 30), 19, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
		var qbar = _mk_bar(qr, Vector2(20, 46), Vector2(600, 28), Color(0.25, 0.85, 1.0))
		var qp: Label = _mk_label(qr, "", Vector2(640, 42), Vector2(250, 34), 17, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		quest_rows.append({"name": qn, "bar": qbar, "prog": qp})
	quest_info_label = _mk_label(p_qu, "", Vector2(32, 444), Vector2(916, 96), 16, Color(0.82, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	quest_info_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	quest_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_claim_btn = _mk_button(p_qu, "CLAIM REWARD", Vector2(340, 552), Vector2(300, 58), 20, Callable(self, "_on_claim"), Color(0.2, 0.16, 0.05, 0.96))
	quest_claim_btn.add_theme_color_override("font_color", GOLD)

	var p_st: Panel = _mk_panel(menu_root, Vector2(150, 50), Vector2(980, 620), 0.98)
	p_st.visible = false
	panels["settings"] = p_st
	_mk_label(p_st, "SETTINGS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_st, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	settings_views.append(_build_settings_view(p_st, 84, true))

	var p_eg: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_eg.visible = false
	panels["egglog"] = p_eg
	eggs_count_label = _mk_label(p_eg, "EGG LOG 0/347", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_eg, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_open_panel").bind("settings"))
	var sc: ScrollContainer = ScrollContainer.new()
	sc.position = Vector2(30, 66)
	sc.size = Vector2(920, 550)
	p_eg.add_child(sc)
	eggs_label = _mk_label(sc, "", Vector2(0, 0), Vector2(880, 400), 15, Color(0.85, 0.94, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	eggs_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	var p_cx: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_cx.visible = false
	panels["codex"] = p_cx
	_mk_label(p_cx, "CODEX", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_cx, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	_mk_label(p_cx, "STORY", Vector2(32, 56), Vector2(460, 24), 18, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	codex_story = _mk_label(p_cx, "", Vector2(32, 84), Vector2(560, 540), 13, Color(0.86, 0.95, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	codex_story.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	codex_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_label(p_cx, "PROFILE", Vector2(624, 56), Vector2(330, 24), 18, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	codex_stats = _mk_label(p_cx, "", Vector2(624, 84), Vector2(330, 540), 15, Color(0.86, 0.95, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	codex_stats.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	codex_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var p_op: Panel = _mk_panel(menu_root, Vector2(150, 40), Vector2(980, 640), 0.98)
	p_op.visible = false
	panels["options"] = p_op
	_mk_label(p_op, "OPTIONS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_op, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	_mk_label(p_op, "FEEL & PERFORMANCE", Vector2(32, 64), Vector2(600, 26), 20, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	opt_btns["shake"] = _mk_button(p_op, "SCREEN SHAKE: ON", Vector2(32, 100), Vector2(280, 52), 17, Callable(self, "_on_toggle").bind("shake"))
	opt_btns["dmg_numbers"] = _mk_button(p_op, "DAMAGE NUMBERS: ON", Vector2(324, 100), Vector2(310, 52), 17, Callable(self, "_on_toggle").bind("dmg_numbers"))
	opt_btns["auto_quality"] = _mk_button(p_op, "AUTO QUALITY: ON", Vector2(646, 100), Vector2(300, 52), 17, Callable(self, "_on_toggle").bind("auto_quality"))
	opt_btns["haptics"] = _mk_button(p_op, "VIBRATION: ON", Vector2(32, 164), Vector2(280, 52), 17, Callable(self, "_on_toggle").bind("haptics"))
	opt_btns["fps_cap"] = _mk_button(p_op, "FPS CAP: 60", Vector2(324, 164), Vector2(310, 52), 17, Callable(self, "_on_toggle").bind("fps_cap"))
	_mk_label(p_op, "Auto quality drops to LOW when the frame rate stays under 23 FPS.", Vector2(32, 228), Vector2(900, 24), 13, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_op, "CONTROLS", Vector2(32, 276), Vector2(600, 26), 20, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	var ctl_txt: String = "@ctl"
	var ctl_lbl: Label = _mk_label(p_op, ctl_txt, Vector2(32, 306), Vector2(900, 150), 16, Color(0.86, 0.95, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	ctl_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	ctl_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var p_cr: Panel = _mk_panel(menu_root, Vector2(150, 60), Vector2(980, 600), 0.98)
	p_cr.visible = false
	panels["credits"] = p_cr
	_mk_label(p_cr, "CREDITS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_cr, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_panels"))
	var crt: Label = _mk_label(p_cr, "@credits", Vector2(50, 84), Vector2(880, 460), 19, Color(0.88, 0.95, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	crt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	crt.vertical_alignment = VERTICAL_ALIGNMENT_TOP

func _build_settings_view(p_parent: Control, top: float, extras: bool) -> Dictionary:
	var w: Dictionary = {}
	var qbtns: Dictionary = {}
	_mk_label(p_parent, "GRAPHICS & CONTROLS", Vector2(40, top), Vector2(560, 32), 23, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "QUALITY PRESET", Vector2(40, top + 46), Vector2(250, 46), 17, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	var qs: Array = ["LOW", "MEDIUM", "HIGH"]
	for i in range(3):
		var qbtn: Button = _mk_button(p_parent, str(qs[i]), Vector2(300 + i * 186, top + 42), Vector2(170, 50), 17, Callable(self, "_on_quality").bind(str(qs[i])))
		qbtns[str(qs[i])] = qbtn
	w["quality"] = qbtns
	_mk_label(p_parent, "LOW: glow, shadows and particles off, 65% resolution, least uniforms.", Vector2(300, top + 94), Vector2(600, 22), 13, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "EFFECTS", Vector2(40, top + 128), Vector2(250, 44), 17, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	w["glow"] = _mk_button(p_parent, "GLOW: ON", Vector2(300, top + 124), Vector2(170, 44), 16, Callable(self, "_on_toggle").bind("glow"))
	w["shadows"] = _mk_button(p_parent, "SHADOWS: ON", Vector2(486, top + 124), Vector2(170, 44), 16, Callable(self, "_on_toggle").bind("shadows"))
	w["particles"] = _mk_button(p_parent, "PARTICLES: ON", Vector2(672, top + 124), Vector2(170, 44), 16, Callable(self, "_on_toggle").bind("particles"))
	_mk_label(p_parent, "RESOLUTION", Vector2(40, top + 184), Vector2(250, 44), 17, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_parent, "-", Vector2(300, top + 180), Vector2(64, 44), 22, Callable(self, "_on_res").bind(-1))
	w["res_label"] = _mk_label(p_parent, "85%", Vector2(372, top + 180), Vector2(120, 44), 19, Color(0.92, 0.98, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(p_parent, "+", Vector2(500, top + 180), Vector2(64, 44), 22, Callable(self, "_on_res").bind(1))
	if extras:
		_mk_button(p_parent, "EGG LOG", Vector2(700, top + 152), Vector2(240, 46), 16, Callable(self, "_open_panel").bind("egglog"))
		reset_btn = _mk_button(p_parent, "RESET SAVE", Vector2(700, top + 206), Vector2(240, 46), 16, Callable(self, "_on_reset"))
		backup_btn = _mk_button(p_parent, "BACKUP SAVE", Vector2(700, top + 304), Vector2(240, 46), 16, Callable(self, "_on_backup"))
		restore_btn = _mk_button(p_parent, "RESTORE BACKUP", Vector2(700, top + 358), Vector2(240, 46), 16, Callable(self, "_on_restore"))
	w["lang_btn"] = _mk_button(p_parent, "LANGUAGE: ENGLISH", Vector2(700, top + 254), Vector2(240, 46), 16, Callable(self, "_on_lang"))
	_mk_label(p_parent, "CAMERA", Vector2(40, top + 240), Vector2(250, 44), 17, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	w["cam_btn"] = _mk_button(p_parent, "THIRD PERSON", Vector2(300, top + 236), Vector2(264, 44), 17, Callable(self, "_on_toggle").bind("camera"))
	w["fp_btn"] = _mk_button(p_parent, "FP VIEW: BLADE", Vector2(574, top + 236), Vector2(230, 44), 16, Callable(self, "_on_toggle").bind("fp_view"))
	_mk_label(p_parent, "FIELD OF VIEW", Vector2(40, top + 296), Vector2(250, 44), 17, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_parent, "-", Vector2(300, top + 292), Vector2(64, 44), 22, Callable(self, "_on_fov").bind(-1))
	w["fov_label"] = _mk_label(p_parent, "62", Vector2(372, top + 292), Vector2(120, 44), 19, Color(0.92, 0.98, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(p_parent, "+", Vector2(500, top + 292), Vector2(64, 44), 22, Callable(self, "_on_fov").bind(1))
	_mk_label(p_parent, "AUDIO", Vector2(40, top + 352), Vector2(300, 32), 23, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "SFX VOLUME", Vector2(40, top + 396), Vector2(250, 40), 17, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	w["sfx_slider"] = _mk_slider(p_parent, Vector2(300, top + 398), Vector2(300, 36), "sfx")
	w["sfx_val"] = _mk_label(p_parent, "80", Vector2(612, top + 396), Vector2(80, 40), 18, Color(0.92, 0.98, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "MUSIC VOLUME", Vector2(40, top + 446), Vector2(250, 40), 17, Color(0.78, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	w["music_slider"] = _mk_slider(p_parent, Vector2(300, top + 448), Vector2(300, 36), "music")
	w["music_val"] = _mk_label(p_parent, "45", Vector2(612, top + 446), Vector2(80, 40), 18, Color(0.92, 0.98, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	w["info"] = _mk_label(p_parent, "GATES v2.5   Changes save to your phone the moment you tap them.", Vector2(40, top + 496), Vector2(880, 28), 14, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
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
	pause_settings_panel = _mk_panel(pause_root, Vector2(150, 50), Vector2(980, 620), 0.98)
	pause_settings_panel.visible = false
	_mk_label(pause_settings_panel, "SETTINGS", Vector2(30, 12), Vector2(500, 44), 30, Color(0.62, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(pause_settings_panel, "X", Vector2(918, 12), Vector2(44, 42), 20, Callable(self, "_close_pause_settings"))
	settings_views.append(_build_settings_view(pause_settings_panel, 84, false))

	# rank up: a System window that rises over the hub
	rankup_root = _mk_root(self)
	rankup_root.visible = false
	rankup_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var rdim: ColorRect = ColorRect.new()
	rdim.position = Vector2.ZERO
	rdim.size = Vector2(1280, 720)
	rdim.color = Color(0.01, 0.02, 0.04, 0.72)
	rdim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rankup_root.add_child(rdim)
	rankup_panel = _mk_panel(rankup_root, Vector2(340, 140), Vector2(600, 440), 0.97, Color(0.4, 0.85, 1.0, 0.95))
	rankup_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_brackets(rankup_panel, Vector2(600, 440), Color(0.55, 0.9, 1.0, 0.95))
	_mk_label(rankup_root, "[ SYSTEM ]", Vector2(340, 156), Vector2(600, 30), 20, Color(0.55, 0.85, 1.0, 0.9))
	_mk_label(rankup_root, "R A N K   U P", Vector2(340, 190), Vector2(600, 54), 42, GOLD)
	rankup_letter_label = _mk_label(rankup_root, "D", Vector2(340, 238), Vector2(600, 190), 150, Color(0.72, 0.96, 1.0))
	rankup_letter_label.add_theme_color_override("font_shadow_color", Color(0.12, 0.5, 0.85, 0.5))
	rankup_letter_label.add_theme_constant_override("shadow_offset_x", 0)
	rankup_letter_label.add_theme_constant_override("shadow_offset_y", 5)
	rankup_letter_label.add_theme_constant_override("shadow_outline_size", 12)
	rankup_sub_label = _mk_label(rankup_root, "E  ->  D", Vector2(340, 438), Vector2(600, 40), 24, Color(0.88, 0.96, 1.0))
	_mk_label(rankup_root, "REWARD: +1 STAT POINT", Vector2(340, 480), Vector2(600, 30), 18, GOLD)
	_mk_label(rankup_root, "tap to continue", Vector2(340, 524), Vector2(600, 24), 14, TEXT_DIM)
	rankup_root.gui_input.connect(Callable(self, "_rankup_input"))

	# daily quest reward window
	quest_root = _mk_root(self)
	quest_root.visible = false
	quest_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var qdim: ColorRect = ColorRect.new()
	qdim.position = Vector2.ZERO
	qdim.size = Vector2(1280, 720)
	qdim.color = Color(0.01, 0.02, 0.04, 0.72)
	qdim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quest_root.add_child(qdim)
	var qp: Panel = _mk_panel(quest_root, Vector2(340, 120), Vector2(600, 480), 0.97, Color(0.4, 0.85, 1.0, 0.95))
	qp.mouse_filter = Control.MOUSE_FILTER_STOP
	_add_brackets(qp, Vector2(600, 480), Color(0.55, 0.9, 1.0, 0.95))
	_mk_label(quest_root, "[ SYSTEM ]", Vector2(340, 136), Vector2(600, 30), 20, Color(0.55, 0.85, 1.0, 0.9))
	_mk_label(quest_root, "DAILY QUEST COMPLETE", Vector2(340, 168), Vector2(600, 44), 32, GOLD)
	quest_body = _mk_label(quest_root, "", Vector2(390, 222), Vector2(500, 260), 18, Color(0.9, 0.98, 1.0))
	quest_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	quest_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(quest_root, "CLAIM", Vector2(490, 506), Vector2(300, 64), 24, Callable(self, "_on_quest_claim"), Color(0.05, 0.22, 0.34, 0.96))

	# level up window (non-blocking system toast on the HUD)
	lvl_root = _mk_root(self)
	lvl_root.visible = false
	lvl_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lvl_panel = _mk_panel(lvl_root, Vector2(24, 122), Vector2(360, 96), 0.9, Color(0.4, 0.85, 1.0, 0.9))
	(lvl_panel as Panel).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_brackets(lvl_panel, Vector2(360, 96), Color(0.55, 0.9, 1.0, 0.95))
	_mk_label(lvl_root, "[ SYSTEM ]  LEVEL UP", Vector2(44, 132), Vector2(330, 22), 14, Color(0.55, 0.88, 1.0, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
	lvl_label = _mk_label(lvl_root, "LEVEL 2", Vector2(44, 153), Vector2(330, 38), 29, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	lvl_sub_label = _mk_label(lvl_root, "+1 stat point  -  full restore", Vector2(44, 191), Vector2(330, 20), 13, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)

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

	# ending: final chapter, epilogue and credits
	ending_root = _mk_root(self)
	ending_root.visible = false
	ending_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var edim: ColorRect = ColorRect.new()
	edim.position = Vector2.ZERO
	edim.size = Vector2(1280, 720)
	edim.color = Color(0.005, 0.01, 0.03, 0.9)
	edim.mouse_filter = Control.MOUSE_FILTER_STOP
	ending_root.add_child(edim)
	var ep: Panel = _mk_panel(ending_root, Vector2(120, 30), Vector2(1040, 660), 0.97, Color(0.5, 0.85, 1.0, 0.95))
	_add_brackets(ep, Vector2(1040, 660), Color(0.62, 0.92, 1.0, 0.95))
	_mk_label(ending_root, "[ SYSTEM ]", Vector2(120, 42), Vector2(1040, 26), 17, Color(0.55, 0.85, 1.0, 0.9))
	_mk_label(ending_root, "THE SYSTEM ACKNOWLEDGES ITS MONARCH", Vector2(120, 70), Vector2(1040, 44), 30, GOLD)
	_mk_label(ending_root, "FINAL CHAPTER  -  ECLIPSE THRONE CLEARED", Vector2(120, 112), Vector2(1040, 24), 15, Color(0.7, 0.9, 1.0))
	var ebody_txt: String = "@ending"
	var ebody: Label = _mk_label(ending_root, ebody_txt, Vector2(160, 146), Vector2(960, 440), 17, Color(0.9, 0.97, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	ebody.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	ebody.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(ending_root, "CONTINUE", Vector2(490, 606), Vector2(300, 58), 24, Callable(self, "_on_ending_continue"), Color(0.05, 0.22, 0.34, 0.96))

func show_ending() -> void:
	if ending_root == null:
		return
	ending_root.visible = true
	ending_root.modulate.a = 0.0
	var tw: Tween = ending_root.create_tween()
	tw.tween_property(ending_root, "modulate:a", 1.0, 0.35)
	if main != null and main.audio != null:
		main.audio.play("rankup", 1.0, 0.85)
	print("[GATES] ENDING")

func _on_ending_continue() -> void:
	if ending_root == null:
		return
	ending_root.visible = false
	if main != null:
		main._check_rank_up_and_show()

func show_menu() -> void:
	hud_root.visible = false
	vig_layer.visible = false
	bg_layer.visible = true
	menu_root.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false
	result_root.visible = false
	defeat_root.visible = false
	rankup_root.visible = false
	rankup_active = false
	quest_root.visible = false
	if ending_root != null:
		ending_root.visible = false
	if lvl_root != null:
		lvl_root.visible = false
	_close_panels()
	refresh_menu()
	refresh_settings()
	fade_in()

func show_hud() -> void:
	if tut_label != null:
		tut_label.visible = false
	menu_root.visible = false
	bg_layer.visible = false
	hud_root.visible = true
	vig_layer.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false
	result_root.visible = false
	defeat_root.visible = false
	rankup_root.visible = false
	rankup_active = false
	quest_root.visible = false
	joy_id = -1
	joy_knob = Vector2.ZERO
	vig_damage = 0.0
	if vig_mat != null:
		vig_mat.set_shader_parameter("damage", 0.0)
	if lvl_root != null:
		lvl_root.visible = false
	fade_in()

func _mk_icon(parent: Control, pos: Vector2, sz: float, slot: String = "weapon", col: Color = Color(0.3, 0.36, 0.42)) -> Control:
	var ic: Control = Control.new()
	ic.set_script(IconScript)
	ic.position = pos
	ic.size = Vector2(sz, sz)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(ic)
	ic.set("slot", slot)
	ic.set("col", col)
	return ic

func refresh_menu() -> void:
	if main == null:
		return
	var s: Dictionary = main.save
	rank_btn.text = Lang.t("RANK %s" % main.rank_letter())
	level_menu_label.text = Lang.t("LV %d  GOLD %d" % [int(s["level"]), int(s["gold"])])
	if diff_btn != null:
		diff_btn.text = Lang.t("DIFFICULTY: %s" % main.difficulty_name())
		var di: int = main.difficulty_index()
		var dc: Color = Color(0.86, 0.97, 1.0)
		if di == 1:
			dc = GOLD
		elif di >= 2:
			dc = Color(1.0, 0.55, 0.45)
		diff_btn.add_theme_color_override("font_color", dc)
		diff_btn.add_theme_color_override("font_pressed_color", dc)
	if endless_btn != null:
		var eon: bool = bool(s.get("endless", false))
		endless_btn.text = Lang.t("ENDLESS: %s" % ("ON" if eon else "OFF"))
		var ec: Color = GOLD if eon else Color(0.82, 0.94, 1.0)
		endless_btn.add_theme_color_override("font_color", ec)
		endless_btn.add_theme_color_override("font_pressed_color", ec)
	if rush_btn != null:
		var ron: bool = bool(s.get("boss_rush", false))
		rush_btn.text = Lang.t("BOSS RUSH: %s" % ("ON" if ron else "OFF"))
		var rc: Color = Color(1.0, 0.7, 0.45) if ron else Color(0.82, 0.94, 1.0)
		rush_btn.add_theme_color_override("font_color", rc)
		rush_btn.add_theme_color_override("font_pressed_color", rc)
	if ng_btn != null:
		if not main.ng_plus_unlocked():
			ng_btn.text = Lang.t("NEW GAME+: LOCKED")
			ng_btn.add_theme_color_override("font_color", Color(0.5, 0.58, 0.66))
			ng_btn.add_theme_color_override("font_pressed_color", Color(0.5, 0.58, 0.66))
		else:
			var ngn: int = main.ng_plus()
			ng_btn.text = Lang.t("NEW GAME+ %d" % ngn) if ngn > 0 else Lang.t("NEW GAME+: OFF")
			var nc: Color = Color(1.0, 0.55, 0.78) if ngn > 0 else Color(0.82, 0.94, 1.0)
			ng_btn.add_theme_color_override("font_color", nc)
			ng_btn.add_theme_color_override("font_pressed_color", nc)
	if ch_daily_btn != null:
		ch_daily_btn.text = Lang.t(main.challenge_btn_text("daily"))
	if ch_weekly_btn != null:
		ch_weekly_btn.text = Lang.t(main.challenge_btn_text("weekly"))
	if ch_blitz_btn != null:
		ch_blitz_btn.text = Lang.t(main.challenge_btn_text("blitz"))
	if ch_nohit_btn != null:
		ch_nohit_btn.text = Lang.t(main.challenge_btn_text("nohit"))
	if ch_label != null:
		ch_label.text = Lang.t(main.challenge_line("daily")) + "\n" + Lang.t(main.challenge_line("weekly"))
	for i in range(gate_btns.size()):
		var b: Button = gate_btns[i]
		if i >= main.GATES.size():
			b.visible = false
			continue
		b.visible = true
		var acc: Color = main.GATES[i]["accent"]
		var sel: bool = i == main.selected_gate
		var unlocked: bool = main.gate_unlocked(i)
		if i == 6:
			b.text = Lang.t("S+ TRIAL" if unlocked else "S+ LOCKED")
		if not unlocked:
			_style_btn(b, Color(0.04, 0.05, 0.07, 0.94), Color(0.35, 0.38, 0.42, 0.5), 2)
			b.add_theme_color_override("font_color", Color(0.45, 0.5, 0.55))
			b.add_theme_color_override("font_pressed_color", Color(0.45, 0.5, 0.55))
			continue
		var bg: Color = Color(acc.r * 0.24, acc.g * 0.24, acc.b * 0.24, 0.96) if sel else Color(0.035, 0.06, 0.1, 0.94)
		var bd: Color = Color(acc.r, acc.g, acc.b, 0.95) if sel else Color(acc.r, acc.g, acc.b, 0.42)
		_style_btn(b, bg, bd, 3 if sel else 2)
		b.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55) if sel else Color(acc.r * 0.65 + 0.35, acc.g * 0.65 + 0.35, acc.b * 0.65 + 0.35))
		b.add_theme_color_override("font_pressed_color", Color(1.0, 0.9, 0.55))
	var g: Dictionary = main.GATES[main.selected_gate]
	var clears: Array = s["clears"]
	var gtxt: String = Lang.t("%s  |  boss: %s  |  cleared %d times" % [str(g["name"]), str(g["boss"]), int(clears[main.selected_gate])])
	if int(s.get("endless_best", 0)) > 0:
		gtxt += Lang.t("  |  endless best F%d" % int(s.get("endless_best", 0)))
	if not main.gate_unlocked(main.selected_gate):
		gtxt = Lang.t("THE TRIAL OPENS AFTER THE ENDING - CLEAR THE S-RANK GATE")
	gate_info_label.text = gtxt
	daily_line.text = main.daily_quest_text()
	streak_line.text = Lang.t("STREAK: %d day(s)  |  LOGIN DAY %d" % [int(s["streak"]), int(s.get("login_streak", 0))])
	hint_line.text = Lang.t("Daily hint:") + " " + main.daily_hint()
	var found: int = main.egg_count()
	egg_btn.text = Lang.t("EGGS %d/%d" % [found, main.eggs_all.size()])
	if claim_btn != null:
		claim_btn.visible = main.quests_all_done() and not main.quests_claimed()
	refresh_settings()

func apply_language() -> void:
	if main == null:
		return
	var ar: bool = Lang.is_ar()
	var th: Theme = Lang.ar_theme() if ar else null
	for r in lang_roots:
		if r == null:
			continue
		_walk_lang(r, ar)
		(r as Control).theme = th
	refresh_menu()
	refresh_settings()
	refresh_panels()
	if main.tutorial_active:
		set_tutorial(main.tutorial_text(main.tutorial_step))

func _walk_lang(n: Node, ar: bool) -> void:
	if n is Control:
		var c: Control = n
		c.text_direction = Control.TEXT_DIRECTION_RTL if ar else Control.TEXT_DIRECTION_INHERITED
		if n is Label:
			var l: Label = n
			if l.has_meta("en"):
				var en: String = str(l.get_meta("en"))
				l.text = Lang.t(en) if ar else Lang.raw(en)
			if l.has_meta("al"):
				var al: int = int(l.get_meta("al"))
				if ar and al == HORIZONTAL_ALIGNMENT_LEFT:
					l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				elif ar and al == HORIZONTAL_ALIGNMENT_RIGHT:
					l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				else:
					l.horizontal_alignment = al
		elif n is Button:
			var b: Button = n
			if b.has_meta("en"):
				var en2: String = str(b.get_meta("en"))
				b.text = Lang.t(en2) if ar else Lang.raw(en2)
	for ch in n.get_children():
		_walk_lang(ch, ar)


func _fmt_toggle(b: Button, label: String, on: bool) -> void:
	b.text = Lang.t(label) + ": " + Lang.t("ON" if on else "OFF")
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
	settings_refreshing = true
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
		(wd["cam_btn"] as Button).text = Lang.t("FIRST PERSON" if first else "THIRD PERSON")
		(wd["cam_btn"] as Button).add_theme_color_override("font_color", GOLD if first else Color(0.86, 0.97, 1.0))
		(wd["fov_label"] as Label).text = "%d" % int(st.get("fov", 62))
		var blade: bool = bool(st.get("fp_view", true))
		var fpb: Button = wd["fp_btn"]
		fpb.text = Lang.t("FP VIEW: BLADE" if blade else "FP VIEW: CLEAN")
		fpb.add_theme_color_override("font_color", GOLD if blade else Color(0.8, 0.86, 0.9))
		var sv: int = int(st.get("sfx_vol", 80))
		var mv: int = int(st.get("music_vol", 45))
		(wd["sfx_slider"] as HSlider).set_value_no_signal(float(sv))
		(wd["music_slider"] as HSlider).set_value_no_signal(float(mv))
		(wd["sfx_val"] as Label).text = str(sv)
		(wd["music_val"] as Label).text = str(mv)
	if opt_btns.size() > 0:
		_fmt_toggle(opt_btns["shake"], "SCREEN SHAKE", bool(st.get("shake", true)))
		_fmt_toggle(opt_btns["dmg_numbers"], "DAMAGE NUMBERS", bool(st.get("dmg_numbers", true)))
		_fmt_toggle(opt_btns["auto_quality"], "AUTO QUALITY", bool(st.get("auto_quality", true)))
		_fmt_toggle(opt_btns["haptics"], "VIBRATION", bool(st.get("haptics", true)))
		var fcb: Button = opt_btns["fps_cap"]
		fcb.text = Lang.t("FPS CAP: %d" % int(st.get("fps_cap", 60)))
	for w2 in settings_views:
		var lb: Button = (w2 as Dictionary).get("lang_btn", null)
		if lb != null:
			lb.text = Lang.t("LANGUAGE: ARABIC") if Lang.is_ar() else Lang.t("LANGUAGE: ENGLISH")
	settings_refreshing = false

func refresh_panels() -> void:
	if main == null:
		return
	var s: Dictionary = main.save
	var ar: bool = Lang.is_ar()
	stat_pts_label.text = Lang.t("STAT POINTS: %d" % int(s["stat_points"]))
	stat_label.text = main.character_text()
	gear_label.text = main.gear_text()
	gear_sum_label.text = main.gear_text()
	var inv: Array = s["inventory"]
	if gear_sel >= inv.size():
		gear_sel = max(0, inv.size() - 1)
	inv_label.text = main.inventory_lines(gear_sel if inv.size() > 0 else -1)
	var arr: Array = s["shadows"]
	if squad_sel >= arr.size():
		squad_sel = max(0, arr.size() - 1)
	shadows_label.text = main.shadows_text(squad_sel if arr.size() > 0 else -1)
	if squad_evo_btn != null:
		var ssel: int = squad_sel if (arr.size() > 0 and squad_sel < arr.size()) else -1
		squad_evo_btn.text = Lang.t(main.evolve_btn_text(ssel))
		squad_evo_btn.disabled = ssel < 0 or not main.can_evolve(ssel)
	for k in skill_btns.keys():
		var sid: String = str(k)
		var b: Button = skill_btns[sid]
		var lv: int = main.skill_level(sid)
		if lv >= main.SKILL_LV_MAX:
			b.text = Lang.t("%s  MAX" % main.skill_short(sid))
			b.disabled = true
		else:
			var cost: int = main.skill_upgrade_cost(sid)
			b.text = Lang.t("UPGRADE %s  (%dg)" % [main.skill_short(sid), cost])
			b.disabled = int(s["gold"]) < cost
		if skill_row_name.has(sid):
			(skill_row_name[sid] as Label).text = Lang.t(str(main.SKILL_INFO[sid]["name"]))
			var lvlbl: Label = skill_row_lv[sid]
			lvlbl.text = Lang.t("Lv %d / %d" % [lv, main.SKILL_LV_MAX])
			lvlbl.add_theme_color_override("font_color", Color(0.7, 0.95, 0.8) if lv >= main.SKILL_LV_MAX else GOLD)
			(skill_row_cd[sid] as Label).text = Lang.t("CD %.1fs" % main.effective_skill_cd(sid))
			(skill_row_desc[sid] as Label).text = Lang.t(str(main.SKILL_INFO[sid]["desc"]))
			var sbar = skill_row_bar[sid]
			sbar.set_values(float(lv), float(main.SKILL_LV_MAX), "")
	if codex_story != null:
		codex_story.text = main.story_text()
	if codex_stats != null:
		codex_stats.text = main.stats_text()
	ach_header.text = Lang.t("%d / %d unlocked" % [main.achievement_count(), main.ACHIEVEMENTS.size()])
	for ai in range(ach_rows.size()):
		if ai >= main.ACHIEVEMENTS.size():
			break
		var a: Dictionary = main.ACHIEVEMENTS[ai]
		var on: bool = s["achievements"].has(str(a["id"]))
		var cur: int = main.achievement_progress(a)
		var need: int = int(a["n"])
		var al: Label = ach_rows[ai]
		var aname: String = Lang.t(str(a["name"]))
		var adesc: String = Lang.t(str(a["desc"]))
		al.text = "%s %s - %s   (%d/%d)   +%dg" % ["[✔]" if on else "[ ]", aname, adesc, cur, need, int(a.get("gold", 25))]
		al.add_theme_color_override("font_color", GOLD if on else Color(0.82, 0.92, 1.0))
	var qitems: Array = main.quest_items()
	for qi in range(quest_rows.size()):
		var row: Dictionary = quest_rows[qi]
		if qi < qitems.size():
			var qd: Dictionary = qitems[qi]
			(row["name"] as Label).text = ("[✔] " if bool(qd.get("done", false)) else "[ ] ") + Lang.t(str(qd.get("text", "")))
			var qbar = row["bar"]
			qbar.set_values(float(int(qd.get("prog", 0))), float(int(qd.get("need", 1))), "")
			(row["prog"] as Label).text = "%d / %d" % [int(qd.get("prog", 0)), int(qd.get("need", 1))]
		else:
			(row["name"] as Label).text = "..."
	if quest_info_label != null:
		quest_info_label.text = Lang.t("Reward: +%d gold  +%d EXP   |   Streak: %d day(s)   |   Endless best: floor %d" % [main.DAILY_REWARD_GOLD, main.DAILY_REWARD_XP, int(s["streak"]), int(s.get("endless_best", 0))]) + "\n" + main.daily_quest_text()
	if quest_claim_btn != null:
		quest_claim_btn.disabled = not (main.quests_all_done() and not main.quests_claimed())
	if gear_icons.size() == 3:
		var icon_slots: Array = ["weapon", "armor", "accessory"]
		for gi in range(3):
			var slot: String = str(icon_slots[gi])
			var it: Dictionary = s["gear"].get(slot, {})
			var has_it: bool = it != null and it.size() > 0
			var ic: Control = gear_icons[gi]
			ic.set("slot", slot)
			ic.set("col", main.rarity_color(int(it.get("rarity", 0))) if has_it else Color(0.3, 0.36, 0.42))
			ic.queue_redraw()
	if gear_sel_icon != null:
		if inv.size() > 0 and gear_sel < inv.size():
			var it2: Dictionary = inv[gear_sel]
			gear_sel_icon.set("slot", str(it2.get("slot", "weapon")))
			gear_sel_icon.set("col", main.rarity_color(int(it2.get("rarity", 0))))
		else:
			gear_sel_icon.set("col", Color(0.3, 0.36, 0.42))
		gear_sel_icon.queue_redraw()
	if gear_forge_btn != null:
		if inv.size() > 0 and gear_sel < inv.size():
			var fit: Dictionary = inv[gear_sel]
			var fc: int = main.forge_cost(fit)
			if fc <= 0:
				gear_forge_btn.text = Lang.t("FORGED +5 (MAX)")
				gear_forge_btn.disabled = true
			else:
				gear_forge_btn.text = Lang.t("FORGE TO +%d  (%dg)" % [int(fit.get("plus", 0)) + 1, fc])
				gear_forge_btn.disabled = int(s["gold"]) < fc
		else:
			gear_forge_btn.text = Lang.t("FORGE SELECTED")
			gear_forge_btn.disabled = true
	var pts: int = int(s["stat_points"])
	for k in stat_btns.keys():
		(stat_btns[k] as Button).disabled = pts <= 0
	eggs_count_label.text = Lang.t("EGG LOG %d/%d" % [main.egg_count(), main.eggs_all.size()])
	var lines: Array = []
	for e in main.eggs_all:
		var key: String = "e%d" % int(e["id"])
		var ename: String = str(e.get("name_ar", e["name"])) if ar else str(e["name"])
		var ehint: String = str(e.get("hint_ar", e["hint"])) if ar else str(e["hint"])
		if s["eggs"].has(key):
			if ar:
				lines.append("[موجود] %s - %s" % [ename, ehint])
			else:
				lines.append("[FOUND] %s - %s" % [ename, ehint])
		else:
			if ar:
				lines.append("[ ؟؟؟ ] %s" % ehint)
			else:
				lines.append("[ ??? ] %s" % ehint)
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
		var pnl: Control = panels[k]
		pnl.visible = (k == name_key)
		if k == name_key:
			_anim_panel(pnl)
	refresh_panels()
	print("[GATES] PANEL %s" % name_key)
	if name_key == "settings":
		main.bump_event("settings_open")
	elif name_key == "character":
		main.bump_event("panel_character")
	elif name_key == "shadows":
		main.bump_event("panel_shadows")
	elif name_key == "skills":
		main.bump_event("panel_skills")
	elif name_key == "quests":
		main.bump_event("panel_quests")
	elif name_key == "gear":
		main.bump_event("panel_gear")
	elif name_key == "achievements":
		main.bump_event("panel_achievements")
	elif name_key == "codex":
		main.bump_event("panel_codex")
	elif name_key == "options":
		main.bump_event("panel_options")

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

func _open_codex() -> void:
	_open_panel("codex")

func _on_portal() -> void:
	main.bump_event("tap_portal")
	if main.audio != null:
		main.audio.play("click", 0.8, 0.4)

func _on_title() -> void:
	main.bump_event("tap_title")

func _on_rank() -> void:
	main.bump_event("tap_rank")

func _on_gate_select(i: int) -> void:
	if menu_shield > 0.0:
		return
	if main != null and main.has_method("gate_unlocked") and not main.gate_unlocked(i):
		print("[GATES] GATE_LOCKED %d" % i)
		toast("THE TRIAL OPENS AFTER THE ENDING - CLEAR THE S-RANK GATE", Color(1.0, 0.72, 0.45))
		return
	main.selected_gate = i
	main.save["selected_gate"] = i
	refresh_menu()

func _on_enter() -> void:
	if menu_shield > 0.0:
		return
	main.start_gate(main.selected_gate)

func _on_add_stat(stat: String) -> void:
	if main.spend_stat(stat):
		refresh_panels()

func _on_vol(value: float, key: String) -> void:
	if settings_refreshing or main == null:
		return
	main.set_volume(key, value)

func _on_gear_next() -> void:
	if main == null:
		return
	var inv: Array = main.save["inventory"]
	if inv.is_empty():
		return
	gear_sel = (gear_sel + 1) % inv.size()
	refresh_panels()

func _on_gear_equip() -> void:
	if main == null:
		return
	var inv: Array = main.save["inventory"]
	if inv.is_empty():
		return
	if gear_sel >= inv.size():
		gear_sel = 0
	if main.equip_inventory(gear_sel):
		refresh_panels()
		refresh_menu()

func _on_gear_sell() -> void:
	if main == null:
		return
	var inv: Array = main.save["inventory"]
	if inv.is_empty():
		return
	if gear_sel >= inv.size():
		gear_sel = 0
	if main.sell_inventory(gear_sel) > 0:
		refresh_panels()
		refresh_menu()

func _on_gear_sell_commons() -> void:
	if main == null:
		return
	main.sell_commons()
	refresh_panels()
	refresh_menu()

func _on_gear_forge() -> void:
	if main == null:
		return
	var inv: Array = main.save["inventory"]
	if inv.is_empty():
		return
	if gear_sel >= inv.size():
		gear_sel = 0
	main.forge_item(inv[gear_sel])
	refresh_panels()
	refresh_menu()

func _on_squad_next() -> void:
	if main == null:
		return
	var arr: Array = main.save["shadows"]
	if arr.is_empty():
		return
	squad_sel = (squad_sel + 1) % arr.size()
	refresh_panels()

func _on_squad_upgrade() -> void:
	if main == null:
		return
	var arr: Array = main.save["shadows"]
	if arr.is_empty():
		return
	if squad_sel >= arr.size():
		squad_sel = 0
	if main.upgrade_shadow_idx(squad_sel):
		refresh_panels()
		refresh_menu()

func _on_squad_toggle() -> void:
	if main == null:
		return
	var arr: Array = main.save["shadows"]
	if arr.is_empty():
		return
	if squad_sel >= arr.size():
		squad_sel = 0
	if main.toggle_shadow_active(squad_sel):
		refresh_panels()
		refresh_menu()

func _on_squad_up() -> void:
	if main == null:
		return
	if main.upgrade_squad():
		refresh_panels()
		refresh_menu()

func _on_squad_evolve() -> void:
	if main == null:
		return
	var arr: Array = main.save["shadows"]
	if arr.is_empty():
		return
	if squad_sel >= arr.size():
		squad_sel = 0
	if main.evolve_shadow_idx(squad_sel):
		refresh_panels()
		refresh_menu()

func _on_challenge(kind: String) -> void:
	if menu_shield > 0.0:
		return
	if main == null:
		return
	main.start_challenge(kind)

func _on_lang() -> void:
	if main == null:
		return
	main.toggle_language()

func _on_skill_up(id: String) -> void:
	if main == null:
		return
	if main.upgrade_skill(id):
		refresh_panels()
		refresh_menu()

func _on_claim() -> void:
	if main == null:
		return
	if main.quests_all_done() and not main.quests_claimed():
		quest_body.text = main.daily_reward_text()
		quest_root.visible = true
		if main.audio != null:
			main.audio.play("quest", 0.95, 0.7)

func _on_quest_claim() -> void:
	if main == null:
		return
	if main.claim_daily():
		quest_root.visible = false
		refresh_menu()
		refresh_panels()

func show_rankup(from_r: String, to_r: String) -> void:
	rankup_letter_label.text = to_r
	rankup_sub_label.text = "%s  ->  %s" % [from_r, to_r]
	rankup_root.visible = true
	rankup_active = true
	rankup_timer = 3.0
	rankup_lock = 0.3
	rankup_root.modulate.a = 0.0
	var tw: Tween = rankup_root.create_tween()
	tw.tween_property(rankup_root, "modulate:a", 1.0, 0.22)
	if rankup_panel != null and is_instance_valid(rankup_panel):
		rankup_panel.pivot_offset = Vector2(300, 220)
		rankup_panel.scale = Vector2(0.86, 0.86)
		var tw2: Tween = rankup_panel.create_tween()
		tw2.tween_property(rankup_panel, "scale", Vector2(1, 1), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if rankup_letter_label != null and is_instance_valid(rankup_letter_label):
		rankup_letter_label.pivot_offset = Vector2(300, 95)
		rankup_letter_label.scale = Vector2(0.45, 0.45)
		var tw3: Tween = rankup_letter_label.create_tween()
		tw3.tween_property(rankup_letter_label, "scale", Vector2(1, 1), 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.06)

func _rankup_input(event: InputEvent) -> void:
	if not rankup_active or rankup_lock > 0.0:
		return
	if event is InputEventScreenTouch:
		if (event as InputEventScreenTouch).pressed:
			if rankup_root != null:
				rankup_root.accept_event()
			_close_rankup()
	elif event is InputEventMouseButton:
		if (event as InputEventMouseButton).pressed:
			if rankup_root != null:
				rankup_root.accept_event()
			_close_rankup()

func _close_rankup() -> void:
	if not rankup_active:
		return
	rankup_active = false
	rankup_root.visible = false
	menu_shield = 0.5
	if main != null and main.audio != null:
		main.audio.play("click", 0.9, 0.6)

func _on_difficulty() -> void:
	if main == null:
		return
	main.cycle_difficulty()
	refresh_menu()

func _on_endless() -> void:
	if main == null:
		return
	main.toggle_endless()
	refresh_menu()

func _on_rush() -> void:
	if main == null:
		return
	main.toggle_boss_rush()
	refresh_menu()

func _on_ng_plus() -> void:
	if main == null:
		return
	main.cycle_ng_plus()
	refresh_menu()

func _on_backup() -> void:
	if main == null:
		return
	main.backup_save()

func _on_restore() -> void:
	if main == null:
		return
	if not restore_armed:
		restore_armed = true
		if restore_btn != null:
			restore_btn.text = Lang.t("TAP AGAIN TO RESTORE")
		return
	restore_armed = false
	if restore_btn != null:
		restore_btn.text = Lang.t("RESTORE BACKUP")
	if main.restore_backup():
		refresh_menu()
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
		reset_btn.text = Lang.t("TAP AGAIN TO RESET")
	else:
		reset_armed = false
		reset_btn.text = Lang.t("RESET SAVE")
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
	if ending_root != null and ending_root.visible:
		_on_ending_continue()
		return true
	if rankup_active:
		_close_rankup()
		return true
	if quest_root.visible:
		quest_root.visible = false
		return true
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
	result_body.text = Lang.t(txt)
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

func set_tutorial(txt: String) -> void:
	if tut_label == null:
		return
	tut_label.text = Lang.t(txt)
	tut_label.visible = txt != ""

func banner(txt: String, col: Color = Color(0.6, 0.95, 1.0), dur: float = 1.6) -> void:
	wave_label.text = Lang.t(txt)
	wave_label.add_theme_color_override("font_color", col)
	wave_label.modulate.a = 1.0
	wave_label.pivot_offset = Vector2(400, 45)
	wave_label.scale = Vector2(0.8, 0.8)
	var tw: Tween = wave_label.create_tween()
	tw.tween_property(wave_label, "scale", Vector2(1, 1), 0.24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	banner_t = dur

func toast(txt: String, col: Color = Color(1, 1, 1)) -> void:
	toast_label.text = txt
	toast_label.add_theme_color_override("font_color", col)
	toast_label.modulate.a = 1.0
	toast_label.position.y = 660
	var tw: Tween = toast_label.create_tween()
	tw.tween_property(toast_label, "position:y", 650.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	toast_t = 2.2

func _process(delta: float) -> void:
	if main == null:
		return
	if menu_shield > 0.0:
		menu_shield = max(0.0, menu_shield - delta)
	if rankup_lock > 0.0:
		rankup_lock = max(0.0, rankup_lock - delta)
	if rankup_active and rankup_root.visible:
		rankup_timer -= delta
		if rankup_timer <= 0.0:
			_close_rankup()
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
		hp_bar.set_values(p.hp, p.max_hp, Lang.t("HP %d / %d" % [int(ceil(p.hp)), int(ceil(p.max_hp))]))
		var lv: int = int(main.save["level"])
		xp_bar.set_values(float(main.save["xp"]), float(main.xp_needed(lv)), "")
		level_label.text = Lang.t("LV %d  RANK %s  STR %d AGI %d VIT %d INT %d  SP %d" % [lv, main.rank_letter(), int(main.save["str"]), int(main.save["agi"]), int(main.save["vit"]), int(main.save["int"]), int(main.save["stat_points"])])
		gold_label.text = Lang.t("GOLD %d" % int(main.save["gold"]))
		var gname: String = Lang.t(str(main.gate.get("name", "")))
		if main.ng_plus() > 0:
			gname = Lang.t("NG+%d  %s" % [main.ng_plus(), gname])
		var efl: String = Lang.t("  FLOOR %d" % int(main.endless_floor)) if main.endless else ""
		if main.boss != null and is_instance_valid(main.boss) and main.boss.alive:
			gate_label.text = Lang.t("%s%s  BOSS" % [gname, efl])
			boss_bar.visible = true
			boss_label.visible = true
			boss_bar.set_values(main.boss.hp, main.boss.max_hp, "")
			var bname: String = Lang.t(str(main.boss.name_str)) if Lang.is_ar() else str(main.boss.name_str).to_upper()
			boss_label.text = bname + (Lang.t("  -  ENRAGED") if bool(main.boss.enraged) else "")
		else:
			boss_bar.visible = false
			boss_label.visible = false
			gate_label.text = Lang.t("%s%s  WAVE %d/%d" % [gname, efl, min(main.wave_idx + 1, main.wave_total()), main.wave_total()])
		hud_canvas.queue_redraw()

func _logical(pos: Vector2) -> Vector2:
	if pos.x > 1300.0 or pos.y > 740.0 or pos.x < -20.0 or pos.y < -20.0:
		var win: Vector2 = Vector2(get_viewport().get_window().size)
		var sc: float = min(win.x / 1280.0, win.y / 720.0)
		if sc > 0.01:
			var off: Vector2 = (win - Vector2(1280, 720) * sc) * 0.5
			return (pos - off) / sc
	return pos

func _key_action(event: InputEventKey) -> bool:
	if not event.pressed or event.echo:
		return false
	var kc: int = event.keycode
	if kc >= KEY_1 and kc <= KEY_7:
		var si: int = kc - KEY_1
		if si < main.SKILL_IDS.size():
			main.use_skill(str(main.SKILL_IDS[si]))
			return true
	if kc == KEY_8:
		main.use_ultimate()
		return true
	if kc == KEY_SPACE or kc == KEY_J:
		if main.player != null:
			main.player.try_attack()
		return true
	if kc == KEY_SHIFT or kc == KEY_K:
		if main.player != null:
			main.player.try_dodge()
		return true
	if kc == KEY_ESCAPE or kc == KEY_P:
		if pause_root.visible:
			_on_resume()
		else:
			_on_pause()
		return true
	return false

func _input(event: InputEvent) -> void:
	if main == null:
		return
	if event is InputEventKey:
		if main.state == "gate" and hud_root.visible and not pause_root.visible and not result_root.visible and not defeat_root.visible:
			if _key_action(event):
				return
		return
	if main.state != "gate":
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
	if pos.distance_to(Vector2(1120, 330)) < 54.0:
		main.use_ultimate()
		return
	for i in range(main.SKILL_IDS.size()):
		var r: Rect2 = Rect2(330 + i * 78, 620, 74, 74)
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
