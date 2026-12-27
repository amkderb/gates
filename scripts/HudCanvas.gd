extends Control

const Lang = preload("res://scripts/Lang.gd")
const SkillArt = preload("res://scripts/SkillArt.gd")
const Combat = preload("res://scripts/Combat.gd")

# 4.4 palette roles (same values as UI.gd): cyan = System only, purple = gates/portals/ranks,
# red = danger static text and borders only, gold = currency only; everything else neutral grey.
const COL_SYSTEM: Color = Color(0.45, 0.85, 1.0)
const COL_GATE: Color = Color(0.72, 0.52, 1.0)
const COL_DANGER: Color = Color(1.0, 0.45, 0.4)
const COL_CURRENCY: Color = Color(1.0, 0.84, 0.45)

var main = null

func _acc(c: Color) -> Color:
	if main == null or not main.has_method("acc_contrast"):
		return c
	var m: String = main.acc_contrast()
	if m == "colorblind":
		if c.r > c.g * 1.3 and c.r > c.b * 1.2:
			return Color(1.0, 0.62, 0.12, c.a)
		if c.g > c.r * 1.3 and c.g > c.b * 1.1:
			return Color(0.3, 0.62, 1.0, c.a)
	elif m == "high":
		return c.lerp(Color(1.0, 1.0, 1.0, c.a), 0.3)
	return c

func _a(col: Color, mul: float) -> Color:
	return Color(col.r, col.g, col.b, clamp(col.a * mul, 0.0, 1.0))

