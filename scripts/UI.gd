extends CanvasLayer

# GATES 3.0 UI: one clean hub menu, modal panels over a dimmed scrim, clean HUD.
const BarScript = preload("res://scripts/Bar.gd")
const HudCanvasScript = preload("res://scripts/HudCanvas.gd")
const IconScript = preload("res://scripts/Icon.gd")
const StoryArtScript = preload("res://scripts/StoryArt.gd")
const TowerMapScript = preload("res://scripts/TowerMap.gd")
const Lang = preload("res://scripts/Lang.gd")
const Combat = preload("res://scripts/Combat.gd")
const ClassOfferScript = preload("res://scripts/ClassOffer.gd")
const Models = preload("res://scripts/Models.gd")

# 4.4 palette: one job per colour.
const COL_SYSTEM: Color = Color(0.45, 0.85, 1.0)     # cyan - System windows, borders and the name card
const COL_GATE: Color = Color(0.72, 0.52, 1.0)       # purple - gates, portals, rank badges and entrances
const COL_DANGER: Color = Color(1.0, 0.45, 0.4)      # red - danger static text and borders only
const COL_CURRENCY: Color = Color(1.0, 0.84, 0.45)   # gold - currency amounts, prices and shop
const TEXT_MAIN: Color = Color(0.95, 0.97, 1.0)
const TEXT_DIM: Color = Color(0.72, 0.80, 0.91)
const NEUTRAL_FILL: Color = Color(0.82, 0.88, 0.94)
const HP_FILL: Color = Color(0.82, 0.88, 0.94)  # 5.5: neutral at full health; Main.hp_fill_color() eases it to red as HP drops
const NEUTRAL_BORDER: Color = Color(0.32, 0.4, 0.48, 0.55)
const BTN_BG: Color = Color(0.06, 0.12, 0.19, 0.95)
const DESIGN_W: float = 1280.0
const DESIGN_H: float = 720.0
const PANEL_X: float = 40.0
const PANEL_Y: float = 30.0
const PANEL_W: float = 1200.0
const PANEL_H: float = 660.0

var main = null
var hud_root: Control = null
var hud_canvas: Control = null
var menu_root: Control = null
var modal_root: Control = null
var panel_host: Control = null
var panels: Dictionary = {}
var settings_views: Array = []
var bg_layer: CanvasLayer = null
# 4.7 layout: one scaled root holds every UI root on the 1280x720 design canvas
var scaled_root: Control = null
var bg_rect: ColorRect = null
var vig_rect: ColorRect = null
var fullscreen_rects: Array = []
var fullwidth_rects: Array = []
var layout_scale: float = 1.0
var layout_offset: Vector2 = Vector2.ZERO
var layout_check_t: float = 0.0

var hp_bar = null
var xp_bar = null
var menu_xp_bar = null
var boss_bar = null
var boss_label: Label = null
var level_label: Label = null
var gate_label: Label = null
var gold_label: Label = null
var menu_gold_label: Label = null
var menu_job_label: Label = null
var wave_label: Label = null
var toast_label: Label = null
var menu_toast_label: Label = null
var banner_t: float = 0.0
var toast_t: float = 0.0

var vig_layer: CanvasLayer = null
var vig_mat: ShaderMaterial = null
var grade_layer: CanvasLayer = null
var grade_mat: ShaderMaterial = null
var grade_rect: ColorRect = null
# 5.2: damage feedback without colour - the vignette edges close in briefly and settle back (shape + scale cue, no flash)
const VIG_CLOSE_DUR: float = 0.18
const VIG_CLOSE_RISE_K: float = 0.28
var vig_close: float = 0.0
var vig_close_t: float = 0.0

var rank_btn: Button = null
var level_menu_label: Label = null
var gate_btns: Array = []
var gate_detail_rank: Label = null
var gate_detail_name: Label = null
var gate_detail_boss: Label = null
var gate_detail_info: Label = null
var gate_detail_elem: Label = null
var gate_detail_note: Label = null
var hub_near_label: Label = null
var enter_btn: Button = null
var class_gate_btn: Button = null
var class_gate_sub: Label = null
var diff_btn: Button = null
var endless_btn: Button = null
var rush_btn: Button = null
var ng_btn: Button = null
# 4.6: resume gate prompt (shown in the hub when an unfinished wave snapshot exists)
var resume_panel: Panel = null
var resume_title_label: Label = null
var resume_info_label: Label = null
var resume_wave_label: Label = null
var resume_sub_label: Label = null
var resume_go_btn: Button = null
var resume_discard_btn: Button = null
# 4.9: daily failed state on the hub card and in the Quests panel
var daily_fail_panel: Panel = null
var quest_fail_label: Label = null
# 5.0: gate timer / broken gate UI refs
var daily_fail_title: Label = null
var result_title: Label = null
var defeat_title: Label = null
var defeat_body: Label = null

var stat_pts_label: Label = null
var stat_label: Label = null
var stat_btns: Dictionary = {}
var gear_label: Label = null
var gear_sum_label: Label = null
var inv_label: Label = null
var gear_sel: int = 0
var gear_icons: Array = []
var gear_sel_icon = null
var gear_forge_btn: Button = null
var shadows_label: Label = null
var squad_sel: int = 0
var squad_help_label: Label = null
var skill_btns: Dictionary = {}
var skill_rune_btns: Dictionary = {}
var loadout_btns: Array = []
var skill_icons: Dictionary = {}
var skill_row_name: Dictionary = {}
var skill_row_lv: Dictionary = {}
var skill_row_cd: Dictionary = {}
var skill_row_desc: Dictionary = {}
var skill_row_bar: Dictionary = {}
var ach_header: Label = null
var ach_rows: Array = []
var codex_story: Label = null
var codex_stats: Label = null
var quest_rows: Array = []
var quest_info_label: Label = null
var quest_claim_btn: Button = null
var challenge_rows: Dictionary = {}
var opt_btns: Dictionary = {}
var reset_btn: Button = null
var reset_armed: bool = false
var backup_btn: Button = null
var restore_btn: Button = null
var restore_armed: bool = false
var settings_refreshing: bool = false
var squad_evo_btn: Button = null
var credits_body: Label = null
var ctl_label: Label = null

var pause_root: Control = null
var pause_panel: Control = null
var pause_settings_panel: Control = null
var pause_abandon_armed: bool = false
# 6.5: the in-gate squad picker (choose which shadows to summon / dismiss; the gate pauses while it is open)
var squad_pick_root: Control = null
var squad_pick_panel: Panel = null
var squad_pick_title: Label = null
var squad_pick_sub: Label = null
var squad_pick_count: Label = null
var squad_pick_row_btns: Array = []
var squad_pick_confirm_btn: Button = null
var squad_pick_cancel_btn: Button = null
var squad_pick_mode: String = ""
var squad_pick_rows_data: Array = []
var squad_pick_sel: Array = []
var result_root: Control = null
var result_body: Label = null
var defeat_root: Control = null
var rankup_root: Control = null
var rankup_panel: Panel = null
var rankup_letter_label: Label = null
var rankup_sub_label: Label = null
var rankup_timer: float = 0.0
var rankup_active: bool = false
var rankup_lock: float = 0.0
var quest_root: Control = null
var quest_body: Label = null
var tut_label: Label = null
var ending_root: Control = null
var ending_body: Label = null
var fade_rect: ColorRect = null
var lvl_root: Control = null
var lvl_panel: Control = null
var lvl_label: Label = null
var lvl_sub_label: Label = null
var lvl_tw: Tween = null
var menu_shield: float = 0.0
var lang_roots: Array = []
var joy_id: int = -1
var joy_origin: Vector2 = Vector2.ZERO
var joy_knob: Vector2 = Vector2.ZERO
var hub_drag_id: int = -1
var hub_drag_origin: Vector2 = Vector2.ZERO
var hub_rot_id: int = -1
var hub_rot_last: Vector2 = Vector2.ZERO
var look_id: int = -1
var look_last: Vector2 = Vector2.ZERO
var gates_btn: Button = null
var activity_btn: Button = null
var rot_btn: Button = null
var hub_say_label: Label = null
# 5.8: the one hub instruction line under the GATES logo, hidden after the first walk
var hub_hint_label: Label = null
var say_t: float = 0.0
var act_time_label: Label = null
var act_reward_label: Label = null
var act_cap_label: Label = null
var act_claim_btn: Button = null
var act_bar = null
# 3.4: story campaign + trial tower
var story_ch_btns: Array = []
var story_detail_title: Label = null
var story_detail_mission: Label = null
var story_detail_sys: Label = null
var story_detail_sys_box: Panel = null
var story_detail_reward: Label = null
var story_play_btn: Button = null
var story_sel: int = 0
var story_scene_speaker: Label = null
var story_scene_text: Label = null
var story_scene_prog: Label = null
var story_scene_next_btn: Button = null
var story_lines: Array = []
var story_line_idx: int = 0
var story_scene_chapter: int = 0
var story_scene_active: bool = false
var tower_label: Label = null
var tower_info: Label = null
var tower_enter_btn: Button = null
# 3.5: story art, progress, tower map, shadow training
var story_art = null
var story_prog_label: Label = null
var story_prog_bar = null
var story_reveal: float = 0.0
var story_scene_done: bool = false
var story_scene_full: String = ""
var tower_map = null
var squad_train_btn: Button = null
# 3.5: 3D story overlay (letterbox + dialogue + System window + chapter card)
var story_root: Control = null
var ov_bar_top: ColorRect = null
var ov_bar_bot: ColorRect = null
var ov_panel: Panel = null
var ov_speaker: Label = null
var ov_text: Label = null
var ov_prog: Label = null
var ov_next_btn: Button = null
var ov_close_btn: Button = null
var ov_sys_panel: Panel = null
var ov_sys_label: Label = null
var ov_card: Panel = null
var ov_card_arc: Label = null
var ov_card_title: Label = null
var sysmsg_panel: Panel = null
var sysmsg_label: Label = null
var sysmsg_root: Control = null
var ov_chapter_n: int = 0
# 3.7: story overlay polish - header, line bar, speaker accent, auto play
var ov_head: Label = null
var ov_line_fill: ColorRect = null
var ov_speak_bar: ColorRect = null
var ov_auto_btn: Button = null
var ov_auto: bool = false
var ov_auto_t: float = 1.8
var story_hint_label: Label = null
# 3.8: accessibility, captions, tutorial card, hub tour
var access_views: Array = []
var acc_pause_panel: Control = null
var caption_label: Label = null
var caption_t: float = 0.0
var attack_hold_id: int = -1
var tut_card: Panel = null
var tut_card_title: Label = null
var tut_card_text: Label = null
var tut_card_key: Label = null
var tut_card_step: Label = null
var tour_root: Control = null
var tour_card: Panel = null
var tour_card_text: Label = null
var tour_card_step: Label = null
var tour_hl: Array = []
var tour_pulse: float = 0.0
# 4.0 Part 2: hub buttons, new panels, photo mode, save import
var tutorial_btn: Button = null
var tour_auto_t: float = 0.0
var shop_btn: Button = null
var hunters_btn: Button = null
var milestones_btn: Button = null
var shop_labels: Array = []
var shop_btns: Array = []
# 7.0: in-gate HUD buttons, the gate STORE overlay, gate settings, and the 2D class cards
var shop_hud_btn: Button = null
var potion_hud_btn: Button = null
var set_hud_btn: Button = null
var gate_shop_root: Control = null
var gate_shop_panel: Panel = null
var gate_shop_labels: Array = []
var gate_shop_btns: Array = []
var gate_shop_rows: Array = []
var gate_shop_gold_label: Label = null
var gate_settings_root: Control = null
var gate_settings_panel: Control = null
var gate_acc_panel: Control = null
var hud_settings_mode: bool = false
# 7.1: inventory screen (items / gear / potions / quest items / weapons), in-gate inventory overlay and potion popup
var gate_inv_root: Control = null
var gate_inv_panel: Panel = null
var inv_views: Array = []
var potion_pop_root: Control = null
var potion_pop_labels: Array = []
var potion_pop_btns: Array = []
var potion_pop_rows: Array = []
var potion_pop_empty: Label = null
var heart_confirm_root: Control = null
var tutorial_ask_root: Control = null
var inv_hud_btn: Button = null
var stamina_bar = null
var mana_bar = null
var class_offer_node: Control = null
var hunters_label: Label = null
var team_btns: Array = []
var hunter_play_btn: Button = null
var hunter_prev_vp: SubViewport = null
var hunter_prev_holder: Node3D = null
var hunter_prev_cam: Camera3D = null
var hunter_prev_info: Label = null
var hunter_prev_model: Dictionary = {}
var hunter_prev_picked: String = "__"
var milestones_label: Label = null
var milestone_claim_btn: Button = null
var art_label: Label = null
var squad_army_btn: Button = null
var squad_leader_btn: Button = null
# 7.3: tap-to-select lists (squad rows, gear rows, and one shared chooser overlay)
var squad_list_vb: VBoxContainer = null
var gear_list_vb: VBoxContainer = null
var diff_btns: Array = []
var pick_root: Control = null
var pick_panel: Panel = null
var pick_title: Label = null
var pick_sub: Label = null
var pick_scroll: ScrollContainer = null
var pick_vbox: VBoxContainer = null
var pick_count_label: Label = null
var pick_close_btn: Button = null
var pick_mode: String = ""
var pick_ctx: String = ""
var pick_rows: Array = []
var photo_root: Control = null
var photo_on: bool = false
var photo_from_pause: bool = false
var export_btn: Button = null
var import_btn: Button = null
var import_armed: bool = false
# 4.0 Part 3: extra modes, side gates, quest board, hunter archive, blessings
var modes_rows: Dictionary = {}
var side_rows: Dictionary = {}
var board_rows: Array = []
var board_head_label: Label = null
var archive_btns: Array = []
var archive_title: Label = null
var archive_text: Label = null
var archive_reward: Label = null
var archive_read_btn: Button = null
var archive_sel: int = 0
var bless_root: Control = null
var bless_title: Label = null
var bless_btns: Array = []

func setup(main_ref) -> void:
	main = main_ref
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	# 4.7: one scaled root for the whole fixed 1280x720 UI canvas (recomputed on viewport resize)
	scaled_root = Control.new()
	scaled_root.name = "ScaledRoot"
	scaled_root.position = Vector2.ZERO
	scaled_root.size = Vector2(DESIGN_W, DESIGN_H)
	scaled_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scaled_root)
	_build_menu_bg()
	_build_vignette()
	_build_grade_vignette()
	_build_hud()
	_build_menu()
	_build_modal()
	_build_squad_pick()
	_build_pick_overlay()
	_build_overlays()
	_build_gate_overlays()
	_build_bless_overlay()
	_build_story_overlay()
	_build_fade()
	_build_caption_layer()
	_reflow_wrap(self)
	lang_roots = [hud_root, menu_root, modal_root, pause_root, squad_pick_root, pick_root, result_root, defeat_root, rankup_root, quest_root, ending_root, lvl_root, story_root, gate_shop_root, gate_settings_root, gate_inv_root, potion_pop_root, heart_confirm_root, tutorial_ask_root]
	_apply_ui_theme()
	_collect_fit_rects()
	_update_layout()
	if not get_viewport().size_changed.is_connected(Callable(self, "_on_viewport_resized")):
		get_viewport().size_changed.connect(Callable(self, "_on_viewport_resized"))
	show_menu()

# ---------------- helpers ----------------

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
	if main != null and main.has_method("acc_reduce_motion") and main.acc_reduce_motion():
		# 3.9: reduce motion - snap the panel in with no slide or pop
		p.position = target
		p.modulate.a = 1.0
		p.scale = Vector2.ONE
		return
	# 3.9: slide-in with a small scale pop
	p.pivot_offset = p.size * 0.5
	p.position = target + Vector2(26, 0)
	p.scale = Vector2(0.94, 0.94)
	p.modulate.a = 0.0
	var tw: Tween = p.create_tween()
	tw.set_parallel(true)
	tw.tween_property(p, "position", target, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(p, "modulate:a", 1.0, 0.16)
	tw.tween_property(p, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	p.set_meta("anim_tw", tw)

func show_levelup(level: int) -> void:
	if lvl_root == null or lvl_panel == null:
		return
	if lvl_label != null:
		lvl_label.text = Lang.t("LEVEL %d  ·  +1 STAT POINT" % level)
	if lvl_tw != null and lvl_tw.is_valid():
		lvl_tw.kill()
	lvl_root.visible = true
	lvl_root.modulate.a = 0.0
	lvl_panel.position = Vector2(-8, 104)
	lvl_tw = lvl_root.create_tween()
	lvl_tw.set_parallel(true)
	lvl_tw.tween_property(lvl_root, "modulate:a", 1.0, 0.18)
	lvl_tw.tween_property(lvl_panel, "position", Vector2(24, 104), 0.26).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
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
	rect.size = Vector2(DESIGN_W, DESIGN_H)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_rect = rect
	var sh: Shader = Shader.new()
	sh.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec2 uv = UV - vec2(0.5);\n\tfloat d = length(uv * vec2(1.0, 1.18));\n\tfloat edge = smoothstep(0.22, 0.85, d);\n\tfloat a = mix(0.05, 0.62, edge);\n\tCOLOR = vec4(0.01, 0.02, 0.05, a);\n}\n"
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
	rect.size = Vector2(DESIGN_W, DESIGN_H)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vig_rect = rect
	var sh: Shader = Shader.new()
	# 5.2: the cue is shape and scale, not colour - close is 0..1 and pulls the vignette edges inward, then settles back.
	# The colour stays a constant dark ink; the centre of the screen is always clear (edge is 0 at d = 0), so no full-screen tint.
	sh.code = "shader_type canvas_item;\nuniform float close = 0.0;\nvoid fragment() {\n\tvec2 uv = UV - vec2(0.5);\n\tfloat d = length(uv * vec2(1.04, 1.12));\n\tfloat inner = mix(0.30, 0.13, close);\n\tfloat outer = mix(0.80, 0.66, close);\n\tfloat edge = smoothstep(inner, outer, d);\n\tfloat a = edge * mix(0.20, 0.34, close);\n\tCOLOR = vec4(0.015, 0.02, 0.04, a);\n}\n"
	vig_mat = ShaderMaterial.new()
	vig_mat.shader = sh
	vig_mat.set_shader_parameter("close", 0.0)
	rect.material = vig_mat
	vig_layer.add_child(rect)
	vig_layer.visible = false

# 7.9: subtle film vignette from the graphics quality tier (below the damage vignette, above the 3D view)
func _build_grade_vignette() -> void:
	grade_layer = CanvasLayer.new()
	grade_layer.layer = 8
	add_child(grade_layer)
	var rect: ColorRect = ColorRect.new()
	rect.position = Vector2.ZERO
	rect.size = Vector2(DESIGN_W, DESIGN_H)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: Shader = Shader.new()
	sh.code = "shader_type canvas_item;\nuniform float strength = 0.0;\nvoid fragment() {\n\tvec2 uv = UV - vec2(0.5);\n\tfloat d = length(uv * vec2(1.0, 0.86));\n\tfloat edge = smoothstep(0.34, 0.86, d);\n\tCOLOR = vec4(0.008, 0.012, 0.03, edge * strength);\n}\n"
	grade_mat = ShaderMaterial.new()
	grade_mat.shader = sh
	grade_mat.set_shader_parameter("strength", 0.0)
	rect.material = grade_mat
	grade_rect = rect
	grade_layer.add_child(rect)
	grade_layer.visible = false

func set_grade(s: float) -> void:
	if grade_mat != null:
		grade_mat.set_shader_parameter("strength", clamp(s, 0.0, 0.6))
	if grade_layer != null:
		grade_layer.visible = s > 0.005

func _mk_root(parent_node: Node) -> Control:
	var c: Control = Control.new()
	c.position = Vector2.ZERO
	c.size = Vector2(DESIGN_W, DESIGN_H)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 4.7: every root lives under the one scaled root so the whole UI moves and scales together
	if scaled_root != null and is_instance_valid(scaled_root):
		scaled_root.add_child(c)
	else:
		parent_node.add_child(c)
	return c

# ---------------- 4.7: layout (expand stretch, safe area, scaled root) ----------------

func _safe_rect(vs: Vector2) -> Rect2:
	# The part of the screen not covered by a display cutout, notch or rounded corner.
	var full: Rect2 = Rect2(Vector2.ZERO, vs)
	if DisplayServer.get_name() == "headless":
		return full
	# QA hook: GATES_SAFE_INSET="left,top,right,bottom" (viewport px) simulates a cutout on desktop for screenshots.
	var ovr: String = OS.get_environment("GATES_SAFE_INSET")
	if ovr != "":
		var parts: PackedStringArray = ovr.split(",")
		if parts.size() == 4:
			var il: float = max(float(parts[0]), 0.0)
			var it: float = max(float(parts[1]), 0.0)
			var ir: float = max(float(parts[2]), 0.0)
			var ib: float = max(float(parts[3]), 0.0)
			var ow: float = max(vs.x - il - ir, 1.0)
			var oh: float = max(vs.y - it - ib, 1.0)
			return Rect2(il, it, ow, oh)
	if not (OS.has_feature("android") or OS.has_feature("ios")):
		return full
	var sa: Rect2i = DisplayServer.get_display_safe_area()
	if sa.size.x <= 0 or sa.size.y <= 0:
		return full
	var ss: Vector2i = DisplayServer.screen_get_size()
	if ss.x <= 0 or ss.y <= 0:
		return full
	var sw: float = float(ss.x)
	var sh: float = float(ss.y)
	var ax: float = float(sa.position.x)
	var ay: float = float(sa.position.y)
	var aw: float = float(sa.size.x)
	var ah: float = float(sa.size.y)
	# some platforms report the safe area in portrait screen pixels while the viewport is landscape (or the reverse)
	if (sw > sh) != (vs.x > vs.y):
		var nx: float = ay
		var ny: float = sw - (ax + aw)
		var nw: float = ah
		var nh: float = aw
		ax = nx
		ay = ny
		aw = nw
		ah = nh
		var tsw: float = sw
		sw = sh
		sh = tsw
	var fx: float = clamp(ax / sw, 0.0, 1.0)
	var fy: float = clamp(ay / sh, 0.0, 1.0)
	var fw: float = clamp(aw / sw, 0.0, 1.0)
	var fh: float = clamp(ah / sh, 0.0, 1.0)
	if fw <= 0.05 or fh <= 0.05:
		return full
	return Rect2(vs.x * fx, vs.y * fy, vs.x * fw, vs.y * fh)

func _collect_fit_rects() -> void:
	# Full-screen dim scrims stay at 1280x720 in the design, but must cover the whole screen at any aspect ratio.
	fullscreen_rects.clear()
	fullwidth_rects.clear()
	if scaled_root == null:
		return
	for r in scaled_root.get_children():
		if not (r is Control):
			continue
		for ch in (r as Control).get_children():
			if ch is ColorRect:
				var cr: ColorRect = ch as ColorRect
				if cr.position == Vector2.ZERO and cr.size == Vector2(DESIGN_W, DESIGN_H):
					fullscreen_rects.append(cr)
	if ov_bar_top != null:
		fullwidth_rects.append(ov_bar_top)
	if ov_bar_bot != null:
		fullwidth_rects.append(ov_bar_bot)

func _update_layout() -> void:
	if scaled_root == null or not is_instance_valid(scaled_root):
		return
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if vs.x <= 1.0 or vs.y <= 1.0:
		return
	var safe: Rect2 = _safe_rect(vs)
	var sc: float = min(safe.size.x / DESIGN_W, safe.size.y / DESIGN_H)
	if sc <= 0.01:
		sc = 1.0
	var off: Vector2 = safe.position + (safe.size - Vector2(DESIGN_W, DESIGN_H) * sc) * 0.5
	layout_scale = sc
	layout_offset = off
	scaled_root.position = off
	scaled_root.scale = Vector2(sc, sc)
	scaled_root.size = Vector2(DESIGN_W, DESIGN_H)
	for ch in fullscreen_rects:
		if ch != null and is_instance_valid(ch):
			var cr: ColorRect = ch as ColorRect
			cr.position = -off / sc
			cr.size = vs / sc
	for ch in fullwidth_rects:
		if ch != null and is_instance_valid(ch):
			var cr2: ColorRect = ch as ColorRect
			cr2.position.x = -off.x / sc
			cr2.size.x = vs.x / sc
	if bg_rect != null and is_instance_valid(bg_rect):
		bg_rect.position = Vector2.ZERO
		bg_rect.size = vs
	if vig_rect != null and is_instance_valid(vig_rect):
		vig_rect.position = Vector2.ZERO
		vig_rect.size = vs
	if fade_rect != null and is_instance_valid(fade_rect):
		fade_rect.position = Vector2.ZERO
		fade_rect.size = vs

func _on_viewport_resized() -> void:
	_update_layout()

func to_design(vp_pos: Vector2) -> Vector2:
	# viewport logical pixel -> the fixed 1280x720 design canvas inside the scaled root
	var sc: float = max(layout_scale, 0.0001)
	return (vp_pos - layout_offset) / sc

func _theme_roots() -> Array:
	return [hud_root, menu_root, modal_root, pause_root, squad_pick_root, pick_root, result_root, defeat_root, rankup_root, quest_root, ending_root, lvl_root, story_root, tour_root, photo_root, sysmsg_root, bless_root, caption_label, gate_shop_root, gate_settings_root, gate_inv_root, potion_pop_root, heart_confirm_root, tutorial_ask_root]

func _apply_ui_theme() -> void:
	# 4.5 typography: one serif bold theme on every UI root (device serif family, no font file).
	var th: Theme = Lang.ui_theme()
	for r in _theme_roots():
		if r != null and is_instance_valid(r):
			(r as Control).theme = th

func _bold_number(l: Label) -> void:
	# 4.5: the numbers that matter (HP, gold, level, damage) take the heaviest serif weight.
	if l != null:
		l.add_theme_font_override("font", Lang.serif_font(true))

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

func _mk_panel(parent: Control, pos: Vector2, sz: Vector2, alpha: float = 0.97, border: Color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.45)) -> Panel:
	var p: Panel = Panel.new()
	p.position = pos
	p.size = sz
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.035, 0.055, 0.09, alpha)
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(0.01, 0.02, 0.03, 0.35)
	sb.shadow_size = 8
	p.add_theme_stylebox_override("panel", sb)
	parent.add_child(p)
	return p

