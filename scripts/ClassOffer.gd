extends Control

# 7.0: THE OFFER, as readable 2D on-screen cards (the 5.9-6.9 3D holograms are gone).
# Three cards side by side on the 1280x720 design canvas, drawn in the System's ink/cyan
# language with gold currency accents. Each card carries the path, the tier, the job name,
# the paragraph, the stat numbers and the bonus-points progress. Tap a card to select it
# (gold frame, others dim), tap the same card again to confirm: the chosen card stays lit
# and the other two fade out over 0.25 s, then finished goes true.
# Nothing above 2 Hz, no full-screen brightness change, no flashes, no red.

const ClassTable = preload("res://scripts/ClassTable.gd")
const Lang = preload("res://scripts/Lang.gd")

const CARD_W: float = 372.0
const CARD_H: float = 520.0
const CARD_GAP: float = 28.0
const CARD_X0: float = 54.0
const CARD_Y0: float = 112.0

const COL_BG: Color = Color(0.02, 0.035, 0.06, 0.95)
const COL_SYSTEM: Color = Color(0.45, 0.85, 1.0)
const COL_GOLD: Color = Color(1.0, 0.84, 0.45)
const COL_TEXT: Color = Color(0.93, 0.96, 1.0)
const COL_DIM: Color = Color(0.6, 0.68, 0.78)
const COL_LINE: Color = Color(0.86, 0.93, 1.0)

var main = null
var cards: Array = []
var pick: String = ""
var confirmed: bool = false
var finished: bool = false
var appear_t: float = 0.0
var aim_id: String = ""
var dissolve_t: float = 0.0
var cur_id: String = ""

func build(main_ref) -> void:
	main = main_ref
	visible = true
	pick = ""
	confirmed = false
	finished = false
	appear_t = 0.0
	dissolve_t = 0.0
	aim_id = ""
	cards = []
	cur_id = ""
	if main != null and main.has_method("class_id"):
		cur_id = str(main.class_id())
	var bp: int = 0
	if main != null and main.has_method("bonus_points"):
		bp = int(main.bonus_points())
	for i in range(ClassTable.IDS.size()):
		var id: String = str(ClassTable.IDS[i])
		var st: int = ClassTable.stage_for(id, bp)
		var d: Dictionary = ClassTable.def(id, st)
		var nk: int = ClassTable.kills_to_next(id, bp)
		var prog_txt: String = ""
		if nk > 0:
			prog_txt = "BONUS %d  -  %d MORE KILLS TO %s" % [bp, nk, ClassTable.stage_name(id, st + 1)]
		else:
			prog_txt = "BONUS %d  -  FINAL TIER" % bp
		var r: Rect2 = Rect2(CARD_X0 + float(i) * (CARD_W + CARD_GAP), CARD_Y0, CARD_W, CARD_H)
		cards.append({
			"id": id, "rect": r, "tier": st + 1, "tiers": ClassTable.STAGE_COUNT,
			"path": ClassTable.path_name(id), "name": str(d.get("name", "")),
			"line": str(d.get("line", "")), "number": str(d.get("number", "")), "prog": prog_txt,
			"current": (cur_id != "" and id == cur_id)
		})
	queue_redraw()

func tick(delta: float, _cam) -> void:
	appear_t += delta
	if confirmed:
		dissolve_t += delta
		if dissolve_t >= 0.5:
			finished = true
	queue_redraw()

func _hit(pos: Vector2) -> String:
	for c in cards:
		var card: Dictionary = c
		if (card["rect"] as Rect2).has_point(pos):
			return str(card["id"])
	return ""

func set_aim(pos: Vector2, _cam, _ui) -> void:
	if confirmed:
		return
	aim_id = _hit(pos)

func tap(pos: Vector2, _cam, _ui) -> String:
	if confirmed:
		return ""
	var id: String = _hit(pos)
	if id == "":
		return ""
	if pick == id:
		confirmed = true
		dissolve_t = 0.0
		return "confirm"
	pick = id
	return "select"

func _col(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, clamp(a, 0.0, 1.0))

func _brackets(r: Rect2, col: Color, L: float, t: float) -> void:
	draw_rect(Rect2(r.position.x - 3.0, r.position.y - 3.0, L, t), col)
	draw_rect(Rect2(r.position.x - 3.0, r.position.y - 3.0, t, L), col)
	draw_rect(Rect2(r.end.x - L + 3.0, r.position.y - 3.0, L, t), col)
	draw_rect(Rect2(r.end.x - t + 3.0, r.position.y - 3.0, t, L), col)
	draw_rect(Rect2(r.position.x - 3.0, r.end.y - t + 3.0, L, t), col)
	draw_rect(Rect2(r.position.x - 3.0, r.end.y - L + 3.0, t, L), col)
	draw_rect(Rect2(r.end.x - L + 3.0, r.end.y - t + 3.0, L, t), col)
	draw_rect(Rect2(r.end.x - t + 3.0, r.end.y - L + 3.0, t, L), col)

