extends RefCounted

# 3.3: original vector skill icons drawn with canvas primitives (HUD, skills panel, main menu).

static func draw_icon(ci: CanvasItem, id: String, c: Vector2, s: float, col: Color, a: float = 1.0) -> void:
	var hi: Color = Color(min(1.0, col.r + 0.3), min(1.0, col.g + 0.3), min(1.0, col.b + 0.3), 0.95 * a)
	var mid: Color = Color(col.r, col.g, col.b, 0.9 * a)
	var lo: Color = Color(col.r * 0.55, col.g * 0.55, col.b * 0.55, 0.85 * a)
	var w: float = max(2.0, s * 0.075)
	if id == "ruler":
		# gauntlet pulling three arrows inward onto a core
		ci.draw_arc(c, s * 0.40, 0.0, TAU, 28, mid, w)
		ci.draw_circle(c, s * 0.13, hi)
		for i in range(3):
			var ang: float = -PI * 0.5 + float(i) * TAU / 3.0
			var d: Vector2 = Vector2(cos(ang), sin(ang))
			var p_out: Vector2 = c + d * s * 0.46
			var p_in: Vector2 = c + d * s * 0.24
			ci.draw_line(p_out, p_in, hi, w)
			var perp: Vector2 = Vector2(-d.y, d.x)
			ci.draw_line(p_in, p_in - d * s * 0.11 + perp * s * 0.09, hi, w)
			ci.draw_line(p_in, p_in - d * s * 0.11 - perp * s * 0.09, hi, w)
	elif id == "stealth":
		# hooded cloak with a masked slit
		var pts: PackedVector2Array = PackedVector2Array([
			c + Vector2(-s * 0.34, s * 0.4), c + Vector2(-s * 0.3, -s * 0.06),
			c + Vector2(-s * 0.14, -s * 0.4), c + Vector2(0, -s * 0.46),
			c + Vector2(s * 0.14, -s * 0.4), c + Vector2(s * 0.3, -s * 0.06),
			c + Vector2(s * 0.34, s * 0.4)
		])
		ci.draw_colored_polygon(pts, lo)
		var outl: PackedVector2Array = PackedVector2Array(pts)
		outl.append(pts[0])
		ci.draw_polyline(outl, mid, w)
		ci.draw_line(c + Vector2(-s * 0.17, -s * 0.04), c + Vector2(s * 0.17, -s * 0.04), hi, w * 1.15)
		ci.draw_line(c + Vector2(-s * 0.2, s * 0.16), c + Vector2(0.0, -s * 0.14), hi, w * 0.8)
		ci.draw_line(c + Vector2(s * 0.2, s * 0.16), c + Vector2(0.0, -s * 0.14), hi, w * 0.8)
	elif id == "dash":
		# triple chevron streak
		for i in range(3):
			var x: float = -s * 0.34 + float(i) * s * 0.26
			var fade: float = 0.45 + 0.275 * float(i)
			var cc: Color = Color(hi.r, hi.g, hi.b, fade * a)
			ci.draw_line(c + Vector2(x - s * 0.12, -s * 0.3), c + Vector2(x + s * 0.14, 0.0), cc, w * 1.35)
			ci.draw_line(c + Vector2(x + s * 0.14, 0.0), c + Vector2(x - s * 0.12, s * 0.3), cc, w * 1.35)
		ci.draw_line(c + Vector2(-s * 0.44, -s * 0.14), c + Vector2(-s * 0.26, -s * 0.14), mid, w * 0.8)
		ci.draw_line(c + Vector2(-s * 0.44, s * 0.14), c + Vector2(-s * 0.26, s * 0.14), mid, w * 0.8)
	elif id == "bloodlust":
		# three rising claw slashes around a furious eye
		ci.draw_circle(c + Vector2(0, s * 0.02), s * 0.14, hi)
		ci.draw_circle(c + Vector2(0, s * 0.02), s * 0.05, Color(0.05, 0.02, 0.03, 0.95 * a))
		for i in range(3):
			var x2: float = (float(i) - 1.0) * s * 0.26
			ci.draw_line(c + Vector2(x2 - s * 0.08, s * 0.4), c + Vector2(x2 + s * 0.06, -s * 0.36), hi if i == 1 else mid, w * 1.2)
	elif id == "rush":
		# fan of flying daggers
		for i in range(5):
			var ang2: float = (float(i) - 2.0) * 0.3
			var d2: Vector2 = Vector2(sin(ang2), -cos(ang2))
			var base: Vector2 = c + Vector2(0, s * 0.3) + d2 * s * 0.15
			var tip: Vector2 = c + Vector2(0, s * 0.3) + d2 * s * 0.8
			ci.draw_line(base, tip, hi if i == 2 else mid, w)
			var p2: Vector2 = Vector2(-d2.y, d2.x)
			ci.draw_line(tip, tip - d2 * s * 0.13 + p2 * s * 0.06, mid, w * 0.8)
			ci.draw_line(tip, tip - d2 * s * 0.13 - p2 * s * 0.06, mid, w * 0.8)
	elif id == "domain":
		# layered dark field with a rune ring
		ci.draw_circle(c, s * 0.4, Color(col.r * 0.35, col.g * 0.3, col.b * 0.55, 0.6 * a))
		ci.draw_arc(c, s * 0.4, 0.0, TAU, 32, hi, w)
		ci.draw_arc(c, s * 0.25, 0.0, TAU, 26, mid, w * 0.8)
		for i in range(6):
			var a3: float = float(i) / 6.0 * TAU
			var dir3: Vector2 = Vector2(cos(a3), sin(a3))
			ci.draw_line(c + dir3 * s * 0.26, c + dir3 * s * 0.38, mid, w * 0.75)
		ci.draw_circle(c, s * 0.09, hi)
	elif id == "command":
		# crown above three shadow soldiers
		ci.draw_colored_polygon(PackedVector2Array([
			c + Vector2(-s * 0.28, -s * 0.12), c + Vector2(-s * 0.32, -s * 0.4),
			c + Vector2(-s * 0.14, -s * 0.24), c + Vector2(0, -s * 0.46),
			c + Vector2(s * 0.14, -s * 0.24), c + Vector2(s * 0.32, -s * 0.4),
			c + Vector2(s * 0.28, -s * 0.12)
		]), hi)
		for i in range(3):
			var x3: float = (float(i) - 1.0) * s * 0.26
			ci.draw_circle(c + Vector2(x3, s * 0.05), s * 0.075, mid)
			ci.draw_rect(Rect2(c + Vector2(x3 - s * 0.075, s * 0.15), Vector2(s * 0.15, s * 0.22)), lo)
	elif id == "frost":
		# 3.9: six-spoke snowflake with a bright core
		for i in range(3):
			var a6: float = float(i) / 3.0 * PI
			var d6: Vector2 = Vector2(cos(a6), sin(a6))
			ci.draw_line(c - d6 * s * 0.4, c + d6 * s * 0.4, hi, w)
		for i in range(6):
			var a7: float = float(i) / 6.0 * TAU
			var d7: Vector2 = Vector2(cos(a7), sin(a7))
			var tip7: Vector2 = c + d7 * s * 0.42
			var perp7: Vector2 = Vector2(-d7.y, d7.x)
			ci.draw_line(c + d7 * s * 0.26, tip7 + perp7 * s * 0.1, mid, w * 0.8)
			ci.draw_line(c + d7 * s * 0.26, tip7 - perp7 * s * 0.1, mid, w * 0.8)
		ci.draw_circle(c, s * 0.1, hi)
	elif id == "ult":
		# pentagram star with a bright core
		for i in range(5):
			var a4: float = -PI * 0.5 + float(i) * TAU / 5.0
			var a5: float = -PI * 0.5 + float(i + 2) * TAU / 5.0
			ci.draw_line(c + Vector2(cos(a4), sin(a4)) * s * 0.4, c + Vector2(cos(a5), sin(a5)) * s * 0.4, hi, w)
		ci.draw_circle(c, s * 0.1, Color(1.0, 0.9, 0.55, a))
	else:
		ci.draw_arc(c, s * 0.34, 0.0, TAU, 24, mid, w)