func _mk_label(parent: Control, txt: String, pos: Vector2, sz: Vector2, fs: int, col: Color, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l: Label = Label.new()
	l.set_meta("en", txt)
	l.set_meta("al", align)
	l.set_meta("base_fs", fs)
	l.set_meta("base_col", col)
	l.set_meta("base_size", sz)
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

func _reflow_wrap(n: Node) -> void:
	# Labels set to autowrap after their text is assigned keep the unwrapped width they
	# grew to. Put them back into the box they were given so wrapped text stays inside it.
	if n is Label:
		var l: Label = n as Label
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.has_meta("base_size") and not l.has_meta("size_managed") and not (l.get_parent() is Container):
			var bs: Vector2 = l.get_meta("base_size")
			if l.size.x > bs.x + 1.0 or l.size.y > bs.y + 1.0:
				l.custom_minimum_size = Vector2.ZERO
				l.size = bs
	for c in n.get_children():
		_reflow_wrap(c)

func _style_btn(b: Button, bg: Color, border: Color, bw: int = 2) -> void:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(8)
	b.add_theme_stylebox_override("normal", sb)
	var sbp: StyleBoxFlat = StyleBoxFlat.new()
	sbp.bg_color = Color(min(1.0, bg.r + 0.06), min(1.0, bg.g + 0.1), min(1.0, bg.b + 0.12), bg.a)
	sbp.border_color = Color(min(1.0, border.r + 0.2), min(1.0, border.g + 0.2), min(1.0, border.b + 0.2), 0.95)
	sbp.set_border_width_all(bw)
	sbp.set_corner_radius_all(8)
	b.add_theme_stylebox_override("pressed", sbp)
	b.add_theme_stylebox_override("hover", sbp)
	var sbd: StyleBoxFlat = StyleBoxFlat.new()
	sbd.bg_color = Color(0.04, 0.05, 0.07, 0.75)
	sbd.border_color = Color(0.18, 0.24, 0.3, 0.6)
	sbd.set_border_width_all(1)
	sbd.set_corner_radius_all(8)
	b.add_theme_stylebox_override("disabled", sbd)

func _play_click() -> void:
	if main != null and main.audio != null:
		main.audio.play("click", 1.0, 0.45)

func _mk_button(parent: Control, txt: String, pos: Vector2, sz: Vector2, fs: int, cb: Callable, col: Color = BTN_BG) -> Button:
	var b: Button = Button.new()
	b.set_meta("en", txt)
	b.set_meta("base_fs", fs)
	b.text = Lang.t(txt)
	if Lang.is_ar():
		b.text_direction = Control.TEXT_DIRECTION_RTL
	b.position = pos
	b.size = sz
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_color_override("font_color", TEXT_MAIN)
	b.add_theme_color_override("font_pressed_color", TEXT_MAIN)
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_disabled_color", Color(0.6, 0.68, 0.78))
	_style_btn(b, col, NEUTRAL_BORDER, 1)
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

# ---------------- HUD ----------------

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
	gate_label = _mk_label(hud_root, "", Vector2(52, 12), Vector2(520, 24), 14, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	level_label = _mk_label(hud_root, "", Vector2(52, 36), Vector2(520, 22), 12, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_bold_number(level_label)
	hp_bar = _mk_bar(hud_root, Vector2(20, 638), Vector2(330, 24), HP_FILL)
	# 7.1: visible stamina bar (skills drain it, it regenerates over time) and mana bar
	stamina_bar = _mk_bar(hud_root, Vector2(20, 666), Vector2(330, 14), Color(0.45, 0.9, 0.62))
	stamina_bar.set("label_size", 10)
	mana_bar = _mk_bar(hud_root, Vector2(20, 682), Vector2(330, 14), Color(0.45, 0.7, 1.0))
	mana_bar.set("label_size", 10)
	xp_bar = _mk_bar(hud_root, Vector2(20, 698), Vector2(330, 5), NEUTRAL_FILL)
	# 5.0: moved down 38 px to clear the top-centre gate timer
	boss_bar = _mk_bar(hud_root, Vector2(380, 52), Vector2(520, 18), NEUTRAL_FILL)
	boss_bar.set("segments", 3)
	boss_bar.set("border_col", Color(COL_DANGER.r, COL_DANGER.g, COL_DANGER.b, 0.85))
	boss_bar.visible = false
	boss_label = _mk_label(hud_root, "", Vector2(380, 72), Vector2(520, 22), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	boss_label.visible = false
	gold_label = _mk_label(hud_root, "", Vector2(960, 12), Vector2(128, 40), 14, COL_CURRENCY, HORIZONTAL_ALIGNMENT_RIGHT)
	_bold_number(gold_label)
	_mk_button(hud_root, "II", Vector2(1202, 10), Vector2(58, 44), 17, Callable(self, "_on_pause"))
	# 7.0: SET (settings stays reachable even while the job change quest is locked in), SHOP and POTION
	set_hud_btn = _mk_button(hud_root, "SET", Vector2(1092, 10), Vector2(102, 44), 11, Callable(self, "_on_gate_settings"))
	shop_hud_btn = _mk_button(hud_root, "SHOP", Vector2(16, 64), Vector2(90, 38), 12, Callable(self, "_on_gate_shop"))
	shop_hud_btn.add_theme_color_override("font_color", COL_CURRENCY)
	_style_btn(shop_hud_btn, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.7), 1)
	potion_hud_btn = _mk_button(hud_root, "POTION  H0 G0 S0 M0", Vector2(112, 64), Vector2(200, 38), 10, Callable(self, "_on_gate_potion"))
	inv_hud_btn = _mk_button(hud_root, "INV", Vector2(16, 104), Vector2(90, 38), 12, Callable(self, "_on_gate_inventory"))
	wave_label = _mk_label(hud_root, "", Vector2(240, 170), Vector2(800, 88), 48, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	wave_label.modulate.a = 0.0
	toast_label = _mk_label(hud_root, "", Vector2(290, 536), Vector2(700, 34), 16, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER)
	toast_label.modulate.a = 0.0
	tut_label = _mk_label(hud_root, "", Vector2(340, 516), Vector2(600, 30), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	tut_label.visible = false
	# 3.8: guided tutorial card (top center, never blocks touch)
	tut_card = _mk_panel(hud_root, Vector2(300, 120), Vector2(680, 152), 0.9, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85))
	tut_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tut_card.visible = false
	var tstrip: ColorRect = ColorRect.new()
	tstrip.position = Vector2(0, 0)
	tstrip.size = Vector2(680, 4)
	tstrip.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9)
	tstrip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tut_card.add_child(tstrip)
	tut_card_step = _mk_label(tut_card, "", Vector2(18, 10), Vector2(420, 20), 11, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	tut_card_title = _mk_label(tut_card, "", Vector2(18, 30), Vector2(644, 30), 21, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	tut_card_text = _mk_label(tut_card, "", Vector2(18, 62), Vector2(644, 48), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(tut_card_text as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(tut_card_text as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	tut_card_key = _mk_label(tut_card, "", Vector2(18, 116), Vector2(520, 26), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	var tut_skip: Button = _mk_button(tut_card, "SKIP", Vector2(594, 8), Vector2(72, 26), 10, Callable(self, "_on_skip_tut"), Color(0.08, 0.1, 0.14, 0.95))
	tut_skip.add_theme_color_override("font_color", TEXT_MAIN)

# ---------------- MENU ----------------

func _build_menu() -> void:
	menu_root = _mk_root(self)
	# top bar
	_mk_panel(menu_root, Vector2(0, 0), Vector2(1280, 62), 0.94, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.25))
	rank_btn = _mk_button(menu_root, "RANK E", Vector2(16, 9), Vector2(124, 44), 17, Callable(self, "_open_panel").bind("character"), BTN_BG)
	rank_btn.add_theme_color_override("font_color", COL_GATE)
	_style_btn(rank_btn, BTN_BG, Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, 0.7), 1)
	level_menu_label = _mk_label(menu_root, "LEVEL 1", Vector2(152, 7), Vector2(260, 24), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_bold_number(level_menu_label)
	menu_xp_bar = _mk_bar(menu_root, Vector2(152, 38), Vector2(260, 8), NEUTRAL_FILL)
	_mk_label(menu_root, "GATES", Vector2(470, 10), Vector2(340, 42), 30, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	menu_gold_label = _mk_label(menu_root, "GOLD 0", Vector2(880, 6), Vector2(250, 48), 19, COL_CURRENCY, HORIZONTAL_ALIGNMENT_RIGHT)
	_bold_number(menu_gold_label)
	_mk_label(menu_root, "v7.11", Vector2(1116, 18), Vector2(148, 24), 10, Color(0.68, 0.76, 0.86), HORIZONTAL_ALIGNMENT_RIGHT)
	# 6.7: job, tier, kills and bonus points on the hub itself
	menu_job_label = _mk_label(menu_root, "", Vector2(16, 66), Vector2(640, 22), 11, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)

	# lobby chrome: bottom-right GATES button, ACTIVITY button above it, VIEW to turn the camera
	gates_btn = _mk_button(menu_root, "GATES", Vector2(1092, 520), Vector2(176, 96), 27, Callable(self, "_on_gates_btn"), BTN_BG)
	gates_btn.add_theme_color_override("font_color", COL_GATE)
	_style_btn(gates_btn, BTN_BG, Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, 0.85), 2)
	activity_btn = _mk_button(menu_root, "ACTIVITY", Vector2(1092, 356), Vector2(176, 54), 15, Callable(self, "_open_panel").bind("activity"), BTN_BG)
	activity_btn.add_theme_color_override("font_color", TEXT_MAIN)
	rot_btn = _mk_button(menu_root, "VIEW", Vector2(1092, 70), Vector2(176, 38), 12, Callable(self, "_on_hub_rotate"))
	# 7.3: one tidy right-hand column, even gaps, no overlapping labels
	tutorial_btn = _mk_button(menu_root, "TUTORIAL", Vector2(1092, 116), Vector2(176, 54), 14, Callable(self, "_on_tutorial_btn"), BTN_BG)
	milestones_btn = _mk_button(menu_root, "MILESTONES", Vector2(1092, 176), Vector2(176, 54), 12, Callable(self, "_open_panel").bind("milestones"), BTN_BG)
	hunters_btn = _mk_button(menu_root, "HUNTERS", Vector2(1092, 236), Vector2(176, 54), 15, Callable(self, "_open_panel").bind("hunters"), BTN_BG)
	shop_btn = _mk_button(menu_root, "SHOP", Vector2(1092, 296), Vector2(176, 54), 15, Callable(self, "_open_panel").bind("shop"), BTN_BG)
	shop_btn.add_theme_color_override("font_color", COL_CURRENCY)
	_style_btn(shop_btn, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.7), 1)

	hub_hint_label = _mk_label(menu_root, "drag the plaza to walk  ·  walk to a portal", Vector2(668, 66), Vector2(410, 22), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	hub_say_label = _mk_label(menu_root, "", Vector2(18, 556), Vector2(620, 60), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	hub_say_label.modulate.a = 0.0
	hub_near_label = _mk_label(menu_root, "", Vector2(300, 606), Vector2(760, 28), 15, COL_GATE, HORIZONTAL_ALIGNMENT_CENTER)
	menu_toast_label = _mk_label(menu_root, "", Vector2(330, 630), Vector2(620, 24), 12, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER)
	menu_toast_label.modulate.a = 0.0

	# bottom navigation
	var nav: Array = [["STORY", "story"], ["CHARACTER", "character"], ["GEAR", "gear"], ["INVENTORY", "inventory"], ["SQUAD", "shadows"], ["SKILLS", "skills"], ["CODEX", "codex"], ["ACHIEVEMENTS", "achievements"], ["QUESTS", "quests"], ["SETTINGS", "settings"]]
	for i in range(nav.size()):
		var item: Array = nav[i]
		_mk_button(menu_root, str(item[0]), Vector2(10 + i * 125, 654), Vector2(120, 52), 9, Callable(self, "_open_panel").bind(str(item[1])), Color(0.05, 0.085, 0.13, 0.96))
	# 4.6: RESUME GATE prompt - hidden until an unfinished run snapshot exists
	resume_panel = _mk_panel(menu_root, Vector2(380, 92), Vector2(520, 196), 0.97, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.8))
	_add_brackets(resume_panel, Vector2(520, 196), COL_SYSTEM)
	resume_title_label = _mk_label(resume_panel, "RESUME GATE", Vector2(24, 10), Vector2(472, 34), 22, COL_SYSTEM)
	resume_info_label = _mk_label(resume_panel, "", Vector2(24, 44), Vector2(472, 28), 18, TEXT_MAIN)
	_bold_number(resume_info_label)
	resume_wave_label = _mk_label(resume_panel, "", Vector2(24, 72), Vector2(472, 26), 16, COL_SYSTEM)
	resume_sub_label = _mk_label(resume_panel, "Resume from the start of this wave.", Vector2(24, 98), Vector2(472, 22), 12, TEXT_DIM)
	resume_go_btn = _mk_button(resume_panel, "RESUME GATE", Vector2(44, 132), Vector2(262, 48), 17, Callable(self, "_on_resume_run"), BTN_BG)
	resume_go_btn.add_theme_color_override("font_color", COL_SYSTEM)
	resume_go_btn.add_theme_color_override("font_pressed_color", COL_SYSTEM)
	_style_btn(resume_go_btn, BTN_BG, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85), 2)
	resume_discard_btn = _mk_button(resume_panel, "DISCARD", Vector2(322, 132), Vector2(154, 48), 14, Callable(self, "_on_discard_run"), BTN_BG)
	resume_panel.visible = false
	# 4.9: hub card - the daily quest failed, next gate carries the penalty (hidden while none is pending)
	daily_fail_panel = _mk_panel(menu_root, Vector2(16, 92), Vector2(258, 96), 0.94, Color(COL_DANGER.r, COL_DANGER.g, COL_DANGER.b, 0.85))
	daily_fail_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_brackets(daily_fail_panel, Vector2(258, 96), COL_DANGER)
	daily_fail_title = _mk_label(daily_fail_panel, "DAILY QUEST FAILED", Vector2(14, 6), Vector2(230, 26), 14, COL_DANGER, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(daily_fail_panel, "NEXT GATE:  MAX HP -30%", Vector2(14, 34), Vector2(230, 24), 12, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(daily_fail_panel, "ULTIMATE SEALED UNTIL THE FIRST BOSS", Vector2(14, 60), Vector2(230, 24), 10, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	daily_fail_panel.visible = false
	_build_tour_ui()

# ---------------- MODAL PANELS ----------------

func _panel_shell(key: String, title: String) -> Panel:
	var p: Panel = _mk_panel(panel_host, Vector2.ZERO, Vector2(PANEL_W, PANEL_H), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.45))
	p.visible = false
	p.clip_contents = true
	panels[key] = p
	_mk_label(p, title, Vector2(34, 10), Vector2(760, 46), 25, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p, "X", Vector2(PANEL_W - 60.0, 14), Vector2(44, 40), 18, Callable(self, "_close_panels"))
	var line: ColorRect = ColorRect.new()
	line.position = Vector2(34, 60)
	line.size = Vector2(PANEL_W - 68.0, 1)
	line.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(line)
	return p

func _build_modal() -> void:
	modal_root = _mk_root(self)
	modal_root.mouse_filter = Control.MOUSE_FILTER_STOP
	modal_root.visible = false
	var scrim: ColorRect = ColorRect.new()
	scrim.position = Vector2.ZERO
	scrim.size = Vector2(1280, 720)
	scrim.color = Color(0.005, 0.01, 0.02, 0.78)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	modal_root.add_child(scrim)
	panel_host = Control.new()
	panel_host.position = Vector2(PANEL_X, PANEL_Y)
	panel_host.size = Vector2(PANEL_W, PANEL_H)
	panel_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal_root.add_child(panel_host)

	# GATES (gate menu overlay: opened by the GATES button, X closes back to the plaza)
	var p_gates: Panel = _panel_shell("gates", "GATE MENU")
	var gate_names: Array = ["E GOBLIN", "D ICE", "C FIRE", "B SHADOW", "A STORM", "S ECLIPSE", "S TRIAL", "SS CATHEDRAL", "SS FORGE", "SSS ABYSS", "SSS SPIRE", "SSS LABYRINTH", "NATIONAL"]
	var gn: int = main.GATES.size() if main != null else 13
	for i in range(gn):
		var nm: String = str(gate_names[i]) if i < gate_names.size() else "GATE %d" % (i + 1)
		var gcol: int = int(i / 7)
		var grow: int = i % 7
		var gb: Button = _mk_button(p_gates, nm, Vector2(14.0 + float(gcol) * 198.0, 68.0 + float(grow) * 58.0), Vector2(190, 52), 12, Callable(self, "_on_gate_select").bind(i), Color(0.045, 0.07, 0.11, 0.95))
		gb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		gate_btns.append(gb)
	_mk_label(p_gates, "Tap a gate, or walk your hunter to its portal in the plaza.", Vector2(14, 478), Vector2(392, 44), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	gate_detail_rank = _mk_label(p_gates, "E", Vector2(470, 64), Vector2(120, 100), 76, COL_GATE, HORIZONTAL_ALIGNMENT_CENTER)
	gate_detail_name = _mk_label(p_gates, "", Vector2(600, 68), Vector2(560, 50), 18, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(gate_detail_name as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	(gate_detail_name as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gate_detail_boss = _mk_label(p_gates, "", Vector2(600, 120), Vector2(560, 24), 13, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	gate_detail_info = _mk_label(p_gates, "", Vector2(480, 148), Vector2(680, 22), 12, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	gate_detail_elem = _mk_label(p_gates, "", Vector2(480, 172), Vector2(680, 20), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var div: ColorRect = ColorRect.new()
	div.position = Vector2(480, 198)
	div.size = Vector2(690, 1)
	div.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_gates.add_child(div)
	diff_btns.clear()
	var diff_n: int = main.DIFFICULTIES.size() if main != null else 3
	for di in range(diff_n):
		var dname: String = "NORMAL"
		if main != null and di < main.DIFFICULTIES.size():
			dname = str(main.DIFFICULTIES[di]["name"])
		var db: Button = _mk_button(p_gates, dname, Vector2(480 + di * 234, 204), Vector2(222, 44), 14, Callable(self, "_on_difficulty_pick").bind(di))
		diff_btns.append(db)
	endless_btn = _mk_button(p_gates, "ENDLESS: OFF", Vector2(480, 254), Vector2(330, 42), 12, Callable(self, "_on_endless"))
	rush_btn = _mk_button(p_gates, "BOSS RUSH: OFF", Vector2(824, 254), Vector2(346, 42), 12, Callable(self, "_on_rush"))
	ng_btn = _mk_button(p_gates, "NEW GAME+: LOCKED", Vector2(480, 302), Vector2(690, 40), 12, Callable(self, "_on_ng_plus"))
	enter_btn = _mk_button(p_gates, "ENTER GATE", Vector2(480, 348), Vector2(690, 86), 27, Callable(self, "_on_enter"), BTN_BG)
	enter_btn.add_theme_color_override("font_color", COL_GATE)
	_style_btn(enter_btn, BTN_BG, Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, 0.85), 2)
	# 5.9: THE GATE - the solo B-rank instant dungeon (shown once a shadow has been extracted, until the class is set)
	class_gate_btn = _mk_button(p_gates, "THE GATE", Vector2(14, 584), Vector2(392, 46), 14, Callable(self, "_on_class_gate"), Color(0.08, 0.06, 0.14, 0.95))
	class_gate_btn.add_theme_color_override("font_color", Color(0.78, 0.6, 1.0))
	class_gate_btn.visible = false
	# 7.2: the replay entry carries the sub-line "Change your job" under the button (Instinct's copy)
	class_gate_sub = _mk_label(p_gates, "Change your job", Vector2(14, 634), Vector2(392, 18), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_CENTER)
	class_gate_sub.visible = false
	_mk_button(p_gates, "CHALLENGES", Vector2(470, 442), Vector2(150, 42), 10, Callable(self, "_open_panel").bind("challenges"))
	_mk_button(p_gates, "TOWER", Vector2(630, 442), Vector2(140, 42), 10, Callable(self, "_open_panel").bind("tower"))
	_mk_button(p_gates, "TUTORIAL", Vector2(780, 442), Vector2(150, 42), 10, Callable(self, "_on_tutorial_btn"))
	_mk_button(p_gates, "CREDITS", Vector2(940, 442), Vector2(170, 42), 10, Callable(self, "_open_panel").bind("credits"))
	var m4_keys: Array = ["MODES", "SIDE GATES", "BOARD", "ARCHIVE"]
	var m4_pans: Array = ["modes", "side", "board", "archive"]
	for mi4 in range(4):
		_mk_button(p_gates, str(m4_keys[mi4]), Vector2(14 + mi4 * 102, 540), Vector2(96, 36), 8, Callable(self, "_open_panel").bind(str(m4_pans[mi4])), Color(0.06, 0.1, 0.16, 0.95))
	gate_detail_note = _mk_label(p_gates, "", Vector2(480, 492), Vector2(690, 100), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	(gate_detail_note as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(gate_detail_note as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# ACTIVITY HUB (idle rewards; replaced the daily login gift)
	var p_act: Panel = _panel_shell("activity", "ACTIVITY HUB")
	var act_box: Panel = _mk_panel(p_act, Vector2(230, 96), Vector2(740, 258), 0.72, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.25))
	_mk_label(act_box, "TIME ACCUMULATED", Vector2(0, 16), Vector2(740, 22), 13, TEXT_DIM)
	act_time_label = _mk_label(act_box, "0m", Vector2(0, 40), Vector2(740, 74), 56, TEXT_MAIN)
	act_bar = _mk_bar(act_box, Vector2(120, 128), Vector2(500, 18), NEUTRAL_FILL)
	act_reward_label = _mk_label(act_box, "", Vector2(0, 156), Vector2(740, 34), 24, COL_CURRENCY)
	act_cap_label = _mk_label(act_box, "20 gold + 10 EXP an hour  ·  up to 3 days", Vector2(0, 202), Vector2(740, 24), 12, TEXT_DIM)
	act_claim_btn = _mk_button(p_act, "CLAIM REWARD", Vector2(400, 378), Vector2(400, 70), 22, Callable(self, "_on_activity_claim"), BTN_BG)
	act_claim_btn.add_theme_color_override("font_color", COL_CURRENCY)
	_style_btn(act_claim_btn, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.75), 1)

	# CHARACTER
	var p_char: Panel = _panel_shell("character", "CHARACTER")
	stat_pts_label = _mk_label(p_char, "", Vector2(660, 18), Vector2(460, 30), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_RIGHT)
	stat_label = _mk_label(p_char, "", Vector2(30, 78), Vector2(620, 420), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(stat_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var stat_names: Array = ["str", "agi", "vit", "int", "per"]
	var stat_caps: Array = ["+ STR", "+ AGI", "+ VIT", "+ INT", "+ PER"]
	for i in range(5):
		stat_btns[str(stat_names[i])] = _mk_button(p_char, str(stat_caps[i]), Vector2(720, 84 + i * 64), Vector2(420, 56), 19, Callable(self, "_on_add_stat").bind(str(stat_names[i])))
	var stat_legend: Label = _mk_label(p_char, "+ STR  raises attack\n+ AGI  raises speed and crit\n+ VIT  raises health and armor\n+ INT  raises skill power, lowers stamina costs\n+ PER  earlier telegraphs, reveals hidden elites", Vector2(720, 402), Vector2(420, 96), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	stat_legend.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	# gear lines live in a scroll box so a long list never spills past the panel
	var gsc: ScrollContainer = ScrollContainer.new()
	gsc.position = Vector2(30, 508)
	gsc.size = Vector2(1110, 136)
	p_char.add_child(gsc)
	var gvb: VBoxContainer = VBoxContainer.new()
	gvb.custom_minimum_size = Vector2(1084, 0)
	gsc.add_child(gvb)
	gear_label = _mk_label(gvb, "", Vector2.ZERO, Vector2(1084, 100), 12, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	(gear_label as Label).custom_minimum_size = Vector2(1084, 0)
	(gear_label as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(gear_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(gear_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# GEAR
	var p_gear: Panel = _panel_shell("gear", "GEAR")
	_mk_label(p_gear, "EQUIPPED", Vector2(30, 68), Vector2(400, 22), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	var gs_sc: ScrollContainer = ScrollContainer.new()
	gs_sc.position = Vector2(30, 94)
	gs_sc.size = Vector2(600, 152)
	p_gear.add_child(gs_sc)
	var gs_vb: VBoxContainer = VBoxContainer.new()
	gs_vb.custom_minimum_size = Vector2(576, 0)
	gs_sc.add_child(gs_vb)
	gear_sum_label = _mk_label(gs_vb, "", Vector2.ZERO, Vector2(576, 100), 12, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(gear_sum_label as Label).custom_minimum_size = Vector2(576, 0)
	(gear_sum_label as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(gear_sum_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(gear_sum_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_label(p_gear, "SPARE GEAR", Vector2(30, 256), Vector2(400, 22), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	var inv_sc: ScrollContainer = ScrollContainer.new()
	inv_sc.position = Vector2(30, 284)
	inv_sc.size = Vector2(600, 356)
	p_gear.add_child(inv_sc)
	gear_list_vb = VBoxContainer.new()
	gear_list_vb.custom_minimum_size = Vector2(576, 0)
	gear_list_vb.add_theme_constant_override("separation", 4)
	inv_sc.add_child(gear_list_vb)
	var g_slots: Array = ["weapon", "armor", "accessory"]
	var g_tags: Array = ["WEAPON", "ARMOR", "ACCESSORY"]
	for gi in range(3):
		gear_icons.append(_mk_icon(p_gear, Vector2(664, 76 + gi * 46), 40, str(g_slots[gi]), Color(0.3, 0.36, 0.42)))
		_mk_label(p_gear, str(g_tags[gi]), Vector2(712, 76 + gi * 46), Vector2(140, 40), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_gear, "SELECTED", Vector2(664, 224), Vector2(120, 20), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	gear_sel_icon = _mk_icon(p_gear, Vector2(664, 246), 44, "weapon", Color(0.3, 0.36, 0.42))
	_mk_button(p_gear, "EQUIP", Vector2(880, 70), Vector2(290, 44), 12, Callable(self, "_on_gear_equip"))
	_mk_button(p_gear, "SELL", Vector2(880, 120), Vector2(290, 44), 12, Callable(self, "_on_gear_sell"))
	gear_forge_btn = _mk_button(p_gear, "FORGE", Vector2(880, 170), Vector2(290, 44), 12, Callable(self, "_on_gear_forge"), BTN_BG)
	gear_forge_btn.add_theme_color_override("font_color", COL_CURRENCY)
	_style_btn(gear_forge_btn, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.75), 1)
	loadout_btns.clear()
	loadout_btns.append(_mk_button(p_gear, "W1: DAGGER", Vector2(880, 224), Vector2(290, 46), 11, Callable(self, "_on_loadout_pick").bind(0)))
	loadout_btns.append(_mk_button(p_gear, "W2: LONGSWORD", Vector2(880, 276), Vector2(290, 46), 11, Callable(self, "_on_loadout_pick").bind(1)))
	_mk_button(p_gear, "ARTIFACT SETS", Vector2(880, 332), Vector2(290, 44), 12, Callable(self, "_open_panel").bind("artifacts"), BTN_BG)
	_mk_button(p_gear, "SELL COMMONS", Vector2(880, 388), Vector2(290, 44), 11, Callable(self, "_on_gear_sell_commons"))

	# INVENTORY (7.1): items, gear, potions, quest items, weapons and the blade collection
	var p_inv: Panel = _panel_shell("inventory", "INVENTORY")
	_build_inventory_body(p_inv, "menu")

	# SQUAD (7.3): tap a shadow row to select it; Choose Team / Choose Leader open tap lists
	var p_sh: Panel = _panel_shell("shadows", "SQUAD")
	var sh_sc: ScrollContainer = ScrollContainer.new()
	sh_sc.position = Vector2(24, 70)
	sh_sc.size = Vector2(660, 380)
	sh_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p_sh.add_child(sh_sc)
	squad_list_vb = VBoxContainer.new()
	squad_list_vb.custom_minimum_size = Vector2(636, 0)
	squad_list_vb.add_theme_constant_override("separation", 5)
	sh_sc.add_child(squad_list_vb)
	_mk_label(p_sh, "SELECTED SHADOW", Vector2(24, 458), Vector2(660, 18), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	shadows_label = _mk_label(p_sh, "", Vector2(24, 480), Vector2(660, 168), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(shadows_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(shadows_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(p_sh, "CHOOSE TEAM", Vector2(720, 70), Vector2(450, 44), 13, Callable(self, "_on_squad_team"), BTN_BG)
	squad_leader_btn = _mk_button(p_sh, "CHOOSE LEADER", Vector2(720, 122), Vector2(450, 44), 13, Callable(self, "_on_squad_leader"), BTN_BG)
	squad_leader_btn.add_theme_color_override("font_color", TEXT_MAIN)
	_mk_button(p_sh, "UPGRADE", Vector2(720, 174), Vector2(450, 42), 12, Callable(self, "_on_squad_upgrade"))
	squad_evo_btn = _mk_button(p_sh, "EVOLVE", Vector2(720, 224), Vector2(450, 42), 12, Callable(self, "_on_squad_evolve"), BTN_BG)
	squad_evo_btn.add_theme_color_override("font_color", COL_CURRENCY)
	_style_btn(squad_evo_btn, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.75), 1)
	_mk_button(p_sh, "UPGRADE SQUAD", Vector2(720, 274), Vector2(450, 42), 12, Callable(self, "_on_squad_up"))
	squad_train_btn = _mk_button(p_sh, "TRAIN SHADOWS", Vector2(720, 324), Vector2(450, 42), 12, Callable(self, "_on_squad_train"), BTN_BG)
	squad_train_btn.add_theme_color_override("font_color", COL_CURRENCY)
	squad_army_btn = _mk_button(p_sh, "ARMY LEVEL", Vector2(720, 374), Vector2(450, 42), 12, Callable(self, "_on_squad_army"), BTN_BG)
	squad_army_btn.add_theme_color_override("font_color", COL_CURRENCY)
	squad_help_label = _mk_label(p_sh, "", Vector2(720, 428), Vector2(450, 26), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)

	# SKILLS
	var p_sk: Panel = _panel_shell("skills", "SKILLS")
	var sk_sc: ScrollContainer = ScrollContainer.new()
	sk_sc.position = Vector2(24, 84)
	sk_sc.size = Vector2(1156, 556)
	sk_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p_sk.add_child(sk_sc)
	var sk_vb: VBoxContainer = VBoxContainer.new()
	sk_vb.custom_minimum_size = Vector2(1132, 0)
	sk_vb.add_theme_constant_override("separation", 6)
	sk_sc.add_child(sk_vb)
	if main != null:
		for i in range(main.SKILL_IDS.size()):
			var sid: String = str(main.SKILL_IDS[i])
			var row: Panel = _mk_panel(sk_vb, Vector2.ZERO, Vector2(1132, 80), 0.72, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22))
			row.custom_minimum_size = Vector2(1132, 80)
			skill_icons[sid] = _mk_icon(row, Vector2(10, 16), 48, "skill_" + sid, Color(0.8, 0.86, 0.9))
			skill_row_name[sid] = _mk_label(row, "", Vector2(68, 4), Vector2(300, 24), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
			skill_row_lv[sid] = _mk_label(row, "", Vector2(376, 6), Vector2(110, 22), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
			skill_row_cd[sid] = _mk_label(row, "", Vector2(492, 6), Vector2(120, 22), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
			skill_row_desc[sid] = _mk_label(row, "", Vector2(68, 30), Vector2(710, 44), 9, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
			(skill_row_desc[sid] as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			(skill_row_desc[sid] as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
			skill_row_bar[sid] = _mk_bar(row, Vector2(624, 13), Vector2(150, 8), NEUTRAL_FILL)
			skill_rune_btns[sid] = _mk_button(row, "RUNE", Vector2(800, 6), Vector2(312, 30), 10, Callable(self, "_on_skill_rune").bind(sid))
			skill_btns[sid] = _mk_button(row, "UPGRADE", Vector2(800, 42), Vector2(312, 30), 10, Callable(self, "_on_skill_up").bind(sid))

	# CODEX
	var p_cx: Panel = _panel_shell("codex", "CODEX")
	_mk_label(p_cx, "STORY", Vector2(30, 64), Vector2(400, 22), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	var sc1: ScrollContainer = ScrollContainer.new()
	sc1.position = Vector2(30, 90)
	sc1.size = Vector2(730, 550)
	p_cx.add_child(sc1)
	codex_story = _mk_label(sc1, "", Vector2.ZERO, Vector2(706, 300), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(codex_story as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(codex_story as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(codex_story as Label).custom_minimum_size = Vector2(706, 300)
	(codex_story as Label).set_meta("size_managed", true)
	_mk_label(p_cx, "PROFILE", Vector2(790, 64), Vector2(300, 22), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	var cx_sc: ScrollContainer = ScrollContainer.new()
	cx_sc.position = Vector2(790, 90)
	cx_sc.size = Vector2(380, 550)
	p_cx.add_child(cx_sc)
	var cx_vb: VBoxContainer = VBoxContainer.new()
	cx_vb.custom_minimum_size = Vector2(356, 0)
	cx_sc.add_child(cx_vb)
	codex_stats = _mk_label(cx_vb, "", Vector2.ZERO, Vector2(356, 100), 12, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(codex_stats as Label).custom_minimum_size = Vector2(356, 0)
	(codex_stats as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(codex_stats as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(codex_stats as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# ACHIEVEMENTS
	var p_ac: Panel = _panel_shell("achievements", "ACHIEVEMENTS")
	ach_header = _mk_label(p_ac, "", Vector2(700, 18), Vector2(420, 30), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_RIGHT)
	var asc: ScrollContainer = ScrollContainer.new()
	asc.position = Vector2(30, 70)
	asc.size = Vector2(1140, 566)
	p_ac.add_child(asc)
	var avb: VBoxContainer = VBoxContainer.new()
	avb.custom_minimum_size = Vector2(1112, 0)
	avb.add_theme_constant_override("separation", 4)
	asc.add_child(avb)
	if main != null:
		for ai in range(main.ACHIEVEMENTS.size()):
			var al: Label = _mk_label(avb, "", Vector2.ZERO, Vector2(1108, 28), 12, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
			al.custom_minimum_size = Vector2(1108, 22)
			al.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ach_rows.append(al)

	# QUESTS
	var p_qu: Panel = _panel_shell("quests", "DAILY QUESTS")
	for qi in range(3):
		var qr: Panel = _mk_panel(p_qu, Vector2(30, 90 + qi * 98), Vector2(1140, 84), 0.72, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.25))
		var qn: Label = _mk_label(qr, "", Vector2(18, 6), Vector2(700, 28), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
		var qbar = _mk_bar(qr, Vector2(18, 42), Vector2(740, 22), NEUTRAL_FILL)
		var qp: Label = _mk_label(qr, "", Vector2(780, 38), Vector2(340, 32), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_RIGHT)
		quest_rows.append({"name": qn, "bar": qbar, "prog": qp})
	quest_fail_label = _mk_label(p_qu, "", Vector2(36, 63), Vector2(1128, 22), 13, COL_DANGER, HORIZONTAL_ALIGNMENT_LEFT)
	quest_info_label = _mk_label(p_qu, "", Vector2(30, 388), Vector2(1140, 88), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	(quest_info_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(quest_info_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_claim_btn = _mk_button(p_qu, "CLAIM REWARD", Vector2(440, 496), Vector2(320, 48), 16, Callable(self, "_on_claim"), BTN_BG)
	quest_claim_btn.add_theme_color_override("font_color", COL_CURRENCY)
	_style_btn(quest_claim_btn, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.75), 1)

	# CHALLENGES
	var p_ch: Panel = _panel_shell("challenges", "CHALLENGES")
	var kinds: Array = ["daily", "weekly", "blitz", "nohit"]
	for ci in range(kinds.size()):
		var kind: String = str(kinds[ci])
		var crow: Panel = _mk_panel(p_ch, Vector2(30, 92 + ci * 100), Vector2(1140, 84), 0.72, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.25))
		var ttl: Label = _mk_label(crow, "", Vector2(18, 6), Vector2(800, 26), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
		var dsc: Label = _mk_label(crow, "", Vector2(18, 32), Vector2(860, 44), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
		(dsc as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(dsc as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
		var btn: Button = _mk_button(crow, "START", Vector2(900, 16), Vector2(210, 50), 14, Callable(self, "_on_challenge").bind(kind))
		challenge_rows[kind] = {"title": ttl, "desc": dsc, "btn": btn}

	# SETTINGS
	var p_st: Panel = _panel_shell("settings", "SETTINGS")
	settings_views.append(_build_settings_view(p_st, true))

	# ACCESSIBILITY (3.8)
	var p_acc: Panel = _panel_shell("access", "ACCESSIBILITY")
	_mk_button(p_acc, "BACK", Vector2(PANEL_W - 164.0, 14), Vector2(92, 40), 12, Callable(self, "_open_panel").bind("settings"))
	access_views.append(_build_access_view(p_acc))

	# OPTIONS
	var p_op: Panel = _panel_shell("options", "OPTIONS")
	opt_btns["shake"] = _mk_button(p_op, "SCREEN SHAKE: ON", Vector2(30, 82), Vector2(370, 46), 13, Callable(self, "_on_toggle").bind("shake"))
	opt_btns["dmg_numbers"] = _mk_button(p_op, "DAMAGE NUMBERS: ON", Vector2(415, 82), Vector2(370, 46), 13, Callable(self, "_on_toggle").bind("dmg_numbers"))
	opt_btns["auto_quality"] = _mk_button(p_op, "AUTO QUALITY: ON", Vector2(800, 82), Vector2(370, 46), 13, Callable(self, "_on_toggle").bind("auto_quality"))
	opt_btns["haptics"] = _mk_button(p_op, "VIBRATION: ON", Vector2(30, 140), Vector2(370, 46), 13, Callable(self, "_on_toggle").bind("haptics"))
	opt_btns["fps_cap"] = _mk_button(p_op, "FPS CAP: 60", Vector2(415, 140), Vector2(370, 46), 13, Callable(self, "_on_toggle").bind("fps_cap"))
	_mk_label(p_op, "Auto quality drops to LOW when the frame rate stays under 23 FPS.", Vector2(30, 196), Vector2(1140, 22), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_op, "CONTROLS", Vector2(30, 236), Vector2(300, 24), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	ctl_label = _mk_label(p_op, "", Vector2(30, 266), Vector2(1140, 340), 12, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(ctl_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(ctl_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# STORY CAMPAIGN (manhwa chapters: mission -> scene -> reward)
	var p_story: Panel = _panel_shell("story", "STORY CAMPAIGN")
	story_hint_label = _mk_label(p_story, "", Vector2(28, 62), Vector2(760, 18), 10, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	story_prog_label = _mk_label(p_story, "", Vector2(800, 62), Vector2(370, 18), 10, TEXT_MAIN, HORIZONTAL_ALIGNMENT_RIGHT)
	var ssc: ScrollContainer = ScrollContainer.new()
	ssc.position = Vector2(22, 86)
	ssc.size = Vector2(420, 550)
	p_story.add_child(ssc)
	var svb: VBoxContainer = VBoxContainer.new()
	svb.custom_minimum_size = Vector2(396, 0)
	svb.add_theme_constant_override("separation", 4)
	ssc.add_child(svb)
	var ch_count: int = main.STORY_CAMPAIGN.size() if main != null else 0
	for si in range(ch_count):
		var sb: Button = _mk_button(svb, "CH %d" % (si + 1), Vector2.ZERO, Vector2(392, 38), 12, Callable(self, "_on_story_select").bind(si), Color(0.045, 0.07, 0.11, 0.95))
		sb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		sb.clip_text = true
		sb.custom_minimum_size = Vector2(392, 38)
		story_ch_btns.append(sb)
	story_detail_title = _mk_label(p_story, "", Vector2(464, 84), Vector2(706, 64), 21, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(story_detail_title as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(story_detail_title as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_detail_mission = _mk_label(p_story, "", Vector2(464, 152), Vector2(706, 56), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(story_detail_mission as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(story_detail_mission as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var sys_box: Panel = _mk_panel(p_story, Vector2(464, 214), Vector2(706, 164), 0.6, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.5))
	story_detail_sys_box = sys_box
	story_detail_sys = _mk_label(sys_box, "", Vector2(16, 10), Vector2(674, 144), 13, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	(story_detail_sys as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(story_detail_sys as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_detail_reward = _mk_label(p_story, "", Vector2(464, 390), Vector2(706, 26), 12, COL_CURRENCY, HORIZONTAL_ALIGNMENT_LEFT)
	story_play_btn = _mk_button(p_story, "PLAY SCENE", Vector2(464, 420), Vector2(706, 70), 20, Callable(self, "_on_story_play"), BTN_BG)
	story_prog_bar = _mk_bar(p_story, Vector2(464, 500), Vector2(706, 8), NEUTRAL_FILL)

	# STORY SCENE READER (3.5: scene art panel, typewriter text, chapter complete card)
	var p_scene: Panel = _panel_shell("storyscene", "STORY")
	story_scene_prog = _mk_label(p_scene, "", Vector2(760, 14), Vector2(360, 36), 12, TEXT_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	story_art = Control.new()
	story_art.set_script(StoryArtScript)
	story_art.position = Vector2(32, 86)
	story_art.size = Vector2(340, 360)
	p_scene.add_child(story_art)
	p_scene.move_child(story_art, 0)
	var scene_box: Panel = _mk_panel(p_scene, Vector2(392, 86), Vector2(776, 360), 0.55, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.5))
	story_scene_speaker = _mk_label(scene_box, "", Vector2(22, 12), Vector2(732, 30), 16, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	story_scene_text = _mk_label(scene_box, "", Vector2(22, 50), Vector2(732, 296), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(story_scene_text as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(story_scene_text as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_scene_next_btn = _mk_button(p_scene, "NEXT", Vector2(392, 470), Vector2(400, 86), 23, Callable(self, "_on_overlay_next"), BTN_BG)
	_mk_button(p_scene, "CLOSE", Vector2(820, 484), Vector2(220, 56), 14, Callable(self, "_on_overlay_close"))
	_mk_label(p_scene, "Tap CONTINUE to reveal the line, then again to move on.", Vector2(34, 466), Vector2(330, 110), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)

	# TRIAL TOWER (3.5: 50-floor map grid)
	var p_tw: Panel = _panel_shell("tower", "TRIAL TOWER")
	tower_label = _mk_label(p_tw, "", Vector2(60, 86), Vector2(1080, 66), 21, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(tower_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	tower_map = Control.new()
	tower_map.set_script(TowerMapScript)
	tower_map.position = Vector2(64, 158)
	tower_map.size = Vector2(1072, 182)
	p_tw.add_child(tower_map)
	_mk_label(p_tw, "Cyan = cleared   ·   Gold = current floor   ·   Purple + diamond = boss floor (every 5th)   ·   Dark = locked", Vector2(64, 346), Vector2(1072, 16), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	tower_info = _mk_label(p_tw, "", Vector2(60, 370), Vector2(1080, 110), 12, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(tower_info as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(tower_info as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tower_enter_btn = _mk_button(p_tw, "ENTER TOWER", Vector2(440, 492), Vector2(320, 66), 22, Callable(self, "_on_tower_enter"), BTN_BG)
	tower_enter_btn.add_theme_color_override("font_color", COL_GATE)
	_style_btn(tower_enter_btn, BTN_BG, Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, 0.85), 2)

	# 4.0 Part 2: SHOP
	var p_shop: Panel = _panel_shell("shop", "SHOP")
	_mk_label(p_shop, "Spend gold, Shades, Traces and Abyssal shards. Two copies of a weapon let you equip it in both W1 and W2.", Vector2(30, 62), Vector2(1140, 18), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	for si in range(6):
		var srow: Panel = _mk_panel(p_shop, Vector2(30, 86 + si * 72), Vector2(1140, 64), 0.72, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22))
		var slbl: Label = _mk_label(srow, "", Vector2(14, 6), Vector2(860, 52), 10, COL_CURRENCY, HORIZONTAL_ALIGNMENT_LEFT)
		(slbl as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(slbl as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
		shop_labels.append(slbl)
		var sbtn: Button = _mk_button(srow, "BUY", Vector2(900, 12), Vector2(220, 40), 12, Callable(self, "_on_shop_buy").bind(si), BTN_BG)
		sbtn.add_theme_color_override("font_color", COL_CURRENCY)
		_style_btn(sbtn, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.75), 1)
		shop_btns.append(sbtn)

	# 4.0 Part 2: HUNTERS
	var p_hu: Panel = _panel_shell("hunters", "HUNTERS")
	hunters_label = _mk_label(p_hu, "", Vector2(30, 72), Vector2(398, 540), 10, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(hunters_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(hunters_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# 7.11: live 3D preview of the selected hunter (real model, colours, signature gear and weapon)
	var hp_cont: SubViewportContainer = SubViewportContainer.new()
	hp_cont.position = Vector2(442, 78)
	hp_cont.size = Vector2(300, 296)
	hp_cont.stretch = true
	hp_cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_hu.add_child(hp_cont)
	hunter_prev_vp = SubViewport.new()
	hunter_prev_vp.size = Vector2i(300, 296)
	hunter_prev_vp.own_world_3d = true
	hunter_prev_vp.transparent_bg = true
	hunter_prev_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	hp_cont.add_child(hunter_prev_vp)
	hunter_prev_holder = Node3D.new()
	hunter_prev_vp.add_child(hunter_prev_holder)
	hunter_prev_cam = Camera3D.new()
	hunter_prev_cam.fov = 30.0
	hunter_prev_cam.position = Vector3(1.0, 1.3, 3.2)
	hunter_prev_vp.add_child(hunter_prev_cam)
	hunter_prev_cam.look_at(Vector3(0.0, 1.02, 0.0), Vector3.UP)
	var hp_light: DirectionalLight3D = DirectionalLight3D.new()
	hp_light.rotation_degrees = Vector3(-34, 30, 0)
	hp_light.light_energy = 1.3
	hunter_prev_vp.add_child(hp_light)
	var hp_rim: DirectionalLight3D = DirectionalLight3D.new()
	hp_rim.rotation_degrees = Vector3(-10, 210, 0)
	hp_rim.light_energy = 0.7
	hp_rim.light_color = Color(0.6, 0.8, 1.0)
	hunter_prev_vp.add_child(hp_rim)
	var hp_world: WorldEnvironment = WorldEnvironment.new()
	var hp_env: Environment = Environment.new()
	hp_env.background_mode = Environment.BG_COLOR
	hp_env.background_color = Color(0.03, 0.04, 0.08)
	hp_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	hp_env.ambient_light_color = Color(0.55, 0.62, 0.8)
	hp_env.ambient_light_energy = 0.7
	hp_world.environment = hp_env
	hunter_prev_vp.add_child(hp_world)
	hunter_prev_info = _mk_label(p_hu, "", Vector2(442, 380), Vector2(302, 250), 10, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(hunter_prev_info as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(hunter_prev_info as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	team_btns.clear()
	for ti in range(3):
		team_btns.append(_mk_button(p_hu, "TEAM %d" % (ti + 1), Vector2(760, 76 + ti * 56), Vector2(410, 46), 12, Callable(self, "_on_hunter_team").bind(ti)))
	hunter_play_btn = _mk_button(p_hu, "PLAY AS: JINWOO", Vector2(760, 250), Vector2(410, 50), 13, Callable(self, "_on_hunter_play"), BTN_BG)
	hunter_play_btn.add_theme_color_override("font_color", TEXT_MAIN)
	var hu_help: Label = _mk_label(p_hu, "Team members give you a SUPPORT skill in a gate (SUPPORT button on the right, or key H). Playing as a hunter changes your look, weapon and element, and turns weapon swap off for that run.", Vector2(760, 316), Vector2(410, 270), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	hu_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hu_help.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	# 4.0 Part 2: MILESTONES
	var p_ms: Panel = _panel_shell("milestones", "MONARCH MILESTONES")
	milestones_label = _mk_label(p_ms, "", Vector2(30, 72), Vector2(780, 540), 12, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(milestones_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(milestones_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	milestone_claim_btn = _mk_button(p_ms, "CLAIM REWARDS", Vector2(830, 90), Vector2(300, 58), 15, Callable(self, "_on_claim_milestones"), BTN_BG)
	milestone_claim_btn.add_theme_color_override("font_color", COL_CURRENCY)
	_style_btn(milestone_claim_btn, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.75), 1)
	var ms_help: Label = _mk_label(p_ms, "Milestones track your whole career: shadows, weapons, hunters, gates, tower, rank and the ultimate. Rewards pay in gold, Shades, Traces, Abyssal shards and artifact pieces.", Vector2(830, 168), Vector2(300, 280), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	ms_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ms_help.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	# 4.0 Part 2: ARTIFACTS
	var p_art: Panel = _panel_shell("artifacts", "ARTIFACT SETS")
	art_label = _mk_label(p_art, "", Vector2(30, 72), Vector2(1140, 540), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(art_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(art_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(p_art, "BACK TO GEAR", Vector2(PANEL_W - 212.0, 14), Vector2(138, 40), 11, Callable(self, "_open_panel").bind("gear"))

	# 4.0 Part 3: EXTRA MODES
	var p_md: Panel = _panel_shell("modes", "EXTRA MODES")
	var msc: ScrollContainer = ScrollContainer.new()
	msc.position = Vector2(24, 86)
	msc.size = Vector2(1152, 556)
	p_md.add_child(msc)
	var mvb: VBoxContainer = VBoxContainer.new()
	mvb.custom_minimum_size = Vector2(1130, 0)
	mvb.add_theme_constant_override("separation", 5)
	msc.add_child(mvb)
	if main != null:
		for mi2 in range(main.MODES_LIST.size()):
			var mdef: Dictionary = main.MODES_LIST[mi2]
			var mid: String = str(mdef.get("id", ""))
			var mrow: Panel = _mk_panel(mvb, Vector2.ZERO, Vector2(1130, 72), 0.72, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22))
			mrow.custom_minimum_size = Vector2(1130, 72)
			var mtl: Label = _mk_label(mrow, "", Vector2(14, 4), Vector2(860, 24), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
			var mds: Label = _mk_label(mrow, "", Vector2(14, 26), Vector2(860, 44), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
			mds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			mds.vertical_alignment = VERTICAL_ALIGNMENT_TOP
			var mbt: Button = _mk_button(mrow, "START", Vector2(910, 12), Vector2(206, 48), 13, Callable(self, "_on_mode_go").bind(mid))
			modes_rows[mid] = {"title": mtl, "desc": mds, "btn": mbt}

	# 4.0 Part 3: SIDE GATES & ENDGAME
	var p_sd: Panel = _panel_shell("side", "SIDE GATES & ENDGAME")
	var ssc2: ScrollContainer = ScrollContainer.new()
	ssc2.position = Vector2(24, 86)
	ssc2.size = Vector2(1152, 556)
	p_sd.add_child(ssc2)
	var svb2: VBoxContainer = VBoxContainer.new()
	svb2.custom_minimum_size = Vector2(1130, 0)
	svb2.add_theme_constant_override("separation", 5)
	ssc2.add_child(svb2)
	if main != null:
		for si2 in range(main.SIDE_LIST.size()):
			var sdef: Dictionary = main.SIDE_LIST[si2]
			var sid2: String = str(sdef.get("id", ""))
			var srow2: Panel = _mk_panel(svb2, Vector2.ZERO, Vector2(1130, 76), 0.72, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22))
			srow2.custom_minimum_size = Vector2(1130, 76)
			var stl: Label = _mk_label(srow2, "", Vector2(14, 4), Vector2(860, 24), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
			var sds: Label = _mk_label(srow2, "", Vector2(14, 26), Vector2(860, 48), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
			sds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sds.vertical_alignment = VERTICAL_ALIGNMENT_TOP
			var sbt: Button = _mk_button(srow2, "START", Vector2(910, 14), Vector2(206, 48), 13, Callable(self, "_on_mode_go").bind(sid2))
			sbt.add_theme_color_override("font_color", COL_GATE)
			_style_btn(sbt, BTN_BG, Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, 0.7), 1)
			side_rows[sid2] = {"title": stl, "desc": sds, "btn": sbt}

	# 4.0 Part 3: QUEST BOARD
	var p_bd: Panel = _panel_shell("board", "QUEST BOARD")
	board_head_label = _mk_label(p_bd, "", Vector2(30, 62), Vector2(1140, 18), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	for qi2 in range(6):
		var brow: Panel = _mk_panel(p_bd, Vector2(30, 88 + qi2 * 78), Vector2(1140, 70), 0.72, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.25))
		var btl: Label = _mk_label(brow, "", Vector2(16, 6), Vector2(620, 26), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
		var bpr: Label = _mk_label(brow, "", Vector2(16, 34), Vector2(620, 26), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
		var brw: Label = _mk_label(brow, "", Vector2(656, 20), Vector2(260, 30), 11, COL_CURRENCY, HORIZONTAL_ALIGNMENT_LEFT)
		var bbtn: Button = _mk_button(brow, "CLAIM", Vector2(924, 12), Vector2(200, 46), 12, Callable(self, "_on_board_claim").bind(qi2))
		board_rows.append({"title": btl, "prog": bpr, "reward": brw, "btn": bbtn})

	# 4.0 Part 3: HUNTER ARCHIVE
	var p_ar: Panel = _panel_shell("archive", "HUNTER ARCHIVE")
	var asc2: ScrollContainer = ScrollContainer.new()
	asc2.position = Vector2(24, 88)
	asc2.size = Vector2(336, 540)
	p_ar.add_child(asc2)
	var avb2: VBoxContainer = VBoxContainer.new()
	avb2.custom_minimum_size = Vector2(312, 0)
	avb2.add_theme_constant_override("separation", 4)
	asc2.add_child(avb2)
	if main != null:
		for ai2 in range(main.ARCHIVE_LIST.size()):
			var adef: Dictionary = main.ARCHIVE_LIST[ai2]
			var ab: Button = _mk_button(avb2, str(adef.get("who", "")) + " - " + str(adef.get("title", "")), Vector2.ZERO, Vector2(308, 44), 10, Callable(self, "_on_archive_select").bind(ai2), Color(0.045, 0.07, 0.11, 0.95))
			ab.custom_minimum_size = Vector2(308, 44)
			ab.clip_text = true
			archive_btns.append(ab)
	archive_title = _mk_label(p_ar, "", Vector2(380, 88), Vector2(790, 34), 19, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	archive_text = _mk_label(p_ar, "", Vector2(380, 128), Vector2(790, 350), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	archive_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	archive_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	archive_reward = _mk_label(p_ar, "", Vector2(380, 488), Vector2(790, 24), 12, COL_CURRENCY, HORIZONTAL_ALIGNMENT_LEFT)
	archive_read_btn = _mk_button(p_ar, "READ STORY", Vector2(380, 520), Vector2(360, 66), 17, Callable(self, "_on_archive_read"), BTN_BG)

	# CREDITS
	var p_cr: Panel = _panel_shell("credits", "CREDITS")
	credits_body = _mk_label(p_cr, "", Vector2(40, 74), Vector2(1120, 550), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(credits_body as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(credits_body as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reflow_wrap(panel_host)

func _build_settings_view(p_parent: Control, extras: bool) -> Dictionary:
	var w: Dictionary = {}
	var qbtns: Dictionary = {}
	_mk_label(p_parent, "GRAPHICS", Vector2(30, 70), Vector2(300, 24), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "QUALITY", Vector2(30, 102), Vector2(110, 36), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var qs: Array = ["VERY LOW", "LOW", "MEDIUM", "HIGH"]
	for i in range(4):
		qbtns[str(qs[i])] = _mk_button(p_parent, str(qs[i]), Vector2(140 + i * 104, 98), Vector2(96, 40), 11, Callable(self, "_on_quality").bind(str(qs[i])))
	w["quality"] = qbtns
	_mk_label(p_parent, "VERY LOW is flat and fastest. HIGH adds real shadows, 2K textures, cel shading and ink outlines.", Vector2(30, 140), Vector2(620, 18), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	w["glow"] = _mk_button(p_parent, "GLOW", Vector2(30, 164), Vector2(140, 38), 11, Callable(self, "_on_toggle").bind("glow"))
	w["shadows"] = _mk_button(p_parent, "SHADOWS", Vector2(178, 164), Vector2(140, 38), 11, Callable(self, "_on_toggle").bind("shadows"))
	w["particles"] = _mk_button(p_parent, "PARTICLES", Vector2(326, 164), Vector2(140, 38), 11, Callable(self, "_on_toggle").bind("particles"))
	_mk_label(p_parent, "RESOLUTION", Vector2(30, 218), Vector2(140, 36), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_parent, "-", Vector2(180, 214), Vector2(56, 38), 17, Callable(self, "_on_res").bind(-1))
	w["res_label"] = _mk_label(p_parent, "85%", Vector2(240, 214), Vector2(110, 38), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(p_parent, "+", Vector2(354, 214), Vector2(56, 38), 17, Callable(self, "_on_res").bind(1))
	_mk_label(p_parent, "CAMERA", Vector2(30, 266), Vector2(140, 36), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	w["cam_btn"] = _mk_button(p_parent, "THIRD PERSON", Vector2(180, 262), Vector2(260, 38), 11, Callable(self, "_on_toggle").bind("camera"))
	_mk_label(p_parent, "VIEW", Vector2(30, 312), Vector2(140, 36), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	w["fp_btn"] = _mk_button(p_parent, "FP VIEW: BLADE", Vector2(180, 308), Vector2(300, 38), 10, Callable(self, "_on_toggle").bind("fp_view"))
	_mk_label(p_parent, "FIELD OF VIEW", Vector2(30, 358), Vector2(140, 36), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_parent, "-", Vector2(180, 354), Vector2(56, 38), 17, Callable(self, "_on_fov").bind(-1))
	w["fov_label"] = _mk_label(p_parent, "62", Vector2(240, 354), Vector2(110, 38), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(p_parent, "+", Vector2(354, 354), Vector2(56, 38), 17, Callable(self, "_on_fov").bind(1))
	w["lang_en"] = _mk_button(p_parent, "ENGLISH", Vector2(30, 404), Vector2(126, 40), 11, Callable(self, "_on_lang_set").bind("en"))
	w["lang_ar"] = _mk_button(p_parent, "العربية", Vector2(164, 404), Vector2(126, 40), 11, Callable(self, "_on_lang_set").bind("ar"))
	w["arise_prompt_btn"] = _mk_button(p_parent, "ARISE PROMPT: WORLD", Vector2(310, 404), Vector2(270, 40), 10, Callable(self, "_on_toggle").bind("arise_prompt"))
	if extras:
		_mk_button(p_parent, "MORE OPTIONS", Vector2(30, 456), Vector2(240, 40), 11, Callable(self, "_open_panel").bind("options"))
		_mk_button(p_parent, "ACCESSIBILITY", Vector2(278, 456), Vector2(222, 40), 11, Callable(self, "_open_panel").bind("access"))
		_mk_button(p_parent, "CREDITS", Vector2(30, 508), Vector2(240, 40), 11, Callable(self, "_open_panel").bind("credits"))
	else:
		_mk_button(p_parent, "ACCESSIBILITY", Vector2(30, 456), Vector2(260, 40), 11, Callable(self, "_on_pause_access"))
	_mk_label(p_parent, "AUDIO", Vector2(620, 70), Vector2(300, 24), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "SFX VOLUME", Vector2(620, 102), Vector2(260, 28), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	w["sfx_slider"] = _mk_slider(p_parent, Vector2(620, 132), Vector2(340, 28), "sfx")
	w["sfx_val"] = _mk_label(p_parent, "80", Vector2(970, 130), Vector2(100, 28), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "MUSIC VOLUME", Vector2(620, 172), Vector2(260, 28), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	w["music_slider"] = _mk_slider(p_parent, Vector2(620, 202), Vector2(340, 28), "music")
	w["music_val"] = _mk_label(p_parent, "45", Vector2(970, 200), Vector2(100, 28), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "SYSTEM", Vector2(620, 250), Vector2(300, 24), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	if extras:
		backup_btn = _mk_button(p_parent, "BACKUP SAVE", Vector2(620, 278), Vector2(260, 38), 11, Callable(self, "_on_backup"))
		restore_btn = _mk_button(p_parent, "RESTORE BACKUP", Vector2(896, 278), Vector2(274, 38), 11, Callable(self, "_on_restore"))
		export_btn = _mk_button(p_parent, "EXPORT SAVE", Vector2(620, 322), Vector2(260, 38), 11, Callable(self, "_on_export"), BTN_BG)
		import_btn = _mk_button(p_parent, "IMPORT SAVE", Vector2(896, 322), Vector2(274, 38), 11, Callable(self, "_on_import"), BTN_BG)
		reset_btn = _mk_button(p_parent, "RESET SAVE", Vector2(620, 366), Vector2(260, 38), 11, Callable(self, "_on_reset"), BTN_BG)
		reset_btn.add_theme_color_override("font_color", COL_DANGER)
		_style_btn(reset_btn, BTN_BG, Color(COL_DANGER.r, COL_DANGER.g, COL_DANGER.b, 0.7), 1)
		w["info"] = _mk_label(p_parent, "", Vector2(620, 414), Vector2(550, 210), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	else:
		w["info"] = _mk_label(p_parent, "", Vector2(620, 280), Vector2(550, 210), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	(w["info"] as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(w["info"] as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(w["info"] as Label).text = Lang.t("GATES v7.11 - richer textures with glowing runes and flare, distinct hunter, shadow and boss looks, full canon hunter roster.")
	return w

# ---------------- 3.8: ACCESSIBILITY ----------------

func _build_access_view(p_parent: Control) -> Dictionary:
	var w: Dictionary = {}
	_mk_label(p_parent, "TEXT SIZE", Vector2(30, 72), Vector2(300, 24), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	var tbtns: Dictionary = {}
	w["text_size"] = tbtns
	var ts_opts: Array = [["small", "SMALL"], ["normal", "NORMAL"], ["large", "LARGE"]]
	for i in range(3):
		tbtns[str(ts_opts[i][0])] = _mk_button(p_parent, "TEXT: " + str(ts_opts[i][1]), Vector2(30 + i * 182, 102), Vector2(170, 42), 11, Callable(self, "_on_acc_set").bind("text_size", str(ts_opts[i][0])))
	_mk_label(p_parent, "COLOUR / CONTRAST", Vector2(30, 154), Vector2(420, 24), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	var cbtns: Dictionary = {}
	w["contrast"] = cbtns
	var c_opts: Array = [["off", "OFF"], ["high", "HIGH CONTRAST"], ["colorblind", "COLOURBLIND"]]
	for i in range(3):
		cbtns[str(c_opts[i][0])] = _mk_button(p_parent, str(c_opts[i][1]), Vector2(30 + i * 182, 184), Vector2(170, 42), 10, Callable(self, "_on_acc_set").bind("contrast", str(c_opts[i][0])))
	w["reduce_motion"] = _mk_button(p_parent, "REDUCE MOTION: OFF", Vector2(30, 240), Vector2(534, 44), 12, Callable(self, "_on_toggle").bind("reduce_motion"))
	w["captions"] = _mk_button(p_parent, "AUDIO CAPTIONS: OFF", Vector2(30, 292), Vector2(534, 44), 12, Callable(self, "_on_toggle").bind("captions"))
	w["screen_reader"] = _mk_button(p_parent, "SCREEN READER: OFF", Vector2(30, 344), Vector2(534, 44), 12, Callable(self, "_on_toggle").bind("screen_reader"))
	var rml: Label = _mk_label(p_parent, "Reduce Motion turns off screen shake, camera sway, boss-intro drift, the FOV punch and panel slide animations.", Vector2(30, 398), Vector2(534, 120), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	rml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rml.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_mk_label(p_parent, "TOUCH CONTROLS", Vector2(630, 72), Vector2(420, 24), 13, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(p_parent, "BUTTON SIZE", Vector2(630, 104), Vector2(170, 36), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_parent, "-", Vector2(806, 102), Vector2(56, 38), 17, Callable(self, "_on_acc_step").bind("btn_size", -1))
	w["btn_size_val"] = _mk_label(p_parent, "100%", Vector2(868, 102), Vector2(110, 38), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(p_parent, "+", Vector2(986, 102), Vector2(56, 38), 17, Callable(self, "_on_acc_step").bind("btn_size", 1))
	_mk_label(p_parent, "BUTTON OPACITY", Vector2(630, 154), Vector2(170, 36), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(p_parent, "-", Vector2(806, 152), Vector2(56, 38), 17, Callable(self, "_on_acc_step").bind("btn_opacity", -1))
	w["btn_opacity_val"] = _mk_label(p_parent, "100%", Vector2(868, 152), Vector2(110, 38), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	_mk_button(p_parent, "+", Vector2(986, 152), Vector2(56, 38), 17, Callable(self, "_on_acc_step").bind("btn_opacity", 1))
	w["left_handed"] = _mk_button(p_parent, "LEFT-HANDED: OFF", Vector2(630, 206), Vector2(540, 44), 12, Callable(self, "_on_toggle").bind("left_handed"))
	w["hold_attack"] = _mk_button(p_parent, "HOLD ATTACK: OFF", Vector2(630, 258), Vector2(540, 44), 12, Callable(self, "_on_toggle").bind("hold_attack"))
	w["haptics"] = _mk_button(p_parent, "VIBRATION: ON", Vector2(630, 310), Vector2(540, 44), 12, Callable(self, "_on_toggle").bind("haptics"))
	var fsl: Label = _mk_label(p_parent, "FLASH SAFETY: GATES never uses strobes or harsh full-screen flashes; every effect is a soft fade. Reduce Motion also removes the FOV punch.", Vector2(630, 366), Vector2(540, 84), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	fsl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fsl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var hol: Label = _mk_label(p_parent, "Hold Attack: keep the ATTACK button (or SPACE / J) held to strike again and again. Left-handed swaps the stick and the attack cluster.", Vector2(630, 456), Vector2(540, 84), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	hol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hol.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	return w

func _on_acc_set(key: String, val: Variant) -> void:
	if main == null:
		return
	main.bump_event("settings_touch")
	main.set_acc_option(key, val)

func _on_acc_step(key: String, d: int) -> void:
	if main == null:
		return
	main.bump_event("settings_touch")
	main.step_acc_option(key, d)

func _on_tutorial_btn() -> void:
	if menu_shield > 0.0 or main == null:
		return
	_close_panels()
	main.start_tutorial_gate()

func _build_tour_ui() -> void:
	tour_root = _mk_root(self)
	tour_root.z_index = 20
	tour_card = _mk_panel(tour_root, Vector2(330, 62), Vector2(620, 112), 0.92, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85))
	tour_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tour_card.visible = false
	tour_card_step = _mk_label(tour_card, "", Vector2(16, 8), Vector2(500, 20), 11, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	tour_card_text = _mk_label(tour_card, "", Vector2(16, 28), Vector2(588, 74), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	var tour_skip: Button = _mk_button(tour_card, "SKIP", Vector2(544, 6), Vector2(64, 24), 10, Callable(self, "_on_skip_tour"), Color(0.08, 0.1, 0.14, 0.95))
	tour_skip.add_theme_color_override("font_color", TEXT_MAIN)
	(tour_card_text as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(tour_card_text as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	# highlight frame pieces sit on the menu layer so they hug the real buttons
	tour_hl = []
	for i in range(4):
		var cr: ColorRect = ColorRect.new()
		cr.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95)
		cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cr.visible = false
		menu_root.add_child(cr)
		tour_hl.append(cr)

# ---------------- OVERLAYS ----------------

func _build_overlays() -> void:
	# PAUSE
	pause_root = _mk_root(self)
	pause_root.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_root.visible = false
	var pscrim: ColorRect = ColorRect.new()
	pscrim.position = Vector2.ZERO
	pscrim.size = Vector2(1280, 720)
	pscrim.color = Color(0.005, 0.01, 0.02, 0.78)
	pscrim.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_root.add_child(pscrim)
	pause_panel = _mk_panel(pause_root, Vector2(430, 108), Vector2(420, 504), 0.98, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.5))
	_mk_label(pause_root, "PAUSED", Vector2(430, 124), Vector2(420, 44), 28, COL_SYSTEM)
	_mk_label(pause_root, "The gate waits for you.", Vector2(430, 168), Vector2(420, 24), 12, TEXT_DIM)
	_mk_button(pause_root, "RESUME", Vector2(490, 204), Vector2(300, 56), 21, Callable(self, "_on_resume"), BTN_BG)
	_mk_button(pause_root, "SETTINGS", Vector2(490, 270), Vector2(300, 48), 16, Callable(self, "_on_pause_settings"))
	_mk_button(pause_root, "PHOTO MODE", Vector2(490, 328), Vector2(300, 48), 16, Callable(self, "_on_photo_mode"), BTN_BG)
	var abandon_btn: Button = _mk_button(pause_root, "ABANDON GATE", Vector2(490, 386), Vector2(300, 48), 16, Callable(self, "_on_abandon"), BTN_BG)
	abandon_btn.add_theme_color_override("font_color", COL_DANGER)
	_style_btn(abandon_btn, BTN_BG, Color(COL_DANGER.r, COL_DANGER.g, COL_DANGER.b, 0.7), 1)
	_mk_label(pause_root, "Abandoning returns you to the hub with no rewards.", Vector2(430, 448), Vector2(420, 40), 11, TEXT_DIM)
	# 4.0 Part 2: photo mode overlay (hides the HUD and UI; tap to exit)
	photo_root = _mk_root(self)
	photo_root.mouse_filter = Control.MOUSE_FILTER_STOP
	photo_root.visible = false
	var ph_bg: ColorRect = ColorRect.new()
	ph_bg.position = Vector2.ZERO
	ph_bg.size = Vector2(1280, 720)
	ph_bg.color = Color(0, 0, 0, 0.0)
	ph_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	photo_root.add_child(ph_bg)
	var ph_lbl: Label = _mk_label(photo_root, "PHOTO MODE  -  TAP TO EXIT", Vector2(340, 676), Vector2(600, 28), 13, Color(TEXT_MAIN.r, TEXT_MAIN.g, TEXT_MAIN.b, 0.92))
	ph_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_settings_panel = _mk_panel(pause_root, Vector2(PANEL_X, PANEL_Y), Vector2(PANEL_W, PANEL_H), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.45))
	pause_settings_panel.visible = false
	pause_settings_panel.clip_contents = true
	_mk_label(pause_settings_panel, "SETTINGS", Vector2(34, 10), Vector2(760, 46), 25, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(pause_settings_panel, "X", Vector2(PANEL_W - 60.0, 14), Vector2(44, 40), 18, Callable(self, "_close_pause_settings"))
	var psl: ColorRect = ColorRect.new()
	psl.position = Vector2(34, 60)
	psl.size = Vector2(PANEL_W - 68.0, 1)
	psl.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22)
	psl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_settings_panel.add_child(psl)
	settings_views.append(_build_settings_view(pause_settings_panel, false))
	# 3.8: accessibility inside pause
	acc_pause_panel = _mk_panel(pause_root, Vector2(PANEL_X, PANEL_Y), Vector2(PANEL_W, PANEL_H), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.45))
	acc_pause_panel.visible = false
	acc_pause_panel.clip_contents = true
	_mk_label(acc_pause_panel, "ACCESSIBILITY", Vector2(34, 10), Vector2(760, 46), 25, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(acc_pause_panel, "BACK", Vector2(PANEL_W - 164.0, 14), Vector2(92, 40), 12, Callable(self, "_on_pause_access_back"))
	_mk_button(acc_pause_panel, "X", Vector2(PANEL_W - 60.0, 14), Vector2(44, 40), 18, Callable(self, "_close_pause_access"))
	var psl2: ColorRect = ColorRect.new()
	psl2.position = Vector2(34, 60)
	psl2.size = Vector2(PANEL_W - 68.0, 1)
	psl2.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22)
	psl2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	acc_pause_panel.add_child(psl2)
	access_views.append(_build_access_view(acc_pause_panel))

	# RANK UP (System window)
	rankup_root = _mk_root(self)
	rankup_root.visible = false
	rankup_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var rdim: ColorRect = ColorRect.new()
	rdim.position = Vector2.ZERO
	rdim.size = Vector2(1280, 720)
	rdim.color = Color(0.01, 0.02, 0.04, 0.74)
	rdim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rankup_root.add_child(rdim)
	rankup_panel = _mk_panel(rankup_root, Vector2(340, 140), Vector2(600, 440), 0.97, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85))
	rankup_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_brackets(rankup_panel, Vector2(600, 440), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	_mk_label(rankup_root, "[ SYSTEM ]", Vector2(340, 156), Vector2(600, 30), 18, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9))
	_mk_label(rankup_root, "R A N K   U P", Vector2(340, 190), Vector2(600, 54), 40, TEXT_MAIN)
	rankup_letter_label = _mk_label(rankup_root, "D", Vector2(340, 238), Vector2(600, 190), 150, COL_GATE)
	rankup_letter_label.add_theme_color_override("font_shadow_color", Color(COL_GATE.r * 0.4, COL_GATE.g * 0.3, COL_GATE.b * 0.45, 0.5))
	rankup_letter_label.add_theme_constant_override("shadow_offset_y", 5)
	rankup_letter_label.add_theme_constant_override("shadow_outline_size", 12)
	rankup_sub_label = _mk_label(rankup_root, "", Vector2(340, 438), Vector2(600, 40), 22, TEXT_MAIN)
	_mk_label(rankup_root, "REWARD: +1 STAT POINT", Vector2(340, 480), Vector2(600, 30), 16, TEXT_MAIN)
	_mk_label(rankup_root, "tap to continue", Vector2(340, 524), Vector2(600, 24), 13, TEXT_DIM)
	rankup_root.gui_input.connect(Callable(self, "_rankup_input"))

	# DAILY QUEST REWARD window
	quest_root = _mk_root(self)
	quest_root.visible = false
	quest_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var qdim: ColorRect = ColorRect.new()
	qdim.position = Vector2.ZERO
	qdim.size = Vector2(1280, 720)
	qdim.color = Color(0.01, 0.02, 0.04, 0.74)
	qdim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quest_root.add_child(qdim)
	var qp: Panel = _mk_panel(quest_root, Vector2(340, 120), Vector2(600, 480), 0.97, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9))
	qp.mouse_filter = Control.MOUSE_FILTER_STOP
	_add_brackets(qp, Vector2(600, 480), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	_mk_label(quest_root, "[ SYSTEM ]", Vector2(340, 136), Vector2(600, 30), 18, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9))
	_mk_label(quest_root, "DAILY QUEST COMPLETE", Vector2(340, 168), Vector2(600, 44), 30, TEXT_MAIN)
	quest_body = _mk_label(quest_root, "", Vector2(390, 222), Vector2(500, 260), 17, TEXT_MAIN)
	quest_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	quest_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(quest_root, "CLAIM", Vector2(490, 510), Vector2(300, 60), 22, Callable(self, "_on_quest_claim"), BTN_BG)

	# LEVEL UP toast
	lvl_root = _mk_root(self)
	lvl_root.visible = false
	lvl_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lvl_panel = _mk_panel(lvl_root, Vector2(24, 104), Vector2(360, 88), 0.92, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9))
	(lvl_panel as Panel).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_brackets(lvl_panel, Vector2(360, 88), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	_mk_label(lvl_root, "[ SYSTEM ] LEVEL UP", Vector2(44, 112), Vector2(330, 20), 12, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
	lvl_label = _mk_label(lvl_root, "LEVEL 2", Vector2(44, 132), Vector2(330, 34), 26, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	_bold_number(lvl_label)
	lvl_sub_label = _mk_label(lvl_root, "", Vector2(44, 166), Vector2(330, 18), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)

	# RESULT
	result_root = _mk_root(self)
	result_root.visible = false
	result_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var rscrim: ColorRect = ColorRect.new()
	rscrim.position = Vector2.ZERO
	rscrim.size = Vector2(1280, 720)
	rscrim.color = Color(0.005, 0.01, 0.02, 0.66)
	rscrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_root.add_child(rscrim)
	var rp: Panel = _mk_panel(result_root, Vector2(320, 40), Vector2(640, 640), 0.98, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.5))
	rp.clip_contents = true
	result_title = _mk_label(rp, "GATE CLEARED", Vector2(20, 18), Vector2(600, 54), 36, COL_SYSTEM)
	var r_sc: ScrollContainer = ScrollContainer.new()
	r_sc.position = Vector2(30, 88)
	r_sc.size = Vector2(580, 440)
	rp.add_child(r_sc)
	var r_vb: VBoxContainer = VBoxContainer.new()
	r_vb.custom_minimum_size = Vector2(556, 0)
	r_sc.add_child(r_vb)
	result_body = _mk_label(r_vb, "", Vector2(0, 0), Vector2(556, 100), 16, TEXT_MAIN)
	result_body.custom_minimum_size = Vector2(556, 0)
	result_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_mk_button(rp, "RETURN TO HUB", Vector2(160, 544), Vector2(320, 62), 21, Callable(self, "_on_return_hub"), BTN_BG)

	# DEFEAT
	defeat_root = _mk_root(self)
	defeat_root.visible = false
	defeat_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var dscrim: ColorRect = ColorRect.new()
	dscrim.position = Vector2.ZERO
	dscrim.size = Vector2(1280, 720)
	dscrim.color = Color(0.005, 0.01, 0.02, 0.66)
	dscrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	defeat_root.add_child(dscrim)
	var dp: Panel = _mk_panel(defeat_root, Vector2(390, 150), Vector2(500, 420), 0.98, Color(COL_DANGER.r, COL_DANGER.g, COL_DANGER.b, 0.5))
	defeat_title = _mk_label(dp, "YOU FELL", Vector2(20, 22), Vector2(460, 60), 40, COL_DANGER)
	defeat_body = _mk_label(dp, "The gate pushed you back.\nGear and level are safe.", Vector2(36, 104), Vector2(428, 186), 17, TEXT_MAIN)
	_mk_button(dp, "RETURN TO HUB", Vector2(90, 300), Vector2(320, 62), 21, Callable(self, "_on_return_hub"), BTN_BG)

	# ENDING
	ending_root = _mk_root(self)
	ending_root.visible = false
	ending_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var edim: ColorRect = ColorRect.new()
	edim.position = Vector2.ZERO
	edim.size = Vector2(1280, 720)
	edim.color = Color(0.005, 0.01, 0.03, 0.9)
	edim.mouse_filter = Control.MOUSE_FILTER_STOP
	ending_root.add_child(edim)
	var ep: Panel = _mk_panel(ending_root, Vector2(120, 30), Vector2(1040, 660), 0.97, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9))
	_add_brackets(ep, Vector2(1040, 660), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	_mk_label(ending_root, "[ SYSTEM ]", Vector2(120, 42), Vector2(1040, 26), 16, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9))
	_mk_label(ending_root, "THE SYSTEM ACKNOWLEDGES ITS MONARCH", Vector2(120, 70), Vector2(1040, 44), 28, TEXT_MAIN)
	_mk_label(ending_root, "FINAL CHAPTER  -  ECLIPSE THRONE CLEARED", Vector2(120, 112), Vector2(1040, 24), 14, TEXT_MAIN)
	ending_body = _mk_label(ending_root, "", Vector2(160, 146), Vector2(960, 440), 16, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	ending_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	ending_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_button(ending_root, "CONTINUE", Vector2(490, 606), Vector2(300, 58), 21, Callable(self, "_on_ending_continue"), BTN_BG)

func show_ending() -> void:
	if ending_root == null:
		return
	if ending_body != null:
		ending_body.text = Lang.ending_body()
	ending_root.visible = true
	ending_root.modulate.a = 0.0
	var tw: Tween = ending_root.create_tween()
	tw.tween_property(ending_root, "modulate:a", 1.0, 0.35)
	if main != null and main.audio != null:
		main.audio.play("rankup", 1.0, 0.85)
	_dbg("[GATES] ENDING")

func _on_ending_continue() -> void:
	if ending_root == null:
		return
	ending_root.visible = false
	if main != null:
		main._check_rank_up_and_show()

# ---------------- 3.8: captions / tutorial / tour ----------------

func _build_caption_layer() -> void:
	caption_label = Label.new()
	caption_label.position = Vector2(330, 66)
	caption_label.size = Vector2(620, 34)
	caption_label.add_theme_font_size_override("font_size", 16)
	caption_label.add_theme_color_override("font_color", TEXT_MAIN)
	caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption_label.visible = false
	caption_label.z_index = 30
	scaled_root.add_child(caption_label)

func show_caption(txt: String) -> void:
	if caption_label == null:
		return
	caption_label.text = Lang.t(txt)
	if main != null and main.has_method("acc_text_mult"):
		caption_label.add_theme_font_size_override("font_size", max(10, int(round(16.0 * main.acc_text_mult()))))
	caption_label.visible = true
	caption_label.modulate.a = 1.0
	caption_t = 2.4

func apply_accessibility() -> void:
	if main == null:
		return
	var st: Dictionary = main.settings()
	var mult: float = main.acc_text_mult()
	var contrast: String = main.acc_contrast()
	var high: bool = contrast == "high"
	for r in lang_roots:
		if r != null and is_instance_valid(r):
			_apply_acc_tree(r, mult, high)
	if hp_bar != null:
		hp_bar.set("fill_col", main.hp_fill_color(1.0))
	if vig_mat != null:
		vig_mat.set_shader_parameter("close", vig_close)
	if hud_canvas != null:
		hud_canvas.queue_redraw()

func _apply_acc_tree(n: Node, mult: float, high: bool) -> void:
	if n is Label:
		var l: Label = n as Label
		if l.has_meta("base_fs"):
			var bfs: int = int(l.get_meta("base_fs"))
			l.add_theme_font_size_override("font_size", max(8, int(round(float(bfs) * mult))))
		if l.has_meta("base_col"):
			var bc: Color = l.get_meta("base_col")
			if high:
				l.add_theme_color_override("font_color", bc.lerp(Color(1.0, 1.0, 1.0), 0.55))
			else:
				l.add_theme_color_override("font_color", bc)
	elif n is Button:
		var b: Button = n as Button
		if b.has_meta("base_fs"):
			var bbf: int = int(b.get_meta("base_fs"))
			b.add_theme_font_size_override("font_size", max(8, int(round(float(bbf) * mult))))
	for c in n.get_children():
		_apply_acc_tree(c, mult, high)

func set_tutorial_card(title: String, text: String, key_hint: String, n: int, total: int) -> void:
	if tut_card == null:
		return
	tut_card.visible = true
	tut_card_step.text = Lang.t("TUTORIAL  %d / %d" % [n, max(total - 1, 1)])
	tut_card_title.text = Lang.t(title)
	tut_card_text.text = Lang.t(text)
	tut_card_key.text = Lang.t(key_hint)
	# keep the text-size accessibility setting on the card labels
	if main != null:
		var mm: float = main.acc_text_mult()
		if mm > 1.02:
			tut_card_title.add_theme_font_size_override("font_size", int(round(21.0 * mm)))
			tut_card_text.add_theme_font_size_override("font_size", int(round(14.0 * mm)))
			tut_card_key.add_theme_font_size_override("font_size", int(round(13.0 * mm)))

func hide_tutorial_card() -> void:
	if tut_card != null:
		tut_card.visible = false

func set_tour_card(text: String, btn: String, n: int, total: int) -> void:
	if tour_card == null:
		return
	tour_card.visible = true
	if btn != "":
		tour_card_step.text = Lang.t("HUB TOUR %d / %d  -  TAP %s" % [n, total, btn])
	else:
		tour_card_step.text = Lang.t("HUB TOUR %d / %d" % [n, total])
	tour_card_text.text = Lang.t(text)
	tour_pulse = 0.0
	tour_auto_t = 0.0

func hide_tour_card() -> void:
	if tour_card != null:
		tour_card.visible = false
	for cr in tour_hl:
		if cr != null and is_instance_valid(cr):
			(cr as ColorRect).visible = false

func _tour_target_control() -> Control:
	if main == null or not main.tutorial_active or main.tutorial_mode != "hub":
		return null
	var step: int = int(main.tutorial_hub_step)
	if step < 0 or step >= main.TUT_HUB.size():
		return null
	var bname: String = str((main.TUT_HUB[step] as Dictionary).get("btn", ""))
	if bname == "":
		return null
	if bname == "GATES" and gates_btn != null:
		return gates_btn
	for c in menu_root.get_children():
		if c is Button and c.has_meta("en") and str(c.get_meta("en")) == bname:
			return c
	return null

func _place_tour_box(r: Rect2, a: float) -> void:
	if tour_hl.size() < 4:
		return
	var off: float = 5.0
	var th: float = 4.0
	var rects: Array = [
		Rect2(r.position.x - off, r.position.y - off, r.size.x + off * 2.0, th),
		Rect2(r.position.x - off, r.end.y + off - th, r.size.x + off * 2.0, th),
		Rect2(r.position.x - off, r.position.y - off, th, r.size.y + off * 2.0),
		Rect2(r.end.x + off - th, r.position.y - off, th, r.size.y + off * 2.0)
	]
	for i in range(4):
		var cr: ColorRect = tour_hl[i]
		cr.visible = true
		cr.position = rects[i].position
		cr.size = rects[i].size
		cr.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, a)

func _update_tour_overlay(delta: float) -> void:
	if tour_card == null:
		return
	if not tour_card.visible:
		for cr in tour_hl:
			if cr != null and is_instance_valid(cr) and (cr as ColorRect).visible:
				(cr as ColorRect).visible = false
		return
	tour_pulse += delta
	if main != null and main.tutorial_active and main.tutorial_mode == "hub" and main.state == "menu" and menu_root.visible and not modal_root.visible:
		var hs: int = int(main.tutorial_hub_step)
		if hs >= 0 and hs < main.TUT_HUB.size():
			var hd: Dictionary = main.TUT_HUB[hs]
			if hd.has("auto"):
				tour_auto_t += delta
				if tour_auto_t >= float(hd["auto"]):
					tour_auto_t = 0.0
					if main.has_method("tut_hub_advance"):
						main.tut_hub_advance()
	var a: float = 0.5 + 0.4 * (0.5 + 0.5 * sin(tour_pulse * 5.0))
	var tc: Control = _tour_target_control()
	if tc != null and is_instance_valid(tc) and menu_root.visible and not modal_root.visible:
		_place_tour_box(Rect2(tc.position, tc.size), a)
	else:
		for cr in tour_hl:
			if cr != null and is_instance_valid(cr):
				(cr as ColorRect).visible = false

# ---------------- SCREEN SWITCHES ----------------

func show_menu() -> void:
	if story_root != null:
		story_root.visible = false
	if sysmsg_panel != null:
		sysmsg_panel.visible = false
	story_scene_active = false
	story_scene_done = false
	hide_blessings()
	hud_root.visible = false
	vig_layer.visible = false
	bg_layer.visible = true
	menu_root.visible = true
	modal_root.visible = false
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false
	hud_settings_mode = false
	if gate_shop_root != null:
		gate_shop_root.visible = false
	if gate_settings_root != null:
		gate_settings_root.visible = false
	if gate_inv_root != null:
		gate_inv_root.visible = false
	if potion_pop_root != null:
		potion_pop_root.visible = false
	if class_offer_node != null and is_instance_valid(class_offer_node):
		class_offer_node.visible = false
	photo_on = false
	if photo_root != null:
		photo_root.visible = false
	result_root.visible = false
	defeat_root.visible = false
	rankup_root.visible = false
	rankup_active = false
	quest_root.visible = false
	if ending_root != null:
		ending_root.visible = false
	if lvl_root != null:
		lvl_root.visible = false
	hub_drag_id = -1
	attack_hold_id = -1
	if tutorial_ask_root != null:
		tutorial_ask_root.visible = false
	if main == null or not main.tutorial_active or main.tutorial_mode != "hub":
		hide_tour_card()
	_close_panels()
	refresh_menu()
	refresh_settings()
	fade_in()

func show_hud() -> void:
	if tut_label != null:
		tut_label.visible = false
	menu_root.visible = false
	modal_root.visible = false
	if pick_root != null:
		pick_root.visible = false
	pick_mode = ""
	pick_ctx = ""
	bg_layer.visible = false
	hud_root.visible = true
	photo_on = false
	if photo_root != null:
		photo_root.visible = false
	vig_layer.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false
	hud_settings_mode = false
	if gate_shop_root != null:
		gate_shop_root.visible = false
	if gate_settings_root != null:
		gate_settings_root.visible = false
	if gate_inv_root != null:
		gate_inv_root.visible = false
	if potion_pop_root != null:
		potion_pop_root.visible = false
	if acc_pause_panel != null:
		acc_pause_panel.visible = false
	result_root.visible = false
	defeat_root.visible = false
	rankup_root.visible = false
	rankup_active = false
	quest_root.visible = false
	joy_id = -1
	joy_knob = Vector2.ZERO
	look_id = -1
	attack_hold_id = -1
	hub_rot_id = -1
	say_t = 0.0
	if hub_say_label != null:
		hub_say_label.modulate.a = 0.0
	vig_close = 0.0
	vig_close_t = 0.0
	if vig_mat != null:
		vig_mat.set_shader_parameter("close", 0.0)
	if lvl_root != null:
		lvl_root.visible = false
	hide_blessings()
	fade_in()

# ---------------- REFRESH ----------------

func refresh_menu() -> void:
	if main == null:
		return
	var s: Dictionary = main.save
	rank_btn.text = Lang.t("RANK %s" % main.rank_display())
	level_menu_label.text = Lang.t("LEVEL %d" % int(s["level"]))
	menu_xp_bar.set_values(float(s["xp"]), float(main.xp_needed(int(s["level"]))), "")
	menu_gold_label.text = Lang.t("GOLD %d" % int(s["gold"]))
	if menu_job_label != null:
		menu_job_label.text = main.job_line_text()
	if diff_btns.size() > 0:
		var di: int = main.difficulty_index()
		for bi in range(diff_btns.size()):
			var db2: Button = diff_btns[bi]
			var dsel: bool = bi == di
			var dc: Color = TEXT_MAIN if di == 0 else COL_DANGER
			if dsel:
				_style_btn(db2, Color(0.05, 0.11, 0.17, 0.96), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9) if bi == 0 else Color(COL_DANGER.r, COL_DANGER.g, COL_DANGER.b, 0.9), 2)
			else:
				_style_btn(db2, BTN_BG, NEUTRAL_BORDER, 1)
			db2.add_theme_color_override("font_color", dc if dsel else TEXT_DIM)
			db2.add_theme_color_override("font_pressed_color", dc)
	if endless_btn != null:
		var eon: bool = bool(s.get("endless", false))
		endless_btn.text = Lang.t("ENDLESS: %s" % ("ON" if eon else "OFF"))
		var ec: Color = COL_SYSTEM if eon else TEXT_MAIN
		endless_btn.add_theme_color_override("font_color", ec)
		endless_btn.add_theme_color_override("font_pressed_color", ec)
	if rush_btn != null:
		var ron: bool = bool(s.get("boss_rush", false))
		rush_btn.text = Lang.t("BOSS RUSH: %s" % ("ON" if ron else "OFF"))
		var rc: Color = COL_DANGER if ron else TEXT_MAIN
		rush_btn.add_theme_color_override("font_color", rc)
		rush_btn.add_theme_color_override("font_pressed_color", rc)
	if ng_btn != null:
		if not main.ng_plus_unlocked():
			ng_btn.text = Lang.t("NEW GAME+: LOCKED")
			ng_btn.add_theme_color_override("font_color", Color(0.68, 0.76, 0.85))
			ng_btn.add_theme_color_override("font_pressed_color", Color(0.68, 0.76, 0.85))
		else:
			var ngn: int = main.ng_plus()
			ng_btn.text = Lang.t("NEW GAME+ %d" % ngn) if ngn > 0 else Lang.t("NEW GAME+: OFF")
			var nc: Color = COL_SYSTEM if ngn > 0 else TEXT_MAIN
			ng_btn.add_theme_color_override("font_color", nc)
			ng_btn.add_theme_color_override("font_pressed_color", nc)
	var short_names: Array = ["E GOBLIN", "D ICE", "C FIRE", "B SHADOW", "A STORM", "S ECLIPSE", "S TRIAL", "SS CATHEDRAL", "SS FORGE", "SSS ABYSS", "SSS SPIRE", "SSS LABYRINTH", "NATIONAL"]
	for i in range(gate_btns.size()):
		var b: Button = gate_btns[i]
		if i >= main.GATES.size():
			b.visible = false
			continue
		b.visible = true
		var acc: Color = main.GATES[i]["accent"]
		var sel: bool = i == main.selected_gate
		var unlocked: bool = main.gate_unlocked(i)
		var label: String = str(short_names[i]) if i < short_names.size() else str(main.GATES[i]["name"])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if not unlocked:
			b.text = Lang.t(label + "  [LOCKED]")
			_style_btn(b, Color(0.03, 0.04, 0.06, 0.92), Color(0.2, 0.26, 0.32, 0.5), 1)
			b.add_theme_color_override("font_color", Color(0.6, 0.68, 0.78))
			b.add_theme_color_override("font_pressed_color", Color(0.6, 0.68, 0.78))
			b.add_theme_color_override("font_disabled_color", Color(0.6, 0.68, 0.78))
			continue
		b.text = Lang.t(label)
		var bg: Color = Color(0.11, 0.08, 0.19, 0.95) if sel else Color(0.04, 0.065, 0.1, 0.92)
		var bd: Color = Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, 0.95) if sel else Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, 0.3)
		_style_btn(b, bg, bd, 3 if sel else 1)
		b.add_theme_color_override("font_color", Color(1, 1, 1) if sel else TEXT_MAIN)
		b.add_theme_color_override("font_pressed_color", COL_GATE)
		b.add_theme_color_override("font_disabled_color", Color(0.6, 0.68, 0.78))
	var g: Dictionary = main.GATES[main.selected_gate]
	var acc2: Color = COL_GATE
	gate_detail_rank.text = Lang.t(str(g["rank"]))
	gate_detail_rank.add_theme_font_size_override("font_size", 36 if str(g["rank"]).length() >= 4 else 76)
	gate_detail_rank.add_theme_color_override("font_color", acc2)
	gate_detail_name.text = Lang.t(str(g["name"]))
	gate_detail_boss.text = Lang.t("Boss: %s" % str(g["boss"]))
	gate_detail_info.text = Lang.t("WAVES %d  ·  %dg  ·  %d EXP  ·  CLEARED %d" % [(g["waves"] as Array).size(), int(g["reward_gold"]), int(g["reward_xp"]), int(s["clears"][main.selected_gate])])
	var gel_u: String = Combat.gate_element(main.selected_gate)
	if gate_detail_elem != null:
		if gel_u != "none":
			gate_detail_elem.text = Lang.t("ELEMENT %s  ·  WEAK TO %s  ·  RESISTS %s" % [Combat.element_name(gel_u), Combat.element_name(Combat.weak_of(gel_u)), Combat.element_name(Combat.resist_of(gel_u))])
		else:
			gate_detail_elem.text = ""
	var locked: bool = not main.gate_unlocked(main.selected_gate)
	var note: String = ""
	if locked:
		note = "LOCKED - " + main.gate_lock_reason(main.selected_gate)
	else:
		note = "Clear %d waves, then fell %s." % [(g["waves"] as Array).size(), str(g["boss"])]
	gate_detail_note.text = Lang.t(note)
	enter_btn.disabled = locked
	enter_btn.text = Lang.t("LOCKED" if locked else "ENTER GATE")
	if class_gate_btn != null:
		var cg_first: bool = main.class_gate_available()
		var cg_retake: bool = main.has_method("class_gate_retake_available") and main.class_gate_retake_available()
		class_gate_btn.visible = cg_first or cg_retake
		class_gate_btn.text = Lang.t("THE GATE  -  RANK B, SOLO" if cg_first else "REPLAY THE GATE")
		if class_gate_sub != null:
			class_gate_sub.visible = class_gate_btn.visible and cg_retake
			class_gate_sub.text = Lang.t("Change your job")
	if resume_panel != null:
		var ri: Dictionary = main.run_snapshot_info()
		var show_resume: bool = not ri.is_empty() and main.state == "menu"
		resume_panel.visible = show_resume
		if show_resume:
			var r_who: String = Lang.t(str(ri["name"]))
			if bool(ri["tower"]):
				r_who = Lang.t("TRIAL TOWER - FLOOR %d" % int(ri["tower_floor"]))
			elif bool(ri["endless"]):
				r_who = Lang.t("ENDLESS FLOOR %d" % int(ri["endless_floor"]))
			resume_info_label.text = r_who
			resume_wave_label.text = Lang.t("WAVE %d / %d" % [int(ri["wave"]), int(ri["waves"])])
	if daily_fail_panel != null:
		daily_fail_panel.visible = main.daily_pen_pending()
		if daily_fail_title != null:
			daily_fail_title.text = Lang.t("GATE BROKEN" if main.pen_pending_src() == "break" else "DAILY QUEST FAILED")
	if hub_near_label != null:
		if main.hub_near >= 0 and main.gate_unlocked(main.hub_near):
			hub_near_label.text = Lang.t("PORTAL: %s" % str(main.GATES[main.hub_near]["name"]))
		elif main.hub_near >= 0:
			hub_near_label.text = Lang.t("LOCKED PORTAL")
		else:
			hub_near_label.text = ""
	if activity_btn != null:
		var rdy: bool = main.activity_ready() and (main.activity_seconds() >= 45.0 or not bool(s.get("activity_claimed_once", false)))
		activity_btn.text = Lang.t("ACTIVITY  !" if rdy else "ACTIVITY")
	if milestones_btn != null:
		milestones_btn.text = Lang.t("MILESTONES  !" if main.milestone_claimable_count() > 0 else "MILESTONES")
	refresh_settings()
	refresh_panels()

func _refresh_activity() -> void:
	if main == null or act_time_label == null:
		return
	var sec: float = main.activity_seconds()
	var r: Dictionary = main.activity_reward()
	var total_min: int = int(sec / 60.0)
	var h: int = total_min / 60
	var m: int = total_min % 60
	act_time_label.text = Lang.t("%dh %02dm" % [h, m]) if h > 0 else Lang.t("%dm" % m)
	if act_bar != null:
		act_bar.set_values(clamp(sec, 0.0, 259200.0), 259200.0, "")
	act_reward_label.text = Lang.t("+%d GOLD   ·   +%d EXP" % [int(r["gold"]), int(r["xp"])])
	if act_claim_btn != null:
		var ok: bool = main.activity_ready()
		act_claim_btn.disabled = not ok
		act_claim_btn.text = Lang.t("CLAIM REWARD" if ok else "COME BACK LATER")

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

func apply_language() -> void:
	if main == null:
		return
	var ar: bool = Lang.is_ar()
	for r in lang_roots:
		if r == null:
			continue
		_walk_lang(r, ar)
	_apply_ui_theme()
	refresh_menu()
	refresh_settings()
	refresh_panels()
	if main.tutorial_active:
		set_tutorial(main.tutorial_text(main.tutorial_step))

func _fmt_toggle(b: Button, label: String, on: bool) -> void:
	b.text = Lang.t(label) + ": " + Lang.t("ON" if on else "OFF")
	var col: Color = TEXT_MAIN if on else Color(0.74, 0.82, 0.92)
	b.add_theme_color_override("font_color", col)
	b.add_theme_color_override("font_pressed_color", col)
	_style_btn(b, BTN_BG if on else Color(0.04, 0.055, 0.075, 0.95), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.8) if on else Color(0.28, 0.38, 0.46, 0.6), 1)

func refresh_settings() -> void:
	if main == null:
		return
	var st: Dictionary = main.settings()
	var q: String = str(st.get("quality", "MEDIUM"))
	var low: bool = q == "LOW" or q == "VERY LOW"
	settings_refreshing = true
	for w in settings_views:
		var wd: Dictionary = w
		var qb: Dictionary = wd["quality"]
		for k in qb.keys():
			var b: Button = qb[k]
			var sel: bool = str(k) == q
			if sel:
				_style_btn(b, BTN_BG, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95), 2)
			else:
				_style_btn(b, BTN_BG, NEUTRAL_BORDER, 1)
			var c: Color = Color(1, 1, 1) if sel else TEXT_MAIN
			b.add_theme_color_override("font_color", c)
			b.add_theme_color_override("font_pressed_color", c)
		_fmt_toggle(wd["glow"], "GLOW", bool(st.get("glow", true)) and not low)
		_fmt_toggle(wd["shadows"], "SHADOWS", bool(st.get("shadows", true)) and not low)
		_fmt_toggle(wd["particles"], "PARTICLES", bool(st.get("particles", true)) and not low)
		(wd["res_label"] as Label).text = "%d%%" % int(st.get("res_scale", 85))
		var first: bool = str(st.get("camera", "third")) == "first"
		(wd["cam_btn"] as Button).text = Lang.t("FIRST PERSON" if first else "THIRD PERSON")
		(wd["cam_btn"] as Button).add_theme_color_override("font_color", COL_SYSTEM if first else TEXT_MAIN)
		(wd["fov_label"] as Label).text = "%d" % int(st.get("fov", 62))
		var blade: bool = bool(st.get("fp_view", true))
		var fpb: Button = wd["fp_btn"]
		fpb.text = Lang.t("FP VIEW: BLADE" if blade else "FP VIEW: CLEAN")
		fpb.add_theme_color_override("font_color", Color(1, 1, 1) if blade else Color(0.8, 0.86, 0.9))
		var sv: int = int(st.get("sfx_vol", 80))
		var mv: int = int(st.get("music_vol", 45))
		(wd["sfx_slider"] as HSlider).set_value_no_signal(float(sv))
		(wd["music_slider"] as HSlider).set_value_no_signal(float(mv))
		(wd["sfx_val"] as Label).text = str(sv)
		(wd["music_val"] as Label).text = str(mv)
	for aw in access_views:
		var av: Dictionary = aw
		var ts_cur: String = str(st.get("text_size", "normal"))
		for tk in (av["text_size"] as Dictionary).keys():
			var tb: Button = (av["text_size"] as Dictionary)[tk]
			var tsel: bool = str(tk) == ts_cur
			_style_btn(tb, BTN_BG, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95) if tsel else NEUTRAL_BORDER, 2 if tsel else 1)
			tb.add_theme_color_override("font_color", Color(1, 1, 1) if tsel else TEXT_MAIN)
			tb.add_theme_color_override("font_pressed_color", Color(1, 1, 1) if tsel else TEXT_MAIN)
		var ct_cur: String = str(st.get("contrast", "off"))
		for ck in (av["contrast"] as Dictionary).keys():
			var cb2: Button = (av["contrast"] as Dictionary)[ck]
			var csel: bool = str(ck) == ct_cur
			_style_btn(cb2, BTN_BG, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95) if csel else NEUTRAL_BORDER, 2 if csel else 1)
			cb2.add_theme_color_override("font_color", Color(1, 1, 1) if csel else TEXT_MAIN)
			cb2.add_theme_color_override("font_pressed_color", Color(1, 1, 1) if csel else TEXT_MAIN)
		_fmt_toggle(av["reduce_motion"], "REDUCE MOTION", bool(st.get("reduce_motion", false)))
		_fmt_toggle(av["captions"], "AUDIO CAPTIONS", bool(st.get("captions", false)))
		_fmt_toggle(av["screen_reader"], "SCREEN READER", bool(st.get("screen_reader", false)))
		_fmt_toggle(av["left_handed"], "LEFT-HANDED", bool(st.get("left_handed", false)))
		_fmt_toggle(av["hold_attack"], "HOLD ATTACK", bool(st.get("hold_attack", false)))
		_fmt_toggle(av["haptics"], "VIBRATION", bool(st.get("haptics", true)))
		(av["btn_size_val"] as Label).text = "%d%%" % int(st.get("btn_size", 100))
		(av["btn_opacity_val"] as Label).text = "%d%%" % int(st.get("btn_opacity", 100))
	if opt_btns.size() > 0:
		_fmt_toggle(opt_btns["shake"], "SCREEN SHAKE", bool(st.get("shake", true)))
		_fmt_toggle(opt_btns["dmg_numbers"], "DAMAGE NUMBERS", bool(st.get("dmg_numbers", true)))
		_fmt_toggle(opt_btns["auto_quality"], "AUTO QUALITY", bool(st.get("auto_quality", true)))
		_fmt_toggle(opt_btns["haptics"], "VIBRATION", bool(st.get("haptics", true)))
		var fcb: Button = opt_btns["fps_cap"]
		fcb.text = Lang.t("FPS CAP: %d" % int(st.get("fps_cap", 60)))
	for w2 in settings_views:
		var wd2: Dictionary = w2
		var len_b: Button = wd2.get("lang_en", null)
		var lar_b: Button = wd2.get("lang_ar", null)
		if len_b != null and lar_b != null:
			var ar_on: bool = Lang.is_ar()
			_style_btn(len_b, BTN_BG, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95) if not ar_on else NEUTRAL_BORDER, 2 if not ar_on else 1)
			_style_btn(lar_b, BTN_BG, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95) if ar_on else NEUTRAL_BORDER, 2 if ar_on else 1)
			len_b.add_theme_color_override("font_color", Color(1, 1, 1) if not ar_on else TEXT_MAIN)
			len_b.add_theme_color_override("font_pressed_color", Color(1, 1, 1) if not ar_on else TEXT_MAIN)
			lar_b.add_theme_color_override("font_color", Color(1, 1, 1) if ar_on else TEXT_MAIN)
			lar_b.add_theme_color_override("font_pressed_color", Color(1, 1, 1) if ar_on else TEXT_MAIN)
		var ab: Button = (w2 as Dictionary).get("arise_prompt_btn", null)
		if ab != null:
			var aw: bool = str(st.get("arise_prompt", "world")) != "off"
			ab.text = Lang.t("ARISE PROMPT: WORLD") if aw else Lang.t("ARISE PROMPT: OFF")
			ab.add_theme_color_override("font_color", TEXT_MAIN if aw else Color(0.74, 0.82, 0.92))
			ab.add_theme_color_override("font_pressed_color", TEXT_MAIN if aw else Color(0.74, 0.82, 0.92))
			_style_btn(ab, BTN_BG if aw else Color(0.04, 0.055, 0.075, 0.95), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.8) if aw else Color(0.28, 0.38, 0.46, 0.6), 1)
	if ctl_label != null:
		ctl_label.text = Lang.controls_text()
	if credits_body != null:
		credits_body.text = Lang.credits_text()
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
	_rebuild_gear_rows()
	var arr: Array = s["shadows"]
	if squad_sel >= arr.size():
		squad_sel = max(0, arr.size() - 1)
	_rebuild_squad_rows()
	shadows_label.text = main.shadow_detail_text(squad_sel if arr.size() > 0 else -1)
	if squad_help_label != null:
		var lname: String = "NONE"
		var lrec0: Dictionary = main.shadow_leader_rec()
		if not lrec0.is_empty():
			lname = str(lrec0.get("name", "Shadow")).to_upper()
		squad_help_label.text = Lang.t("TEAM %d / %d   -   LEADER: %s" % [main._active_shadow_records().size(), main.shadow_army_cap(), lname])
	if squad_evo_btn != null:
		var ssel: int = squad_sel if (arr.size() > 0 and squad_sel < arr.size()) else -1
		squad_evo_btn.text = Lang.t(main.evolve_btn_text(ssel))
		squad_evo_btn.disabled = ssel < 0 or not main.can_evolve(ssel)
	if squad_train_btn != null:
		squad_train_btn.text = Lang.t(main.shadow_train_btn_text())
		squad_train_btn.disabled = main.shadow_train_lv() >= 15 or int(s["gold"]) < main.shadow_train_cost()
	for k in skill_btns.keys():
		var sid: String = str(k)
		var b: Button = skill_btns[sid]
		var lv: int = main.skill_level(sid)
		var unlocked: bool = main.skill_unlocked(sid)
		if not unlocked:
			b.text = Lang.t("LOCKED")
			b.disabled = true
		elif lv >= main.SKILL_LV_MAX:
			var rar_cur: int = main.cur_rune_rarity(sid)
			if rar_cur >= 3:
				b.text = Lang.t("RUNE TRANSCENDENT (MAX)")
				b.disabled = true
			else:
				var tcost: int = main.ascend_rune_cost(sid)
				b.text = Lang.t("ASCEND RUNE  (%d Traces)" % tcost)
				b.disabled = int(s.get("traces", 0)) < tcost
		else:
			var cost: int = main.skill_upgrade_cost(sid)
			b.text = Lang.t("UPGRADE %s  (%dg)" % [main.skill_short(sid), cost])
			b.disabled = int(s["gold"]) < cost
		if skill_rune_btns.has(sid):
			var rb: Button = skill_rune_btns[sid]
			if unlocked:
				rb.text = Lang.t(main.skill_rune_text(sid))
				rb.add_theme_color_override("font_color", TEXT_MAIN)
				rb.add_theme_color_override("font_pressed_color", TEXT_MAIN)
				rb.disabled = false
			else:
				rb.text = Lang.t("RUNE")
				rb.disabled = true
		if skill_row_name.has(sid):
			var nlbl: Label = skill_row_name[sid]
			nlbl.text = Lang.t(str(main.SKILL_INFO[sid]["name"]))
			nlbl.add_theme_color_override("font_color", TEXT_MAIN if unlocked else Color(0.64, 0.72, 0.82))
			var lvlbl: Label = skill_row_lv[sid]
			lvlbl.text = Lang.t("Lv %d / %d" % [lv, main.SKILL_LV_MAX]) if unlocked else Lang.t("LOCKED")
			lvlbl.add_theme_color_override("font_color", TEXT_MAIN if unlocked else Color(0.72, 0.79, 0.88))
			(skill_row_cd[sid] as Label).text = main.skill_cost_text(sid) if unlocked else ""
			(skill_row_desc[sid] as Label).text = Lang.t(str(main.SKILL_INFO[sid]["desc"])) if unlocked else (Lang.t("LOCKED") + " - " + Lang.t(main.skill_unlock_text(sid)))
			var sbar = skill_row_bar[sid]
			sbar.set_values(float(lv if unlocked else 0), float(main.SKILL_LV_MAX), "")
			if skill_icons.has(sid):
				var ic = skill_icons[sid]
				ic.set("col", Color(0.8, 0.86, 0.9) if unlocked else Color(0.26, 0.3, 0.36))
				ic.queue_redraw()
	if codex_story != null:
		var stxt: String = main.story_text()
		codex_story.text = stxt
		var lines_n: int = stxt.count("\n") + int(stxt.length() / 100) + 2
		var h1: float = 15.0 * float(lines_n)
		codex_story.custom_minimum_size = Vector2(706, h1)
		codex_story.size = Vector2(706, h1)
	if codex_stats != null:
		var ptxt: String = main.stats_text()
		codex_stats.text = ptxt
		var lines2: int = ptxt.count("\n") + int(ptxt.length() / 46) + 2
		var h2: float = 18.0 * float(lines2)
		codex_stats.custom_minimum_size = Vector2(356, h2)
		codex_stats.size = Vector2(356, h2)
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
		al.text = "%s  %s - %s   (%d/%d)   +%dg" % ["[✔]" if on else "[  ]", aname, adesc, cur, need, int(a.get("gold", 25))]
		al.add_theme_color_override("font_color", Color(1, 1, 1) if on else Color(0.82, 0.92, 1.0))
	var qitems: Array = main.quest_items()
	for qi in range(quest_rows.size()):
		var row: Dictionary = quest_rows[qi]
		if qi < qitems.size():
			var qd: Dictionary = qitems[qi]
			(row["name"] as Label).text = ("[✔] " if bool(qd.get("done", false)) else "[  ] ") + Lang.t(str(qd.get("text", "")))
			var qbar = row["bar"]
			qbar.set_values(float(int(qd.get("prog", 0))), float(int(qd.get("need", 1))), "")
			(row["prog"] as Label).text = "%d / %d" % [int(qd.get("prog", 0)), int(qd.get("need", 1))]
		else:
			(row["name"] as Label).text = "..."
	if quest_fail_label != null:
		if main.daily_pen_pending():
			quest_fail_label.text = Lang.t("GATE BROKEN  -  NEXT GATE: MAX HP -30%  ·  ULTIMATE SEALED UNTIL THE FIRST BOSS" if main.pen_pending_src() == "break" else "DAILY QUEST FAILED  -  NEXT GATE: MAX HP -30%  ·  ULTIMATE SEALED UNTIL THE FIRST BOSS")
		else:
			quest_fail_label.text = ""
	if quest_info_label != null:
		var qinfo: String = Lang.t("Reward: +%d gold  +%d EXP   |   Streak: %d day(s)   |   Endless best: floor %d" % [main.DAILY_REWARD_GOLD, main.DAILY_REWARD_XP, int(s["streak"]), int(s.get("endless_best", 0))])
		if bool(s.get("quest_claimed", false)):
			qinfo += "\n" + Lang.t("Reward claimed today. Come back tomorrow.")
		elif main.quests_all_done():
			qinfo += "\n" + Lang.t("All done - tap CLAIM REWARD.")
		quest_info_label.text = qinfo
	if quest_claim_btn != null:
		quest_claim_btn.disabled = not (main.quests_all_done() and not main.quests_claimed())
	for kind in challenge_rows.keys():
		var cd: Dictionary = challenge_rows[kind]
		var k: String = str(kind)
		(cd["title"] as Label).text = Lang.t(main.challenge_btn_text(k))
		(cd["desc"] as Label).text = Lang.t(main.challenge_line(k))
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
			gear_forge_btn.text = Lang.t("FORGE")
			gear_forge_btn.disabled = true
	var pts: int = int(s["stat_points"])
	for k in stat_btns.keys():
		(stat_btns[k] as Button).disabled = pts <= 0
	if loadout_btns.size() == 2:
		var lo: Array = main.weapon_loadout()
		for li in range(2):
			var ldef: Dictionary = Combat.weapon(str(lo[li]))
			var cnt_w: int = main.weapon_owned_count(str(lo[li]))
			(loadout_btns[li] as Button).text = Lang.t("W%d: %s x%d" % [li + 1, str(ldef["name"]).to_upper(), cnt_w])
	if squad_army_btn != null:
		if main.army_level() >= 10:
			squad_army_btn.text = Lang.t("SHADOW ARMY MAX (Lv 10)")
			squad_army_btn.disabled = true
		else:
			squad_army_btn.text = Lang.t("SHADOW ARMY Lv %d  (%d Shades)" % [main.army_level(), main.army_cost()])
			squad_army_btn.disabled = int(s.get("shades", 0)) < main.army_cost()
	if squad_leader_btn != null:
		squad_leader_btn.text = Lang.t("CHOOSE LEADER")
	if hunters_label != null:
		hunters_label.text = main.hunters_text()
		_refresh_hunter_preview()
		if hunter_prev_info != null:
			hunter_prev_info.text = main.hunter_preview_text(hunter_prev_picked)
	if team_btns.size() == 3:
		var team: Array = s.get("hunter_team", [])
		for ti in range(3):
			var hid_t: String = str(team[ti]) if ti < team.size() else ""
			var btxt: String = "EMPTY" if hid_t == "" else str(Combat.hunter_def(hid_t).get("name", hid_t)).to_upper()
			(team_btns[ti] as Button).text = Lang.t("TEAM %d: %s" % [ti + 1, btxt])
	if hunter_play_btn != null:
		var hm_def: Dictionary = main.hunter_mode_def()
		hunter_play_btn.text = Lang.t("PLAY AS: JINWOO" if hm_def.is_empty() else "PLAY AS: %s" % str(hm_def.get("name", "")).to_upper())
	if milestones_label != null:
		milestones_label.text = main.milestones_text()
		if milestone_claim_btn != null:
			var mc: int = main.milestone_claimable_count()
			milestone_claim_btn.text = Lang.t("CLAIM REWARDS (%d)" % mc if mc > 0 else "CLAIM REWARDS")
			milestone_claim_btn.disabled = mc <= 0
	if art_label != null:
		art_label.text = main.artifacts_text()
	if shop_labels.size() == 6:
		for si in range(6):
			(shop_labels[si] as Label).text = main.shop_item_text(si)
			var sb: Button = shop_btns[si]
			sb.disabled = not main.shop_can_buy(si)
			var it_s: Dictionary = main.shop_item(si)
			if not it_s.is_empty():
				sb.text = Lang.t("BUY  (%d %s)" % [int(it_s["cost"]), str(it_s["cost_key"]).to_upper()])
	if story_detail_title != null:
		_refresh_story()
	if tower_label != null:
		_refresh_tower()
	_refresh_m4()
	_refresh_activity()
	_refresh_inventory_views()
	refresh_settings()

# ---------------- ACTIONS ----------------

func _open_panel(name_key: String) -> void:
	if main == null:
		return
	if main.state != "menu":
		return
	var found: bool = panels.has(name_key)
	for k in panels.keys():
		var pnl: Control = panels[k]
		pnl.visible = (k == name_key)
	if found:
		modal_root.visible = true
		_anim_panel(panels[name_key])
	refresh_panels()
	_dbg("[GATES] PANEL %s" % name_key)
	if main.has_method("tut_hub_open"):
		main.tut_hub_open(name_key)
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
	elif name_key == "story":
		main.bump_event("panel_story")
	elif name_key == "shop":
		main.bump_event("panel_shop")
	elif name_key == "hunters":
		main.bump_event("panel_hunters")
	elif name_key == "milestones":
		main.bump_event("panel_milestones")

func _close_panels() -> void:
	if pick_root != null:
		pick_root.visible = false
	pick_mode = ""
	pick_ctx = ""
	import_armed = false
	if import_btn != null:
		import_btn.text = Lang.t("IMPORT SAVE")
	story_scene_active = false
	var was_gates: bool = panels.has("gates") and (panels["gates"] as Control).visible
	for k in panels.keys():
		(panels[k] as Control).visible = false
	if modal_root != null:
		modal_root.visible = false
	if was_gates:
		_dbg("[GATES] GATES_CLOSE")

func _on_resume_run() -> void:
	if main == null or menu_shield > 0.0:
		return
	_dbg("[GATES] RESUME_TAP")
	main.resume_run()
	if resume_panel != null:
		resume_panel.visible = false

func _on_discard_run() -> void:
	if main == null or menu_shield > 0.0:
		return
	_dbg("[GATES] DISCARD_TAP")
	main.discard_run()

func _on_gates_btn() -> void:
	if menu_shield > 0.0 or main == null:
		return
	if main.state != "menu":
		return
	_dbg("[GATES] GATES_MENU")
	_open_panel("gates")

func _on_hub_rotate() -> void:
	if main != null:
		main.hub_tap_rotate()
		if main.has_method("tut_hub_open"):
			main.tut_hub_open("view")

func _on_skip_tut() -> void:
	if main == null:
		return
	main.skip_tutorial()

func _on_skip_tour() -> void:
	if main == null:
		return
	main.skip_tutorial()

func _on_squad_army() -> void:
	if main == null:
		return
	if main.upgrade_army():
		refresh_panels()

func _on_squad_leader() -> void:
	if main == null:
		return
	_pick_open("leader", "")

func _on_squad_team() -> void:
	if main == null:
		return
	_pick_open("team", "")

func _on_squad_select(i: int) -> void:
	squad_sel = i
	refresh_panels()

func _on_gear_select(i: int) -> void:
	gear_sel = i
	refresh_panels()

func _on_spare_pick(i: int) -> void:
	gear_sel = i
	refresh_panels()

func _on_shop_buy(i: int) -> void:
	if main == null:
		return
	var it: Dictionary = main.shop_item(i)
	if it.is_empty():
		return
	main.buy_shop_item(str(it["id"]))
	refresh_menu()
	refresh_panels()

func _on_hunter_team(slot_i: int) -> void:
	if main == null:
		return
	_pick_open("hunter_team", str(slot_i))

func _on_hunter_play() -> void:
	if main == null:
		return
	_pick_open("hunter_play", "")

func _on_claim_milestones() -> void:
	if main == null:
		return
	main.claim_milestones()
	refresh_menu()
	refresh_panels()

func _on_export() -> void:
	if main == null:
		return
	var txt: String = main.export_save_text()
	toast("SAVE EXPORTED (%d chars) - COPIED TO CLIPBOARD" % txt.length(), TEXT_MAIN)

func _on_import() -> void:
	if main == null:
		return
	if not import_armed:
		import_armed = true
		if import_btn != null:
			import_btn.text = Lang.t("TAP AGAIN TO IMPORT")
		toast("IMPORT REPLACES THIS SAVE - TAP AGAIN", COL_DANGER)
		return
	import_armed = false
	if import_btn != null:
		import_btn.text = Lang.t("IMPORT SAVE")
	if main.import_save_text(DisplayServer.clipboard_get()):
		refresh_menu()
		refresh_panels()
		refresh_settings()

func _on_photo_mode() -> void:
	if main == null or main.state != "gate":
		return
	photo_from_pause = pause_root.visible
	pause_root.visible = false
	hud_root.visible = false
	photo_on = true
	photo_root.visible = true

func _exit_photo() -> void:
	if not photo_on:
		return
	photo_on = false
	photo_root.visible = false
	if main != null and main.state == "gate":
		if photo_from_pause:
			pause_root.visible = true
			pause_panel.visible = true
		else:
			hud_root.visible = true
	photo_from_pause = false

func _on_activity_claim() -> void:
	if main == null:
		return
	if main.activity_claim():
		refresh_menu()
		refresh_panels()

func hub_say(who: String, role: String, line: String) -> void:
	if hub_say_label == null:
		return
	hub_say_label.text = "%s  ·  %s\n\"%s\"" % [who, role, line]
	say_t = 4.4
	hub_say_label.modulate.a = 1.0

func _story_speaker_color(who: String) -> Color:
	if who == "SYSTEM":
		return COL_SYSTEM
	if who == "NARRATOR":
		return Color(0.80, 0.86, 0.95)
	return TEXT_MAIN

func _refresh_story() -> void:
	if main == null or story_detail_title == null:
		return
	var arr: Array = main.STORY_CAMPAIGN
	if story_sel < 0 or story_sel >= arr.size():
		story_sel = 0
	var total_n: int = arr.size()
	var next_unread: int = -1
	for ni in range(total_n):
		var chn: Dictionary = arr[ni]
		if main.story_chapter_unlocked(chn) and not main.story_chapter_read(int(chn["n"])):
			next_unread = ni
			break
	for i in range(story_ch_btns.size()):
		var b: Button = story_ch_btns[i]
		if i >= arr.size():
			b.visible = false
			continue
		b.visible = true
		var ch: Dictionary = arr[i]
		var unlocked: bool = main.story_chapter_unlocked(ch)
		var read: bool = main.story_chapter_read(int(ch["n"]))
		if unlocked:
			b.text = "CH %d  [%s] %s%s%s" % [int(ch["n"]), str(ch.get("rank", "E")), str(ch["title"]), "  [READ]" if read else "", "  [NEW]" if i == next_unread else ""]
		else:
			b.text = "CH %d  [%s] [LOCKED]" % [int(ch["n"]), str(ch.get("rank", "E"))]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var sel: bool = i == story_sel
		var bd: Color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95) if sel else (Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.7) if i == next_unread else Color(0.3, 0.36, 0.44, 0.5))
		_style_btn(b, BTN_BG if sel else Color(0.045, 0.07, 0.11, 0.95), bd, 2 if sel else 1)
		b.add_theme_color_override("font_color", Color(1, 1, 1) if sel else (TEXT_MAIN if unlocked else Color(0.6, 0.68, 0.78)))
		b.add_theme_color_override("font_pressed_color", COL_SYSTEM)
	var ch2: Dictionary = arr[story_sel]
	var unlocked2: bool = main.story_chapter_unlocked(ch2)
	var read2: bool = main.story_chapter_read(int(ch2["n"]))
	story_detail_title.text = "CHAPTER %d  (%s)\n%s" % [int(ch2["n"]), str(ch2.get("src", "")), str(ch2["title"])]
	if unlocked2:
		story_detail_mission.text = "%s  -  READY TO PLAY" % str(ch2.get("arc", ""))
		story_detail_sys.text = str(ch2.get("sys", ""))
		story_detail_reward.text = "First read: +%d gold  +%d EXP (tokens)%s" % [int(ch2.get("gold", 0)), int(ch2.get("xp", 0)), "   (claimed)" if read2 else ""]
	else:
		story_detail_mission.text = "%s\nMISSION: %s   (%d / %d)" % [str(ch2.get("arc", "")), str(ch2.get("mission", "")), main.story_mission_progress(ch2), main.story_mission_need(ch2)]
		story_detail_sys.text = "[ SYSTEM ] CHAPTER LOCKED."
		story_detail_reward.text = "First read: +%d gold  +%d EXP (tokens)" % [int(ch2.get("gold", 0)), int(ch2.get("xp", 0))]
	story_play_btn.disabled = not unlocked2
	story_play_btn.text = "READ SCENE" if read2 else ("PLAY SCENE" if unlocked2 else "LOCKED")
	# 5.4: shrink the System box to fit its text and pull the buttons up under it
	if story_detail_sys_box != null:
		var sys_txt: String = story_detail_sys.text
		var est_lines: int = max(1, int(ceil(float(max(sys_txt.length(), 1)) / 76.0)))
		var box_h: float = clamp(22.0 + float(est_lines) * 20.0, 50.0, 164.0)
		story_detail_sys_box.size = Vector2(706, box_h)
		story_detail_sys.size = Vector2(674, box_h - 20.0)
		var rw_y: float = 214.0 + box_h + 8.0
		story_detail_reward.position.y = rw_y
		if story_play_btn != null:
			story_play_btn.position.y = rw_y + 32.0
		if story_prog_bar != null:
			story_prog_bar.position.y = rw_y + 112.0
	if story_hint_label != null and main != null:
		story_hint_label.text = "%s  |  %s" % [main.rank_display(), main.rank_next_text()]
	if story_prog_label != null:
		var rd_n: int = main.story_read_count()
		story_prog_label.text = Lang.t("READ %d / %d" % [rd_n, total_n])
		if story_prog_bar != null:
			story_prog_bar.set_values(float(rd_n), float(max(total_n, 1)), "")

func _refresh_tower() -> void:
	if main == null or tower_label == null:
		return
	var fl: int = int(clamp(int(main.save.get("tower_floor", 1)), 1, main.TOWER_MAX))
	var best: int = int(main.save.get("tower_best", 0))
	var done: bool = bool(main.save.get("tower_cleared", false))
	if tower_map != null:
		tower_map.call("set_state", fl, best, main.TOWER_MAX, done)
	if done:
		tower_label.text = "TOWER CONQUERED  -  %d / %d\nBEST CLEARED: %d" % [main.TOWER_MAX, main.TOWER_MAX, best]
	else:
		tower_label.text = "NEXT FLOOR: %d  /  %d\nBEST CLEARED: %d" % [fl, main.TOWER_MAX, best]
	var nm: int = main.tower_next_milestone()
	var tb: Dictionary = main.tower_boss_for(fl)
	var boss_txt: String = "none on this floor"
	if not tb.is_empty():
		boss_txt = str(tb["name"])
	var next_boss: int = int((int(fl / 5) + 1) * 5)
	var nb_line: String = ""
	if next_boss <= main.TOWER_MAX:
		var nb: Dictionary = main.tower_boss_for(next_boss)
		if not nb.is_empty():
			nb_line = "  Next boss: floor %d - %s." % [next_boss, str(nb["name"])]
	var ms_line: String = "  All milestones claimed."
	if nm <= main.TOWER_MAX:
		ms_line = "  Next milestone: floor %d (+%d gold%s)." % [nm, 80 + nm * 18, " and +1 stat point" if nm % 10 == 0 else ""]
	tower_info.text = "Floor %d: %d gold, %d EXP on clear.  This floor's boss: %s.%s\nEnemies scale +11%% per floor. Boss every 5th floor - all 20 bosses wait in the tower, and the Absolute Being Reborn guards floor 100.%s\nCleared floors are saved - if you fall you restart from floor %d." % [fl, 25 + fl * 10, 12 + fl * 9, boss_txt, nb_line, ms_line, fl]
	tower_enter_btn.text = ("REPLAY FLOOR %d" % main.TOWER_MAX) if done else "ENTER FLOOR %d" % fl

func _on_story_select(i: int) -> void:
	if menu_shield > 0.0:
		return
	story_sel = i
	_refresh_story()

func _on_story_play() -> void:
	if main == null:
		return
	_play_story_index(story_sel)

func _play_story_index(i: int) -> void:
	if main == null:
		return
	var arr: Array = main.STORY_CAMPAIGN
	if i < 0 or i >= arr.size():
		return
	var ch: Dictionary = arr[i]
	if not main.story_chapter_unlocked(ch):
		toast("LOCKED - " + str(ch.get("mission", "")), COL_DANGER)
		return
	story_sel = i
	_close_panels()
	_start_story_chapter(i)

func _start_story_chapter(i: int) -> void:
	if fade_rect != null:
		var cur: float = fade_rect.color.a
		var tw: Tween = fade_rect.create_tween()
		tw.tween_property(fade_rect, "color:a", 1.0, 0.0 if cur > 0.5 else 0.2)
		tw.tween_callback(Callable(self, "_start_story_chapter_mid").bind(i))
	else:
		_start_story_chapter_mid(i)

func _start_story_chapter_mid(i: int) -> void:
	if main != null:
		main.story_stage_open(i)
	show_story_overlay(i)
	if fade_rect != null:
		var tw2: Tween = fade_rect.create_tween()
		tw2.tween_property(fade_rect, "color:a", 0.0, 0.45)

func _build_story_overlay() -> void:
	story_root = _mk_root(self)
	story_root.visible = false
	story_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov_bar_top = ColorRect.new()
	ov_bar_top.position = Vector2(0, 0)
	ov_bar_top.size = Vector2(1280, 64)
	ov_bar_top.color = Color(0.0, 0.0, 0.0, 0.92)
	ov_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_root.add_child(ov_bar_top)
	ov_bar_bot = ColorRect.new()
	ov_bar_bot.position = Vector2(0, 720)
	ov_bar_bot.size = Vector2(1280, 0)
	ov_bar_bot.color = Color(0.0, 0.0, 0.0, 0.92)
	ov_bar_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_root.add_child(ov_bar_bot)
	ov_panel = _mk_panel(story_root, Vector2(80, 516), Vector2(1120, 190), 0.86, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.55))
	ov_speaker = _mk_label(ov_panel, "", Vector2(24, 10), Vector2(700, 28), 16, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	ov_text = _mk_label(ov_panel, "", Vector2(24, 44), Vector2(800, 130), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	(ov_text as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(ov_text as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ov_prog = _mk_label(story_root, "", Vector2(930, 72), Vector2(300, 24), 12, Color(TEXT_MAIN.r, TEXT_MAIN.g, TEXT_MAIN.b, 0.9), HORIZONTAL_ALIGNMENT_RIGHT)
	ov_next_btn = _mk_button(story_root, "CONTINUE", Vector2(890, 578), Vector2(280, 84), 22, Callable(self, "_on_overlay_next"), BTN_BG)
	ov_close_btn = _mk_button(story_root, "END SCENE", Vector2(1040, 16), Vector2(210, 40), 12, Callable(self, "_on_overlay_close"))
	ov_auto_btn = _mk_button(story_root, "AUTO: OFF", Vector2(884, 16), Vector2(140, 40), 12, Callable(self, "_on_overlay_auto"))
	ov_head = _mk_label(story_root, "", Vector2(28, 18), Vector2(820, 28), 14, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	ov_speak_bar = ColorRect.new()
	ov_speak_bar.position = Vector2(12, 14)
	ov_speak_bar.size = Vector2(4, 24)
	ov_speak_bar.color = TEXT_MAIN
	ov_panel.add_child(ov_speak_bar)
	var line_bg: ColorRect = ColorRect.new()
	line_bg.position = Vector2(80, 510)
	line_bg.size = Vector2(1120, 4)
	line_bg.color = Color(0.08, 0.12, 0.16, 0.9)
	line_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_root.add_child(line_bg)
	ov_line_fill = ColorRect.new()
	ov_line_fill.position = Vector2(80, 510)
	ov_line_fill.size = Vector2(0, 4)
	ov_line_fill.color = Color(NEUTRAL_FILL.r, NEUTRAL_FILL.g, NEUTRAL_FILL.b, 0.95)
	ov_line_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_root.add_child(ov_line_fill)
	ov_sys_panel = _mk_panel(story_root, Vector2(340, 116), Vector2(600, 150), 0.8, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85))
	ov_sys_label = _mk_label(ov_sys_panel, "", Vector2(20, 14), Vector2(560, 122), 15, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	(ov_sys_label as Label).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	(ov_sys_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ov_sys_panel.visible = false
	ov_card = _mk_panel(story_root, Vector2(220, 200), Vector2(840, 220), 0.84, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.7))
	ov_card_arc = _mk_label(ov_card, "", Vector2(20, 26), Vector2(800, 30), 15, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	ov_card_title = _mk_label(ov_card, "", Vector2(20, 66), Vector2(800, 120), 34, TEXT_MAIN, HORIZONTAL_ALIGNMENT_CENTER)
	(ov_card_title as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ov_card.visible = false
	# System message banner used by story beats and boss finishers (works in gate and story)
	sysmsg_root = _mk_root(self)
	sysmsg_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sysmsg_panel = _mk_panel(sysmsg_root, Vector2(360, 96), Vector2(560, 104), 0.88, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9))
	sysmsg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sysmsg_label = _mk_label(sysmsg_panel, "", Vector2(16, 10), Vector2(528, 84), 18, COL_SYSTEM, HORIZONTAL_ALIGNMENT_CENTER)
	(sysmsg_label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sysmsg_panel.visible = false

func show_system_message(txt: String, dur: float = 1.8, wide: bool = false) -> void:
	if sysmsg_panel == null:
		return
	sysmsg_label.text = Lang.t(txt)
	if wide:
		sysmsg_panel.position = Vector2(240, 96)
		sysmsg_panel.size = Vector2(800, 104)
		sysmsg_label.position = Vector2(16, 10)
		sysmsg_label.size = Vector2(768, 84)
		sysmsg_label.set_meta("base_size", Vector2(768, 84))
		sysmsg_panel.pivot_offset = Vector2(400, 52)
	else:
		sysmsg_panel.position = Vector2(360, 96)
		sysmsg_panel.size = Vector2(560, 104)
		sysmsg_label.position = Vector2(16, 10)
		sysmsg_label.size = Vector2(528, 84)
		sysmsg_label.set_meta("base_size", Vector2(528, 84))
		sysmsg_panel.pivot_offset = Vector2(280, 52)
	sysmsg_panel.visible = true
	sysmsg_panel.modulate.a = 0.0
	sysmsg_panel.scale = Vector2(0.94, 0.94)
	if sysmsg_panel.has_meta("tw"):
		var old: Variant = sysmsg_panel.get_meta("tw")
		if old != null and old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw: Tween = sysmsg_panel.create_tween()
	tw.set_parallel(true)
	tw.tween_property(sysmsg_panel, "modulate:a", 1.0, 0.16)
	tw.tween_property(sysmsg_panel, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(max(dur - 0.5, 0.2))
	tw.chain().tween_property(sysmsg_panel, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(Callable(self, "_hide_sysmsg"))
	sysmsg_panel.set_meta("tw", tw)

func _hide_sysmsg() -> void:
	if sysmsg_panel != null:
		sysmsg_panel.visible = false

func show_story_overlay(ch_idx: int) -> void:
	if main == null:
		return
	var arr: Array = main.STORY_CAMPAIGN
	if ch_idx < 0 or ch_idx >= arr.size():
		return
	var ch: Dictionary = arr[ch_idx]
	story_sel = ch_idx
	ov_chapter_n = int(ch["n"])
	story_scene_chapter = ov_chapter_n
	story_lines = (ch.get("lines", []) as Array).duplicate(true)
	story_line_idx = 0
	story_scene_done = false
	story_scene_active = true
	story_reveal = 0.0
	ov_bar_top.size.y = 0.0
	ov_bar_bot.size.y = 0.0
	ov_bar_bot.position.y = 720.0
	story_root.visible = true
	if menu_root != null:
		menu_root.visible = false
	if hud_root != null:
		hud_root.visible = false
	ov_sys_panel.visible = false
	ov_next_btn.visible = true
	if ov_head != null:
		ov_head.text = "CH %d  ·  %s" % [ov_chapter_n, str(ch.get("arc", ""))]
	if ov_line_fill != null:
		ov_line_fill.size.x = 0.0
	ov_auto_t = 1.8
	var tw: Tween = story_root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ov_bar_top, "size:y", 64.0, 0.35).set_ease(Tween.EASE_OUT)
	tw.tween_property(ov_bar_bot, "size:y", 64.0, 0.35).set_ease(Tween.EASE_OUT)
	tw.tween_property(ov_bar_bot, "position:y", 656.0, 0.35).set_ease(Tween.EASE_OUT)
	# animated chapter title card (soft fade in / hold / fade out, no flash)
	ov_card_arc.text = Lang.t(str(ch.get("arc", "")))
	ov_card_title.text = "CHAPTER %d\n%s" % [ov_chapter_n, str(ch["title"])]
	ov_card.visible = true
	ov_card.modulate.a = 0.0
	var ctw: Tween = ov_card.create_tween()
	ctw.tween_property(ov_card, "modulate:a", 1.0, 0.3)
	ctw.tween_interval(1.1)
	ctw.tween_property(ov_card, "modulate:a", 0.0, 0.4)
	ctw.tween_callback(Callable(self, "_hide_ov_card"))
	_refresh_story_line()

func _hide_ov_card() -> void:
	if ov_card != null:
		ov_card.visible = false

func _refresh_story_line() -> void:
	if story_lines.is_empty():
		return
	if story_line_idx < 0:
		story_line_idx = 0
	if story_line_idx >= story_lines.size():
		story_line_idx = story_lines.size() - 1
	var ln: Array = story_lines[story_line_idx]
	var who: String = str(ln[0])
	var txt: String = str(ln[1])
	story_scene_done = false
	story_scene_full = txt
	story_reveal = 0.0
	ov_speaker.text = who
	ov_speaker.add_theme_color_override("font_color", _story_speaker_color(who))
	if ov_speak_bar != null:
		ov_speak_bar.color = _story_speaker_color(who)
	if ov_line_fill != null and story_lines.size() > 0:
		ov_line_fill.size.x = 1120.0 * float(story_line_idx + 1) / float(story_lines.size())
	ov_auto_t = 1.8
	ov_text.text = ""
	ov_prog.text = "CH %d  -  %d / %d" % [story_scene_chapter, story_line_idx + 1, story_lines.size()]
	ov_next_btn.text = "CONTINUE" if story_line_idx < story_lines.size() - 1 else "FINISH"
	var is_sys: bool = who == "SYSTEM"
	ov_sys_panel.visible = is_sys
	if is_sys:
		ov_sys_label.text = "[ SYSTEM ]"
		ov_sys_panel.modulate.a = 0.0
		var stw: Tween = ov_sys_panel.create_tween()
		stw.tween_property(ov_sys_panel, "modulate:a", 1.0, 0.2)
	if main != null:
		main.story_stage_line(who, story_line_idx, story_lines.size())

func _on_overlay_auto() -> void:
	ov_auto = not ov_auto
	if ov_auto_btn != null:
		ov_auto_btn.text = "AUTO: ON" if ov_auto else "AUTO: OFF"
		_style_btn(ov_auto_btn, BTN_BG, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95), 1)
	ov_auto_t = 1.2
	toast("AUTO PLAY ON" if ov_auto else "AUTO PLAY OFF", TEXT_MAIN)

func _on_overlay_next() -> void:
	if menu_shield > 0.0 or not story_scene_active:
		return
	if story_scene_done:
		var arr: Array = main.STORY_CAMPAIGN if main != null else []
		var next_i: int = story_sel + 1
		if next_i < arr.size() and main != null and main.story_chapter_unlocked(arr[next_i]):
			_start_story_chapter(next_i)
		else:
			_on_overlay_close()
		return
	if story_reveal < float(story_scene_full.length()) - 0.5:
		story_reveal = float(story_scene_full.length())
		var is_sys_line: bool = str((story_lines[story_line_idx] as Array)[0]) == "SYSTEM"
		if is_sys_line:
			ov_sys_label.text = "[ SYSTEM ]\n" + story_scene_full
		else:
			ov_text.text = story_scene_full
		return
	story_line_idx += 1
	if story_line_idx >= story_lines.size():
		_finish_story_scene()
		return
	_refresh_story_line()

func _finish_story_scene() -> void:
	story_scene_done = true
	story_scene_active = true
	var newly: bool = false
	if main != null:
		newly = main.finish_story_read(story_scene_chapter)
	var ch: Dictionary = main.story_chapter_by_n(story_scene_chapter) if main != null else {}
	var g: int = int(ch.get("gold", 0))
	var x: int = int(ch.get("xp", 0))
	ov_sys_panel.visible = false
	ov_speaker.text = "CHAPTER %d COMPLETE" % story_scene_chapter
	ov_speaker.add_theme_color_override("font_color", TEXT_MAIN)
	story_scene_full = "%s\n\nReward: +%d gold  +%d EXP%s\n\nThe next chapter opens when your hunter rank and the last chapter allow it." % [str(ch.get("title", "")), g, x, "" if newly else "   (already claimed)"]
	ov_text.text = story_scene_full
	story_reveal = float(story_scene_full.length())
	ov_prog.text = "CH %d  -  DONE" % story_scene_chapter
	var nxt_ok: bool = false
	if main != null:
		var arr: Array = main.STORY_CAMPAIGN
		var ni: int = story_sel + 1
		if ni < arr.size() and main.story_chapter_unlocked(arr[ni]):
			nxt_ok = true
	ov_next_btn.text = "NEXT CHAPTER" if nxt_ok else "BACK TO CHAPTERS"
	if main != null:
		main.story_stage_line("NARRATOR", -1, 0)
	_refresh_story()

func _on_overlay_close() -> void:
	story_scene_active = false
	story_scene_done = false
	if story_root != null:
		story_root.visible = false
	if ov_sys_panel != null:
		ov_sys_panel.visible = false
	if main != null:
		main.story_stage_close()
		_open_panel("story")

func _on_tower_enter() -> void:
	if menu_shield > 0.0 or main == null:
		return
	_close_panels()
	main.start_tower()

func _on_gate_select(i: int) -> void:
	if menu_shield > 0.0:
		return
	if main == null:
		return
	if main.has_method("gate_unlocked") and not main.gate_unlocked(i):
		_dbg("[GATES] GATE_LOCKED %d" % i)
		toast("LOCKED - " + main.gate_lock_reason(i), COL_DANGER)
		return
	main.selected_gate = i
	main.save["selected_gate"] = i
	refresh_menu()

func _on_enter() -> void:
	if menu_shield > 0.0:
		return
	if main == null:
		return
	if not main.gate_unlocked(main.selected_gate):
		_dbg("[GATES] GATE_LOCKED %d" % main.selected_gate)
		toast("LOCKED - " + main.gate_lock_reason(main.selected_gate), COL_DANGER)
		return
	_close_panels()
	main.start_gate(main.selected_gate)

func _on_class_gate() -> void:
	if main == null or menu_shield > 0.0:
		return
	if not main.class_gate_entry_available():
		return
	_close_panels()
	main.start_class_gate()

func _on_add_stat(stat: String) -> void:
	if main.spend_stat(stat):
		refresh_panels()

func _on_skill_rune(sid: String) -> void:
	if main == null:
		return
	_pick_open("rune", sid)

func _on_loadout_pick(slot_i: int) -> void:
	if main == null:
		return
	_pick_open("weapon", str(slot_i))

func _on_loadout_cycle(slot_i: int) -> void:
	if main == null:
		return
	main.cycle_weapon_slot(slot_i)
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

func _on_squad_train() -> void:
	if main == null:
		return
	if main.upgrade_shadow_train():
		refresh_panels()
		refresh_menu()

func _on_challenge(kind: String) -> void:
	if menu_shield > 0.0:
		return
	if main == null:
		return
	_close_panels()
	main.start_challenge(kind)

func _on_lang() -> void:
	if main == null:
		return
	main.toggle_language()

func _on_lang_set(v: String) -> void:
	if main == null:
		return
	main.set_language(v)
	refresh_panels()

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
	var disp_to: String = main.rank_display(to_r) if main != null else to_r
	rankup_letter_label.text = disp_to
	var fsz: int = 150
	if disp_to.length() > 14:
		fsz = 52
	elif disp_to.length() > 9:
		fsz = 66
	elif disp_to.length() > 4:
		fsz = 100
	rankup_letter_label.add_theme_font_size_override("font_size", fsz)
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
	_pick_open("difficulty", "")

func _on_difficulty_pick(di: int) -> void:
	if main == null:
		return
	main.set_difficulty(di)
	refresh_menu()
	refresh_panels()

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
	if not main.ng_plus_unlocked():
		main.set_ng_plus(0)
		return
	_pick_open("ngplus", "")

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

# ---------------- 7.0: the gate STORE, gate settings and the 2D class cards ----------------

func _build_gate_overlays() -> void:
	# the in-gate STORE (every normal gate; the job change quest is restricted): System frame, gold prices
	gate_shop_root = _mk_root(self)
	gate_shop_root.mouse_filter = Control.MOUSE_FILTER_STOP
	gate_shop_root.visible = false
	var gscrim: ColorRect = ColorRect.new()
	gscrim.position = Vector2.ZERO
	gscrim.size = Vector2(1280, 720)
	gscrim.color = Color(0.005, 0.01, 0.02, 0.78)
	gscrim.mouse_filter = Control.MOUSE_FILTER_STOP
	gate_shop_root.add_child(gscrim)
	gate_shop_panel = _mk_panel(gate_shop_root, Vector2(150, 40), Vector2(980, 640), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.55))
	gate_shop_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_add_brackets(gate_shop_panel, Vector2(980, 640), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	_mk_label(gate_shop_panel, "[ SYSTEM ] STORE", Vector2(24, 10), Vector2(520, 34), 22, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(gate_shop_panel, "Spend gold inside the gate. Potions are drunk from the POTION button or the inventory.", Vector2(24, 44), Vector2(600, 20), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	gate_shop_gold_label = _mk_label(gate_shop_panel, "GOLD 0", Vector2(620, 10), Vector2(200, 34), 18, COL_CURRENCY, HORIZONTAL_ALIGNMENT_RIGHT)
	_bold_number(gate_shop_gold_label)
	_mk_button(gate_shop_panel, "CLOSE", Vector2(830, 12), Vector2(130, 40), 12, Callable(self, "_close_gate_shop"))
	for i in range(main.GATE_SHOP_ITEMS.size()):
		var row: Panel = _mk_panel(gate_shop_panel, Vector2(20, 76 + i * 76), Vector2(940, 70), 0.8, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.2))
		gate_shop_rows.append(row)
		var lbl: Label = _mk_label(row, "", Vector2(14, 4), Vector2(710, 62), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		gate_shop_labels.append(lbl)
		var gb: Button = _mk_button(row, "BUY", Vector2(748, 14), Vector2(170, 42), 12, Callable(self, "_on_gate_buy").bind(i), BTN_BG)
		gb.add_theme_color_override("font_color", COL_CURRENCY)
		_style_btn(gb, BTN_BG, Color(COL_CURRENCY.r, COL_CURRENCY.g, COL_CURRENCY.b, 0.6), 1)
		gate_shop_btns.append(gb)
	# gate settings overlay - reachable from the SET button in any gate, including the locked-in job change quest
	gate_settings_root = _mk_root(self)
	gate_settings_root.mouse_filter = Control.MOUSE_FILTER_STOP
	gate_settings_root.visible = false
	var gsscrim: ColorRect = ColorRect.new()
	gsscrim.position = Vector2.ZERO
	gsscrim.size = Vector2(1280, 720)
	gsscrim.color = Color(0.005, 0.01, 0.02, 0.78)
	gsscrim.mouse_filter = Control.MOUSE_FILTER_STOP
	gate_settings_root.add_child(gsscrim)
	gate_settings_panel = _mk_panel(gate_settings_root, Vector2(PANEL_X, PANEL_Y), Vector2(PANEL_W, PANEL_H), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.45))
	(gate_settings_panel as Control).clip_contents = true
	_mk_label(gate_settings_panel, "SETTINGS", Vector2(34, 10), Vector2(760, 46), 25, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(gate_settings_panel, "X", Vector2(PANEL_W - 60.0, 14), Vector2(44, 40), 18, Callable(self, "_close_gate_settings"))
	var gss: ColorRect = ColorRect.new()
	gss.position = Vector2(34, 60)
	gss.size = Vector2(PANEL_W - 68.0, 1)
	gss.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22)
	gss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gate_settings_panel.add_child(gss)
	settings_views.append(_build_settings_view(gate_settings_panel, false))
	gate_acc_panel = _mk_panel(gate_settings_root, Vector2(PANEL_X, PANEL_Y), Vector2(PANEL_W, PANEL_H), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.45))
	(gate_acc_panel as Control).visible = false
	(gate_acc_panel as Control).clip_contents = true
	_mk_label(gate_acc_panel, "ACCESSIBILITY", Vector2(34, 10), Vector2(760, 46), 25, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(gate_acc_panel, "BACK", Vector2(PANEL_W - 164.0, 14), Vector2(92, 40), 12, Callable(self, "_on_gate_access_back"))
	_mk_button(gate_acc_panel, "X", Vector2(PANEL_W - 60.0, 14), Vector2(44, 40), 18, Callable(self, "_close_gate_access"))
	var gss2: ColorRect = ColorRect.new()
	gss2.position = Vector2(34, 60)
	gss2.size = Vector2(PANEL_W - 68.0, 1)
	gss2.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.22)
	gss2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gate_acc_panel.add_child(gss2)
	access_views.append(_build_access_view(gate_acc_panel))
	# 7.1: in-gate inventory overlay (items, gear, potions, quest items, heartstone, weapons)
	gate_inv_root = _mk_root(self)
	gate_inv_root.mouse_filter = Control.MOUSE_FILTER_STOP
	gate_inv_root.visible = false
	var giscrim: ColorRect = ColorRect.new()
	giscrim.position = Vector2.ZERO
	giscrim.size = Vector2(1280, 720)
	giscrim.color = Color(0.005, 0.01, 0.02, 0.78)
	giscrim.mouse_filter = Control.MOUSE_FILTER_STOP
	gate_inv_root.add_child(giscrim)
	gate_inv_panel = _mk_panel(gate_inv_root, Vector2(PANEL_X, PANEL_Y), Vector2(PANEL_W, PANEL_H), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.55))
	gate_inv_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_add_brackets(gate_inv_panel, Vector2(PANEL_W, PANEL_H), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	_mk_label(gate_inv_panel, "INVENTORY", Vector2(24, 12), Vector2(600, 34), 22, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(gate_inv_panel, "CLOSE", Vector2(PANEL_W - 140.0, 14), Vector2(104, 40), 12, Callable(self, "_close_gate_inventory"))
	_build_inventory_body(gate_inv_panel, "gate")
	# 7.1: POTION button quick popup (healing, greater, stamina, mana)
	potion_pop_root = _mk_root(self)
	potion_pop_root.mouse_filter = Control.MOUSE_FILTER_STOP
	potion_pop_root.visible = false
	var ppscrim: ColorRect = ColorRect.new()
	ppscrim.position = Vector2.ZERO
	ppscrim.size = Vector2(1280, 720)
	ppscrim.color = Color(0.005, 0.01, 0.02, 0.78)
	ppscrim.mouse_filter = Control.MOUSE_FILTER_STOP
	potion_pop_root.add_child(ppscrim)
	var pp: Panel = _mk_panel(potion_pop_root, Vector2(400, 120), Vector2(480, 470), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.55))
	pp.mouse_filter = Control.MOUSE_FILTER_STOP
	_add_brackets(pp, Vector2(480, 470), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	_mk_label(pp, "POTIONS", Vector2(24, 10), Vector2(300, 30), 18, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_button(pp, "CLOSE", Vector2(374, 12), Vector2(90, 36), 11, Callable(self, "_close_potion_pop"))
	for i in range(4):
		var prow: Panel = _mk_panel(pp, Vector2(20, 60 + i * 98), Vector2(440, 86), 0.8, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.2))
		var plbl: Label = _mk_label(prow, "", Vector2(14, 8), Vector2(300, 70), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
		plbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		plbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		potion_pop_labels.append(plbl)
		potion_pop_rows.append(prow)
		var pbtn: Button = _mk_button(prow, "USE", Vector2(324, 22), Vector2(100, 42), 13, Callable(self, "_on_potion_pop_use").bind(i), BTN_BG)
		potion_pop_btns.append(pbtn)
	# 7.2: empty popup line (Instinct's copy); the rows hide while the bag holds no potion
	potion_pop_empty = _mk_label(pp, "No potions.", Vector2(24, 70), Vector2(432, 40), 13, TEXT_DIM)
	potion_pop_empty.visible = false
	# 7.2: heartstone use confirm - System line in brackets, YES / NO (Instinct's copy)
	heart_confirm_root = _mk_root(self)
	heart_confirm_root.mouse_filter = Control.MOUSE_FILTER_STOP
	heart_confirm_root.visible = false
	var hcscrim: ColorRect = ColorRect.new()
	hcscrim.position = Vector2.ZERO
	hcscrim.size = Vector2(1280, 720)
	hcscrim.color = Color(0.005, 0.01, 0.02, 0.78)
	hcscrim.mouse_filter = Control.MOUSE_FILTER_STOP
	heart_confirm_root.add_child(hcscrim)
	var hcp: Panel = _mk_panel(heart_confirm_root, Vector2(310, 220), Vector2(660, 250), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.55))
	hcp.mouse_filter = Control.MOUSE_FILTER_STOP
	_add_brackets(hcp, Vector2(660, 250), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	var hcl: Label = _mk_label(hcp, "[USING THE HEARTSTONE WILL END THE JOB CHANGE QUEST. CONTINUE?]", Vector2(30, 30), Vector2(600, 120), 16, COL_SYSTEM)
	hcl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hcl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mk_button(hcp, "YES", Vector2(110, 174), Vector2(200, 52), 16, Callable(self, "_on_heart_confirm_yes"), BTN_BG)
	_mk_button(hcp, "NO", Vector2(350, 174), Vector2(200, 52), 16, Callable(self, "_on_heart_confirm_no"), BTN_BG)
	# 7.10: first-join tutorial ask - YES / NO modal, asked once (the answer is saved)
	tutorial_ask_root = _mk_root(self)
	tutorial_ask_root.mouse_filter = Control.MOUSE_FILTER_STOP
	tutorial_ask_root.visible = false
	var tascrim: ColorRect = ColorRect.new()
	tascrim.position = Vector2.ZERO
	tascrim.size = Vector2(1280, 720)
	tascrim.color = Color(0.005, 0.01, 0.02, 0.78)
	tascrim.mouse_filter = Control.MOUSE_FILTER_STOP
	tutorial_ask_root.add_child(tascrim)
	var tasp: Panel = _mk_panel(tutorial_ask_root, Vector2(280, 190), Vector2(720, 340), 0.985, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.55))
	tasp.mouse_filter = Control.MOUSE_FILTER_STOP
	_add_brackets(tasp, Vector2(720, 340), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
	var tas_title: Label = _mk_label(tasp, "[ DO YOU WANT TO PLAY THE TUTORIAL? ]", Vector2(30, 24), Vector2(660, 60), 18, COL_SYSTEM)
	tas_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var tas_sub: Label = _mk_label(tasp, "The tutorial teaches the controls, the hub and how to leave a gate through the portal. You can replay it any time from the TUTORIAL button.", Vector2(40, 88), Vector2(640, 110), 13, TEXT_MAIN)
	tas_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tas_sub.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_mk_button(tasp, "YES", Vector2(130, 250), Vector2(200, 56), 17, Callable(self, "_on_tutorial_ask_yes"), BTN_BG)
	_mk_button(tasp, "NO", Vector2(390, 250), Vector2(200, 56), 17, Callable(self, "_on_tutorial_ask_no"), BTN_BG)

func show_tutorial_ask() -> void:
	if tutorial_ask_root != null:
		tutorial_ask_root.visible = true

func _on_tutorial_ask_yes() -> void:
	if tutorial_ask_root != null:
		tutorial_ask_root.visible = false
	if main != null and main.has_method("tutorial_ask_answer"):
		main.tutorial_ask_answer(true)

func _on_tutorial_ask_no() -> void:
	if tutorial_ask_root != null:
		tutorial_ask_root.visible = false
	if main != null and main.has_method("tutorial_ask_answer"):
		main.tutorial_ask_answer(false)

func _on_gate_shop() -> void:
	if main == null or main.state != "gate":
		return
	if bool(main.class_gate):
		toast("[SHOP ABILITY IS RESTRICTED]", COL_SYSTEM)
		return
	if result_root.visible or defeat_root.visible or pause_root.visible:
		return
	main.pause_game()
	if not main.get_tree().paused:
		return
	gate_shop_root.visible = true
	if main.has_method("tut_note"):
		main.tut_note("shop")
	_refresh_gate_shop()
	joy_id = -1
	joy_knob = Vector2.ZERO
	attack_hold_id = -1
	look_id = -1
	main.set_joy(Vector2.ZERO)

func _refresh_gate_shop() -> void:
	if main == null:
		return
	if gate_shop_gold_label != null:
		gate_shop_gold_label.text = Lang.t("GOLD %d" % int(main.save["gold"]))
	for i in range(gate_shop_labels.size()):
		(gate_shop_labels[i] as Label).text = main.gate_shop_item_text(i)
		if i < gate_shop_btns.size():
			(gate_shop_btns[i] as Button).disabled = not main.gate_shop_can_buy(i)

func _close_gate_shop() -> void:
	if gate_shop_root == null or not gate_shop_root.visible:
		return
	gate_shop_root.visible = false
	if main != null and main.state == "gate":
		main.resume_game()

func _on_gate_buy(i: int) -> void:
	if main == null:
		return
	var it: Dictionary = main.gate_shop_item(i)
	if it.is_empty():
		return
	main.bump_event("panel_shop")
	main.buy_gate_shop_item(str(it["id"]))
	_refresh_gate_shop()

func _tab_potion_kinds() -> Array:
	return ["heal", "great", "stamina", "mana"]

func _on_gate_potion() -> void:
	if main == null or main.state != "gate":
		return
	if result_root.visible or defeat_root.visible or pause_root.visible:
		return
	if potion_pop_root == null or potion_pop_root.visible:
		return
	if main.has_method("class_gate_lock_active") and main.class_gate_lock_active():
		main.pause_for_settings()
	else:
		main.pause_game()
	if not main.get_tree().paused:
		return
	potion_pop_root.visible = true
	if main.has_method("tut_note"):
		main.tut_note("potion")
	_refresh_potion_pop()
	joy_id = -1
	joy_knob = Vector2.ZERO
	attack_hold_id = -1
	look_id = -1
	main.set_joy(Vector2.ZERO)

func _refresh_potion_pop() -> void:
	if main == null:
		return
	var kinds: Array = _tab_potion_kinds()
	var total_n: int = 0
	for kk in kinds:
		total_n += main.potion_count(str(kk))
	if potion_pop_empty != null:
		potion_pop_empty.visible = total_n <= 0
	for i in range(potion_pop_rows.size()):
		(potion_pop_rows[i] as Panel).visible = total_n > 0
	for i in range(potion_pop_labels.size()):
		var k: String = str(kinds[i])
		# 7.2 copy: name, count, effect, price (HEALING POTION 40% HP 60G)
		(potion_pop_labels[i] as Label).text = "%s  x%d  -  %s  -  %dG" % [main.potion_display_name(k), main.potion_count(k), main.potion_effect_text(k), main.potion_price(k)]
		if i < potion_pop_btns.size():
			(potion_pop_btns[i] as Button).disabled = main.potion_count(k) <= 0

func _on_potion_pop_use(i: int) -> void:
	if main == null:
		return
	var kinds: Array = _tab_potion_kinds()
	if i < 0 or i >= kinds.size():
		return
	main.use_potion(str(kinds[i]))
	_refresh_potion_pop()

func _close_potion_pop() -> void:
	if potion_pop_root == null or not potion_pop_root.visible:
		return
	potion_pop_root.visible = false
	if main != null and main.state == "gate":
		main.resume_game()

func _on_gate_inventory() -> void:
	if main == null or main.state != "gate":
		return
	if result_root.visible or defeat_root.visible or pause_root.visible:
		return
	if gate_inv_root == null or gate_inv_root.visible:
		return
	if main.has_method("class_gate_lock_active") and main.class_gate_lock_active():
		main.pause_for_settings()
	else:
		main.pause_game()
	if not main.get_tree().paused:
		return
	gate_inv_root.visible = true
	if main.has_method("tut_note"):
		main.tut_note("inventory")
	_refresh_inventory_views()
	joy_id = -1
	joy_knob = Vector2.ZERO
	attack_hold_id = -1
	look_id = -1
	main.set_joy(Vector2.ZERO)

func _close_gate_inventory() -> void:
	if gate_inv_root == null or not gate_inv_root.visible:
		return
	if heart_confirm_root != null:
		heart_confirm_root.visible = false
	gate_inv_root.visible = false
	if main != null and main.state == "gate":
		main.resume_game()

func _build_inventory_body(parent: Control, tag: String) -> void:
	var v: Dictionary = {"tag": tag}
	v["summary"] = _mk_label(parent, "", Vector2(24, 68), Vector2(1150, 24), 12, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	_mk_label(parent, "CONSUMABLES", Vector2(24, 100), Vector2(540, 18), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var pl: Label = _mk_label(parent, "", Vector2(24, 120), Vector2(560, 88), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	pl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	v["potions"] = pl
	var pbtns: Array = []
	var pnames: Array = ["USE", "USE", "USE", "USE"]
	var pkinds: Array = ["heal", "great", "stamina", "mana"]
	for i in range(4):
		pbtns.append(_mk_button(parent, str(pnames[i]), Vector2(24 + i * 136, 212), Vector2(128, 38), 9, Callable(self, "_on_inv_potion").bind(str(pkinds[i])), BTN_BG))
	v["potion_btns"] = pbtns
	_mk_label(parent, "QUEST ITEMS", Vector2(24, 262), Vector2(540, 18), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var ql: Label = _mk_label(parent, "", Vector2(24, 282), Vector2(380, 76), 10, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ql.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	v["quest"] = ql
	v["heart_btn"] = _mk_button(parent, "USE", Vector2(410, 284), Vector2(168, 44), 9, Callable(self, "_on_inv_heartstone"), BTN_BG)
	_mk_label(parent, "EQUIPMENT", Vector2(24, 362), Vector2(540, 18), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var gl: Label = _mk_label(parent, "", Vector2(24, 382), Vector2(560, 88), 9, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	gl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	v["gear"] = gl
	_mk_label(parent, "SPARE GEAR  -  TAP TO PICK", Vector2(24, 474), Vector2(430, 18), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var sp_sc: ScrollContainer = ScrollContainer.new()
	sp_sc.position = Vector2(24, 494)
	sp_sc.size = Vector2(430, 150)
	sp_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(sp_sc)
	var sp_vb: VBoxContainer = VBoxContainer.new()
	sp_vb.custom_minimum_size = Vector2(410, 0)
	sp_vb.add_theme_constant_override("separation", 4)
	sp_sc.add_child(sp_vb)
	v["spare_vb"] = sp_vb
	v["spare_equip"] = _mk_button(parent, "EQUIP", Vector2(462, 536), Vector2(108, 36), 9, Callable(self, "_on_gear_equip"), BTN_BG)
	_mk_label(parent, "WEAPONS", Vector2(620, 68), Vector2(556, 18), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var wl: Label = _mk_label(parent, "", Vector2(620, 88), Vector2(556, 114), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	wl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	v["weapons"] = wl
	var wbtns: Array = []
	for i in range(5):
		var bx: float = 620.0 + float(i % 2) * 282.0
		var by: float = 208.0 + float(int(i / 2)) * 44.0
		wbtns.append(_mk_button(parent, "EQUIP", Vector2(bx, by), Vector2(274, 38), 10, Callable(self, "_on_inv_weapon").bind(i), BTN_BG))
	v["weapon_btns"] = wbtns
	_mk_label(parent, "BLADE COLLECTION", Vector2(620, 352), Vector2(556, 18), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var cl: Label = _mk_label(parent, "", Vector2(620, 372), Vector2(556, 150), 11, TEXT_MAIN, HORIZONTAL_ALIGNMENT_LEFT)
	cl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	v["collection"] = cl
	var hint: Label = _mk_label(parent, "Potion counts here are the same counts the POTION button and the gate store use. Gear and weapon changes save at once.", Vector2(620, 536), Vector2(556, 76), 9, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	inv_views.append(v)

func _refresh_inventory_views() -> void:
	if main == null:
		return
	for vv in inv_views:
		var view: Dictionary = vv
		(view["summary"] as Label).text = main.inventory_summary_text()
		(view["potions"] as Label).text = main.potions_inventory_text()
		var kinds: Array = _tab_potion_kinds()
		var pbt: Array = view["potion_btns"]
		for i in range(pbt.size()):
			var k: String = str(kinds[i])
			var pb: Button = pbt[i]
			pb.disabled = main.state != "gate" or main.potion_count(k) <= 0
			pb.text = Lang.t("USE")
		(view["quest"] as Label).text = main.quest_items_text()
		var hb: Button = view["heart_btn"]
		hb.disabled = not main.can_use_heartstone_now()
		hb.text = Lang.t("USE")
		(view["gear"] as Label).text = main.gear_text()
		var inv_arr: Array = main.save["inventory"]
		if gear_sel >= inv_arr.size():
			gear_sel = max(0, inv_arr.size() - 1)
		_fill_spare_rows(view.get("spare_vb", null), inv_arr)
		(view["spare_equip"] as Button).disabled = inv_arr.is_empty()
		(view["weapons"] as Label).text = main.weapons_inventory_text()
		var wbt: Array = view["weapon_btns"]
		var wlines: Array = main.weapon_class_lines()
		for i in range(wbt.size()):
			var wb: Button = wbt[i]
			if i < wlines.size():
				var wd: Dictionary = wlines[i]
				wb.visible = true
				if bool(wd["equipped"]):
					wb.text = Lang.t("EQUIPPED")
				elif bool(wd["owned"]):
					wb.text = Lang.t("EQUIP")
				else:
					wb.text = Lang.t("NOT FOUND")
				wb.disabled = not bool(wd["owned"]) or bool(wd["equipped"])
			else:
				wb.visible = false
		(view["collection"] as Label).text = main.blade_collection_text()

func _on_inv_potion(kind: String) -> void:
	if main == null:
		return
	main.use_potion(kind)
	_refresh_inventory_views()
	if potion_pop_root != null and potion_pop_root.visible:
		_refresh_potion_pop()

func _on_inv_heartstone() -> void:
	if main == null:
		return
	if not main.can_use_heartstone_now():
		return
	# 7.2: a confirm before the heartstone is used (Instinct's copy): USE -> YES / NO
	if heart_confirm_root != null:
		heart_confirm_root.visible = true
		return
	var used: bool = false
	if main.has_method("use_heartstone_item"):
		used = main.use_heartstone_item()
	if used:
		if gate_inv_root != null and gate_inv_root.visible:
			_close_gate_inventory()
		return
	_refresh_inventory_views()

func _on_heart_confirm_yes() -> void:
	if heart_confirm_root != null:
		heart_confirm_root.visible = false
	if main == null:
		return
	var used: bool = false
	if main.has_method("use_heartstone_item"):
		used = main.use_heartstone_item()
	if used:
		if gate_inv_root != null and gate_inv_root.visible:
			_close_gate_inventory()
		return
	_refresh_inventory_views()

func _on_heart_confirm_no() -> void:
	if heart_confirm_root != null:
		heart_confirm_root.visible = false

func _on_inv_weapon(i: int) -> void:
	if main == null:
		return
	var wlines: Array = main.weapon_class_lines()
	if i < 0 or i >= wlines.size():
		return
	var wd: Dictionary = wlines[i]
	main.equip_weapon_class(str(wd["id"]))
	_refresh_inventory_views()

func _on_gate_settings() -> void:
	if main == null or main.state != "gate" or main.player == null:
		return
	if result_root.visible or defeat_root.visible:
		return
	if main.has_method("class_gate_lock_active") and main.class_gate_lock_active():
		# 7.0: the job change quest is locked in, but Settings stays reachable
		if main.has_method("pause_for_settings"):
			main.pause_for_settings()
		if not main.get_tree().paused:
			return
		gate_settings_root.visible = true
		gate_settings_panel.visible = true
		if gate_acc_panel != null:
			gate_acc_panel.visible = false
		if main.has_method("tut_note"):
			main.tut_note("gate_settings")
		refresh_settings()
		joy_id = -1
		joy_knob = Vector2.ZERO
		attack_hold_id = -1
		look_id = -1
		main.set_joy(Vector2.ZERO)
		return
	if pause_root.visible:
		return
	hud_settings_mode = true
	_on_pause()
	if pause_root.visible:
		_on_pause_settings()
		if main.has_method("tut_note"):
			main.tut_note("gate_settings")
	else:
		hud_settings_mode = false

func _close_gate_settings() -> void:
	if gate_settings_root == null:
		return
	gate_settings_root.visible = false
	if gate_acc_panel != null:
		gate_acc_panel.visible = false
	gate_settings_panel.visible = true
	if main != null and main.state == "gate":
		main.resume_game()

func _on_gate_access_back() -> void:
	if gate_acc_panel != null:
		gate_acc_panel.visible = false
	if gate_settings_panel != null:
		gate_settings_panel.visible = true
	refresh_settings()

func _close_gate_access() -> void:
	_on_gate_access_back()

func open_class_offer(main_ref) -> Control:
	if class_offer_node == null or not is_instance_valid(class_offer_node):
		class_offer_node = ClassOfferScript.new()
		class_offer_node.position = Vector2.ZERO
		class_offer_node.size = Vector2(DESIGN_W, DESIGN_H)
		class_offer_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scaled_root.add_child(class_offer_node)
	class_offer_node.build(main_ref)
	return class_offer_node

func close_class_offer() -> void:
	if class_offer_node != null and is_instance_valid(class_offer_node):
		class_offer_node.visible = false
		class_offer_node.queue_free()
	class_offer_node = null

func _on_pause() -> void:
	if main == null or main.state != "gate":
		return
	if result_root.visible or defeat_root.visible:
		return
	if main.has_method("class_gate_lock_active") and main.class_gate_lock_active():
		toast("JOB CHANGE QUEST  -  NO PAUSE", COL_SYSTEM)
		_dbg("[GATES] CLASS_LOCKED")
		return
	if squad_pick_root != null and squad_pick_root.visible:
		_on_squad_pick_cancel()
		return
	main.pause_game()
	pause_root.visible = true
	pause_panel.visible = true
	pause_settings_panel.visible = false
	if acc_pause_panel != null:
		acc_pause_panel.visible = false
	pause_abandon_armed = false
	joy_id = -1
	joy_knob = Vector2.ZERO
	attack_hold_id = -1
	look_id = -1
	main.set_joy(Vector2.ZERO)

func _on_pause_settings() -> void:
	pause_panel.visible = false
	pause_settings_panel.visible = true
	if acc_pause_panel != null:
		acc_pause_panel.visible = false
	refresh_settings()

func _on_pause_access() -> void:
	if gate_settings_root != null and gate_settings_root.visible:
		if gate_settings_panel != null:
			gate_settings_panel.visible = false
		if gate_acc_panel != null:
			gate_acc_panel.visible = true
		refresh_settings()
		return
	pause_panel.visible = false
	pause_settings_panel.visible = false
	if acc_pause_panel != null:
		acc_pause_panel.visible = true
	refresh_settings()

func _on_pause_access_back() -> void:
	if acc_pause_panel != null:
		acc_pause_panel.visible = false
	pause_panel.visible = false
	pause_settings_panel.visible = true
	refresh_settings()

func _close_pause_access() -> void:
	if acc_pause_panel != null:
		acc_pause_panel.visible = false
	pause_settings_panel.visible = true
	refresh_settings()

func _close_pause_settings() -> void:
	if hud_settings_mode:
		hud_settings_mode = false
		pause_settings_panel.visible = false
		if acc_pause_panel != null:
			acc_pause_panel.visible = false
		pause_panel.visible = true
		pause_root.visible = false
		if main != null and main.state == "gate":
			main.resume_game()
		return
	pause_settings_panel.visible = false
	if acc_pause_panel != null:
		acc_pause_panel.visible = false
	pause_panel.visible = true

func _on_resume() -> void:
	if acc_pause_panel != null and acc_pause_panel.visible:
		acc_pause_panel.visible = false
		pause_settings_panel.visible = true
		return
	if pause_settings_panel.visible:
		pause_settings_panel.visible = false
		pause_panel.visible = true
		return
	pause_root.visible = false
	pause_panel.visible = true
	pause_abandon_armed = false
	main.resume_game()

func _on_abandon() -> void:
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false
	if acc_pause_panel != null:
		acc_pause_panel.visible = false
	pause_abandon_armed = false
	main.abandon_gate()

func _on_return_hub() -> void:
	main.return_to_hub()

func handle_back() -> bool:
	if main == null:
		return false
	if tutorial_ask_root != null and tutorial_ask_root.visible:
		_on_tutorial_ask_no()
		return true
	if heart_confirm_root != null and heart_confirm_root.visible:
		_on_heart_confirm_no()
		return true
	if pick_root != null and pick_root.visible:
		_on_pick_close()
		return true
	if gate_inv_root != null and gate_inv_root.visible:
		_close_gate_inventory()
		return true
	if potion_pop_root != null and potion_pop_root.visible:
		_close_potion_pop()
		return true
	if gate_shop_root != null and gate_shop_root.visible:
		_close_gate_shop()
		return true
	if gate_settings_root != null and gate_settings_root.visible:
		if gate_acc_panel != null and gate_acc_panel.visible:
			_on_gate_access_back()
		else:
			_close_gate_settings()
		return true
	if ending_root != null and ending_root.visible:
		_on_ending_continue()
		return true
	if rankup_active:
		_close_rankup()
		return true
	if quest_root.visible:
		quest_root.visible = false
		return true
	if squad_pick_root != null and squad_pick_root.visible:
		_on_squad_pick_cancel()
		return true
	if main.state == "gate":
		if result_root.visible or defeat_root.visible:
			main.return_to_hub()
			return true
		if main.has_method("class_gate_lock_active") and main.class_gate_lock_active():
			toast("JOB CHANGE QUEST  -  NO PAUSE", COL_SYSTEM)
			_dbg("[GATES] CLASS_LOCKED")
			return true
		if pause_root.visible:
			if acc_pause_panel != null and acc_pause_panel.visible:
				_on_pause_access_back()
			elif pause_settings_panel.visible:
				_close_pause_settings()
			else:
				_on_resume()
			return true
		_on_pause()
		return true
	if story_root != null and story_root.visible and story_scene_active:
		_on_overlay_close()
		return true
	if modal_root != null and modal_root.visible:
		_close_panels()
		return true
	return false

func show_result(txt: String, title: String = "GATE CLEARED") -> void:
	if result_title != null:
		result_title.text = Lang.t(title)
	result_body.text = Lang.t(txt)
	result_root.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false

func show_defeat() -> void:
	if defeat_title != null:
		defeat_title.text = Lang.t("YOU FELL")
	if defeat_body != null:
		defeat_body.text = Lang.t("The gate pushed you back.\nGear and level are safe.")
	defeat_root.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false

# 5.0: dying in a gate break - GATE BROKEN result screen (gold halved, next run carries the penalty)
func show_defeat_broken(lost: int, kills: int, low_kills: bool) -> void:
	if defeat_title != null:
		defeat_title.text = Lang.t("GATE BROKEN")
	if defeat_body != null:
		var b: String = ""
		if low_kills:
			b = Lang.t("GATE COLLAPSED  -  NOT ENOUGH KILLS (%d / %d)" % [kills, int(main.GATE_BREAK_KILLS)]) + "\n"
		b += Lang.t("GOLD HALVED  -%d" % lost) + "\n"
		b += Lang.t("Next gate: max HP -30%, ultimate sealed until the first boss.") + "\n"
		b += Lang.t("Gear and level are safe.")
		defeat_body.text = b
	defeat_root.visible = true
	pause_root.visible = false
	pause_panel.visible = true
	pause_settings_panel.visible = false

func damage_vignette() -> void:
	# 5.2: one soft close-in and settle per hit. No stacking, no strobe, no repeat: a hit that lands while the
	# pulse is still running lets the running pulse finish (hits a second apart each get their own pulse).
	if vig_close_t <= 0.0:
		vig_close_t = VIG_CLOSE_DUR

func flash_damage() -> void:
	damage_vignette()

func set_tutorial(txt: String) -> void:
	if tut_label == null:
		return
	tut_label.text = Lang.t(txt)
	tut_label.visible = txt != ""

func banner(txt: String, col: Color = TEXT_MAIN, dur: float = 1.6) -> void:
	wave_label.text = Lang.t(txt)
	wave_label.add_theme_color_override("font_color", col)
	wave_label.modulate.a = 1.0
	wave_label.pivot_offset = Vector2(400, 44)
	wave_label.scale = Vector2(0.82, 0.82)
	var tw: Tween = wave_label.create_tween()
	tw.tween_property(wave_label, "scale", Vector2(1, 1), 0.24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	banner_t = dur

func toast(txt: String, col: Color = Color(1, 1, 1)) -> void:
	toast_label.text = txt
	toast_label.add_theme_color_override("font_color", col)
	toast_label.modulate.a = 1.0
	if menu_toast_label != null:
		menu_toast_label.text = txt
		menu_toast_label.add_theme_color_override("font_color", col)
		menu_toast_label.modulate.a = 1.0
	toast_t = 2.2

func _refresh_hunter_preview() -> void:
	if main == null or hunter_prev_vp == null or hunter_prev_holder == null:
		return
	var hid: String = ""
	var hm: Dictionary = main.hunter_mode_def()
	if not hm.is_empty():
		hid = str(hm.get("id", ""))
	else:
		var team: Array = main.save.get("hunter_team", [])
		for t in team:
			var tid: String = str(t)
			if tid != "" and main.hunter_owned(tid):
				hid = tid
				break
	if hid == hunter_prev_picked and not hunter_prev_model.is_empty():
		return
	hunter_prev_picked = hid
	for c in hunter_prev_holder.get_children():
		c.queue_free()
	hunter_prev_model = {}
	var hd: Dictionary = Combat.hunter_def(hid) if hid != "" else {}
	var col: Color = hd.get("col", Color(0.45, 0.85, 1.0))
	var wk: String = str(hd.get("wclass", "dagger")) if not hd.is_empty() else "worn"
	var md: Dictionary = Models.build_hunter(col, wk)
	if not hd.is_empty():
		Models.style_hunter(md, hid, col, col, hd.get("look", {}))
		hunter_prev_model = md
	else:
		hunter_prev_model = md
	var root: Node3D = md["root"]
	hunter_prev_holder.add_child(root)
	root.position = Vector3(0.0, -0.02, 0.0)
	root.rotation.y = 0.3

func _process(delta: float) -> void:
	if main == null:
		return
	if hunter_prev_holder != null and is_instance_valid(hunter_prev_holder) and hunter_prev_holder.get_child_count() > 0:
		hunter_prev_holder.rotation.y += delta * 0.5
	layout_check_t -= delta
	if layout_check_t <= 0.0:
		layout_check_t = 0.25
		_update_layout()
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
	if story_scene_active and not story_scene_done and story_scene_full != "" and story_root != null and story_root.visible:
		if story_reveal < float(story_scene_full.length()):
			story_reveal = min(float(story_scene_full.length()), story_reveal + delta * 58.0)
			var part: String = story_scene_full.substr(0, int(floor(story_reveal)))
			var is_sys_line: bool = story_line_idx >= 0 and story_line_idx < story_lines.size() and str((story_lines[story_line_idx] as Array)[0]) == "SYSTEM"
			if is_sys_line:
				if ov_sys_label != null:
					ov_sys_label.text = "[ SYSTEM ]\n" + part
			elif ov_text != null:
				ov_text.text = part
	if story_scene_active and not story_scene_done and ov_auto and story_root != null and story_root.visible:
		if story_reveal >= float(story_scene_full.length()) - 0.5:
			ov_auto_t -= delta
			if ov_auto_t <= 0.0:
				ov_auto_t = 1.8
				_on_overlay_next()
		else:
			ov_auto_t = 1.2
	if hub_hint_label != null and menu_root != null and menu_root.visible:
		hub_hint_label.visible = not main.hub_walk_marked
	if say_t > 0.0:
		say_t -= delta
		if hub_say_label != null and menu_root != null and menu_root.visible:
			hub_say_label.modulate.a = clamp(say_t / 0.7, 0.0, 1.0)
	if toast_t > 0.0:
		toast_t -= delta
		toast_label.modulate.a = clamp(toast_t / 0.6, 0.0, 1.0)
		if menu_toast_label != null:
			menu_toast_label.modulate.a = clamp(toast_t / 0.6, 0.0, 1.0)
	if caption_t > 0.0:
		caption_t -= delta
		if caption_label != null:
			caption_label.modulate.a = clamp(caption_t / 0.5, 0.0, 1.0)
			if caption_t <= 0.0:
				caption_label.visible = false
	if main != null and not main.acc_captions_on() and caption_label != null and caption_label.visible:
		caption_label.visible = false
	_update_tour_overlay(delta)
	if vig_close_t > 0.0:
		vig_close_t = max(0.0, vig_close_t - delta)
		var vk: float = 1.0 - vig_close_t / VIG_CLOSE_DUR
		if vk < VIG_CLOSE_RISE_K:
			var vx: float = vk / VIG_CLOSE_RISE_K
			vig_close = 1.0 - (1.0 - vx) * (1.0 - vx)
		else:
			var vq: float = (vk - VIG_CLOSE_RISE_K) / (1.0 - VIG_CLOSE_RISE_K)
			vig_close = 0.5 + 0.5 * cos(PI * vq)
		if vig_close_t <= 0.0:
			vig_close = 0.0
		if vig_mat != null:
			vig_mat.set_shader_parameter("close", vig_close)
	if photo_on:
		return
	if hud_root.visible and main.player != null:
		var p = main.player
		hp_bar.set_values(p.hp, p.max_hp, Lang.t("HP %d / %d" % [int(ceil(p.hp)), int(ceil(p.max_hp))]))
		hp_bar.set("fill_col", main.hp_fill_color(p.hp / max(p.max_hp, 0.0001)))
		if stamina_bar != null:
			stamina_bar.set_values(main.stamina, main.stamina_max(), Lang.t("STAMINA %d" % int(round(main.stamina))))
		if mana_bar != null:
			mana_bar.set_values(main.mana, main.mana_max(), Lang.t("MANA %d" % int(round(main.mana))))
		var lv: int = int(main.save["level"])
		xp_bar.set_values(float(main.save["xp"]), float(main.xp_needed(lv)), "")
		level_label.text = Lang.t("LV %d  ·  RANK %s  ·  SP %d" % [lv, main.rank_display(), int(main.save["stat_points"])])
		gold_label.text = Lang.t("GOLD %d" % int(main.save["gold"]))
		if shop_hud_btn != null:
			shop_hud_btn.visible = not bool(main.class_gate)
		if potion_hud_btn != null:
			var pc_h: int = main.potion_count("heal")
			var pc_g: int = main.potion_count("great")
			var pc_s: int = main.potion_count("stamina")
			var pc_m: int = main.potion_count("mana")
			potion_hud_btn.text = Lang.t("POTION  H%d G%d S%d M%d" % [pc_h, pc_g, pc_s, pc_m])
			if pc_h + pc_g + pc_s + pc_m <= 0:
				potion_hud_btn.add_theme_color_override("font_color", Color(0.62, 0.68, 0.76))
			else:
				potion_hud_btn.add_theme_color_override("font_color", TEXT_MAIN)
		if set_hud_btn != null:
			set_hud_btn.text = Lang.t("SET")
		var gname: String = Lang.t(str(main.gate.get("name", "")))
		if main.ng_plus() > 0:
			gname = Lang.t("NG+%d  %s" % [main.ng_plus(), gname])
		var efl: String = Lang.t("  FLOOR %d" % int(main.endless_floor)) if main.endless else ""
		if main.boss != null and is_instance_valid(main.boss) and main.boss.alive:
			gate_label.text = Lang.t("%s%s" % [gname, efl])
			boss_bar.visible = true
			boss_label.visible = true
			boss_bar.set_values(main.boss.hp, main.boss.max_hp, "")
			var bname: String = Lang.t(str(main.boss.name_str)) if Lang.is_ar() else str(main.boss.name_str).to_upper()
			var btag: String = ""
			if int(main.boss.get("phase")) == 3:
				btag = Lang.t("  -  FINAL STAND")
			elif bool(main.boss.enraged):
				btag = Lang.t("  -  ENRAGED")
			boss_label.text = bname + btag
		else:
			boss_bar.visible = false
			boss_label.visible = false
			if bool(main.class_gate):
				gate_label.text = Lang.t("%s  -  %s" % [gname, str(main.class_quest_phase_label())])
			else:
				gate_label.text = Lang.t("%s%s  ·  WAVE %d/%d" % [gname, efl, min(main.wave_idx + 1, main.wave_total()), main.wave_total()])
		hud_canvas.queue_redraw()

# ---------------- INPUT ----------------

func _logical(pos: Vector2) -> Vector2:
	# 4.7: inverse of the scaled root transform (works at every aspect ratio and safe-area inset)
	return to_design(pos)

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
	if kc == KEY_9:
		# 3.9: the 8th skill (Frost Nova) sits on key 9 past the ultimate on 8
		if main.SKILL_IDS.size() > 7:
			main.use_skill(str(main.SKILL_IDS[7]))
		return true
	if kc == KEY_Q or kc == KEY_E:
		if main.qte_active:
			main.on_qte_tapped()
			return true
	if kc == KEY_SPACE or kc == KEY_J:
		if main.player != null:
			main.player.try_attack()
		return true
	if kc == KEY_SHIFT or kc == KEY_K:
		if main.player != null:
			main.player.try_dodge()
		return true
	if kc == KEY_R:
		main.swap_weapon()
		return true
	if kc == KEY_H:
		main.use_support()
		return true
	if kc == KEY_G:
		main.squad_summon()
		return true
	if kc == KEY_V:
		if photo_on:
			_exit_photo()
		else:
			_on_photo_mode()
		return true
	if kc == KEY_F and float(main.shadow_step_t) > 0.0:
		main.on_shadow_step_tapped()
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
	# DESKTOP_MOUSE_TO_TOUCH: on desktop the mouse acts as a finger (left click = tap, left drag = touch drag)
	if event is InputEventMouseButton:
		var mbtn_d: InputEventMouseButton = event
		if mbtn_d.button_index == MOUSE_BUTTON_LEFT:
			var mtouch_d: InputEventScreenTouch = InputEventScreenTouch.new()
			mtouch_d.index = -2
			mtouch_d.position = mbtn_d.position
			mtouch_d.pressed = mbtn_d.pressed
			event = mtouch_d
	elif event is InputEventMouseMotion:
		var mmot_d: InputEventMouseMotion = event
		if (mmot_d.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			var mdrag_d: InputEventScreenDrag = InputEventScreenDrag.new()
			mdrag_d.index = -2
			mdrag_d.position = mmot_d.position
			event = mdrag_d
	if photo_on:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_V or event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
				_exit_photo()
			return
		if event is InputEventScreenTouch and event.pressed:
			_exit_photo()
			return
		if event is InputEventMouseButton and event.pressed:
			_exit_photo()
			return
		return
	if event is InputEventKey:
		if main.state == "gate" and hud_root.visible:
			if squad_pick_root != null and squad_pick_root.visible:
				if event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.keycode == KEY_P):
					_on_squad_pick_cancel()
				return
			if not pause_root.visible and not result_root.visible and not defeat_root.visible and not (gate_shop_root != null and gate_shop_root.visible) and not (gate_settings_root != null and gate_settings_root.visible) and not (gate_inv_root != null and gate_inv_root.visible) and not (potion_pop_root != null and potion_pop_root.visible):
				if _key_action(event):
					return
		return
	if main.state == "menu":
		if modal_root.visible or rankup_active or (ending_root != null and ending_root.visible) or (tutorial_ask_root != null and tutorial_ask_root.visible):
			hub_drag_id = -1
			hub_rot_id = -1
			main.set_hub_move(Vector2.ZERO)
			return
		if event is InputEventScreenTouch:
			var st0: InputEventScreenTouch = event
			var p0: Vector2 = _logical(st0.position)
			if st0.pressed:
				if hub_drag_id == -1 and p0.x > 280.0 and p0.x < 1060.0 and p0.y > 66.0 and p0.y < 644.0:
					hub_drag_id = st0.index
					hub_drag_origin = p0
					main.set_hub_move(Vector2.ZERO)
				elif hub_rot_id == -1 and hub_drag_id != -1:
					hub_rot_id = st0.index
					hub_rot_last = p0
			else:
				if st0.index == hub_drag_id:
					hub_drag_id = -1
					main.set_hub_move(Vector2.ZERO)
				elif st0.index == hub_rot_id:
					hub_rot_id = -1
		elif event is InputEventScreenDrag:
			var sd0: InputEventScreenDrag = event
			if sd0.index == hub_drag_id:
				var p1: Vector2 = _logical(sd0.position)
				var d0: Vector2 = (p1 - hub_drag_origin) / 70.0
				main.set_hub_move(d0.limit_length(1.0))
			elif sd0.index == hub_rot_id:
				var p2: Vector2 = _logical(sd0.position)
				main.add_hub_rot(p2.x - hub_rot_last.x)
				hub_rot_last = p2
		return
	if main.state != "gate":
		return
	if not hud_root.visible:
		return
	if result_root.visible or defeat_root.visible or pause_root.visible or (squad_pick_root != null and squad_pick_root.visible) or (gate_shop_root != null and gate_shop_root.visible) or (gate_settings_root != null and gate_settings_root.visible) or (gate_inv_root != null and gate_inv_root.visible) or (potion_pop_root != null and potion_pop_root.visible):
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
	var lay: Dictionary = main.touch_layout()
	var sc: float = float(lay["scale"])
	if main.class_offer_active():
		main.class_offer_tap(pos)
		return
	if main.qte_active and pos.distance_to(main.qte_pos) < 100.0 * sc:
		main.on_qte_tapped()
		return
	# 6.2: ARISE fires only when the prompt itself is pressed - the world hologram word or the HUD badge
	if main.arise_pending and not main.arise_cine_active:
		if main.arise_prompt_tap(pos):
			return
		if pos.distance_to(lay["arise"]) < float(lay["arise_r"]) + 8.0:
			main.on_arise_tapped()
			return
	if main.temp_arise_available() and not main.arise_pending and pos.distance_to(lay["arise"]) < float(lay["arise_r"]) + 8.0:
		main.on_temp_arise_tapped()
		return
	if float(main.shadow_step_t) > 0.0 and pos.distance_to(lay["step"]) < float(lay["step_r"]) + 8.0:
		main.on_shadow_step_tapped()
		return
	if pos.distance_to(lay["swap"]) < float(lay["swap_r"]) + 8.0:
		main.swap_weapon()
		return
	if lay.has("support") and pos.distance_to(lay["support"]) < float(lay["support_r"]) + 8.0:
		main.use_support()
		return
	if lay.has("squad") and not main.squad_control_hidden() and pos.distance_to(lay["squad"]) < float(lay["squad_r"]) + 8.0:
		main.squad_summon()
		return
	if main.command_control_visible() and lay.has("command") and pos.distance_to(lay["command"]) < float(lay["command_r"]) + 8.0:
		main.use_skill("command")
		return
	var jz: Rect2 = lay["joy_zone"]
	if joy_id == -1 and pos.y > 380.0 and jz.has_point(pos):
		joy_id = index
		joy_origin = pos
		joy_knob = Vector2.ZERO
		main.set_joy(Vector2.ZERO)
		return
	var lr: Rect2 = lay["look"]
	if look_id == -1 and index != joy_id and lr.has_point(pos):
		look_id = index
		look_last = pos
		return
	if main.player == null or not main.player.alive:
		return
	if pos.distance_to(lay["attack"]) < float(lay["attack_r"]):
		main.player.try_attack()
		if main.acc_hold_attack():
			attack_hold_id = index
		return
	if pos.distance_to(lay["dodge"]) < float(lay["dodge_r"]) + 4.0:
		main.player.try_dodge()
		return
	var ur: Rect2 = lay["ult"]
	if ur.has_point(pos):
		main.use_ultimate()
		return
	var sb_ids: Array = main.skill_bar_ids()
	for i in range(sb_ids.size()):
		var r: Rect2 = Rect2(float(lay["skill_x0"]) + float(i) * float(lay["cell"]), float(lay["skill_y"]), float(lay["box"]), float(lay["box"]))
		if r.has_point(pos):
			main.use_skill(str(sb_ids[i]))
			return

func _touch_drag(index: int, pos: Vector2) -> void:
	if index == joy_id:
		var jr: float = 78.0 * main.acc_btn_scale()
		var d: Vector2 = pos - joy_origin
		if d.length() > jr:
			d = d.normalized() * jr
		joy_knob = d
		main.set_joy(Vector2(d.x, d.y) / jr)
		return
	if index == look_id:
		var dl: Vector2 = pos - look_last
		look_last = pos
		if dl.length() > 0.01:
			main.add_camera_look(dl.x, dl.y)

func _touch_up(index: int) -> void:
	if index == attack_hold_id:
		attack_hold_id = -1
	if index == joy_id:
		joy_id = -1
		joy_knob = Vector2.ZERO
		main.set_joy(Vector2.ZERO)
	if index == look_id:
		look_id = -1

# ---------------- 6.5: SQUAD PICKER (choose which shadows to summon / dismiss) ----------------

func _build_squad_pick() -> void:
	squad_pick_root = _mk_root(self)
	squad_pick_root.mouse_filter = Control.MOUSE_FILTER_STOP
	squad_pick_root.visible = false
	var scrim: ColorRect = ColorRect.new()
	scrim.position = Vector2.ZERO
	scrim.size = Vector2(DESIGN_W, DESIGN_H)
	scrim.color = Color(0.005, 0.01, 0.02, 0.74)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	squad_pick_root.add_child(scrim)
	# 6.7: the picker draws a row for every shadow in the army up to the cap of 7
	# (Necromancer King 6, Shadow Monarch 7) - it was fixed at 4 rows, so a 5th shadow was
	# never drawn or toggleable while its data stayed selected and it still got summoned.
	squad_pick_panel = _mk_panel(squad_pick_root, Vector2(280, 62), Vector2(720, 596), 0.97, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.6))
	_add_brackets(squad_pick_panel, Vector2(720, 596), COL_SYSTEM)
	squad_pick_title = _mk_label(squad_pick_panel, "CHOOSE SHADOWS TO SUMMON", Vector2(26, 12), Vector2(668, 36), 24, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	squad_pick_sub = _mk_label(squad_pick_panel, "", Vector2(26, 48), Vector2(668, 24), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var line: ColorRect = ColorRect.new()
	line.position = Vector2(26, 78)
	line.size = Vector2(668, 1)
	line.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.25)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	squad_pick_panel.add_child(line)
	squad_pick_row_btns.clear()
	for i in range(7):
		var rb: Button = _mk_button(squad_pick_panel, "", Vector2(26, 86 + i * 56), Vector2(668, 52), 14, Callable(self, "_on_squad_pick_row").bind(i), BTN_BG)
		rb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		rb.visible = false
		squad_pick_row_btns.append(rb)
	squad_pick_count = _mk_label(squad_pick_panel, "", Vector2(26, 484), Vector2(668, 24), 12, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	squad_pick_cancel_btn = _mk_button(squad_pick_panel, "CANCEL", Vector2(26, 516), Vector2(320, 56), 15, Callable(self, "_on_squad_pick_cancel"), BTN_BG)
	squad_pick_confirm_btn = _mk_button(squad_pick_panel, "CONFIRM", Vector2(374, 516), Vector2(320, 56), 19, Callable(self, "_on_squad_pick_confirm"), BTN_BG)
	squad_pick_confirm_btn.add_theme_color_override("font_color", COL_SYSTEM)
	squad_pick_confirm_btn.add_theme_color_override("font_pressed_color", COL_SYSTEM)
	_style_btn(squad_pick_confirm_btn, BTN_BG, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85), 2)

func open_squad_picker(mode: String, rows: Array) -> void:
	if squad_pick_root == null:
		return
	squad_pick_mode = mode
	squad_pick_rows_data = rows.duplicate(true)
	squad_pick_sel.clear()
	for r in squad_pick_rows_data:
		squad_pick_sel.append(bool((r as Dictionary).get("on", true)))
	_squad_pick_refresh()
	squad_pick_root.visible = true
	if squad_pick_panel != null:
		_anim_panel(squad_pick_panel)

func close_squad_picker() -> void:
	if squad_pick_root != null:
		squad_pick_root.visible = false
	squad_pick_mode = ""
	squad_pick_rows_data.clear()
	squad_pick_sel.clear()

func squad_pick_open() -> bool:
	return squad_pick_root != null and squad_pick_root.visible

func _squad_pick_refresh() -> void:
	if squad_pick_root == null:
		return
	var ar: bool = Lang.is_ar()
	var is_sum: bool = squad_pick_mode == "summon"
	var t_en: String = "CHOOSE SHADOWS TO SUMMON" if is_sum else "CHOOSE SHADOWS TO DISMISS"
	squad_pick_title.set_meta("en", t_en)
	squad_pick_title.text = Lang.t(t_en)
	var s_en: String = "Pick the shadows to call. The gate is paused while you choose." if is_sum else "Pick the shadows to send back. The gate is paused while you choose."
	squad_pick_sub.set_meta("en", s_en)
	squad_pick_sub.text = Lang.t(s_en)
	var total: int = squad_pick_rows_data.size()
	var sel_n: int = 0
	for i in range(squad_pick_sel.size()):
		if bool(squad_pick_sel[i]):
			sel_n += 1
	for i in range(squad_pick_row_btns.size()):
		var b: Button = squad_pick_row_btns[i]
		if i >= total:
			b.visible = false
			continue
		b.visible = true
		var row: Dictionary = squad_pick_rows_data[i]
		var on: bool = bool(squad_pick_sel[i])
		var gi: int = clampi(int(row.get("grade", 0)), 0, 2)
		var g_raw: String = str(Combat.SHADOW_GRADE_NAMES[gi])
		var g_name: String = Lang.t(g_raw.to_upper())
		var nm: String = str(row.get("name", "Shadow"))
		var tr: int = int(row.get("tier", 1))
		var hgt: float = float(row.get("height", 1.85))
		var box: String = "[X]" if on else "[  ]"
		var en_txt: String = "%s  %s  -  %s  -  TIER %d  -  %.1fm" % [box, nm, g_raw.to_upper(), tr, hgt]
		var txt: String = en_txt
		if ar:
			txt = "%s  %s  -  %s  -  رتبة %d  -  %.1fم" % [box, nm, g_name, tr, hgt]
		b.set_meta("en", en_txt)
		b.text = txt
		b.alignment = HORIZONTAL_ALIGNMENT_RIGHT if ar else HORIZONTAL_ALIGNMENT_LEFT
		if on:
			_style_btn(b, Color(0.05, 0.11, 0.17, 0.96), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9), 2)
			b.add_theme_color_override("font_color", COL_SYSTEM)
			b.add_theme_color_override("font_pressed_color", COL_SYSTEM)
		else:
			_style_btn(b, BTN_BG, NEUTRAL_BORDER, 1)
			b.add_theme_color_override("font_color", TEXT_DIM)
			b.add_theme_color_override("font_pressed_color", TEXT_DIM)
	var c_en: String = "SELECTED  %d / %d" % [sel_n, total]
	if sel_n <= 0:
		c_en += "  -  PICK AT LEAST ONE SHADOW"
	squad_pick_count.set_meta("en", c_en)
	squad_pick_count.text = Lang.t(c_en)
	var btn_en: String = ("SUMMON  (%d)" if is_sum else "DISMISS  (%d)") % sel_n
	squad_pick_confirm_btn.set_meta("en", btn_en)
	squad_pick_confirm_btn.text = Lang.t(btn_en)
	squad_pick_confirm_btn.disabled = sel_n <= 0

func _on_squad_pick_row(i: int) -> void:
	if i < 0 or i >= squad_pick_sel.size():
		return
	squad_pick_sel[i] = not bool(squad_pick_sel[i])
	_squad_pick_refresh()

func _on_squad_pick_cancel() -> void:
	if not squad_pick_open():
		return
	close_squad_picker()
	if main != null and main.has_method("squad_pick_cancel"):
		main.squad_pick_cancel()

func _on_squad_pick_confirm() -> void:
	if not squad_pick_open() or main == null:
		return
	var sids: Array = []
	for i in range(squad_pick_rows_data.size()):
		if i < squad_pick_sel.size() and bool(squad_pick_sel[i]):
			sids.append(int((squad_pick_rows_data[i] as Dictionary).get("sid", 0)))
	if sids.is_empty():
		return
	var m: String = squad_pick_mode
	close_squad_picker()
	main.squad_pick_confirm(m, sids)

# ---------------- 4.0 Part 3: EXTRA MODES, BOARD, ARCHIVE, BLESSINGS ----------------

func _build_bless_overlay() -> void:
	bless_root = _mk_root(self)
	bless_root.visible = false
	bless_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var bsc: ColorRect = ColorRect.new()
	bsc.position = Vector2.ZERO
	bsc.size = Vector2(1280, 720)
	bsc.color = Color(0.005, 0.01, 0.02, 0.72)
	bsc.mouse_filter = Control.MOUSE_FILTER_STOP
	bless_root.add_child(bsc)
	bless_title = _mk_label(bless_root, "CHOOSE A BLESSING", Vector2(140, 116), Vector2(1000, 50), 28, TEXT_MAIN)
	_mk_label(bless_root, "The Workshop of Brilliant Light: one blessing or curse before the next fight.", Vector2(140, 168), Vector2(1000, 24), 12, TEXT_DIM)
	bless_btns.clear()
	for bi in range(3):
		var bb: Button = _mk_button(bless_root, "", Vector2(160 + bi * 330, 220), Vector2(300, 250), 13, Callable(self, "_on_blessing").bind(bi), BTN_BG)
		bless_btns.append(bb)

func show_blessings(choices: Array) -> void:
	if bless_root == null:
		return
	for i in range(bless_btns.size()):
		var b: Button = bless_btns[i]
		if i < choices.size():
			var c: Dictionary = choices[i]
			b.text = str(c.get("name", "")) + "\n\n" + str(c.get("desc", ""))
			b.visible = true
			b.disabled = false
		else:
			b.visible = false
	bless_root.visible = true

func hide_blessings() -> void:
	if bless_root != null:
		bless_root.visible = false

func _on_blessing(i: int) -> void:
	if main == null:
		return
	main.pick_blessing(i)
	hide_blessings()

func _refresh_m4() -> void:
	if main == null:
		return
	for mid in modes_rows.keys():
		var id: String = str(mid)
		var row: Dictionary = modes_rows[mid]
		(row["title"] as Label).text = main.mode_row_title(id)
		(row["desc"] as Label).text = main.mode_row_desc(id)
		var mb: Button = row["btn"]
		mb.text = main.mode_row_btn(id)
		mb.disabled = not main.mode_available(id)
	for sid in side_rows.keys():
		var sid_s: String = str(sid)
		var srow: Dictionary = side_rows[sid]
		(srow["title"] as Label).text = main.mode_row_title(sid_s)
		(srow["desc"] as Label).text = main.mode_row_desc(sid_s)
		var sb: Button = srow["btn"]
		sb.text = "START" if main.mode_available(sid_s) else "LOCKED"
		sb.disabled = not main.mode_available(sid_s)
	if board_head_label != null:
		var brd: Array = main.board_rows_data()
		board_head_label.text = "Daily resets at midnight. Weekly resets every Monday. Progress counts every gate you clear."
		for i in range(board_rows.size()):
			var rw: Dictionary = board_rows[i]
			if i < brd.size():
				var it: Dictionary = brd[i]
				(rw["title"] as Label).text = str(it.get("title", ""))
				(rw["prog"] as Label).text = "Progress: %d / %d" % [int(it.get("prog", 0)), int(it.get("need", 1))]
				(rw["reward"] as Label).text = str(it.get("reward", ""))
				var cb: Button = rw["btn"]
				cb.disabled = not (bool(it.get("done", false)) and not bool(it.get("claimed", false)))
				cb.text = "CLAIMED" if bool(it.get("claimed", false)) else ("CLAIM" if bool(it.get("done", false)) else "IN PROGRESS")
			else:
				(rw["title"] as Label).text = ""
				(rw["prog"] as Label).text = ""
				(rw["reward"] as Label).text = ""
				(rw["btn"] as Button).disabled = true
	if archive_title != null:
		var alist: Array = main.ARCHIVE_LIST
		if alist.size() > 0:
			if archive_sel >= alist.size() or archive_sel < 0:
				archive_sel = 0
			var ad: Dictionary = alist[archive_sel]
			archive_title.text = str(ad.get("who", "")) + "  -  " + str(ad.get("title", ""))
			archive_text.text = str(ad.get("text", ""))
			var is_rd: bool = main.archive_is_read(str(ad.get("id", "")))
			archive_reward.text = "+%d gold  +%d EXP" % [int(ad.get("gold", 0)), int(ad.get("xp", 0))]
			archive_read_btn.text = "READ AGAIN" if is_rd else "READ STORY"
			archive_read_btn.disabled = is_rd
		for i in range(archive_btns.size()):
			if i < alist.size():
				var ad2: Dictionary = alist[i]
				var mark: String = "  [READ]" if main.archive_is_read(str(ad2.get("id", ""))) else ""
				(archive_btns[i] as Button).text = str(ad2.get("who", "")) + " - " + str(ad2.get("title", "")) + mark

func _on_mode_go(id: String) -> void:
	if menu_shield > 0.0 or main == null:
		return
	if main.state != "menu":
		return
	if id == "reverse":
		main.start_extra_mode(id)
		refresh_panels()
		return
	_close_panels()
	main.start_extra_mode(id)

func _on_board_claim(i: int) -> void:
	if main == null:
		return
	var brd: Array = main.board_rows_data()
	if i < 0 or i >= brd.size():
		return
	var it: Dictionary = brd[i]
	main.board_claim(str(it.get("group", "daily")), int(it.get("idx", 0)))
	refresh_panels()

func _on_archive_select(i: int) -> void:
	archive_sel = i
	_refresh_m4()

func _on_archive_read() -> void:
	if main == null:
		return
	var alist: Array = main.ARCHIVE_LIST
	if archive_sel < 0 or archive_sel >= alist.size():
		return
	var ad: Dictionary = alist[archive_sel]
	if main.archive_read(str(ad.get("id", ""))):
		toast("ARCHIVE: +%d gold  +%d EXP" % [int(ad.get("gold", 0)), int(ad.get("xp", 0))], COL_CURRENCY)
	_refresh_m4()

func _dbg(line: String) -> void:
	if OS.is_debug_build():
		print(line)


# ---------------- 7.3: TAP-TO-SELECT LISTS ----------------

func _clear_vbox(vb: VBoxContainer) -> void:
	if vb == null:
		return
	for c in vb.get_children():
		vb.remove_child(c)
		c.queue_free()

func _mk_row_button(vb: VBoxContainer, txt: String, cb: Callable, w: float, h: float, fs: int, selected: bool = false) -> Button:
	var b: Button = _mk_button(vb, txt, Vector2.ZERO, Vector2(w, h), fs, cb, BTN_BG)
	b.custom_minimum_size = Vector2(w, h)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	if selected:
		_style_btn(b, Color(0.05, 0.11, 0.17, 0.96), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9), 2)
		b.add_theme_color_override("font_color", COL_SYSTEM)
		b.add_theme_color_override("font_pressed_color", COL_SYSTEM)
	return b

func _rebuild_squad_rows() -> void:
	if squad_list_vb == null or main == null:
		return
	_clear_vbox(squad_list_vb)
	var arr: Array = main.save["shadows"]
	if arr.is_empty():
		var l: Label = _mk_label(squad_list_vb, Lang.t("No shadows yet. Fell a gate boss, then tap ARISE to extract its shadow."), Vector2.ZERO, Vector2(632, 60), 12, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
		l.custom_minimum_size = Vector2(632, 60)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return
	for i in range(arr.size()):
		_mk_row_button(squad_list_vb, main.shadow_row_text(i), Callable(self, "_on_squad_select").bind(i), 632.0, 46.0, 13, i == squad_sel)

func _rebuild_gear_rows() -> void:
	if gear_list_vb == null or main == null:
		return
	_clear_vbox(gear_list_vb)
	var inv: Array = main.save["inventory"]
	if inv.is_empty():
		var l: Label = _mk_label(gear_list_vb, Lang.t("Nothing here yet."), Vector2.ZERO, Vector2(572, 44), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
		l.custom_minimum_size = Vector2(572, 44)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return
	for i in range(inv.size()):
		_mk_row_button(gear_list_vb, main.inventory_row_text(i), Callable(self, "_on_gear_select").bind(i), 572.0, 42.0, 11, i == gear_sel)

func _fill_spare_rows(vb: VBoxContainer, inv_arr: Array) -> void:
	if vb == null or main == null:
		return
	_clear_vbox(vb)
	if inv_arr.is_empty():
		var l: Label = _mk_label(vb, Lang.t("Nothing here yet."), Vector2.ZERO, Vector2(410, 40), 10, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
		l.custom_minimum_size = Vector2(410, 40)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return
	for i in range(inv_arr.size()):
		_mk_row_button(vb, main.inventory_row_text(i), Callable(self, "_on_spare_pick").bind(i), 408.0, 38.0, 10, i == gear_sel)

func _build_pick_overlay() -> void:
	pick_root = _mk_root(self)
	pick_root.mouse_filter = Control.MOUSE_FILTER_STOP
	pick_root.visible = false
	var scrim: ColorRect = ColorRect.new()
	scrim.position = Vector2.ZERO
	scrim.size = Vector2(DESIGN_W, DESIGN_H)
	scrim.color = Color(0.005, 0.01, 0.02, 0.74)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	pick_root.add_child(scrim)
	pick_panel = _mk_panel(pick_root, Vector2(300, 70), Vector2(680, 580), 0.97, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.6))
	_add_brackets(pick_panel, Vector2(680, 580), COL_SYSTEM)
	pick_title = _mk_label(pick_panel, "", Vector2(26, 12), Vector2(628, 36), 23, COL_SYSTEM, HORIZONTAL_ALIGNMENT_LEFT)
	pick_sub = _mk_label(pick_panel, "", Vector2(26, 48), Vector2(628, 22), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	var line: ColorRect = ColorRect.new()
	line.position = Vector2(26, 76)
	line.size = Vector2(628, 1)
	line.color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.25)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pick_panel.add_child(line)
	pick_scroll = ScrollContainer.new()
	pick_scroll.position = Vector2(20, 86)
	pick_scroll.size = Vector2(640, 416)
	pick_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pick_panel.add_child(pick_scroll)
	pick_vbox = VBoxContainer.new()
	pick_vbox.custom_minimum_size = Vector2(620, 0)
	pick_vbox.add_theme_constant_override("separation", 6)
	pick_scroll.add_child(pick_vbox)
	pick_count_label = _mk_label(pick_panel, "", Vector2(26, 508), Vector2(628, 22), 11, TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	pick_close_btn = _mk_button(pick_panel, "CLOSE", Vector2(26, 536), Vector2(628, 34), 13, Callable(self, "_on_pick_close"), BTN_BG)

func pick_open() -> bool:
	return pick_root != null and pick_root.visible

func _pick_open(mode: String, ctx: String) -> void:
	if pick_root == null or main == null:
		return
	pick_mode = mode
	pick_ctx = ctx
	_pick_refresh()
	pick_root.visible = true
	if pick_panel != null:
		_anim_panel(pick_panel)

func _on_pick_close() -> void:
	if pick_root != null:
		pick_root.visible = false
	pick_mode = ""
	pick_ctx = ""

func _pick_refresh() -> void:
	if main == null or pick_vbox == null:
		return
	_clear_vbox(pick_vbox)
	pick_rows.clear()
	var t_en: String = "CHOOSE"
	var s_en: String = ""
	var count_en: String = ""
	match pick_mode:
		"leader":
			t_en = "CHOOSE LEADER"
			s_en = "Active soldiers only. Tap one to lead your squad."
			var lead_sid: int = int(main.save.get("shadow_leader", -1))
			for rec in main.save["shadows"]:
				if int(rec.get("active", 0)) == 1:
					var sid: int = int(rec.get("sid", 0))
					var nm: String = str(rec.get("name", "Shadow"))
					var is_lead: bool = sid == lead_sid
					pick_rows.append({"sid": sid, "text": "%s%s   Lv %d" % [nm, "   [LEADER]" if is_lead else "", int(rec.get("tier", 1))], "on": is_lead})
			pick_rows.append({"sid": -1, "text": "NO LEADER", "on": lead_sid < 0})
			count_en = "ACTIVE SHADOWS  %d" % main._active_shadow_records().size()
		"team":
			t_en = "CHOOSE TEAM"
			s_en = "Tap a shadow to add or remove it."
			for ti in range(main.save["shadows"].size()):
				var rec2: Dictionary = main.save["shadows"][ti]
				pick_rows.append({"idx": ti, "text": main.shadow_team_line(ti), "on": int(rec2.get("active", 0)) == 1})
			count_en = "TEAM  %d / %d" % [main._active_shadow_records().size(), main.shadow_army_cap()]
		"weapon":
			var slot_i: int = int(pick_ctx)
			t_en = "CHOOSE W%d WEAPON" % (slot_i + 1)
			s_en = "Tap a weapon you own to put it in this hand."
			var lo: Array = main.weapon_loadout()
			for cls in Combat.WEAPON_IDS:
				var cid: String = str(cls)
				if main.weapon_slot_available(slot_i, cid):
					pick_rows.append({"id": cid, "text": main.weapon_option_text(cid), "on": slot_i >= 0 and slot_i < lo.size() and str(lo[slot_i]) == cid})
		"rune":
			t_en = "CHOOSE RUNE"
			s_en = "Tap a rune to bind it to this skill."
			var s_id: String = pick_ctx
			var arr_r: Array = Combat.runes_for(s_id)
			var cur_r: int = 0
			if typeof(main.save.get("skill_runes")) == TYPE_DICTIONARY:
				cur_r = int((main.save["skill_runes"] as Dictionary).get(s_id, 0))
			for ri in range(arr_r.size()):
				pick_rows.append({"idx": ri, "text": main.skill_rune_option_text(s_id, ri), "on": ri == cur_r})
			count_en = main.skill_rune_text(s_id)
		"difficulty":
			t_en = "CHOOSE DIFFICULTY"
			s_en = "Tap a difficulty."
			for di2 in range(main.DIFFICULTIES.size()):
				pick_rows.append({"idx": di2, "text": main.difficulty_option_text(di2), "on": di2 == main.difficulty_index()})
		"ngplus":
			t_en = "NEW GAME+"
			s_en = "Tap a New Game+ level."
			for ni in range(main.NG_PLUS_MAX + 1):
				pick_rows.append({"n": ni, "text": main.ng_plus_option_text(ni), "on": ni == main.ng_plus()})
		"hunter_team":
			var hslot: int = int(pick_ctx)
			t_en = "CHOOSE TEAM %d HUNTER" % (hslot + 1)
			s_en = "Tap a hunter for this support slot."
			var hteam: Array = main.save.get("hunter_team", [])
			var cur_h: String = str(hteam[hslot]) if hslot >= 0 and hslot < hteam.size() else ""
			pick_rows.append({"id": "", "text": "EMPTY", "on": cur_h == ""})
			for hid in main.save.get("hunters", []):
				var hids: String = str(hid)
				pick_rows.append({"id": hids, "text": main.hunter_option_text(hids), "on": cur_h == hids})
		"hunter_play":
			t_en = "PLAY AS"
			s_en = "Tap a hunter to play as them."
			var cur_mode: String = str(main.save.get("hunter_mode", ""))
			pick_rows.append({"id": "", "text": "JINWOO", "on": cur_mode == ""})
			for hid2 in main.save.get("hunters", []):
				var hids2: String = str(hid2)
				pick_rows.append({"id": hids2, "text": main.hunter_option_text(hids2), "on": cur_mode == hids2})
		_:
			t_en = ""
	pick_title.set_meta("en", t_en)
	pick_title.text = Lang.t(t_en)
	pick_sub.set_meta("en", s_en)
	pick_sub.text = Lang.t(s_en)
	for pi in range(pick_rows.size()):
		var row: Dictionary = pick_rows[pi]
		_mk_row_button(pick_vbox, str(row.get("text", "")), Callable(self, "_on_pick_row").bind(pi), 618.0, 46.0, 12, bool(row.get("on", false)))
	pick_count_label.set_meta("en", count_en)
	pick_count_label.text = Lang.t(count_en)

func _on_pick_row(i: int) -> void:
	if main == null or i < 0 or i >= pick_rows.size():
		return
	var row: Dictionary = pick_rows[i]
	match pick_mode:
		"leader":
			main.set_shadow_leader(int(row.get("sid", -1)))
			_on_pick_close()
		"team":
			main.toggle_shadow_active(int(row.get("idx", -1)))
			_pick_refresh()
		"weapon":
			main.set_weapon_slot(int(pick_ctx), str(row.get("id", "")))
			_on_pick_close()
		"rune":
			main.set_skill_rune(pick_ctx, int(row.get("idx", 0)))
			_on_pick_close()
		"difficulty":
			main.set_difficulty(int(row.get("idx", 0)))
			_on_pick_close()
		"ngplus":
			main.set_ng_plus(int(row.get("n", 0)))
			_on_pick_close()
		"hunter_team":
			main.set_hunter_team_slot(int(pick_ctx), str(row.get("id", "")))
			_on_pick_close()
		"hunter_play":
			main.set_hunter_mode(str(row.get("id", "")))
			_on_pick_close()
	refresh_menu()
	refresh_panels()
