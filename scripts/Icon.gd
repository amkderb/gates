extends Control

# Tiny original vector icons for gear slots and skills, drawn with canvas primitives.

const SkillArt = preload("res://scripts/SkillArt.gd")

var slot: String = "weapon"
var col: Color = Color(0.5, 0.65, 0.75)

func _draw() -> void:
	var s: float = min(size.x, size.y)
	var c: Vector2 = Vector2(size.x, size.y) * 0.5
	var bg: Color = Color(0.03, 0.06, 0.1, 0.9)
	draw_rect(Rect2(0, 0, size.x, size.y), Color(col.r, col.g, col.b, 0.35))
	draw_rect(Rect2(2, 2, size.x - 4, size.y - 4), bg)
	draw_rect(Rect2(0, 0, size.x, size.y), Color(col.r, col.g, col.b, 0.9), false, 2.0)
	var hi: Color = Color(min(1.0, col.r + 0.25), min(1.0, col.g + 0.25), min(1.0, col.b + 0.25), 0.95)
	if slot.begins_with("skill_"):
		SkillArt.draw_icon(self, slot.substr(6), c, s * 0.78, col)
	elif slot == "lock":
		draw_arc(c + Vector2(0, -s * 0.1), s * 0.16, PI, TAU, 14, hi, max(2.0, s * 0.08))
		draw_rect(Rect2(c + Vector2(-s * 0.24, -s * 0.06), Vector2(s * 0.48, s * 0.34)), Color(col.r, col.g, col.b, 0.9))
		draw_circle(c + Vector2(0, s * 0.08), s * 0.05, Color(0.02, 0.03, 0.05, 0.95))
	elif slot == "weapon":
		draw_line(c + Vector2(-s * 0.24, s * 0.26), c + Vector2(s * 0.22, -s * 0.28), hi, max(3.0, s * 0.11))
		draw_line(c + Vector2(-s * 0.16, s * 0.04), c + Vector2(s * 0.02, s * 0.22), col, max(2.0, s * 0.07))
		draw_line(c + Vector2(-s * 0.3, s * 0.18), c + Vector2(-s * 0.02, s * 0.3), col, max(2.0, s * 0.05))
	elif slot == "armor":
		var pts: PackedVector2Array = PackedVector2Array([
			c + Vector2(-s * 0.3, -s * 0.24), c + Vector2(-s * 0.12, -s * 0.3),
			c + Vector2(0, -s * 0.18), c + Vector2(s * 0.12, -s * 0.3),
			c + Vector2(s * 0.3, -s * 0.24), c + Vector2(s * 0.22, s * 0.3),
			c + Vector2(0, s * 0.16), c + Vector2(-s * 0.22, s * 0.3)
		])
		draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.75))
		var outline: PackedVector2Array = PackedVector2Array(pts)
		outline.append(pts[0])
		draw_polyline(outline, hi, 2.0)
		draw_line(c + Vector2(0, -s * 0.14), c + Vector2(0, s * 0.12), hi, max(2.0, s * 0.06))
	else:
		draw_arc(c + Vector2(0, s * 0.06), s * 0.2, 0.0, TAU, 28, hi, max(2.5, s * 0.09))
		draw_circle(c + Vector2(0, -s * 0.22), s * 0.11, hi)
		draw_circle(c + Vector2(0, -s * 0.22), s * 0.05, Color(1, 1, 1, 0.85))
