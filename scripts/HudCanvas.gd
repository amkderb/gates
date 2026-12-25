extends Control

const Lang = preload("res://scripts/Lang.gd")
const SkillArt = preload("res://scripts/SkillArt.gd")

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

	# temp ARISE button (any fallen enemy this run) - top of the screen, away from attack
	var tc: Vector2 = Vector2(640, 108)
	if main.temp_arise_available() and not main.arise_pending:
		draw_circle(tc, 50.0, Color(0.03, 0.12, 0.18, 0.85))
		draw_arc(tc, 48.0, 0.0, TAU, 44, Color(0.45, 0.88, 1.0, 0.85), 3.0)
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

	# skill row (one tidy row, bottom-center): real icons, locked skills greyed with their condition
	var skill_ids: Array = main.SKILL_IDS
	for i in range(skill_ids.size()):
		var id: String = str(skill_ids[i])
		var r: Rect2 = Rect2(402 + i * 70, 640, 64, 64)
		var c: Vector2 = Vector2(r.position.x + 32.0, r.position.y + 32.0)
		var cd: float = float(main.skill_cds.get(id, 0.0))
		var unlocked: bool = main.skill_unlocked(id)
		if unlocked:
			draw_rect(r, Color(0.035, 0.07, 0.11, 0.88))
			draw_rect(r, Color(0.4, 0.82, 1.0, 0.7), false, 2.0)
		else:
			draw_rect(r, Color(0.03, 0.04, 0.055, 0.85))
			draw_rect(r, Color(0.32, 0.4, 0.48, 0.55), false, 2.0)
		draw_string(get_theme_default_font(), Vector2(r.position.x + 5, r.position.y + 13), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.5, 0.65, 0.8, 0.75 if unlocked else 0.4))
		if not unlocked:
			_draw_lock(c + Vector2(0, -6), 20.0, Color(0.55, 0.62, 0.7, 0.9))
			_draw_ctext(main.skill_lock_short(id), Vector2(c.x, r.position.y + 55), 8, Color(0.62, 0.7, 0.8, 0.9))
		elif cd > 0.0:
			SkillArt.draw_icon(self, id, c + Vector2(0, -4), 34.0, Color(0.45, 0.62, 0.75), 0.35)
			draw_rect(Rect2(r.position.x + 2, r.position.y + 2, 60, 60), Color(0.0, 0.0, 0.0, 0.5))
			_draw_ctext(str(int(ceil(cd))), c + Vector2(0, -4), 22, Color(1, 0.9, 0.5, 1))
		else:
			SkillArt.draw_icon(self, id, c + Vector2(0, -5), 34.0, Color(0.72, 0.94, 1.0), 1.0)
			_draw_ctext(main.skill_short(id), Vector2(c.x, r.position.y + 55), 8, Color(0.75, 0.92, 1.0, 0.85))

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

	# boss ARISE prompt window (System style, clean) - top of the screen, not near attack
	if main.arise_pending:
		var ar: Rect2 = Rect2(420, 34, 440, 148)
		draw_rect(ar, Color(0.02, 0.04, 0.07, 0.94))
		draw_rect(ar, Color(0.45, 0.86, 1.0, 0.9), false, 3.0)
		draw_rect(Rect2(ar.position.x - 6, ar.position.y - 6, 22, 3), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(ar.position.x - 6, ar.position.y - 6, 3, 22), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(ar.end.x + 3, ar.end.y + 3, 22, 3), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(ar.end.x + 22, ar.end.y - 16, 3, 22), Color(0.55, 0.9, 1.0, 0.95))
		_draw_ctext("ARISE", Vector2(640, 92), 48, Color(0.75, 0.96, 1.0, 1))
		_draw_ctext("EXTRACT THE SHADOW", Vector2(640, 130), 13, Color(0.82, 0.93, 1.0, 0.85))
		_draw_ctext("tap", Vector2(640, 154), 11, Color(0.55, 0.7, 0.85, 0.8))

	# QTE counter prompt on enemy heavy attacks
	if main.qte_active:
		var qc: Vector2 = main.qte_pos
		var qfrac: float = clamp(main.qte_t / max(main.qte_dur, 0.01), 0.0, 1.0)
		draw_circle(qc, 84.0, Color(0.02, 0.05, 0.09, 0.84))
		draw_arc(qc, 82.0, 0.0, TAU, 48, Color(0.45, 0.86, 1.0, 0.85), 4.0)
		draw_arc(qc, 68.0, -PI * 0.5, -PI * 0.5 + TAU * qfrac, 44, Color(1.0, 0.82, 0.4, 0.95), 8.0)
		draw_line(qc + Vector2(-30, -28), qc + Vector2(30, -4), Color(0.88, 0.97, 1.0, 0.95), 4.0)
		draw_line(qc + Vector2(30, -28), qc + Vector2(-30, -4), Color(0.88, 0.97, 1.0, 0.95), 4.0)
		_draw_ctext("COUNTER!", qc + Vector2(0, 26), 18, Color(1.0, 0.86, 0.45, 1))
		_draw_ctext("TAP", qc + Vector2(0, 48), 11, Color(0.85, 0.95, 1.0, 0.9))

	# ultimate sequence is now fully 3D (no 2D cut-in art)

	# ARISE cinematic (boss shadow rises)
	if main.arise_cine_t > 0.0:
		_draw_arise_cine()