func _draw() -> void:
	if main == null or cards.is_empty():
		return
	var f_n: Font = Lang.serif_font(false)
	var f_b: Font = Lang.serif_font(true)
	var ap: float = clamp(appear_t / 0.4, 0.0, 1.0)
	ap = ap * ap * (3.0 - 2.0 * ap)
	draw_string(f_n, Vector2(0, 46), Lang.t("[ SYSTEM ]"), HORIZONTAL_ALIGNMENT_CENTER, 1280, 15, _col(COL_SYSTEM, 0.9 * ap))
	draw_string(f_b, Vector2(0, 88), Lang.t("CHANGE YOUR JOB" if cur_id != "" else "CHOOSE YOUR JOB"), HORIZONTAL_ALIGNMENT_CENTER, 1280, 30, _col(COL_TEXT, ap))
	if not confirmed:
		draw_string(f_n, Vector2(0, 692), Lang.t("TAP A CARD TO SELECT  -  TAP IT AGAIN TO CONFIRM"), HORIZONTAL_ALIGNMENT_CENTER, 1280, 14, _col(COL_SYSTEM, 0.85 * ap))
	for c in cards:
		var card: Dictionary = c
		var r: Rect2 = card["rect"]
		var cid: String = str(card["id"])
		var sel: bool = pick == cid
		var a: float = ap
		if confirmed:
			if sel:
				a *= clamp(1.0 - dissolve_t / 0.45, 0.0, 1.0)
			else:
				a *= clamp(1.0 - dissolve_t / 0.25, 0.0, 1.0)
		elif pick != "" and not sel:
			a *= 0.42
		if a <= 0.01:
			continue
		draw_rect(r, _col(COL_BG, 0.95 * a))
		var border: Color = COL_GOLD if sel else COL_SYSTEM
		if aim_id == cid and not sel and not confirmed:
			border = Color(0.78, 0.94, 1.0)
		draw_rect(r, _col(border, (0.95 if (sel or confirmed) else 0.65) * a), false, 3.0 if sel else 2.0)
		_brackets(r, _col(border, 0.95 * a), 16.0, 3.0)
		var pad: float = 22.0
		var cw: float = r.size.x - pad * 2.0
		var x0: float = r.position.x + pad
		var y: float = r.position.y + 36.0
		draw_string(f_n, Vector2(x0, y), Lang.t(str(card["path"])), HORIZONTAL_ALIGNMENT_LEFT, cw, 15, _col(COL_GOLD, 0.95 * a))
		y += 22.0
		draw_string(f_n, Vector2(x0, y), Lang.t("TIER %d / %d" % [int(card["tier"]), int(card["tiers"])]), HORIZONTAL_ALIGNMENT_LEFT, cw, 11, _col(COL_DIM, 0.95 * a))
		if bool(card.get("current", false)):
			draw_string(f_n, Vector2(x0, y), Lang.t("CURRENT JOB"), HORIZONTAL_ALIGNMENT_RIGHT, cw, 11, _col(COL_GOLD, 0.95 * a))
		y += 40.0
		draw_string(f_b, Vector2(x0, y), Lang.t(str(card["name"])), HORIZONTAL_ALIGNMENT_LEFT, cw, 25, _col(COL_TEXT, a))
		y += 22.0
		draw_line(Vector2(x0, y), Vector2(r.end.x - pad, y), _col(COL_SYSTEM, 0.35 * a), 1.0)
		y += 28.0
		draw_multiline_string(f_n, Vector2(x0, y), Lang.t(str(card["line"])), HORIZONTAL_ALIGNMENT_LEFT, cw, 14, 5, _col(COL_LINE, a))
		var ny: float = r.end.y - 106.0
		draw_line(Vector2(x0, ny - 20.0), Vector2(r.end.x - pad, ny - 20.0), _col(COL_SYSTEM, 0.25 * a), 1.0)
		draw_multiline_string(f_n, Vector2(x0, ny), Lang.t(str(card["number"])), HORIZONTAL_ALIGNMENT_LEFT, cw, 12, 2, _col(COL_GOLD, 0.95 * a))
		draw_multiline_string(f_n, Vector2(x0, r.end.y - 46.0), Lang.t(str(card["prog"])), HORIZONTAL_ALIGNMENT_LEFT, cw, 12, 2, _col(Color(0.7, 0.95, 1.0), 0.95 * a))
		if confirmed and sel:
			draw_string(f_n, Vector2(x0, r.end.y - 12.0), Lang.t("CONFIRMED"), HORIZONTAL_ALIGNMENT_LEFT, cw, 11, _col(COL_GOLD, 0.95 * a))
		elif sel:
			draw_string(f_n, Vector2(x0, r.end.y - 12.0), Lang.t("SELECTED  -  TAP AGAIN TO CONFIRM"), HORIZONTAL_ALIGNMENT_LEFT, cw, 10, _col(COL_GOLD, 0.95 * a))