func _draw() -> void:
	if main == null:
		return
	var ui = main.ui
	var t: float = main.clock_t
	var lay: Dictionary = main.touch_layout()
	var sc: float = float(lay["scale"])
	var al: float = main.acc_btn_alpha()
	var high: bool = main.acc_contrast() == "high"
	var hl: String = ""
	if main.has_method("tutorial_highlight"):
		hl = main.tutorial_highlight()
	var pulse: float = 0.55 + 0.4 * (0.5 + 0.5 * sin(t * 5.5))

	# joystick
	var jc: Vector2 = lay["joy"]
	var jr: float = float(lay["joy_r"])
	draw_circle(jc, jr, _a(Color(0.03, 0.06, 0.1, 0.42), al))
	draw_arc(jc, jr - 2.0 * sc, 0.0, TAU, 48, _a(Color(0.8, 0.86, 0.9, 0.45), al), 3.0 * sc)
	var jk: Vector2 = ui.joy_knob
	draw_circle(jc + jk, 36.0 * sc, _a(Color(0.55, 0.62, 0.7, 0.6), al))
	draw_arc(jc + jk, 36.0 * sc, 0.0, TAU, 36, _a(Color(0.92, 0.95, 0.98, 0.85), al), 2.0 * sc)
	_draw_ctext("MOVE", jc + Vector2(0, jr * 0.0), 12, _a(Color(0.88, 0.92, 0.96, 0.75), al))

	# attack button (big)
	var ac: Vector2 = lay["attack"]
	var ar: float = float(lay["attack_r"])
	var atk_cd: float = main.player.attack_cd if main.player != null else 0.0
	draw_circle(ac, ar, _a(Color(0.08, 0.1, 0.14, 0.7), al))
	draw_arc(ac, ar - 2.0 * sc, 0.0, TAU, 48, _a(Color(0.82, 0.88, 0.94, 0.85), al), (5.0 if high else 4.0) * sc)
	if atk_cd > 0.0:
		draw_arc(ac, 62.0 * sc, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - clamp(atk_cd / 0.3, 0.0, 1.0)), 40, Color(0.82, 0.88, 0.94, 0.9), 7.0 * sc)
	_draw_ctext("ATTACK", ac, int(18.0 * sc), Color(1, 1, 1, 1))

	# dodge button (4.0: glows gold inside an enemy wind-up = perfect dash timing)
	var dc: Vector2 = lay["dodge"]
	var dodge_cd: float = main.player.dodge_cd if main.player != null else 0.0
	var glow_on: bool = float(main.dash_glow_t) > 0.0
	if glow_on:
		var gfrac: float = clamp(float(main.dash_glow_t) / max(float(main.dash_glow_max), 0.05), 0.0, 1.0)
		draw_circle(dc, 62.0 * sc, _a(Color(0.85, 0.9, 0.95, 0.42), al))
		draw_arc(dc, 54.0 * sc, 0.0, TAU, 44, Color(0.88, 0.93, 0.97, 0.95), 5.0 * sc)
		draw_arc(dc, 70.0 * sc, -PI * 0.5, -PI * 0.5 + TAU * gfrac, 44, Color(1.0, 1.0, 1.0, 0.95), 4.0 * sc)
		_draw_ctext("DASH NOW", dc + Vector2(0, -78.0 * sc), int(13.0 * sc), Color(1.0, 1.0, 1.0, 1))
	else:
		draw_circle(dc, 54.0 * sc, _a(Color(0.05, 0.08, 0.12, 0.75), al))
		draw_arc(dc, 52.0 * sc, 0.0, TAU, 40, _a(Color(0.8, 0.86, 0.9, 0.8), al), 3.0 * sc)
	_draw_ctext("DODGE" if dodge_cd <= 0.0 else str(int(ceil(dodge_cd))), dc, int(12.0 * sc), Color(0.92, 0.95, 0.98, 1))
	# 4.0: shadow step follow-up button after a perfect dash
	if float(main.shadow_step_t) > 0.0:
		var spc: Vector2 = lay["step"]
		var spr: float = float(lay["step_r"])
		var sf: float = clamp(float(main.shadow_step_t) / 1.7, 0.0, 1.0)
		draw_circle(spc, spr, _a(Color(0.05, 0.07, 0.1, 0.9), al))
		draw_arc(spc, spr, 0.0, TAU, 40, Color(0.82, 0.88, 0.94, 0.95), 4.0 * sc)
		draw_arc(spc, spr - 6.0 * sc, -PI * 0.5, -PI * 0.5 + TAU * sf, 40, Color(0.92, 0.95, 0.98, 0.95), 4.0 * sc)
		_draw_ctext("SHADOW", spc + Vector2(0, -8.0 * sc), int(13.0 * sc), Color(0.92, 0.95, 0.98, 1))
		_draw_ctext("STEP", spc + Vector2(0, 8.0 * sc), int(13.0 * sc), Color(0.92, 0.95, 0.98, 1))

	# temp ARISE button (any fallen enemy this run) - top of the screen
	var tc: Vector2 = lay["arise"]
	var tr: float = float(lay["arise_r"])
	if main.temp_arise_available() and not main.arise_pending:
		draw_circle(tc, tr, _a(Color(0.03, 0.12, 0.18, 0.85), al))
		draw_arc(tc, tr - 2.0 * sc, 0.0, TAU, 44, _a(Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85), al), 3.0 * sc)
		_draw_ctext("ARISE", tc + Vector2(0, -8), int(15.0 * sc), COL_SYSTEM)
		_draw_ctext("x%d" % main.temp_arise_count(), tc + Vector2(0, 14), int(12.0 * sc), Color(0.9, 0.95, 1.0, 1))

	# ultimate gauge (above the skill row, centered)
	var ur: Rect2 = lay["ult"]
	var uq: float = clamp(main.ult_charge / max(main.ULT_MAX, 1.0), 0.0, 1.0)
	draw_rect(ur, Color(0.02, 0.03, 0.05, 0.82 * al))
	var uin: float = 4.0 * sc
	var ir: Rect2 = Rect2(ur.position.x + uin, ur.position.y + uin, ur.size.x - uin * 2.0, ur.size.y - uin * 2.0)
	draw_rect(ir, Color(0.05, 0.07, 0.1, 0.95))
	if uq > 0.0:
		draw_rect(Rect2(ir.position.x, ir.position.y, ir.size.x * uq, ir.size.y), Color(0.82, 0.88, 0.94, 0.9) if uq >= 1.0 else Color(0.5, 0.58, 0.65, 0.9))
	var ucy: float = ur.position.y + ur.size.y * 0.5
	if main.ult_seq_active:
		draw_rect(ur, Color(0.92, 0.95, 0.98, 0.95), false, 3.0 * sc)
		_draw_ctext("MONARCH'S WRATH  -  RAMPING SLASH %d" % max(int(main.ult_seq_step) - 1, 0), Vector2(ur.position.x + ur.size.x * 0.5, ucy), int(13.0 * sc), Color(0.92, 0.95, 0.98, 0.95))
	elif main.ult_sealed:
		# 4.9: failed daily penalty - the ultimate is sealed until the first boss
		draw_rect(ur, Color(0.5, 0.55, 0.65, 0.45), false, 1.0)
		_draw_ctext("ULTIMATE SEALED  -  UNTIL FIRST BOSS", Vector2(ur.position.x + ur.size.x * 0.5, ucy), int(13.0 * sc), Color(0.86, 0.9, 0.94, 0.9))
	elif uq >= 1.0:
		draw_rect(ur, Color(0.92, 0.95, 0.98, 0.95), false, 3.0 * sc)
		_draw_ctext("ULTIMATE READY  -  TAP", Vector2(ur.position.x + ur.size.x * 0.5, ucy), int(15.0 * sc), Color(0.08, 0.06, 0.02, 0.95))
	else:
		draw_rect(ur, Color(0.5, 0.55, 0.65, 0.45), false, 1.0)
		_draw_ctext("MONARCH'S WRATH  %d%%" % int(uq * 100.0), Vector2(ur.position.x + ur.size.x * 0.5, ucy), int(12.0 * sc), Color(0.86, 0.9, 0.94, 0.9))

	# skill row (bottom-center)
	var skill_ids: Array = main.SKILL_IDS
	var sx0: float = float(lay["skill_x0"])
	var sy: float = float(lay["skill_y"])
	var cell: float = float(lay["cell"])
	var box: float = float(lay["box"])
	for i in range(skill_ids.size()):
		var id: String = str(skill_ids[i])
		var r: Rect2 = Rect2(sx0 + float(i) * cell, sy, box, box)
		var c: Vector2 = Vector2(r.position.x + box * 0.5, r.position.y + box * 0.5)
		var cd: float = float(main.skill_cds.get(id, 0.0))
		var unlocked: bool = main.skill_unlocked(id)
		if unlocked:
			draw_rect(r, _a(Color(0.035, 0.07, 0.11, 0.88), al))
			draw_rect(r, Color(0.8, 0.86, 0.9, 0.7), false, 2.0 * sc)
		else:
			draw_rect(r, _a(Color(0.03, 0.04, 0.055, 0.85), al))
			draw_rect(r, Color(0.32, 0.4, 0.48, 0.55), false, 2.0 * sc)
		var slot_lbl: String = "9" if i == 7 else str(i + 1)
		draw_string(get_theme_default_font(), Vector2(r.position.x + 5, r.position.y + 13.0 * sc), slot_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, max(8, int(round(9.0 * sc * main.acc_text_mult()))), Color(0.74, 0.82, 0.91, 0.95 if unlocked else 0.6))
		if not unlocked:
			_draw_lock(c + Vector2(0, -6), 20.0 * sc, Color(0.55, 0.62, 0.7, 0.9))
			_draw_ctext(main.skill_lock_short(id), Vector2(c.x, r.position.y + box * 0.86), int(8.0 * sc), Color(0.78, 0.85, 0.93, 0.95))
		elif cd > 0.0:
			SkillArt.draw_icon(self, id, c + Vector2(0, -4), 34.0 * sc, Color(0.45, 0.62, 0.75), 0.35)
			draw_rect(Rect2(r.position.x + 2, r.position.y + 2, box - 4.0, box - 4.0), Color(0.0, 0.0, 0.0, 0.5))
			_draw_ctext(str(int(ceil(cd))), c + Vector2(0, -4), int(22.0 * sc), Color(0.95, 0.97, 1.0, 1))
		else:
			SkillArt.draw_icon(self, id, c + Vector2(0, -5), 34.0 * sc, Color(0.82, 0.9, 0.95), 1.0)
			_draw_ctext(main.skill_short(id), Vector2(c.x, r.position.y + box * 0.86), int(8.0 * sc), Color(0.93, 0.96, 0.99, 0.95))

	# 4.0: weapon swap button and current weapon / element
	var swc: Vector2 = lay["swap"]
	var swr: float = float(lay["swap_r"])
	draw_circle(swc, swr, _a(Color(0.05, 0.1, 0.16, 0.78), al))
	draw_arc(swc, swr - 1.0 * sc, 0.0, TAU, 36, _a(Color(0.8, 0.86, 0.9, 0.8), al), 3.0 * sc)
	_draw_ctext("SWAP", swc + Vector2(0, -6.0 * sc), int(11.0 * sc), Color(0.9, 0.94, 0.98, 1))
	_draw_ctext(str(main.weapon_class()).to_upper(), swc + Vector2(0, 10.0 * sc), int(9.0 * sc), Color(0.88, 0.93, 0.98, 1))
	var elnow: String = main.weapon_element()
	var elcol: Color = Combat.element_color(elnow)
	draw_circle(Vector2(40.0, 620.0), 10.0 * sc, elcol)
	_draw_ctext("%s  -  %s" % [str(main.weapon_class()).to_upper(), Combat.element_name(elnow)], Vector2(190.0, 620.0), int(12.0 * sc), Color(0.88, 0.93, 0.98, 0.95))

	# 4.0 Part 2: hunter SUPPORT button (next ready hunter's skill) + SQUAD SUMMON button
	if lay.has("support"):
		var suc: Vector2 = lay["support"]
		var sur: float = float(lay["support_r"])
		var nrd: int = main.hunter_ready_count()
		var nhid: String = main.hunter_next_ready()
		draw_circle(suc, sur, _a(Color(0.04, 0.1, 0.14, 0.82) if nrd > 0 else Color(0.03, 0.04, 0.05, 0.7), al))
		draw_arc(suc, sur - 1.0 * sc, 0.0, TAU, 36, Color(0.82, 0.88, 0.94, 0.9) if nrd > 0 else Color(0.4, 0.45, 0.5, 0.7), 3.0 * sc)
		_draw_ctext("SUPPORT", suc + Vector2(0, -7.0 * sc), int(10.0 * sc), Color(0.92, 0.95, 0.98, 1) if nrd > 0 else Color(0.78, 0.83, 0.89, 0.95))
		if nrd > 0 and nhid != "":
			var hd_n: Dictionary = Combat.hunter_def(nhid)
			_draw_ctext(str(hd_n.get("name", "")).split(" ")[0].to_upper(), suc + Vector2(0, 9.0 * sc), int(9.0 * sc), Color(0.88, 0.93, 0.98, 0.95))
		else:
			_draw_ctext("WAIT", suc + Vector2(0, 9.0 * sc), int(9.0 * sc), Color(0.78, 0.83, 0.89, 0.9))
	if lay.has("squad"):
		var sqc: Vector2 = lay["squad"]
		var sqr: float = float(lay["squad_r"])
		var scd: float = float(main.squad_summon_cd)
		var sready: bool = scd <= 0.0
		draw_circle(sqc, sqr, _a(Color(0.04, 0.09, 0.16, 0.82) if sready else Color(0.03, 0.04, 0.05, 0.7), al))
		draw_arc(sqc, sqr - 1.0 * sc, 0.0, TAU, 36, Color(0.8, 0.86, 0.9, 0.9) if sready else Color(0.4, 0.45, 0.5, 0.7), 3.0 * sc)
		if not sready:
			var sf2: float = clamp(1.0 - scd / max(float(main.squad_summon_cd_max()), 0.1), 0.0, 1.0)
			draw_arc(sqc, sqr - 6.0 * sc, -PI * 0.5, -PI * 0.5 + TAU * sf2, 32, Color(0.82, 0.88, 0.94, 0.95), 4.0 * sc)
		_draw_ctext("SQUAD", sqc + Vector2(0, -7.0 * sc), int(10.0 * sc), Color(0.92, 0.95, 0.98, 1) if sready else Color(0.78, 0.83, 0.89, 0.95))
		_draw_ctext("%s" % ("SUMMON" if sready else "%ds" % int(ceil(scd))), sqc + Vector2(0, 9.0 * sc), int(9.0 * sc), Color(0.88, 0.93, 0.98, 0.95) if sready else Color(0.84, 0.88, 0.92, 0.95))

	# combo counter
	if main.combo_hits >= 3:
		var cm: float = main.combo_mult()
		_draw_ctext("COMBO x%d" % main.combo_hits, Vector2(1110, 108), 24, Color(0.9, 0.94, 0.98, 0.95))
		if cm > 1.001:
			_draw_ctext("DMG +%d%%" % int(round((cm - 1.0) * 100.0)), Vector2(1110, 136), 13, Color(0.9, 0.94, 0.97, 0.95))

	# off-screen enemy arrows
	if main.camera != null and main.player != null:
		var shown: int = 0
		for e in main.enemies:
			if shown >= 8:
				break
			if not is_instance_valid(e) or not e.alive:
				continue
			if bool(e.get("veiled")):
				continue
			var wp: Vector3 = e.global_position + Vector3(0, 1.2, 0)
			if main.camera.is_position_behind(wp):
				continue
			var sp: Vector2 = main.camera.unproject_position(wp)
			# 4.7: viewport logical pixels -> the scaled 1280x720 design canvas
			if ui != null and ui.has_method("to_design"):
				sp = ui.to_design(sp)
			else:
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
			draw_colored_polygon(PackedVector2Array([tip, b1, b2]), Color(0.85, 0.88, 0.92, 0.75))
			shown += 1

	# 4.0: boss break gauge (perfect dodges, QTEs and heavy hits fill it)
	if main.boss != null and is_instance_valid(main.boss) and main.boss.alive and float(main.boss.brk_max) > 0.0:
		var brk_r: float = clamp(float(main.boss.brk_val) / max(float(main.boss.brk_max), 1.0), 0.0, 1.0)
		var br: Rect2 = Rect2(410.0, 98.0, 460.0, 8.0)
		draw_rect(br, Color(0.02, 0.03, 0.05, 0.85))
		draw_rect(Rect2(br.position.x + 1.0, br.position.y + 1.0, (br.size.x - 2.0) * brk_r, br.size.y - 2.0), Color(0.82, 0.88, 0.94, 0.95))
		if float(main.boss.broken_t) > 0.0:
			_draw_ctext("BREAK!  x1.5 DAMAGE", Vector2(640.0, 114.0), 13, Color(0.9, 0.94, 0.98, 1))

	# boss ARISE prompt window
	if main.arise_pending:
		var ar2: Rect2 = Rect2(420, 34, 440, 148)
		draw_rect(ar2, Color(0.02, 0.04, 0.07, 0.94))
		draw_rect(ar2, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.9), false, 3.0)
		draw_rect(Rect2(ar2.position.x - 6, ar2.position.y - 6, 22, 3), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
		draw_rect(Rect2(ar2.position.x - 6, ar2.position.y - 6, 3, 22), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
		draw_rect(Rect2(ar2.end.x + 3, ar2.end.y + 3, 22, 3), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
		draw_rect(Rect2(ar2.end.x + 22, ar2.end.y - 16, 3, 22), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.95))
		_draw_ctext("ARISE", Vector2(640, 92), 48, COL_SYSTEM)
		_draw_ctext("EXTRACT THE SHADOW", Vector2(640, 130), 13, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85))
		_draw_ctext("tap", Vector2(640, 154), 11, Color(0.78, 0.87, 0.95, 0.95))

	# 5.0: gate timer, top centre, counting down
	if main.gate_timer_on and main.state == "gate" and not main.gate_cleared and not main.arise_pending:
		_draw_gate_timer()

	# 5.4: boss ARISE toast - one cold line between thin cyan hairlines, off the timer's spot
	if main.arise_toast_t > 0.0 and main.state == "gate":
		_draw_arise_toast()

	# QTE counter prompt on enemy heavy attacks
	if main.qte_active:
		var qc: Vector2 = main.qte_pos
		var qfrac: float = clamp(main.qte_t / max(main.qte_dur, 0.01), 0.0, 1.0)
		draw_circle(qc, 84.0 * sc, Color(0.02, 0.05, 0.09, 0.84))
		draw_arc(qc, 82.0 * sc, 0.0, TAU, 48, Color(0.85, 0.9, 0.95, 0.85), 4.0)
		draw_arc(qc, 68.0 * sc, -PI * 0.5, -PI * 0.5 + TAU * qfrac, 44, Color(0.92, 0.95, 0.98, 0.95), 8.0)
		draw_line(qc + Vector2(-30, -28) * sc, qc + Vector2(30, -4) * sc, Color(0.88, 0.97, 1.0, 0.95), 4.0 * sc)
		draw_line(qc + Vector2(30, -28) * sc, qc + Vector2(-30, -4) * sc, Color(0.88, 0.97, 1.0, 0.95), 4.0 * sc)
		var qlabel: String = "COUNTER!"
		if str(main.qte_kind) == "shadow_step":
			qlabel = "SHADOW STEP!"
		elif str(main.qte_kind) == "collapse":
			qlabel = "COLLAPSE!"
		elif str(main.qte_kind) == "death":
			qlabel = "DEATH!"
		_draw_ctext(qlabel, qc + Vector2(0, 26), 18, Color(1.0, 1.0, 1.0, 1))
		_draw_ctext("TAP  -  KEY Q / E", qc + Vector2(0, 48), 11, Color(0.88, 0.92, 0.96, 0.9))

	# 3.8: tutorial highlight - glowing ring on the exact control to use
	if hl != "":
		_draw_tut_highlight(hl, lay, pulse)
	else:
		_draw_silent_hint(hl, pulse)

	# ARISE cinematic (boss shadow rises)
	if main.arise_cine_t > 0.0:
		_draw_arise_cine()

func _draw_arise_toast() -> void:
	var a: float = clamp(float(main.arise_toast_t) / 0.35, 0.0, 1.0)
	var col_c: Color = _acc(COL_SYSTEM)
	var w: float = 440.0
	var h: float = 30.0
	var x: float = 640.0 - w * 0.5
	var y: float = 492.0
	draw_rect(Rect2(x, y, w, h), Color(0.02, 0.035, 0.055, 0.55 * a))
	draw_rect(Rect2(x, y, w, 1.0), Color(col_c.r, col_c.g, col_c.b, 0.7 * a))
	draw_rect(Rect2(x, y + h - 1.0, w, 1.0), Color(col_c.r, col_c.g, col_c.b, 0.7 * a))
	_draw_ctext("BOSS ELIMINATED  ·  SHADOW READY", Vector2(640.0, y + h * 0.5 - 0.5), 12, Color(0.82, 0.93, 1.0, 0.95 * a))

func _draw_gate_timer() -> void:
	var w: float = 188.0
	var h: float = 44.0
	var r: Rect2 = Rect2(640.0 - w * 0.5, 4.0, w, h)
	var broken: bool = bool(main.gate_broken)
	var secs: float = float(main.break_t) if broken else float(main.gate_timer_t)
	var ti: int = int(ceil(max(secs, 0.0)))
	var mm: int = int(ti / 60)
	var ss: int = ti % 60
	var digits: String = "%02d:%02d" % [mm, ss]
	var danger: bool = broken or bool(main.gate_timer_warn())
	var col_c: Color = _acc(COL_SYSTEM)
	# 5.0: static System window, top centre; no pulse, no flash. Only the digits change colour.
	draw_rect(r, Color(0.02, 0.035, 0.055, 0.88))
	draw_rect(r, Color(col_c.r, col_c.g, col_c.b, 0.8), false, 2.0)
	draw_rect(Rect2(r.position.x - 4.0, r.position.y - 4.0, 16.0, 3.0), Color(col_c.r, col_c.g, col_c.b, 0.95))
	draw_rect(Rect2(r.position.x - 4.0, r.position.y - 4.0, 3.0, 16.0), Color(col_c.r, col_c.g, col_c.b, 0.95))
	draw_rect(Rect2(r.end.x + 1.0, r.end.y + 1.0, 16.0, 3.0), Color(col_c.r, col_c.g, col_c.b, 0.95))
	draw_rect(Rect2(r.end.x + 14.0, r.end.y - 12.0, 3.0, 16.0), Color(col_c.r, col_c.g, col_c.b, 0.95))
	var label: String = "GATE TIMER"
	if broken:
		label = "GATE BROKEN  -  KILLS %d/%d" % [int(main.break_kills), int(main.GATE_BREAK_KILLS)]
	_draw_ctext(label, Vector2(640.0, r.position.y + 11.0), 9, Color(col_c.r, col_c.g, col_c.b, 0.95))
	_draw_ctext(digits, Vector2(640.0, r.position.y + 29.0), 22, _acc(COL_DANGER) if danger else Color(0.95, 0.97, 1.0, 1.0))

func _draw_tut_highlight(hl: String, lay: Dictionary, pulse: float) -> void:
	var sc: float = float(lay["scale"])
	if hl == "joystick":
		var jc: Vector2 = lay["joy"]
		draw_arc(jc, float(lay["joy_r"]) + 14.0, 0.0, TAU, 48, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse), 5.0)
		_draw_ctext("MOVE HERE  -  DRAG", jc + Vector2(0, -float(lay["joy_r"]) - 26.0), 16, Color(0.85, 0.95, 1.0, 1.0))
	elif hl == "look":
		var lr: Rect2 = lay["look"]
		var c: Vector2 = lr.position + lr.size * 0.5
		draw_arc(c, 70.0 * sc, 0.0, TAU, 40, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse), 4.0)
		draw_arc(c, 44.0 * sc, 0.0, TAU, 32, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse * 0.7), 3.0)
		_draw_ctext("DRAG TO LOOK AROUND", c + Vector2(0, -96), 18, Color(0.85, 0.95, 1.0, 1.0))
		_draw_ctext("keys ,  and  .", c + Vector2(0, 96), 13, Color(0.85, 0.95, 1.0, 0.9))
	elif hl == "attack":
		var ac: Vector2 = lay["attack"]
		draw_arc(ac, float(lay["attack_r"]) + 12.0, 0.0, TAU, 48, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse), 6.0)
		_draw_ctext("ATTACK", ac + Vector2(0, -float(lay["attack_r"]) - 24.0), 20, Color(0.85, 0.95, 1.0, 1.0))
		_draw_ctext("SPACE / J", ac + Vector2(0, -float(lay["attack_r"]) - 46.0), 13, Color(0.85, 0.95, 1.0, 0.9))
	elif hl == "dodge":
		var dc: Vector2 = lay["dodge"]
		draw_arc(dc, float(lay["dodge_r"]) + 12.0, 0.0, TAU, 40, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse), 6.0)
		_draw_ctext("DODGE", dc + Vector2(0, -float(lay["dodge_r"]) - 22.0), 18, Color(0.85, 0.95, 1.0, 1.0))
		_draw_ctext("SHIFT / K", dc + Vector2(0, -float(lay["dodge_r"]) - 42.0), 12, Color(0.85, 0.95, 1.0, 0.9))
	elif hl == "skill0":
		var r: Rect2 = Rect2(float(lay["skill_x0"]), float(lay["skill_y"]), float(lay["box"]), float(lay["box"]))
		draw_rect(Rect2(r.position.x - 6, r.position.y - 6, r.size.x + 12, r.size.y + 12), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse), false, 5.0)
		_draw_ctext("SKILL 1  -  TAP  (KEY 1)", Vector2(r.position.x + r.size.x * 0.5, r.position.y - 24.0), 17, Color(0.85, 0.95, 1.0, 1.0))
	elif hl == "qte":
		var qc: Vector2 = main.qte_pos if main.qte_active else Vector2(640, 442)
		draw_arc(qc, 100.0 * sc, 0.0, TAU, 48, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse), 6.0)
		_draw_ctext("TAP THE CIRCLE  -  KEY Q / E", qc + Vector2(0, -116), 17, Color(0.85, 0.95, 1.0, 1.0))
	elif hl == "ult":
		var ur: Rect2 = lay["ult"]
		draw_rect(Rect2(ur.position.x - 8, ur.position.y - 8, ur.size.x + 16, ur.size.y + 16), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse), false, 6.0)
		_draw_ctext("TAP THE ULTIMATE BAR  -  KEY 8", Vector2(ur.position.x + ur.size.x * 0.5, ur.position.y - 26.0), 17, Color(0.85, 0.95, 1.0, 1.0))
	elif hl == "arise":
		var tc: Vector2 = lay["arise"]
		draw_arc(tc, float(lay["arise_r"]) + 16.0, 0.0, TAU, 48, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, pulse), 6.0)
		_draw_ctext("TAP ARISE HERE", tc + Vector2(0, -float(lay["arise_r"]) - 26.0), 18, Color(0.85, 0.95, 1.0, 1.0))
		_draw_ctext("raise the fallen enemy as your shadow", tc + Vector2(0, float(lay["arise_r"]) + 26.0), 12, Color(0.85, 0.95, 1.0, 0.9))