func _draw_arise_cine() -> void:
	var dur: float = max(float(main.arise_cine_dur), 0.1)
	var t: float = clamp(1.0 - main.arise_cine_t / dur, 0.0, 1.0)
	var fade: float = clamp(main.arise_cine_t / 0.3, 0.0, 1.0) * clamp(t / 0.06, 0.0, 1.0)
	var bar: float = 84.0 * clamp(t / 0.1, 0.0, 1.0)
	draw_rect(Rect2(0, 0, 1280, bar), Color(0.0, 0.0, 0.0, 0.94))
	draw_rect(Rect2(0, 720 - bar, 1280, bar), Color(0.0, 0.0, 0.0, 0.94))
	draw_rect(Rect2(0, bar, 1280, 2), Color(0.45, 0.85, 1.0, 0.7 * fade))
	draw_rect(Rect2(0, 718 - bar, 1280, 2), Color(0.45, 0.85, 1.0, 0.7 * fade))
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.07, 0.03, 0.16, 0.34 * fade))
	for i in range(5):
		var p: float = clamp((t - 0.1 - 0.08 * float(i)) / 0.7, 0.0, 1.0)
		if p <= 0.0:
			continue
		var rr: float = 50.0 + p * (520.0 + 80.0 * float(i))
		draw_arc(Vector2(640, 310), rr, 0.0, TAU, 72, Color(0.6, 0.32, 1.0, (1.0 - p) * 0.5 * fade), 7.0)
	_draw_monarch_art(Vector2(640, 250 + 60.0 * (1.0 - clamp(t / 0.5, 0.0, 1.0))), 1.15, fade * clamp(t / 0.25, 0.0, 1.0))
	var ta: float = clamp((t - 0.14) / 0.16, 0.0, 1.0) * fade
	if ta > 0.0:
		var pulse: float = 1.0 + 0.04 * sin(t * 14.0)
		var fs: int = int(lerpf(140.0, 104.0, clamp((t - 0.14) / 0.3, 0.0, 1.0)) * pulse)
		_glow_text("ARISE", Vector2(640, 322), fs, Color(0.85, 0.97, 1.0, ta), Color(0.55, 0.3, 1.0, 0.75 * ta))
		var nm: String = Lang.t(str(main.arise_cine_name))
		var na: float = clamp((t - 0.45) / 0.15, 0.0, 1.0) * fade
		if na > 0.0:
			_draw_ctext(nm, Vector2(640, 430), 26, Color(1.0, 0.88, 0.55, na))
			_draw_ctext("JOINS YOUR SHADOW ARMY", Vector2(640, 468), 14, Color(0.8, 0.9, 1.0, 0.85 * na))
	for i in range(26):
		var f: float = float(i) / 26.0
		var ph: float = fposmod(f * 4.3 + t * 1.6, 1.0)
		var ex: float = 300.0 + f * 680.0 + sin(t * 5.0 + float(i) * 1.3) * 22.0
		var ey: float = 640.0 - ph * 560.0
		draw_circle(Vector2(ex, ey), 3.5 + 2.5 * sin(float(i) * 2.1), Color(0.6, 0.34, 1.0, (1.0 - ph) * 0.75 * fade))

