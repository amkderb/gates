extends Control

const Lang = preload("res://scripts/Lang.gd")

var main = null

func _draw() -> void:
	if main == null:
		return
	var ui = main.ui
	var t: float = main.clock_t

	# joystick (bottom-left)
	var jc: Vector2 = Vector2(130, 550)
	draw_circle(jc, 88.0, Color(0.03, 0.06, 0.1, 0.42))
	draw_arc(jc, 86.0, 0.0, TAU, 48, Color(0.45, 0.85, 1.0, 0.45), 3.0)
	var jk: Vector2 = ui.joy_knob
	draw_circle(jc + jk, 36.0, Color(0.3, 0.82, 1.0, 0.6))
	draw_arc(jc + jk, 36.0, 0.0, TAU, 36, Color(0.85, 0.97, 1.0, 0.85), 2.0)

	# attack button (bottom-right, big)
	var ac: Vector2 = Vector2(1150, 600)
	var atk_cd: float = main.player.attack_cd if main.player != null else 0.0
	draw_circle(ac, 92.0, Color(0.32, 0.09, 0.1, 0.7))
	draw_arc(ac, 90.0, 0.0, TAU, 48, Color(1.0, 0.55, 0.5, 0.85), 4.0)
	if atk_cd > 0.0:
		draw_arc(ac, 62.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - clamp(atk_cd / 0.3, 0.0, 1.0)), 40, Color(1.0, 0.85, 0.4, 0.9), 7.0)
	_draw_ctext("ATTACK", ac, 18, Color(1, 0.95, 0.95, 1))

	# dodge button
	var dc: Vector2 = Vector2(1002, 652)
	var dodge_cd: float = main.player.dodge_cd if main.player != null else 0.0
	draw_circle(dc, 54.0, Color(0.06, 0.17, 0.22, 0.75))
	draw_arc(dc, 52.0, 0.0, TAU, 40, Color(0.45, 0.9, 1.0, 0.8), 3.0)
	_draw_ctext("DODGE" if dodge_cd <= 0.0 else str(int(ceil(dodge_cd))), dc, 12, Color(0.88, 0.97, 1, 1))

	# temp ARISE button (any fallen enemy this run)
	var tc: Vector2 = Vector2(1120, 468)
	if main.temp_arise_available():
		draw_circle(tc, 56.0, Color(0.03, 0.12, 0.18, 0.85))
		draw_arc(tc, 54.0, 0.0, TAU, 44, Color(0.45, 0.88, 1.0, 0.85), 3.0)
		_draw_ctext("ARISE", tc + Vector2(0, -8), 15, Color(0.75, 0.96, 1.0, 1))
		_draw_ctext("x%d" % main.temp_arise_count(), tc + Vector2(0, 14), 12, Color(1.0, 0.86, 0.45, 1))

	# ultimate gauge (above the skill row, centered)
	var uq: float = clamp(main.ult_charge / max(main.ULT_MAX, 1.0), 0.0, 1.0)
	var ur: Rect2 = Rect2(430, 598, 420, 32)
	draw_rect(ur, Color(0.02, 0.03, 0.05, 0.82))
	draw_rect(Rect2(434, 602, 412, 24), Color(0.09, 0.075, 0.03, 0.95))
	if uq > 0.0:
		draw_rect(Rect2(434, 602, 412.0 * uq, 24), Color(0.95, 0.78, 0.36, 0.9) if uq >= 1.0 else Color(0.55, 0.44, 0.18, 0.9))
	if uq >= 1.0:
		draw_rect(ur, Color(1.0, 0.88, 0.5, 0.95), false, 3.0)
		_draw_ctext("ULTIMATE READY  -  TAP", Vector2(640, 614), 15, Color(0.08, 0.06, 0.02, 0.95))
	else:
		draw_rect(ur, Color(0.5, 0.55, 0.65, 0.45), false, 1.0)
		_draw_ctext("MONARCH'S WRATH  %d%%" % int(uq * 100.0), Vector2(640, 614), 12, Color(0.92, 0.9, 0.8, 0.9))

	# skill row (one tidy row, bottom-center)
	var skill_ids: Array = main.SKILL_IDS
	for i in range(skill_ids.size()):
		var id: String = str(skill_ids[i])
		var r: Rect2 = Rect2(402 + i * 70, 640, 64, 64)
		var c: Vector2 = Vector2(r.position.x + 32.0, r.position.y + 30.0)
		var cd: float = float(main.skill_cds.get(id, 0.0))
		draw_rect(r, Color(0.035, 0.07, 0.11, 0.86))
		draw_rect(r, Color(0.4, 0.82, 1.0, 0.7), false, 2.0)
		draw_string(get_theme_default_font(), Vector2(r.position.x + 5, r.position.y + 13), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.5, 0.65, 0.8, 0.8))
		if cd > 0.0:
			draw_rect(Rect2(r.position.x + 2, r.position.y + 2, 60, 60), Color(0.0, 0.0, 0.0, 0.55))
			_draw_ctext(str(int(ceil(cd))), c, 22, Color(1, 0.9, 0.5, 1))
		else:
			_draw_ctext(main.skill_short(id), c, 11, Color(0.82, 0.96, 1.0, 1))

	# combo counter
	if main.combo_hits >= 3:
		var cm: float = main.combo_mult()
		_draw_ctext("COMBO x%d" % main.combo_hits, Vector2(1110, 108), 24, Color(0.8, 0.96, 1.0, 0.95))
		if cm > 1.001:
			_draw_ctext("DMG +%d%%" % int(round((cm - 1.0) * 100.0)), Vector2(1110, 136), 13, Color(1.0, 0.86, 0.45, 0.9))

	# off-screen enemy arrows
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
			var cc: Vector2 = Vector2(640, 360)
			var dirv: Vector2 = sp - cc
			if dirv.length() < 1.0:
				continue
			dirv = dirv.normalized()
			var edge: Vector2 = cc + dirv * 300.0
			var perp: Vector2 = Vector2(-dirv.y, dirv.x)
			var tip: Vector2 = edge + dirv * 16.0
			var b1: Vector2 = edge - dirv * 8.0 + perp * 11.0
			var b2: Vector2 = edge - dirv * 8.0 - perp * 11.0
			draw_colored_polygon(PackedVector2Array([tip, b1, b2]), Color(1.0, 0.55, 0.4, 0.75))
			shown += 1

	# boss ARISE prompt window (System style, clean)
	if main.arise_pending:
		var ar: Rect2 = Rect2(420, 250, 440, 160)
		draw_rect(ar, Color(0.02, 0.04, 0.07, 0.94))
		draw_rect(ar, Color(0.45, 0.86, 1.0, 0.9), false, 3.0)
		draw_rect(Rect2(ar.position.x - 6, ar.position.y - 6, 22, 3), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(ar.position.x - 6, ar.position.y - 6, 3, 22), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(ar.end.x + 3, ar.end.y + 3, 22, 3), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(ar.end.x + 22, ar.end.y - 16, 3, 22), Color(0.55, 0.9, 1.0, 0.95))
		_draw_ctext("ARISE", Vector2(640, 308), 54, Color(0.75, 0.96, 1.0, 1))
		_draw_ctext("EXTRACT THE SHADOW", Vector2(640, 362), 13, Color(0.82, 0.93, 1.0, 0.85))
		_draw_ctext("tap", Vector2(640, 386), 11, Color(0.55, 0.7, 0.85, 0.8))

	# ultimate cut-in
	if main.ult_cut_t > 0.0:
		var a: float = clamp(main.ult_cut_t / 0.35, 0.0, 1.0)
		draw_rect(Rect2(0, 246, 1280, 156), Color(0.02, 0.015, 0.03, 0.78 * a))
		draw_rect(Rect2(0, 246, 1280, 3), Color(1.0, 0.84, 0.45, 0.9 * a))
		draw_rect(Rect2(0, 399, 1280, 3), Color(1.0, 0.84, 0.45, 0.9 * a))
		_draw_ctext("MONARCH'S WRATH", Vector2(640, 316), 54, Color(1.0, 0.86, 0.45, a))
		_draw_ctext("ULTIMATE", Vector2(640, 366), 18, Color(0.85, 0.92, 1.0, 0.9 * a))

	# ARISE cinematic (boss shadow rises)
	if main.arise_cine_t > 0.0:
		var ca: float = clamp(main.arise_cine_t / 0.4, 0.0, 1.0)
		var bar: float = 84.0
		draw_rect(Rect2(0, 0, 1280, bar), Color(0.0, 0.0, 0.0, 0.92 * ca))
		draw_rect(Rect2(0, 720 - bar, 1280, bar), Color(0.0, 0.0, 0.0, 0.92 * ca))
		draw_rect(Rect2(0, bar, 1280, 3), Color(0.45, 0.85, 1.0, 0.85 * ca))
		draw_rect(Rect2(0, 720 - bar - 3, 1280, 3), Color(0.45, 0.85, 1.0, 0.85 * ca))
		_draw_ctext("ARISE", Vector2(640, 330), 96, Color(0.8, 0.97, 1.0, ca))
		var nm: String = Lang.t(str(main.arise_cine_name))
		_draw_ctext(nm, Vector2(640, 420), 26, Color(1.0, 0.88, 0.55, ca))
		_draw_ctext("JOINS YOUR SHADOW ARMY", Vector2(640, 458), 14, Color(0.8, 0.9, 1.0, 0.85 * ca))

func _draw_ctext(txt: String, c: Vector2, fs: int, col: Color) -> void:
	var font: Font = get_theme_default_font()
	var t2: String = Lang.t(txt)
	var ts: Vector2 = font.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	draw_string(font, Vector2(c.x - ts.x * 0.5, c.y + fs * 0.34), t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