func _draw_silent_hint(_hl: String, _pulse: float) -> void:
	pass

func _draw_arise_cine() -> void:
	var dur: float = max(float(main.arise_cine_dur), 0.1)
	var t: float = clamp(1.0 - main.arise_cine_t / dur, 0.0, 1.0)
	var fade: float = clamp(main.arise_cine_t / 0.3, 0.0, 1.0) * clamp(t / 0.06, 0.0, 1.0)
	var bar: float = 84.0 * clamp(t / 0.1, 0.0, 1.0)
	draw_rect(Rect2(0, 0, 1280, bar), Color(0.0, 0.0, 0.0, 0.94))
	draw_rect(Rect2(0, 720 - bar, 1280, bar), Color(0.0, 0.0, 0.0, 0.94))
	draw_rect(Rect2(0, bar, 1280, 2), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.7 * fade))
	draw_rect(Rect2(0, 718 - bar, 1280, 2), Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.7 * fade))
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.03, 0.05, 0.34 * fade))
	for i in range(5):
		var p: float = clamp((t - 0.1 - 0.08 * float(i)) / 0.7, 0.0, 1.0)
		if p <= 0.0:
			continue
		var rr: float = 50.0 + p * (520.0 + 80.0 * float(i))
		draw_arc(Vector2(640, 310), rr, 0.0, TAU, 72, Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, (1.0 - p) * 0.5 * fade), 7.0)
	_draw_monarch_art(Vector2(640, 250 + 60.0 * (1.0 - clamp(t / 0.5, 0.0, 1.0))), 1.15, fade * clamp(t / 0.25, 0.0, 1.0))
	var ta: float = clamp((t - 0.14) / 0.16, 0.0, 1.0) * fade
	if ta > 0.0:
		var pulse: float = 1.0 + 0.04 * sin(t * 14.0)
		var fs: int = int(lerpf(140.0, 104.0, clamp((t - 0.14) / 0.3, 0.0, 1.0)) * pulse)
		_glow_text("ARISE", Vector2(640, 322), fs, Color(0.88, 0.96, 1.0, ta), Color(0.18, 0.4, 0.52, 0.75 * ta))
		var nm: String = Lang.t(str(main.arise_cine_name))
		var na: float = clamp((t - 0.45) / 0.15, 0.0, 1.0) * fade
		if na > 0.0:
			_draw_ctext(nm, Vector2(640, 430), 26, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, na))
			_draw_ctext("JOINS YOUR SHADOW ARMY", Vector2(640, 468), 14, Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85 * na))
	for i in range(26):
		var f: float = float(i) / 26.0
		var ph: float = fposmod(f * 4.3 + t * 1.6, 1.0)
		var ex: float = 300.0 + f * 680.0 + sin(t * 5.0 + float(i) * 1.3) * 22.0
		var ey: float = 640.0 - ph * 560.0
		draw_circle(Vector2(ex, ey), 3.5 + 2.5 * sin(float(i) * 2.1), Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, (1.0 - ph) * 0.75 * fade))

