extends Control

# 3.5: original procedural scene art for the Story Campaign reader.
# Everything is drawn with canvas primitives (no external images): a backdrop per
# story arc, slow drifting motes, a speaker emblem and a soft frame.

var chapter: int = 1
var speaker: String = "NARRATOR"
var t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	t += delta
	queue_redraw()

func set_scene(ch: int, who: String) -> void:
	chapter = ch
	speaker = who
	t = 0.0
	queue_redraw()

func _lerp_col(a: Color, b: Color, k: float) -> Color:
	return Color(lerpf(a.r, b.r, k), lerpf(a.g, b.g, k), lerpf(a.b, b.b, k), 1.0)

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 4.0 or h < 4.0:
		return
	var grp: int = 0
	if chapter <= 1:
		grp = 0
	elif chapter <= 4:
		grp = 1
	elif chapter <= 10:
		grp = 0
	elif chapter <= 19:
		grp = 1
	elif chapter <= 21:
		grp = 5
	elif chapter <= 26:
		grp = 2
	elif chapter <= 36:
		grp = 5
	elif chapter <= 40:
		grp = 3
	elif chapter <= 45:
		grp = 1
	elif chapter <= 55:
		grp = 4
	else:
		grp = 6
	var top: Color = Color(0.03, 0.05, 0.12)
	var bot: Color = Color(0.08, 0.12, 0.24)
	var acc: Color = Color(0.4, 0.85, 1.0)
	if grp == 1:
		top = Color(0.03, 0.04, 0.06)
		bot = Color(0.07, 0.09, 0.13)
		acc = Color(0.45, 0.82, 1.0)
	elif grp == 2:
		top = Color(0.07, 0.12, 0.2)
		bot = Color(0.3, 0.42, 0.52)
		acc = Color(0.75, 0.92, 1.0)
	elif grp == 3:
		top = Color(0.05, 0.08, 0.14)
		bot = Color(0.16, 0.2, 0.3)
		acc = Color(1.0, 0.46, 0.36)
	elif grp == 4:
		top = Color(0.07, 0.03, 0.13)
		bot = Color(0.16, 0.07, 0.24)
		acc = Color(0.72, 0.42, 1.0)
	elif grp == 5:
		top = Color(0.04, 0.03, 0.05)
		bot = Color(0.11, 0.08, 0.07)
		acc = Color(1.0, 0.78, 0.36)
	elif grp == 6:
		top = Color(0.1, 0.08, 0.16)
		bot = Color(0.42, 0.26, 0.2)
		acc = Color(1.0, 0.82, 0.5)
	# sky gradient bands
	for i in range(12):
		var k: float = float(i) / 11.0
		draw_rect(Rect2(0.0, h * k, w, h / 11.0 + 2.0), _lerp_col(top, bot, k))
	draw_rect(Rect2(0.0, h * 0.74, w, h * 0.26), Color(top.r * 0.5, top.g * 0.5, top.b * 0.55, 0.65))
	if grp == 0:
		# night city and the first blue gate
		draw_circle(Vector2(w * 0.78, h * 0.18), 20.0, Color(0.82, 0.9, 1.0, 0.28))
		draw_circle(Vector2(w * 0.78, h * 0.18), 13.0, Color(0.9, 0.95, 1.0, 0.55))
		for i in range(7):
			var bw: float = 22.0 + float(i % 3) * 8.0
			var bh: float = 34.0 + absf(sin(float(i) * 1.7)) * 62.0
			var bx: float = float(i) * (w / 7.0) + 3.0
			draw_rect(Rect2(bx, h * 0.74 - bh, bw, bh), Color(0.02, 0.03, 0.05, 0.96))
			for wi in range(2):
				draw_rect(Rect2(bx + 5.0 + float(wi) * 9.0, h * 0.74 - bh + 10.0 + float(wi) * 14.0, 4.0, 5.0), Color(1.0, 0.84, 0.45, 0.55))
		var gp: Vector2 = Vector2(w * 0.5, h * 0.56)
		draw_arc(gp, w * 0.2, 0.0, TAU, 36, Color(0.4, 0.85, 1.0, 0.75), 4.0)
		draw_arc(gp, w * 0.14, t * 0.6, t * 0.6 + TAU * 0.75, 28, Color(0.75, 0.95, 1.0, 0.65), 2.0)
		draw_circle(gp, w * 0.09, Color(0.25, 0.65, 1.0, 0.35))
	elif grp == 1:
		# dungeon columns and arch
		for i in range(4):
			var cx: float = w * (0.1 + 0.27 * float(i))
			draw_rect(Rect2(cx - 9.0, 0.0, 18.0, h), Color(0.035, 0.045, 0.06, 0.95))
			draw_rect(Rect2(cx - 13.0, h * 0.16, 26.0, 8.0), Color(0.05, 0.065, 0.085, 0.95))
		var ag: Vector2 = Vector2(w * 0.5, h * 0.5)
		draw_arc(ag, w * 0.24, PI, TAU, 30, Color(0.45, 0.82, 1.0, 0.55), 5.0)
		draw_rect(Rect2(w * 0.5 - 44.0, h * 0.5, 88.0, h * 0.3), Color(0.02, 0.03, 0.05, 0.85))
		for i in range(3):
			var tx: float = w * (0.24 + 0.26 * float(i))
			var pu: float = 0.5 + 0.5 * sin(t * 3.4 + float(i) * 1.9)
			draw_circle(Vector2(tx, h * 0.46), 12.0 + 3.0 * pu, Color(1.0, 0.55, 0.22, 0.16 + 0.08 * pu))
			draw_circle(Vector2(tx, h * 0.46), 4.5, Color(1.0, 0.78, 0.4, 0.8))
	elif grp == 2:
		# blood-red gate in the snow
		for i in range(8):
			var sx: float = fposmod(float(i) * 37.0 + 11.0, w)
			var sy: float = fposmod(float(i) * 53.0 + t * 22.0, h * 0.75)
			draw_circle(Vector2(sx, sy), 1.8, Color(0.9, 0.96, 1.0, 0.7))
		for i in range(3):
			var tx2: float = w * (0.16 + 0.34 * float(i))
			draw_line(Vector2(tx2, h * 0.76), Vector2(tx2, h * 0.5), Color(0.03, 0.05, 0.07, 0.95), 4.0)
			draw_line(Vector2(tx2, h * 0.56), Vector2(tx2 - 13.0, h * 0.48), Color(0.03, 0.05, 0.07, 0.95), 3.0)
			draw_line(Vector2(tx2, h * 0.62), Vector2(tx2 + 12.0, h * 0.53), Color(0.03, 0.05, 0.07, 0.95), 3.0)
		var rp: Vector2 = Vector2(w * 0.5, h * 0.46)
		draw_arc(rp, w * 0.24, PI, TAU, 30, Color(1.0, 0.3, 0.3, 0.8), 6.0)
		draw_rect(Rect2(rp.x - w * 0.24, h * 0.46, 9.0, h * 0.3), Color(1.0, 0.3, 0.3, 0.7))
		draw_rect(Rect2(rp.x + w * 0.24 - 9.0, h * 0.46, 9.0, h * 0.3), Color(1.0, 0.3, 0.3, 0.7))
	elif grp == 3:
		# Jeju sea, island and the red sun
		draw_circle(Vector2(w * 0.72, h * 0.24), 24.0, Color(1.0, 0.42, 0.32, 0.75))
		draw_circle(Vector2(w * 0.72, h * 0.24), 36.0, Color(1.0, 0.3, 0.24, 0.18))
		for i in range(3):
			var ph: float = fposmod(t * 0.5 + float(i) * 0.37, 1.0)
			var ix: float = w * (0.2 + 0.6 * float(i) / 2.0) + ph * 8.0
			var iy: float = h * (0.72 + 0.04 * sin(ph * TAU))
			draw_arc(Vector2(ix, iy), 26.0, PI * 0.1, PI * 0.9, 14, Color(0.3, 0.36, 0.46, 0.85), 3.0)
		# island hump
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.18, h * 0.72), Vector2(w * 0.4, h * 0.5), Vector2(w * 0.62, h * 0.58), Vector2(w * 0.82, h * 0.72)]), Color(0.05, 0.07, 0.11, 0.95))
		# ant king silhouette horns
		var ak: Vector2 = Vector2(w * 0.5, h * 0.5)
		draw_line(ak + Vector2(-10, 4), ak + Vector2(-24, -18), Color(0.03, 0.04, 0.06, 0.95), 5.0)
		draw_line(ak + Vector2(10, 4), ak + Vector2(24, -18), Color(0.03, 0.04, 0.06, 0.95), 5.0)
		draw_circle(ak, 9.0, Color(0.03, 0.04, 0.06, 0.95))
	elif grp == 4:
		# monarchs' war sky
		for i in range(5):
			var lx: float = w * (0.1 + 0.2 * float(i)) + 10.0 * sin(t * 2.0 + float(i))
			var ly: float = h * (0.12 + 0.07 * float(i % 2))
			draw_line(Vector2(lx, ly), Vector2(lx + 14.0, ly + 26.0), Color(0.8, 0.6, 1.0, 0.55), 2.0)
			draw_line(Vector2(lx + 14.0, ly + 26.0), Vector2(lx - 4.0, ly + 48.0), Color(0.8, 0.6, 1.0, 0.45), 2.0)
		for i in range(4):
			var px: float = w * (0.12 + 0.26 * float(i))
			draw_rect(Rect2(px - 8.0, h * 0.42, 16.0, h * 0.36), Color(0.03, 0.025, 0.05, 0.95))
			draw_colored_polygon(PackedVector2Array([Vector2(px - 8.0, h * 0.42), Vector2(px + 8.0, h * 0.42), Vector2(px, h * 0.36)]), Color(0.03, 0.025, 0.05, 0.95))
		for i in range(4):
			var gx: float = w * (0.2 + 0.2 * float(i))
			draw_line(Vector2(gx, h * 0.78), Vector2(gx - 22.0, h), Color(0.55, 0.25, 0.75, 0.55), 2.0)
	elif grp == 5:
		# throne hall
		for i in range(4):
			var cx2: float = w * (0.08 + 0.28 * float(i))
			draw_rect(Rect2(cx2 - 8.0, 0.0, 16.0, h), Color(0.03, 0.025, 0.03, 0.96))
			draw_rect(Rect2(cx2 - 12.0, h * 0.2, 24.0, 7.0), Color(0.06, 0.05, 0.045, 0.96))
		var tc: Vector2 = Vector2(w * 0.5, h * 0.52)
		draw_rect(Rect2(tc.x - 34.0, tc.y, 68.0, h * 0.28), Color(0.02, 0.018, 0.022, 0.97))
		draw_rect(Rect2(tc.x - 44.0, tc.y - 46.0, 88.0, 48.0), Color(0.02, 0.018, 0.022, 0.97))
		for i in range(5):
			var sx2: float = tc.x - 40.0 + float(i) * 20.0
			draw_colored_polygon(PackedVector2Array([Vector2(sx2 - 6.0, tc.y - 46.0), Vector2(sx2, tc.y - 76.0), Vector2(sx2 + 6.0, tc.y - 46.0)]), Color(1.0, 0.78, 0.36, 0.85))
		draw_rect(Rect2(tc.x - 40.0, tc.y - 40.0, 80.0, 4.0), Color(1.0, 0.82, 0.4, 0.55))
		for i in range(3):
			var dais: float = float(i)
			draw_rect(Rect2(tc.x - 70.0 - dais * 22.0, h * 0.8 + dais * 12.0, 140.0 + dais * 44.0, 10.0), Color(0.05, 0.04, 0.035, 0.9))
	elif grp == 6:
		# new dawn
		var sun: Vector2 = Vector2(w * 0.5, h * 0.66)
		for i in range(7):
			var ang: float = PI + float(i) / 6.0 * PI
			draw_line(sun, sun + Vector2(cos(ang), sin(ang)) * (w * 0.75), Color(1.0, 0.82, 0.5, 0.12), 5.0)
		draw_circle(sun, 34.0, Color(1.0, 0.86, 0.55, 0.85))
		draw_rect(Rect2(0.0, h * 0.66, w, 2.0), Color(1.0, 0.88, 0.6, 0.5))
		draw_rect(Rect2(0.0, h * 0.66, w, h * 0.34), Color(0.06, 0.05, 0.08, 0.88))
		# small walking figure
		var fx: float = w * 0.5 - 30.0 + fposmod(t * 12.0, 60.0)
		draw_circle(Vector2(fx, h * 0.78), 5.0, Color(0.02, 0.02, 0.03, 0.95))
		draw_rect(Rect2(fx - 4.0, h * 0.78 + 5.0, 8.0, 18.0), Color(0.02, 0.02, 0.03, 0.95))
	# drifting motes
	for i in range(16):
		var px2: float = fposmod(float(i) * 71.0 + sin(t * 0.6 + float(i)) * 12.0, w)
		var py2: float = h - fposmod(float(i) * 43.0 + t * (8.0 + float(i % 4) * 3.0), h)
		draw_circle(Vector2(px2, py2), 1.4 + 0.6 * sin(t * 2.0 + float(i)), Color(acc.r, acc.g, acc.b, 0.28))
	# speaker emblem (foreground)
	_draw_speaker(w, h, acc)
	# frame + corner brackets
	draw_rect(Rect2(0.0, 0.0, w, h), Color(acc.r, acc.g, acc.b, 0.55), false, 2.0)
	draw_rect(Rect2(4.0, 4.0, 22.0, 3.0), Color(acc.r, acc.g, acc.b, 0.95))
	draw_rect(Rect2(4.0, 4.0, 3.0, 22.0), Color(acc.r, acc.g, acc.b, 0.95))
	draw_rect(Rect2(w - 26.0, h - 7.0, 22.0, 3.0), Color(acc.r, acc.g, acc.b, 0.95))
	draw_rect(Rect2(w - 7.0, h - 26.0, 3.0, 22.0), Color(acc.r, acc.g, acc.b, 0.95))

