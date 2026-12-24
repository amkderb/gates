extends Control

var value: float = 1.0
var max_value: float = 1.0
var fill_col: Color = Color(0.85, 0.2, 0.25)
var back_col: Color = Color(0.04, 0.06, 0.09, 0.88)
var border_col: Color = Color(0.35, 0.8, 1.0, 0.85)
var label_text: String = ""
var segments: int = 0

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
		var font: Font = get_theme_default_font()
		draw_string(font, Vector2(10, size.y - 9), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.96))