func _draw_monarch_art(c: Vector2, sc: float, a: float) -> void:
	var dark: Color = Color(0.03, 0.015, 0.06, 0.96 * a)
	var glow: Color = Color(COL_GATE.r, COL_GATE.g, COL_GATE.b, 0.95 * a)
	draw_circle(c + Vector2(0, 20) * sc, 200.0 * sc, Color(COL_GATE.r * 0.6, COL_GATE.g * 0.45, COL_GATE.b * 0.72, 0.28 * a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-180, 330) * sc, c + Vector2(-110, 100) * sc, c + Vector2(-50, 20) * sc, c + Vector2(50, 20) * sc, c + Vector2(110, 100) * sc, c + Vector2(180, 330) * sc]), dark)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-96, 40) * sc, c + Vector2(-150, -26) * sc, c + Vector2(-70, 18) * sc]), dark)
	draw_colored_polygon(PackedVector2Array([c + Vector2(96, 40) * sc, c + Vector2(150, -26) * sc, c + Vector2(70, 18) * sc]), dark)
	draw_circle(c + Vector2(0, -6) * sc, 46.0 * sc, dark)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-40, -36) * sc, c + Vector2(0, -120) * sc, c + Vector2(40, -36) * sc]), glow)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-74, -30) * sc, c + Vector2(-92, -84) * sc, c + Vector2(-44, -40) * sc]), glow)
	draw_colored_polygon(PackedVector2Array([c + Vector2(74, -30) * sc, c + Vector2(92, -84) * sc, c + Vector2(44, -40) * sc]), glow)
	draw_rect(Rect2(c + Vector2(-30, -12) * sc, Vector2(20, 6) * sc), Color(0.95, 0.97, 1.0, a))
	draw_rect(Rect2(c + Vector2(10, -12) * sc, Vector2(20, 6) * sc), Color(0.95, 0.97, 1.0, a))
	draw_circle(c + Vector2(0, 110) * sc, 16.0 * sc, glow)

