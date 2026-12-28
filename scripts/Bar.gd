extends Control

const Lang = preload("res://scripts/Lang.gd")

# 4.4 palette roles (same values as UI.gd): cyan = System borders only, purple = gates/portals/ranks,
# red = danger static text and borders only, gold = currency only; bar fills are neutral grey.
const COL_SYSTEM: Color = Color(0.45, 0.85, 1.0)
const COL_GATE: Color = Color(0.72, 0.52, 1.0)
const COL_DANGER: Color = Color(1.0, 0.45, 0.4)
const COL_CURRENCY: Color = Color(1.0, 0.84, 0.45)

var value: float = 1.0
var max_value: float = 1.0
var fill_col: Color = Color(0.82, 0.88, 0.94)
var back_col: Color = Color(0.04, 0.06, 0.09, 0.88)
var border_col: Color = Color(COL_SYSTEM.r, COL_SYSTEM.g, COL_SYSTEM.b, 0.85)
var label_text: String = ""
var segments: int = 0
var label_size: int = 20

func set_values(v: float, m: float, txt: String = "") -> void:
	value = v
	max_value = max(m, 0.0001)
	label_text = txt
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, size.x, size.y), border_col)
	draw_rect(Rect2(3, 3, size.x - 6, size.y - 6), back_col)
	var ratio: float = clamp(value / max_value, 0.0, 1.0)
	if ratio > 0.0:
		draw_rect(Rect2(3, 3, (size.x - 6) * ratio, size.y - 6), fill_col)
	if segments > 1:
		for i in range(1, segments):
			var sx: float = 3.0 + (size.x - 6.0) * float(i) / float(segments)
			draw_rect(Rect2(sx - 1.0, 3, 2.0, size.y - 6), Color(0.01, 0.02, 0.04, 0.7))
	if label_text != "":
		# 4.5: HP numbers use the heavy serif face and stay bright white for contrast.
		var font: Font = Lang.serif_font(true)
		var ty: float = size.y - 9.0 if label_size >= 16 else size.y - 3.0
		draw_string(font, Vector2(10, ty), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size, Color(1, 1, 1, 0.98))