func _draw_speaker(w: float, h: float, acc: Color) -> void:
	if speaker == "SYSTEM":
		# the blue System window
		var r: Rect2 = Rect2(w * 0.16, h * 0.3, w * 0.68, h * 0.36)
		draw_rect(r, Color(0.02, 0.08, 0.14, 0.88))
		draw_rect(r, Color(0.45, 0.86, 1.0, 0.85), false, 2.0)
		draw_rect(Rect2(r.position.x - 5.0, r.position.y - 5.0, 16.0, 3.0), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(r.position.x - 5.0, r.position.y - 5.0, 3.0, 16.0), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(r.end.x - 11.0, r.end.y + 2.0, 16.0, 3.0), Color(0.55, 0.9, 1.0, 0.95))
		draw_rect(Rect2(r.end.x + 8.0, r.end.y - 11.0, 3.0, 16.0), Color(0.55, 0.9, 1.0, 0.95))
		var pulse: float = 0.6 + 0.4 * sin(t * 4.0)
		draw_rect(Rect2(r.position.x + 16.0, r.position.y + 16.0, 3.0, 18.0), Color(0.7, 0.95, 1.0, 0.9))
		draw_circle(Vector2(r.position.x + 17.5, r.position.y + 42.0), 2.0, Color(0.7, 0.95, 1.0, 0.9))
		for i in range(3):
			var lw: float = r.size.x * (0.56 - 0.12 * float(i))
			draw_rect(Rect2(r.position.x + 30.0, r.position.y + 18.0 + float(i) * 15.0, lw, 4.0), Color(0.55, 0.88, 1.0, 0.35 + 0.25 * pulse))
		return
	if speaker == "NARRATOR":
		# an open book under a small moon
		var c: Vector2 = Vector2(w * 0.5, h * 0.62)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-46, 12), c + Vector2(-2, 0), c + Vector2(0, 30), c + Vector2(-42, 40)]), Color(0.85, 0.9, 1.0, 0.2))
		draw_colored_polygon(PackedVector2Array([c + Vector2(46, 12), c + Vector2(2, 0), c + Vector2(0, 30), c + Vector2(42, 40)]), Color(0.85, 0.9, 1.0, 0.2))
		draw_line(c + Vector2(0, 0), c + Vector2(0, 30), Color(0.85, 0.95, 1.0, 0.6), 2.0)
		draw_arc(c + Vector2(0, -40), 22.0, 0.0, TAU, 32, Color(0.85, 0.92, 1.0, 0.6), 2.5)
		draw_arc(c + Vector2(6, -44), 20.0, 0.0, TAU, 28, Color(0.03, 0.05, 0.1, 0.85), 6.0)
		return
	# hunter / character bust
	var is_main: bool = speaker == "JINWOO" or speaker == "SUNG JINWOO"
	var bc: Vector2 = Vector2(w * 0.5, h * 0.56)
	var sc: float = 0.42
	var dark: Color = Color(0.025, 0.025, 0.04, 0.97)
	var rim: Color = Color(0.72, 0.42, 1.0, 0.9) if is_main else Color(1.0, 0.84, 0.48, 0.85)
	draw_circle(bc + Vector2(0, 10) * sc, 210.0 * sc, Color(rim.r, rim.g, rim.b, 0.12))
	# shoulders / cloak
	draw_colored_polygon(PackedVector2Array([
		bc + Vector2(-150, 210) * sc, bc + Vector2(-92, 70) * sc,
		bc + Vector2(-46, 22) * sc, bc + Vector2(46, 22) * sc,
		bc + Vector2(92, 70) * sc, bc + Vector2(150, 210) * sc
	]), dark)
	# head + hood
	draw_circle(bc + Vector2(0, -22) * sc, 46.0 * sc, dark)
	draw_colored_polygon(PackedVector2Array([
		bc + Vector2(-64, -18) * sc, bc + Vector2(-30, -92) * sc,
		bc + Vector2(0, -110) * sc, bc + Vector2(30, -92) * sc,
		bc + Vector2(64, -18) * sc
	]), Color(dark.r + 0.01, dark.g + 0.01, dark.b + 0.02, 0.97))
	draw_polyline(PackedVector2Array([
		bc + Vector2(-64, -18) * sc, bc + Vector2(-30, -92) * sc,
		bc + Vector2(0, -110) * sc, bc + Vector2(30, -92) * sc,
		bc + Vector2(64, -18) * sc
	]), rim, 2.5)
	# eyes
	var eye_col: Color = Color(0.78, 0.5, 1.0, 0.95) if is_main else Color(1.0, 0.86, 0.55, 0.9)
	draw_rect(Rect2(bc + Vector2(-24, -28) * sc, Vector2(17, 5) * sc), eye_col)
	draw_rect(Rect2(bc + Vector2(7, -28) * sc, Vector2(17, 5) * sc), eye_col)
	# collar light
	draw_rect(Rect2(bc + Vector2(-16, 44) * sc, Vector2(32, 8) * sc), Color(rim.r, rim.g, rim.b, 0.6))
	if is_main:
		# dagger across the shoulder
		draw_line(bc + Vector2(60, 130) * sc, bc + Vector2(128, 14) * sc, Color(0.82, 0.94, 1.0, 0.85), 4.0)
		draw_line(bc + Vector2(60, 130) * sc, bc + Vector2(84, 112) * sc, Color(0.55, 0.35, 0.85, 0.9), 8.0)
	elif speaker == "IGRIS" or speaker == "IGIRS" or speaker == "BARUKA" or speaker == "BERU":
		draw_colored_polygon(PackedVector2Array([
			bc + Vector2(-40, -70) * sc, bc + Vector2(0, -130) * sc,
			bc + Vector2(40, -70) * sc
		]), Color(1.0, 0.84, 0.48, 0.75))