func _draw_monarch_art(c: Vector2, sc: float, a: float) -> void:
	var dark: Color = Color(0.03, 0.015, 0.06, 0.96 * a)
	var glow: Color = Color(0.68, 0.36, 1.0, 0.95 * a)
	draw_circle(c + Vector2(0, 20) * sc, 200.0 * sc, Color(0.4, 0.2, 0.7, 0.28 * a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-180, 330) * sc, c + Vector2(-110, 100) * sc, c + Vector2(-50, 20) * sc, c + Vector2(50, 20) * sc, c + Vector2(110, 100) * sc, c + Vector2(180, 330) * sc]), dark)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-96, 40) * sc, c + Vector2(-150, -26) * sc, c + Vector2(-70, 18) * sc]), dark)
	draw_colored_polygon(PackedVector2Array([c + Vector2(96, 40) * sc, c + Vector2(150, -26) * sc, c + Vector2(70, 18) * sc]), dark)
	draw_circle(c + Vector2(0, -6) * sc, 46.0 * sc, dark)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-40, -36) * sc, c + Vector2(0, -120) * sc, c + Vector2(40, -36) * sc]), glow)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-74, -30) * sc, c + Vector2(-92, -84) * sc, c + Vector2(-44, -40) * sc]), glow)
	draw_colored_polygon(PackedVector2Array([c + Vector2(74, -30) * sc, c + Vector2(92, -84) * sc, c + Vector2(44, -40) * sc]), glow)
	draw_rect(Rect2(c + Vector2(-30, -12) * sc, Vector2(20, 6) * sc), Color(0.95, 0.85, 1.0, a))
	draw_rect(Rect2(c + Vector2(10, -12) * sc, Vector2(20, 6) * sc), Color(0.95, 0.85, 1.0, a))
	draw_circle(c + Vector2(0, 110) * sc, 16.0 * sc, glow)

func _glow_text(txt: String, c: Vector2, fs: int, col: Color, gcol: Color) -> void:
	var font: Font = get_theme_default_font()
	var t2: String = Lang.t(txt)
	var ts: Vector2 = font.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	var pos: Vector2 = Vector2(c.x - ts.x * 0.5, c.y + fs * 0.34)
	for off in [Vector2(-4, 0), Vector2(4, 0), Vector2(0, -4), Vector2(0, 4), Vector2(-3, -3), Vector2(3, 3)]:
		draw_string(font, pos + off, t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, gcol)
	draw_string(font, pos, t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _draw_lock(c: Vector2, sz: float, col: Color) -> void:
	draw_arc(c + Vector2(0, -sz * 0.22), sz * 0.34, PI, TAU, 16, col, max(2.0, sz * 0.16))
	draw_rect(Rect2(c + Vector2(-sz * 0.46, -sz * 0.18), Vector2(sz * 0.92, sz * 0.68)), col)
	draw_circle(c + Vector2(0, sz * 0.12), sz * 0.1, Color(0.02, 0.03, 0.05, 0.95))

func _draw_ctext(txt: String, c: Vector2, fs: int, col: Color) -> void:
	var font: Font = get_theme_default_font()
	var t2: String = Lang.t(txt)
	var ts: Vector2 = font.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	draw_string(font, Vector2(c.x - ts.x * 0.5, c.y + fs * 0.34), t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
