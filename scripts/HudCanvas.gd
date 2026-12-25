extends Control

const Lang = preload("res://scripts/Lang.gd")

var main = null

func _draw() -> void:
	if main == null:
		return
	var ui = main.ui
	var t: float = main.clock_t

	# joystick
	var jc: Vector2 = Vector2(164, 570)
	draw_circle(jc, 108.0, Color(0.03, 0.08, 0.13, 0.5))
	draw_arc(jc, 106.0, 0.0, TAU, 48, Color(0.35, 0.85, 1.0, 0.5), 4.0)
	draw_arc(jc, 72.0, 0.0, TAU, 40, Color(0.35, 0.85, 1.0, 0.22), 2.0)
	var jk: Vector2 = ui.joy_knob
	draw_circle(jc + jk, 40.0, Color(0.3, 0.85, 1.0, 0.72))
	draw_arc(jc + jk, 40.0, 0.0, TAU, 36, Color(0.8, 0.96, 1.0, 0.9), 3.0)

	# attack
	var ac: Vector2 = Vector2(1120, 600)
	var atk_cd: float = main.player.attack_cd if main.player != null else 0.0
	draw_circle(ac, 88.0, Color(0.32, 0.08, 0.09, 0.78))
	draw_arc(ac, 86.0, 0.0, TAU, 48, Color(1.0, 0.5, 0.45, 0.85), 5.0)
	if atk_cd > 0.0:
		draw_arc(ac, 70.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - clamp(atk_cd / 0.3, 0.0, 1.0)), 40, Color(1.0, 0.85, 0.4, 0.9), 8.0)
	_draw_ctext("ATK", ac, 20, Color(1, 0.95, 0.95, 1))

	# temp ARISE button (any fallen enemy this run) - steady, no pulsing
	var tc: Vector2 = Vector2(1120, 452)
	if main.temp_arise_available():
		draw_circle(tc, 58.0, Color(0.03, 0.12, 0.18, 0.88))
		draw_arc(tc, 56.0, 0.0, TAU, 44, Color(0.35, 0.85, 1.0, 0.85), 4.0)
		_draw_ctext("ARISE", tc + Vector2(0, -6), 16, Color(0.72, 0.96, 1.0, 1))
		_draw_ctext("x%d" % main.temp_arise_count(), tc + Vector2(0, 16), 13, Color(1.0, 0.86, 0.45, 1))

	# dodge
	var dc: Vector2 = Vector2(928, 640)
	var dodge_cd: float = main.player.dodge_cd if main.player != null else 0.0
	draw_circle(dc, 52.0, Color(0.06, 0.18, 0.24, 0.8))
	draw_arc(dc, 50.0, 0.0, TAU, 40, Color(0.4, 0.9, 1.0, 0.8), 4.0)
	_draw_ctext("DODGE" if dodge_cd <= 0.0 else str(int(ceil(dodge_cd))), dc, 12, Color(0.85, 0.97, 1, 1))

	# Monarch's Wrath ultimate button
	var uc: Vector2 = Vector2(1120, 330)
	var uq: float = clamp(main.ult_charge / max(main.ULT_MAX, 1.0), 0.0, 1.0)
	draw_circle(uc, 46.0, Color(0.1, 0.08, 0.03, 0.85))
	draw_arc(uc, 44.0, 0.0, TAU, 36, Color(0.75, 0.6, 0.25, 0.65), 4.0)
	if uq >= 1.0:
		draw_arc(uc, 47.0, 0.0, TAU, 40, Color(1.0, 0.88, 0.45, 0.95), 5.0)
		_draw_ctext("ULT", uc + Vector2(0, -6), 18, Color(1.0, 0.9, 0.55, 1))
		_draw_ctext("READY", uc + Vector2(0, 16), 12, Color(1.0, 0.95, 0.75, 0.95))
	else:
		draw_arc(uc, 42.0, -PI * 0.5, -PI * 0.5 + TAU * uq, 32, Color(1.0, 0.86, 0.45, 0.85), 7.0)
		_draw_ctext("ULT", uc + Vector2(0, -6), 15, Color(0.9, 0.85, 0.7, 0.9))
		_draw_ctext("%d%%" % int(uq * 100.0), uc + Vector2(0, 15), 13, Color(0.85, 0.9, 1.0, 0.85))

	# skill buttons
	var skill_ids: Array = main.SKILL_IDS
	for i in range(skill_ids.size()):
		var id: String = str(skill_ids[i])
		var c: Vector2 = Vector2(367 + i * 78, 657)
		var r: Rect2 = Rect2(330 + i * 78, 620, 74, 74)
		var cd: float = float(main.skill_cds.get(id, 0.0))
		draw_rect(r, Color(0.04, 0.1, 0.16, 0.85))
		draw_rect(r, Color(0.35, 0.8, 1.0, 0.7), false, 2.0)
		if cd > 0.0:
			draw_rect(r, Color(0.0, 0.0, 0.0, 0.55))
			_draw_ctext(str(int(ceil(cd))), c, 24, Color(1, 0.9, 0.5, 1))
		else:
			_draw_ctext(main.skill_short(id), c, 13, Color(0.8, 0.96, 1.0, 1))

	# combo counter
	if main.combo_hits >= 3:
		var cm: float = main.combo_mult()
		_draw_ctext("COMBO x%d" % main.combo_hits, Vector2(1030, 140), 28, Color(0.78, 0.95, 1.0, 0.95))
		if cm > 1.001:
			_draw_ctext("DMG +%d%%" % int(round((cm - 1.0) * 100.0)), Vector2(1030, 172), 16, Color(1.0, 0.86, 0.45, 0.9))

	# off-screen enemy arrows (steady, pointing to enemies outside the view)
	if main.camera != null and main.player != null:
		var shown: int = 0
		for e in main.enemies:
			if shown >= 8:
				break
			if not is_instance_valid(e) or not e.alive:
				continue
			var wp: Vector3 = e.global_position + Vector3(0, 1.2, 0)
			if main.camera.is_position_behind(wp):
				continue
			var sp: Vector2 = main.camera.unproject_position(wp)
			var vp: Vector2 = get_viewport().get_visible_rect().size
			if vp.x <= 1.0 or vp.y <= 1.0:
				continue
			sp = Vector2(sp.x / vp.x * 1280.0, sp.y / vp.y * 720.0)
			if sp.x >= 30.0 and sp.x <= 1250.0 and sp.y >= 30.0 and sp.y <= 690.0:
				continue
			var c: Vector2 = Vector2(640, 360)
			var dirv: Vector2 = sp - c
			if dirv.length() < 1.0:
				continue
			dirv = dirv.normalized()
			var edge: Vector2 = c + dirv * 305.0
			var perp: Vector2 = Vector2(-dirv.y, dirv.x)
			var tip: Vector2 = edge + dirv * 18.0
			var b1: Vector2 = edge - dirv * 8.0 + perp * 12.0
			var b2: Vector2 = edge - dirv * 8.0 - perp * 12.0
			draw_colored_polygon(PackedVector2Array([tip, b1, b2]), Color(1.0, 0.55, 0.4, 0.8))
			shown += 1

	# boss ARISE prompt - drawn solid and steady (no pulsing border)
	if main.arise_pending:
		var ar: Rect2 = Rect2(430, 260, 420, 140)
		draw_rect(ar, Color(0.02, 0.1, 0.16, 0.92))
		draw_rect(ar, Color(0.35, 0.85, 1.0, 0.85), false, 5.0)
		_draw_ctext("ARISE", Vector2(640, 318), 58, Color(0.7, 0.96, 1.0, 1))
		_draw_ctext("extract the shadow", Vector2(640, 372), 15, Color(0.82, 0.95, 1.0, 0.85))

func _draw_ctext(txt: String, c: Vector2, fs: int, col: Color) -> void:
	var font: Font = get_theme_default_font()
	var t2: String = Lang.t(txt)
	var ts: Vector2 = font.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	draw_string(font, Vector2(c.x - ts.x * 0.5, c.y + fs * 0.34), t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
