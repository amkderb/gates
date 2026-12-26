extends Control

# 3.5: Trial Tower floor map: a 10 x 5 grid of the 50 floors with boss markers.

var cur_floor: int = 1
var best: int = 0
var max_floor: int = 50
var cleared_all: bool = false
var t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	t += delta
	queue_redraw()

func set_state(cur: int, best_v: int, max_v: int, done: bool) -> void:
	cur_floor = cur
	best = best_v
	max_floor = max_v
	cleared_all = done
	queue_redraw()

func _draw() -> void:
	var cols: int = 10
	var cw: float = 84.0
	var chh: float = 30.0
	var gap: float = 8.0
	var font: Font = get_theme_default_font()
	var pulse: float = 0.75 + 0.25 * sin(t * 4.0)
	for n in range(1, max_floor + 1):
		var i: int = n - 1
		var col: int = i % cols
		var row: int = int(i / cols)
		var r: Rect2 = Rect2(float(col) * (cw + gap), float(row) * (chh + gap), cw, chh)
		var boss_f: bool = n % 5 == 0
		var cleared: bool = false
		if cleared_all:
			cleared = true
		elif n < cur_floor:
			cleared = true
		var is_cur: bool = (n == cur_floor) and not cleared_all
		var bg: Color = Color(0.035, 0.05, 0.07, 0.92)
		var bd: Color = Color(0.2, 0.28, 0.36, 0.6)
		var tc: Color = Color(0.68, 0.77, 0.88, 0.95)
		if cleared:
			bg = Color(0.04, 0.13, 0.16, 0.95)
			bd = Color(0.35, 0.8, 0.85, 0.7)
			tc = Color(0.72, 0.95, 1.0, 0.95)
		elif boss_f:
			bg = Color(0.09, 0.05, 0.13, 0.95)
			bd = Color(0.72, 0.45, 1.0, 0.75)
			tc = Color(0.88, 0.78, 1.0, 0.95)
		if is_cur:
			bg = Color(0.15, 0.11, 0.03, 0.96)
			bd = Color(1.0, 0.84, 0.45, pulse)
			tc = Color(1.0, 0.9, 0.56, 1.0)
		draw_rect(r, bg)
		draw_rect(r, bd, false, 2.0 if not is_cur else 3.0)
		var txt: String = str(n)
		draw_string(font, Vector2(r.position.x, r.position.y + 21.0), txt, HORIZONTAL_ALIGNMENT_CENTER, cw, 13, tc)
		if boss_f:
			var dc: Vector2 = Vector2(r.end.x - 9.0, r.position.y + 9.0)
			draw_colored_polygon(PackedVector2Array([
				dc + Vector2(0, -4.5), dc + Vector2(4.5, 0),
				dc + Vector2(0, 4.5), dc + Vector2(-4.5, 0)
			]), Color(1.0, 0.84, 0.45, 0.95) if is_cur else Color(0.78, 0.55, 1.0, 0.9))
		if cleared and (n == 10 or n == 20 or n == 30 or n == 40 or n == 50):
			draw_rect(Rect2(r.position.x + 2.0, r.end.y - 4.0, cw - 4.0, 2.0), Color(1.0, 0.84, 0.45, 0.65))