func _tfs(fs: int) -> int:
	if main != null and main.has_method("acc_text_mult"):
		return max(8, int(round(float(fs) * main.acc_text_mult())))
	return fs

func _glow_text(txt: String, c: Vector2, fs: int, col: Color, gcol: Color) -> void:
	var font: Font = get_theme_default_font()
	var t2: String = Lang.t(txt)
	var fsz: int = _tfs(fs)
	var ts: Vector2 = font.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz)
	var pos: Vector2 = Vector2(c.x - ts.x * 0.5, c.y + fsz * 0.34)
	for off in [Vector2(-4, 0), Vector2(4, 0), Vector2(0, -4), Vector2(0, 4), Vector2(-3, -3), Vector2(3, 3)]:
		draw_string(font, pos + off, t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, gcol)
	draw_string(font, pos, t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, col)

func _draw_lock(c: Vector2, sz: float, col: Color) -> void:
	draw_arc(c + Vector2(0, -sz * 0.22), sz * 0.34, PI, TAU, 16, col, max(2.0, sz * 0.16))
	draw_rect(Rect2(c + Vector2(-sz * 0.46, -sz * 0.18), Vector2(sz * 0.92, sz * 0.68)), col)
	draw_circle(c + Vector2(0, sz * 0.12), sz * 0.1, Color(0.02, 0.03, 0.05, 0.95))

func _draw_ctext(txt: String, c: Vector2, fs: int, col: Color) -> void:
	var font: Font = get_theme_default_font()
	var t2: String = Lang.t(txt)
	var fsz: int = _tfs(fs)
	var ts: Vector2 = font.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz)
	draw_string(font, Vector2(c.x - ts.x * 0.5, c.y + fsz * 0.34), t2, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, col)
