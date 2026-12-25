extends RefCounted

# 3.6: distinguishable original 3D characters for the Story stage.
# Every named manhwa character has their own build, hair, outfit colours, aura,
# silhouette and the weapon they actually carry: no two share a spec.

const Models = preload("res://scripts/Models.gd")

static func spec(who: String) -> Dictionary:
	var k: String = who.to_upper().strip_edges()
	if k == "JINWOO":
		return {"skin": Color(0.78, 0.66, 0.56), "armor": Color(0.07, 0.08, 0.13), "cape": Color(0.03, 0.04, 0.08), "glow": Color(0.68, 0.46, 1.00), "hair": Color(0.04, 0.04, 0.07), "style": "spiky", "weapon": "worn", "scale": 1.00, "aura": Color(0.45, 0.28, 0.95), "trim": Color(0.32, 0.36, 0.50)}
	if k == "JINAH":
		return {"skin": Color(0.86, 0.76, 0.66), "armor": Color(0.14, 0.18, 0.22), "cape": Color(0.10, 0.14, 0.20), "glow": Color(0.75, 0.62, 0.45), "hair": Color(0.20, 0.13, 0.10), "style": "ponytail", "weapon": "none", "scale": 0.92, "aura": Color(0.50, 0.55, 0.70), "trim": Color(0.85, 0.87, 0.90)}
	if k == "KYUNG-HYE":
		return {"skin": Color(0.86, 0.78, 0.72), "armor": Color(0.72, 0.76, 0.80), "cape": Color(0.50, 0.56, 0.62), "glow": Color(0.85, 0.78, 0.55), "hair": Color(0.20, 0.14, 0.10), "style": "bun", "weapon": "none", "scale": 0.94, "aura": Color(0.80, 0.75, 0.60), "trim": Color(0.80, 0.82, 0.86)}
	if k == "IL-HWAN":
		return {"skin": Color(0.74, 0.62, 0.52), "armor": Color(0.16, 0.18, 0.24), "cape": Color(0.10, 0.11, 0.15), "glow": Color(0.55, 0.80, 1.00), "hair": Color(0.08, 0.07, 0.07), "style": "short", "weapon": "worn", "scale": 1.02, "aura": Color(0.50, 0.75, 1.00), "trim": Color(0.40, 0.44, 0.52)}
	if k == "JINHO":
		return {"skin": Color(0.82, 0.72, 0.62), "armor": Color(0.78, 0.80, 0.84), "cape": Color(0.16, 0.24, 0.42), "glow": Color(0.45, 0.60, 0.95), "hair": Color(0.24, 0.17, 0.12), "style": "short", "weapon": "shield", "scale": 0.97, "aura": Color(0.45, 0.62, 1.00), "trim": Color(0.20, 0.32, 0.60)}
	if k == "YOO JINHO":
		return {"skin": Color(0.82, 0.72, 0.62), "armor": Color(0.78, 0.80, 0.84), "cape": Color(0.16, 0.24, 0.42), "glow": Color(0.45, 0.60, 0.95), "hair": Color(0.24, 0.17, 0.12), "style": "short", "weapon": "shield", "scale": 0.97, "aura": Color(0.45, 0.62, 1.00), "trim": Color(0.20, 0.32, 0.60)}
	if k == "LEE JOOHEE":
		return {"skin": Color(0.88, 0.78, 0.70), "armor": Color(0.88, 0.92, 0.96), "cape": Color(0.62, 0.74, 0.88), "glow": Color(0.55, 0.85, 1.00), "hair": Color(0.30, 0.20, 0.14), "style": "long", "weapon": "none", "scale": 0.94, "aura": Color(0.55, 0.85, 1.00), "trim": Color(0.50, 0.70, 0.90)}
	if k == "SONG CHI-YUL":
		return {"skin": Color(0.72, 0.62, 0.54), "armor": Color(0.30, 0.30, 0.34), "cape": Color(0.18, 0.18, 0.20), "glow": Color(1.00, 0.60, 0.25), "hair": Color(0.62, 0.62, 0.64), "style": "short", "weapon": "staff", "scale": 1.00, "aura": Color(0.95, 0.55, 0.25), "trim": Color(0.40, 0.40, 0.44)}
	if k == "KIM SANGSHIK":
		return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.34, 0.30, 0.24), "cape": Color(0.20, 0.16, 0.12), "glow": Color(0.85, 0.75, 0.55), "hair": Color(0.14, 0.10, 0.08), "style": "short", "weapon": "worn", "scale": 1.00, "aura": Color(0.60, 0.50, 0.35), "trim": Color(0.45, 0.36, 0.24)}
	if k == "PARK BEOM-SHIK":
		return {"skin": Color(0.80, 0.68, 0.58), "armor": Color(0.20, 0.22, 0.30), "cape": Color(0.12, 0.14, 0.20), "glow": Color(0.70, 0.70, 0.80), "hair": Color(0.10, 0.09, 0.08), "style": "short", "weapon": "worn", "scale": 0.93, "aura": Color(0.50, 0.55, 0.70), "trim": Color(0.35, 0.38, 0.45)}
	if k == "JOO JAE-HWAN":
		return {"skin": Color(0.74, 0.62, 0.50), "armor": Color(0.26, 0.20, 0.16), "cape": Color(0.16, 0.12, 0.10), "glow": Color(0.75, 0.60, 0.40), "hair": Color(0.12, 0.10, 0.08), "style": "bald", "weapon": "shield", "scale": 1.00, "aura": Color(0.50, 0.45, 0.35), "trim": Color(0.42, 0.34, 0.26)}
	if k == "KANG JEONGHO":
		return {"skin": Color(0.78, 0.66, 0.56), "armor": Color(0.18, 0.26, 0.34), "cape": Color(0.10, 0.14, 0.20), "glow": Color(0.60, 0.80, 1.00), "hair": Color(0.10, 0.10, 0.12), "style": "short", "weapon": "spear", "scale": 1.01, "aura": Color(0.50, 0.70, 0.95), "trim": Color(0.30, 0.40, 0.50)}
	if k == "WOO JINCHUL":
		return {"skin": Color(0.78, 0.66, 0.56), "armor": Color(0.10, 0.11, 0.14), "cape": Color(0.08, 0.09, 0.12), "glow": Color(0.50, 0.75, 1.00), "hair": Color(0.06, 0.06, 0.08), "style": "short", "weapon": "none", "scale": 1.02, "aura": Color(0.45, 0.70, 1.00), "trim": Color(0.60, 0.62, 0.70)}
	if k == "GO GUNHEE":
		return {"skin": Color(0.74, 0.64, 0.56), "armor": Color(0.82, 0.80, 0.76), "cape": Color(0.56, 0.54, 0.50), "glow": Color(0.72, 0.82, 1.00), "hair": Color(0.82, 0.82, 0.84), "style": "short", "weapon": "none", "scale": 1.06, "aura": Color(0.70, 0.82, 1.00), "trim": Color(0.75, 0.62, 0.30)}
	if k == "CHOI JONG-IN":
		return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.09, 0.09, 0.12), "cape": Color(0.06, 0.06, 0.08), "glow": Color(1.00, 0.42, 0.20), "hair": Color(0.08, 0.08, 0.10), "style": "short", "weapon": "none", "scale": 1.04, "aura": Color(1.00, 0.40, 0.20), "trim": Color(0.55, 0.16, 0.12)}
	if k == "CHA HAE-IN":
		return {"skin": Color(0.90, 0.80, 0.72), "armor": Color(0.86, 0.90, 0.95), "cape": Color(0.72, 0.78, 0.88), "glow": Color(1.00, 0.84, 0.50), "hair": Color(0.74, 0.58, 0.34), "style": "ponytail", "weapon": "baruka", "scale": 0.98, "aura": Color(1.00, 0.85, 0.50), "trim": Color(0.90, 0.78, 0.45)}
	if k == "BAEK YOONHO":
		return {"skin": Color(0.74, 0.62, 0.52), "armor": Color(0.88, 0.88, 0.92), "cape": Color(0.74, 0.74, 0.80), "glow": Color(1.00, 0.72, 0.28), "hair": Color(0.90, 0.90, 0.94), "style": "spiky", "weapon": "claw", "scale": 1.08, "aura": Color(1.00, 0.76, 0.30), "trim": Color(0.50, 0.50, 0.56)}
	if k == "MIN BYUNG-GYU":
		return {"skin": Color(0.84, 0.74, 0.64), "armor": Color(0.90, 0.92, 0.96), "cape": Color(0.70, 0.78, 0.88), "glow": Color(0.60, 0.95, 0.82), "hair": Color(0.16, 0.12, 0.10), "style": "long", "weapon": "none", "scale": 1.00, "aura": Color(0.60, 0.95, 0.82), "trim": Color(0.78, 0.86, 0.80)}
	if k == "MIN BYUNG-GU":
		return {"skin": Color(0.84, 0.74, 0.64), "armor": Color(0.90, 0.92, 0.96), "cape": Color(0.70, 0.78, 0.88), "glow": Color(0.60, 0.95, 0.82), "hair": Color(0.16, 0.12, 0.10), "style": "long", "weapon": "none", "scale": 1.00, "aura": Color(0.60, 0.95, 0.82), "trim": Color(0.78, 0.86, 0.80)}
	if k == "HWANG DONGSOO":
		return {"skin": Color(0.66, 0.54, 0.46), "armor": Color(0.26, 0.08, 0.08), "cape": Color(0.14, 0.05, 0.05), "glow": Color(1.00, 0.24, 0.20), "hair": Color(0.05, 0.05, 0.05), "style": "short", "weapon": "sword", "scale": 1.14, "aura": Color(0.92, 0.22, 0.16), "trim": Color(0.50, 0.20, 0.16)}
	if k == "HWANG DONGSU":
		return {"skin": Color(0.68, 0.56, 0.46), "armor": Color(0.30, 0.24, 0.16), "cape": Color(0.18, 0.14, 0.10), "glow": Color(0.95, 0.65, 0.30), "hair": Color(0.10, 0.08, 0.06), "style": "short", "weapon": "sword", "scale": 1.06, "aura": Color(0.90, 0.60, 0.30), "trim": Color(0.50, 0.40, 0.26)}
	if k == "HWANG DONGSUK":
		return {"skin": Color(0.68, 0.56, 0.46), "armor": Color(0.30, 0.24, 0.16), "cape": Color(0.18, 0.14, 0.10), "glow": Color(0.95, 0.65, 0.30), "hair": Color(0.10, 0.08, 0.06), "style": "short", "weapon": "sword", "scale": 1.06, "aura": Color(0.90, 0.60, 0.30), "trim": Color(0.50, 0.40, 0.26)}
	if k == "CHO KYUHWAN":
		return {"skin": Color(0.72, 0.60, 0.50), "armor": Color(0.22, 0.20, 0.24), "cape": Color(0.12, 0.12, 0.16), "glow": Color(0.80, 0.55, 0.45), "hair": Color(0.10, 0.08, 0.08), "style": "short", "weapon": "sword", "scale": 1.00, "aura": Color(0.75, 0.45, 0.40), "trim": Color(0.40, 0.34, 0.36)}
	if k == "GOO JUNTAE":
		return {"skin": Color(0.70, 0.58, 0.48), "armor": Color(0.18, 0.20, 0.22), "cape": Color(0.10, 0.12, 0.14), "glow": Color(0.70, 0.70, 0.60), "hair": Color(0.12, 0.10, 0.08), "style": "short", "weapon": "shield", "scale": 1.02, "aura": Color(0.60, 0.60, 0.50), "trim": Color(0.36, 0.38, 0.40)}
	if k == "LEE CHUL-JIN":
		return {"skin": Color(0.74, 0.62, 0.52), "armor": Color(0.18, 0.16, 0.20), "cape": Color(0.10, 0.10, 0.12), "glow": Color(0.70, 0.60, 0.80), "hair": Color(0.10, 0.09, 0.09), "style": "short", "weapon": "staff", "scale": 1.00, "aura": Color(0.60, 0.50, 0.75), "trim": Color(0.36, 0.32, 0.40)}
	if k == "KIM CHUL":
		return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.44, 0.18, 0.12), "cape": Color(0.24, 0.10, 0.07), "glow": Color(1.00, 0.50, 0.25), "hair": Color(0.08, 0.07, 0.06), "style": "short", "weapon": "axe", "scale": 1.08, "aura": Color(1.00, 0.48, 0.22), "trim": Color(0.50, 0.30, 0.20)}
	if k == "AHN SANGMIN":
		return {"skin": Color(0.78, 0.66, 0.56), "armor": Color(0.14, 0.16, 0.20), "cape": Color(0.10, 0.12, 0.16), "glow": Color(0.50, 0.70, 0.90), "hair": Color(0.07, 0.07, 0.08), "style": "short", "weapon": "none", "scale": 1.00, "aura": Color(0.45, 0.65, 0.85), "trim": Color(0.50, 0.52, 0.58)}
	if k == "HAN SONG-YI":
		return {"skin": Color(0.88, 0.78, 0.70), "armor": Color(0.20, 0.30, 0.26), "cape": Color(0.12, 0.20, 0.16), "glow": Color(0.55, 0.90, 0.70), "hair": Color(0.20, 0.14, 0.10), "style": "ponytail", "weapon": "bow", "scale": 0.93, "aura": Color(0.50, 0.85, 0.65), "trim": Color(0.30, 0.50, 0.40)}
	if k == "PARK HEEJIN":
		return {"skin": Color(0.86, 0.76, 0.68), "armor": Color(0.24, 0.20, 0.30), "cape": Color(0.16, 0.12, 0.20), "glow": Color(0.75, 0.60, 0.95), "hair": Color(0.22, 0.15, 0.12), "style": "long", "weapon": "sword", "scale": 0.98, "aura": Color(0.70, 0.55, 0.90), "trim": Color(0.45, 0.36, 0.55)}
	if k == "YOON KIJOONG":
		return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.20, 0.24, 0.28), "cape": Color(0.10, 0.14, 0.18), "glow": Color(0.70, 0.80, 0.90), "hair": Color(0.14, 0.10, 0.08), "style": "short", "weapon": "worn", "scale": 0.98, "aura": Color(0.60, 0.70, 0.80), "trim": Color(0.36, 0.40, 0.46)}
	if k == "GO MYUNG-HWAN":
		return {"skin": Color(0.74, 0.62, 0.52), "armor": Color(0.26, 0.24, 0.20), "cape": Color(0.14, 0.14, 0.12), "glow": Color(0.80, 0.70, 0.50), "hair": Color(0.10, 0.09, 0.08), "style": "short", "weapon": "worn", "scale": 1.00, "aura": Color(0.70, 0.60, 0.45), "trim": Color(0.42, 0.38, 0.32)}
	if k == "KANG TAESHIK":
		return {"skin": Color(0.70, 0.58, 0.48), "armor": Color(0.07, 0.07, 0.09), "cape": Color(0.04, 0.04, 0.06), "glow": Color(0.90, 0.25, 0.30), "hair": Color(0.06, 0.05, 0.05), "style": "mask", "weapon": "dual", "scale": 1.03, "aura": Color(0.85, 0.20, 0.26), "trim": Color(0.30, 0.14, 0.18)}
	if k == "ESIL RADIRU":
		return {"skin": Color(0.90, 0.76, 0.74), "armor": Color(0.36, 0.16, 0.40), "cape": Color(0.24, 0.10, 0.28), "glow": Color(1.00, 0.60, 0.90), "hair": Color(0.96, 0.62, 0.82), "style": "horns", "weapon": "none", "scale": 0.90, "aura": Color(1.00, 0.55, 0.90), "trim": Color(0.66, 0.36, 0.72)}
	if k == "BARUKA":
		return {"skin": Color(0.60, 0.76, 0.88), "armor": Color(0.40, 0.58, 0.74), "cape": Color(0.26, 0.40, 0.56), "glow": Color(0.80, 0.96, 1.00), "hair": Color(0.92, 0.96, 1.00), "style": "long", "weapon": "baruka", "scale": 1.10, "aura": Color(0.70, 0.92, 1.00), "trim": Color(0.70, 0.85, 0.95)}
	if k == "IGIRS":
		return {"skin": Color(0.10, 0.06, 0.07), "armor": Color(0.38, 0.06, 0.07), "cape": Color(0.20, 0.03, 0.04), "glow": Color(1.00, 0.26, 0.20), "hair": Color(0.10, 0.03, 0.03), "style": "helm", "weapon": "igris", "scale": 1.14, "aura": Color(1.00, 0.25, 0.20), "trim": Color(0.62, 0.12, 0.12)}
	if k == "KARGALGAN":
		return {"skin": Color(0.36, 0.50, 0.28), "armor": Color(0.30, 0.20, 0.14), "cape": Color(0.22, 0.14, 0.10), "glow": Color(1.00, 0.50, 0.20), "hair": Color(0.12, 0.10, 0.08), "style": "tusk", "weapon": "staff", "scale": 1.22, "aura": Color(1.00, 0.55, 0.25), "trim": Color(0.60, 0.44, 0.24)}
	if k == "VULCAN":
		return {"skin": Color(0.50, 0.20, 0.14), "armor": Color(0.30, 0.10, 0.08), "cape": Color(0.20, 0.06, 0.04), "glow": Color(1.00, 0.45, 0.15), "hair": Color(0.10, 0.05, 0.04), "style": "horns", "weapon": "axe", "scale": 1.20, "aura": Color(1.00, 0.40, 0.12), "trim": Color(0.66, 0.24, 0.16)}
	if k == "METUS":
		return {"skin": Color(0.30, 0.34, 0.30), "armor": Color(0.16, 0.20, 0.22), "cape": Color(0.10, 0.12, 0.14), "glow": Color(0.50, 1.00, 0.70), "hair": Color(0.08, 0.10, 0.10), "style": "hood", "weapon": "staff", "scale": 1.10, "aura": Color(0.45, 0.95, 0.65), "trim": Color(0.34, 0.44, 0.42)}
	if k == "BARAN":
		return {"skin": Color(0.44, 0.26, 0.22), "armor": Color(0.20, 0.08, 0.10), "cape": Color(0.12, 0.04, 0.06), "glow": Color(0.70, 0.60, 1.00), "hair": Color(0.08, 0.05, 0.06), "style": "horns", "weapon": "igris", "scale": 1.20, "aura": Color(0.60, 0.50, 1.00), "trim": Color(0.70, 0.30, 0.30)}
	if k == "BERU":
		return {"skin": Color(0.10, 0.06, 0.08), "armor": Color(0.20, 0.08, 0.10), "cape": Color(0.08, 0.03, 0.04), "glow": Color(1.00, 0.22, 0.18), "hair": Color(0.06, 0.03, 0.04), "style": "antler", "weapon": "claw", "scale": 1.30, "aura": Color(1.00, 0.25, 0.20), "trim": Color(0.50, 0.14, 0.14)}
	if k == "GOTO RYUJI":
		return {"skin": Color(0.76, 0.64, 0.52), "armor": Color(0.20, 0.14, 0.12), "cape": Color(0.12, 0.08, 0.06), "glow": Color(0.95, 0.45, 0.30), "hair": Color(0.06, 0.05, 0.05), "style": "short", "weapon": "sword", "scale": 1.08, "aura": Color(0.90, 0.40, 0.26), "trim": Color(0.50, 0.24, 0.20)}
	if k == "THOMAS ANDRE":
		return {"skin": Color(0.72, 0.60, 0.50), "armor": Color(0.50, 0.40, 0.18), "cape": Color(0.30, 0.24, 0.10), "glow": Color(1.00, 0.82, 0.40), "hair": Color(0.86, 0.78, 0.50), "style": "wild", "weapon": "claw", "scale": 1.34, "aura": Color(1.00, 0.80, 0.40), "trim": Color(0.72, 0.56, 0.26)}
	if k == "LIU ZHIGANG":
		return {"skin": Color(0.82, 0.70, 0.60), "armor": Color(0.18, 0.10, 0.12), "cape": Color(0.10, 0.06, 0.08), "glow": Color(1.00, 0.35, 0.25), "hair": Color(0.06, 0.05, 0.05), "style": "short", "weapon": "sword", "scale": 1.12, "aura": Color(0.95, 0.30, 0.22), "trim": Color(0.55, 0.20, 0.20)}
	if k == "CHRISTOPHER REED":
		return {"skin": Color(0.82, 0.72, 0.62), "armor": Color(0.84, 0.80, 0.60), "cape": Color(0.60, 0.56, 0.40), "glow": Color(1.00, 0.90, 0.60), "hair": Color(0.50, 0.40, 0.24), "style": "short", "weapon": "none", "scale": 1.06, "aura": Color(1.00, 0.88, 0.55), "trim": Color(0.80, 0.72, 0.40)}
	if k == "NORMA SELNER":
		return {"skin": Color(0.92, 0.84, 0.78), "armor": Color(0.82, 0.86, 0.94), "cape": Color(0.62, 0.68, 0.80), "glow": Color(0.85, 0.90, 1.00), "hair": Color(0.78, 0.72, 0.60), "style": "bun", "weapon": "none", "scale": 0.94, "aura": Color(0.80, 0.86, 1.00), "trim": Color(0.70, 0.72, 0.80)}
	if k == "ADAM WHITE":
		return {"skin": Color(0.84, 0.74, 0.64), "armor": Color(0.16, 0.20, 0.28), "cape": Color(0.10, 0.12, 0.18), "glow": Color(0.60, 0.80, 1.00), "hair": Color(0.32, 0.24, 0.16), "style": "short", "weapon": "none", "scale": 1.04, "aura": Color(0.55, 0.75, 1.00), "trim": Color(0.36, 0.42, 0.55)}
	if k == "LENNART NIERMANN":
		return {"skin": Color(0.86, 0.78, 0.70), "armor": Color(0.50, 0.52, 0.56), "cape": Color(0.34, 0.36, 0.40), "glow": Color(0.80, 0.85, 1.00), "hair": Color(0.82, 0.80, 0.72), "style": "bald", "weapon": "none", "scale": 1.16, "aura": Color(0.75, 0.80, 1.00), "trim": Color(0.66, 0.68, 0.72)}
	if k == "SILLAD":
		return {"skin": Color(0.66, 0.82, 0.94), "armor": Color(0.46, 0.64, 0.82), "cape": Color(0.30, 0.44, 0.62), "glow": Color(0.75, 0.95, 1.00), "hair": Color(0.88, 0.95, 1.00), "style": "crown", "weapon": "baruka", "scale": 1.28, "aura": Color(0.65, 0.90, 1.00), "trim": Color(0.80, 0.92, 1.00), "wings": 1}
	if k == "RAKAN":
		return {"skin": Color(0.50, 0.34, 0.22), "armor": Color(0.38, 0.24, 0.14), "cape": Color(0.26, 0.16, 0.10), "glow": Color(1.00, 0.75, 0.30), "hair": Color(0.30, 0.20, 0.12), "style": "horns", "weapon": "claw", "scale": 1.28, "aura": Color(1.00, 0.76, 0.32), "trim": Color(0.58, 0.40, 0.22)}
	if k == "QUEREHSHA":
		return {"skin": Color(0.42, 0.52, 0.28), "armor": Color(0.30, 0.40, 0.22), "cape": Color(0.20, 0.28, 0.16), "glow": Color(0.70, 1.00, 0.40), "hair": Color(0.24, 0.30, 0.16), "style": "hood", "weapon": "claw", "scale": 1.26, "aura": Color(0.66, 0.95, 0.35), "trim": Color(0.50, 0.60, 0.30)}
	if k == "TARNAK":
		return {"skin": Color(0.34, 0.36, 0.42), "armor": Color(0.22, 0.24, 0.30), "cape": Color(0.14, 0.16, 0.20), "glow": Color(0.70, 0.85, 1.00), "hair": Color(0.10, 0.10, 0.12), "style": "helm", "weapon": "axe", "scale": 1.32, "aura": Color(0.60, 0.80, 1.00), "trim": Color(0.44, 0.48, 0.56)}
	if k == "YOGUMUNT":
		return {"skin": Color(0.30, 0.26, 0.40), "armor": Color(0.20, 0.16, 0.30), "cape": Color(0.12, 0.10, 0.20), "glow": Color(0.80, 0.40, 1.00), "hair": Color(0.10, 0.08, 0.14), "style": "hood", "weapon": "staff", "scale": 1.20, "aura": Color(0.75, 0.35, 1.00), "trim": Color(0.44, 0.34, 0.60)}
	if k == "LEGIA":
		return {"skin": Color(0.86, 0.82, 0.74), "armor": Color(0.88, 0.82, 0.60), "cape": Color(0.62, 0.56, 0.40), "glow": Color(1.00, 0.88, 0.55), "hair": Color(0.92, 0.88, 0.74), "style": "crown", "weapon": "none", "scale": 1.26, "aura": Color(1.00, 0.86, 0.50), "trim": Color(0.86, 0.76, 0.44), "wings": 1}
	if k == "ANTARES":
		return {"skin": Color(0.26, 0.06, 0.04), "armor": Color(0.36, 0.06, 0.04), "cape": Color(0.20, 0.03, 0.02), "glow": Color(1.00, 0.45, 0.10), "hair": Color(0.12, 0.03, 0.02), "style": "crown", "weapon": "igris", "scale": 1.44, "aura": Color(1.00, 0.40, 0.10), "trim": Color(1.00, 0.62, 0.20), "wings": 1}
	if k == "ASHBORN":
		return {"skin": Color(0.09, 0.07, 0.12), "armor": Color(0.16, 0.10, 0.24), "cape": Color(0.05, 0.03, 0.10), "glow": Color(0.70, 0.45, 1.00), "hair": Color(0.04, 0.03, 0.06), "style": "horns", "weapon": "igris", "scale": 1.30, "aura": Color(0.62, 0.36, 1.00), "trim": Color(0.40, 0.24, 0.60), "wings": 1}
	if k == "KANDIARU":
		return {"skin": Color(0.88, 0.88, 0.92), "armor": Color(0.92, 0.92, 0.96), "cape": Color(0.74, 0.74, 0.80), "glow": Color(0.55, 0.85, 1.00), "hair": Color(0.92, 0.92, 0.96), "style": "mask", "weapon": "none", "scale": 1.24, "aura": Color(0.60, 0.85, 1.00), "trim": Color(0.70, 0.70, 0.78)}
	if k == "ARCHITECT":
		return {"skin": Color(0.88, 0.88, 0.92), "armor": Color(0.92, 0.92, 0.96), "cape": Color(0.74, 0.74, 0.80), "glow": Color(0.55, 0.85, 1.00), "hair": Color(0.92, 0.92, 0.96), "style": "mask", "weapon": "none", "scale": 1.24, "aura": Color(0.60, 0.85, 1.00), "trim": Color(0.70, 0.70, 0.78)}
	if k == "BELLION":
		return {"skin": Color(0.14, 0.06, 0.08), "armor": Color(0.26, 0.06, 0.08), "cape": Color(0.12, 0.03, 0.04), "glow": Color(0.85, 0.35, 1.00), "hair": Color(0.06, 0.03, 0.04), "style": "helm", "weapon": "sword", "scale": 1.30, "aura": Color(0.75, 0.30, 1.00), "trim": Color(0.60, 0.20, 0.30), "wings": 1}
	if k == "TANK":
		return {"skin": Color(0.16, 0.20, 0.26), "armor": Color(0.12, 0.14, 0.20), "cape": Color(0.06, 0.08, 0.12), "glow": Color(0.40, 0.75, 1.00), "hair": Color(0.08, 0.10, 0.14), "style": "wild", "weapon": "claw", "scale": 1.26, "aura": Color(0.35, 0.70, 1.00), "trim": Color(0.20, 0.30, 0.44)}
	if k == "IRON":
		return {"skin": Color(0.20, 0.14, 0.10), "armor": Color(0.30, 0.16, 0.10), "cape": Color(0.16, 0.08, 0.06), "glow": Color(0.90, 0.40, 0.20), "hair": Color(0.10, 0.07, 0.05), "style": "short", "weapon": "axe", "scale": 1.14, "aura": Color(0.85, 0.35, 0.18), "trim": Color(0.42, 0.26, 0.18)}
	if k == "TUSK":
		return {"skin": Color(0.20, 0.40, 0.24), "armor": Color(0.18, 0.14, 0.10), "cape": Color(0.12, 0.10, 0.08), "glow": Color(0.90, 0.45, 0.20), "hair": Color(0.08, 0.08, 0.06), "style": "tusk", "weapon": "staff", "scale": 1.20, "aura": Color(0.85, 0.45, 0.20), "trim": Color(0.36, 0.30, 0.20)}
	if k == "GREED":
		return {"skin": Color(0.14, 0.08, 0.10), "armor": Color(0.26, 0.08, 0.08), "cape": Color(0.14, 0.05, 0.05), "glow": Color(1.00, 0.26, 0.20), "hair": Color(0.05, 0.04, 0.04), "style": "short", "weapon": "sword", "scale": 1.16, "aura": Color(0.90, 0.22, 0.16), "trim": Color(0.42, 0.16, 0.16)}
	if k == "JIMA":
		return {"skin": Color(0.12, 0.30, 0.30), "armor": Color(0.10, 0.22, 0.24), "cape": Color(0.06, 0.14, 0.16), "glow": Color(0.30, 0.90, 0.85), "hair": Color(0.06, 0.10, 0.10), "style": "bald", "weapon": "spear", "scale": 1.20, "aura": Color(0.28, 0.85, 0.80), "trim": Color(0.16, 0.40, 0.40)}
	if k == "KAISEL":
		return {"skin": Color(0.30, 0.10, 0.12), "armor": Color(0.40, 0.12, 0.14), "cape": Color(0.20, 0.06, 0.08), "glow": Color(1.00, 0.35, 0.25), "hair": Color(0.12, 0.05, 0.05), "style": "helm", "weapon": "claw", "scale": 1.18, "aura": Color(0.95, 0.30, 0.22), "trim": Color(0.50, 0.16, 0.16), "wings": 1}
	if k == "LIM TAE-GYU":
		return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.24, 0.26, 0.30), "cape": Color(0.14, 0.16, 0.20), "glow": Color(0.65, 0.85, 1.00), "hair": Color(0.10, 0.09, 0.08), "style": "short", "weapon": "bow", "scale": 1.02, "aura": Color(0.60, 0.80, 1.00), "trim": Color(0.40, 0.44, 0.50)}
	if k == "YOO SOOHYUN":
		return {"skin": Color(0.86, 0.76, 0.68), "armor": Color(0.80, 0.82, 0.90), "cape": Color(0.56, 0.62, 0.76), "glow": Color(0.70, 0.80, 1.00), "hair": Color(0.20, 0.14, 0.12), "style": "long", "weapon": "sword", "scale": 0.96, "aura": Color(0.65, 0.75, 1.00), "trim": Color(0.50, 0.58, 0.72)}
	if k == "SON KIHOON":
		return {"skin": Color(0.74, 0.62, 0.52), "armor": Color(0.26, 0.24, 0.26), "cape": Color(0.14, 0.14, 0.16), "glow": Color(0.70, 0.80, 0.90), "hair": Color(0.10, 0.08, 0.08), "style": "short", "weapon": "shield", "scale": 1.04, "aura": Color(0.60, 0.72, 0.85), "trim": Color(0.40, 0.40, 0.44)}
	if k == "LEE BORA":
		return {"skin": Color(0.86, 0.76, 0.68), "armor": Color(0.34, 0.24, 0.40), "cape": Color(0.20, 0.14, 0.26), "glow": Color(0.85, 0.60, 1.00), "hair": Color(0.24, 0.16, 0.14), "style": "long", "weapon": "staff", "scale": 0.94, "aura": Color(0.80, 0.55, 1.00), "trim": Color(0.48, 0.36, 0.58)}
	if k == "SUNG JINWOO":
		k = "JINWOO"
	if k == "YOO MYUNGHAN":
		return {"skin": Color(0.78, 0.68, 0.58), "armor": Color(0.12, 0.14, 0.18), "cape": Color(0.08, 0.1, 0.14), "glow": Color(0.7, 0.82, 1.0), "hair": Color(0.62, 0.62, 0.66), "style": "wild", "weapon": "none", "scale": 1.06, "aura": Color(0.65, 0.78, 1.0), "trim": Color(0.5, 0.52, 0.6)}
	return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.22, 0.24, 0.3), "cape": Color(0.14, 0.16, 0.2), "glow": Color(0.7, 0.8, 0.9), "hair": Color(0.2, 0.18, 0.16), "style": "short", "weapon": "none", "scale": 1.0, "aura": Color(0.6, 0.7, 0.85), "trim": Color(0.4, 0.44, 0.5)}

static func build_character(who: String) -> Dictionary:
	var sp: Dictionary = spec(who)
	var d: Dictionary = Models._humanoid(sp["skin"], sp["armor"], sp["glow"], sp["cape"], 1.9, true)
	var root: Node3D = d["root"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var mats: Array = d["mats"]
	var m_hair: StandardMaterial3D = Models.mat(sp["hair"], Color(0, 0, 0), 0.0, 0.9)
	var m_trim: StandardMaterial3D = Models.mat(sp["trim"], sp["trim"], 0.6, 0.4, 0.5)
	var m_aura: StandardMaterial3D = Models.mat(sp["aura"], sp["aura"], 2.2, 0.3, 0.0, 1.0, true)
	mats.append(m_hair)
	mats.append(m_trim)
	mats.append(m_aura)
	var style: String = str(sp["style"])
	if style == "spiky":
		for i in range(4):
			var sx: float = (float(i) - 1.5) * 0.1
			var sp1: MeshInstance3D = Models.add_cone(head, 0.075, 0.3, m_hair, Vector3(sx, 0.28 + 0.03 * float(i % 2), -0.14 - 0.03 * float(i % 2)))
			sp1.rotation_degrees = Vector3(-38, 0, sx * 90.0)
		Models.add_box(head, Vector3(0.3, 0.12, 0.1), m_hair, Vector3(0, 0.24, 0.1))
	elif style == "wild":
		for i in range(6):
			var wa: float = (float(i) - 2.5) * 0.5
			var sp2: MeshInstance3D = Models.add_cone(head, 0.09, 0.34, m_hair, Vector3(sin(wa) * 0.16, 0.24 + 0.02 * float(i % 2), -0.1 - cos(wa) * 0.06))
			sp2.rotation_degrees = Vector3(-30, 0, rad_to_deg(wa) * 0.5)
	elif style == "short":
		Models.add_box(head, Vector3(0.32, 0.14, 0.32), m_hair, Vector3(0, 0.2, 0.0))
		Models.add_box(head, Vector3(0.3, 0.1, 0.08), m_hair, Vector3(0, 0.15, 0.16))
	elif style == "long":
		Models.add_box(head, Vector3(0.42, 0.72, 0.16), m_hair, Vector3(0, -0.24, -0.16))
		for sx2 in [-0.2, 0.2]:
			Models.add_box(head, Vector3(0.1, 0.5, 0.14), m_hair, Vector3(sx2, -0.14, -0.06))
		Models.add_box(head, Vector3(0.34, 0.12, 0.34), m_hair, Vector3(0, 0.2, 0.0))
	elif style == "ponytail":
		Models.add_box(head, Vector3(0.32, 0.14, 0.32), m_hair, Vector3(0, 0.2, 0.0))
		var pt: MeshInstance3D = Models.add_box(head, Vector3(0.13, 0.62, 0.13), m_hair, Vector3(0.0, -0.18, -0.24))
		pt.rotation_degrees = Vector3(14, 0, 0)
		Models.add_box(head, Vector3(0.2, 0.08, 0.05), m_trim, Vector3(0, 0.16, -0.2))
	elif style == "bun":
		Models.add_box(head, Vector3(0.32, 0.14, 0.32), m_hair, Vector3(0, 0.2, 0.0))
		Models.add_sphere(head, 0.13, m_hair, Vector3(0, 0.1, -0.26))
	elif style == "bald":
		Models.add_box(head, Vector3(0.24, 0.05, 0.05), m_hair, Vector3(0, 0.16, 0.16))
	elif style == "mask":
		Models.add_box(head, Vector3(0.3, 0.16, 0.06), m_trim, Vector3(0, 0.06, 0.17))
		Models.add_box(head, Vector3(0.26, 0.05, 0.03), m_aura, Vector3(0, 0.1, 0.2))
		Models.add_box(head, Vector3(0.32, 0.12, 0.32), m_hair, Vector3(0, 0.22, 0.0))
	elif style == "helm":
		Models.add_sphere(head, 0.24, m_trim, Vector3(0, 0.1, 0))
		for s3 in [-1.0, 1.0]:
			var hn: MeshInstance3D = Models.add_cone(head, 0.06, 0.34, m_trim, Vector3(0.17 * s3, 0.3, -0.02))
			hn.rotation_degrees = Vector3(-12, 0, -26 * s3)
		Models.add_box(head, Vector3(0.03, 0.3, 0.06), m_aura, Vector3(0, 0.04, 0.23))
	elif style == "horns":
		for s4 in [-1.0, 1.0]:
			var ho: MeshInstance3D = Models.add_cone(head, 0.055, 0.4, m_trim, Vector3(0.15 * s4, 0.3, 0))
			ho.rotation_degrees = Vector3(-10, 0, -24 * s4)
		Models.add_box(head, Vector3(0.32, 0.14, 0.32), m_hair, Vector3(0, 0.2, 0.0))
	elif style == "crown":
		Models.add_box(head, Vector3(0.32, 0.14, 0.32), m_hair, Vector3(0, 0.2, 0.0))
		for i in range(5):
			var ca: float = (float(i) - 2.0) * 0.26
			var cr1: MeshInstance3D = Models.add_cone(head, 0.035, 0.24, m_trim, Vector3(sin(ca) * 0.24, 0.4, cos(ca) * 0.24))
			cr1.rotation_degrees = Vector3(rad_to_deg(-ca) * 0.7, 0, 0)
	elif style == "tusk":
		for s5 in [-1.0, 1.0]:
			var tk: MeshInstance3D = Models.add_cone(head, 0.05, 0.26, m_trim, Vector3(0.11 * s5, -0.02, 0.2))
			tk.rotation_degrees = Vector3(-24, 0, 16 * s5)
		Models.add_box(head, Vector3(0.32, 0.12, 0.32), m_hair, Vector3(0, 0.2, 0.0))
	elif style == "antler":
		for s6 in [-1.0, 1.0]:
			var an: MeshInstance3D = Models.add_cone(head, 0.05, 0.42, m_trim, Vector3(0.14 * s6, 0.36, 0))
			an.rotation_degrees = Vector3(-16, 0, -22 * s6)
			var an2: MeshInstance3D = Models.add_cone(head, 0.04, 0.26, m_trim, Vector3(0.24 * s6, 0.46, -0.04))
			an2.rotation_degrees = Vector3(-22, 0, -40 * s6)
		Models.add_sphere(head, 0.22, m_hair, Vector3(0, 0.14, -0.03))
	elif style == "hood":
		var hd: MeshInstance3D = Models.add_sphere(head, 0.27, mats[3], Vector3(0, 0.08, -0.04))
		hd.scale = Vector3(1.0, 1.05, 1.0)
	if style != "hood" and style != "long":
		for s7 in [-1.0, 1.0]:
			var pl: MeshInstance3D = Models.add_sphere(hips, 0.17, mats[1], Vector3(0.46 * s7, 0.6, 0))
			pl.scale = Vector3(1.15, 0.7, 1.05)
	if int(sp.get("wings", 0)) > 0:
		for s8 in [-1.0, 1.0]:
			var wg: MeshInstance3D = Models.add_box(hips, Vector3(0.9, 0.06, 0.55), mats[3], Vector3(0.62 * s8, 0.5, -0.34))
			wg.rotation_degrees = Vector3(18, 26 * s8, -22 * s8)
			var wg2: MeshInstance3D = Models.add_box(hips, Vector3(0.5, 0.05, 0.4), mats[3], Vector3(1.05 * s8, 0.16, -0.62))
			wg2.rotation_degrees = Vector3(30, 26 * s8, -32 * s8)
	Models.add_box(hips, Vector3(0.3, 0.06, 0.05), m_trim, Vector3(0, 0.52, 0.18))
	Models.add_box(hips, Vector3(0.12, 0.34, 0.04), m_aura, Vector3(0, 0.34, 0.185))
	var wk: String = str(sp["weapon"])
	if wk == "none":
		(d["weapon"] as Node3D).visible = false
	elif wk == "shield":
		Models.build_weapon_visual(d["weapon"], "worn", mats[4], m_aura, mats[2], m_trim)
		Models.add_box(d["arm_l"], Vector3(0.42, 0.62, 0.1), mats[1], Vector3(0, -0.5, 0.12))
		Models.add_box(d["arm_l"], Vector3(0.3, 0.05, 0.03), m_trim, Vector3(0, -0.5, 0.18))
	elif wk == "staff":
		Models.add_box(d["arm_r"], Vector3(0.05, 1.5, 0.05), m_trim, Vector3(0, -0.6, 0.1))
		Models.add_sphere(d["arm_r"], 0.11, m_aura, Vector3(0, -1.36, 0.1))
	elif wk == "spear":
		Models.add_box(d["arm_r"], Vector3(0.045, 1.9, 0.045), m_trim, Vector3(0, -0.7, 0.1))
		Models.add_cone(d["arm_r"], 0.07, 0.34, m_aura, Vector3(0, -1.68, 0.1))
	elif wk == "axe":
		Models.add_box(d["arm_r"], Vector3(0.06, 1.0, 0.06), m_trim, Vector3(0, -0.5, 0.05))
		Models.add_box(d["arm_r"], Vector3(0.42, 0.34, 0.06), mats[1], Vector3(0.2, -0.92, 0.05))
		Models.add_box(d["arm_r"], Vector3(0.36, 0.04, 0.07), m_aura, Vector3(0.2, -0.92, 0.06))
	elif wk == "dual":
		Models.build_weapon_visual(d["weapon"], "worn", mats[4], m_aura, mats[2], m_trim)
		Models.add_box(d["arm_l"], Vector3(0.06, 0.06, 0.6), mats[4], Vector3(0, -0.5, 0.4))
		Models.add_box(d["arm_l"], Vector3(0.02, 0.03, 0.5), m_aura, Vector3(0, -0.5, 0.42))
	elif wk == "bow":
		var bw: MeshInstance3D = Models.add_torus(d["arm_l"], 0.3, 0.34, m_trim, Vector3(0, -0.5, 0.16))
		bw.rotation_degrees = Vector3(90, 0, 0)
		Models.add_box(d["arm_l"], Vector3(0.02, 0.6, 0.02), m_aura, Vector3(0, -0.5, 0.16))
	else:
		Models.build_weapon_visual(d["weapon"], wk, mats[4], m_aura, mats[2], m_trim)
	root.scale = Vector3(float(sp["scale"]), float(sp["scale"]), float(sp["scale"]))
	d["height"] = 1.85 * float(sp["scale"])
	d["aura"] = m_aura
	d["spec"] = sp
	return d

# 3.6: the manhwa's beasts and monsters, built from primitives, each one its own shape.
static func build_beast(kind: String, tint: Color = Color(0.7, 0.75, 0.8)) -> Dictionary:
	var k: String = kind.to_upper()
	var root: Node3D = Node3D.new()
	var m_body: StandardMaterial3D = Models.mat(tint, Color(0, 0, 0), 0.0, 0.85)
	var m_dark: StandardMaterial3D = Models.mat(tint.darkened(0.55), Color(0, 0, 0), 0.0, 0.8)
	var m_glow: StandardMaterial3D = Models.mat(Color(1.0, 0.35, 0.25), Color(1.0, 0.3, 0.2), 2.2, 0.3, 0.0, 1.0, true)
	var hip: Node3D = Node3D.new()
	hip.position = Vector3(0, 1.0, 0)
	root.add_child(hip)
	var arm: Node3D = Node3D.new()
	hip.add_child(arm)
	var h: float = 2.0
	if k == "SPIDER" or k == "GIANT ARACHNID BURYURA":
		Models.add_sphere(hip, 0.85, m_body, Vector3(0, 0.9, -0.5))
		Models.add_sphere(hip, 0.5, m_dark, Vector3(0, 0.8, 0.45))
		for i in range(8):
			var side: float = 1.0 if i < 4 else -1.0
			var li: int = i % 4
			var lg: MeshInstance3D = Models.add_box(hip, Vector3(0.12, 1.5, 0.12), m_dark, Vector3(side * (0.55 + li * 0.12), 0.55, 0.4 - float(li) * 0.32))
			lg.rotation_degrees = Vector3(0, 0, side * (28 + li * 12))
		for e in range(4):
			Models.add_sphere(hip, 0.07, m_glow, Vector3((float(e) - 1.5) * 0.14, 0.98, 0.9))
		h = 3.2
	elif k == "BEAR" or k == "ICE BEAR ALPHA":
		Models.add_box(hip, Vector3(1.0, 0.85, 1.7), m_body, Vector3(0, 0.75, -0.1))
		Models.add_box(hip, Vector3(0.62, 0.55, 0.7), m_body, Vector3(0, 0.95, 0.98))
		Models.add_box(hip, Vector3(0.3, 0.18, 0.3), m_dark, Vector3(0, 0.82, 1.35))
		for s in [-1.0, 1.0]:
			Models.add_box(hip, Vector3(0.24, 0.7, 0.28), m_dark, Vector3(0.34 * s, 0.36, 0.62))
			Models.add_box(hip, Vector3(0.24, 0.7, 0.28), m_dark, Vector3(0.34 * s, 0.36, -0.72))
			Models.add_sphere(hip, 0.06, m_glow, Vector3(0.2 * s, 1.12, 1.33))
		Models.add_box(arm, Vector3(0.3, 0.8, 0.3), m_dark, Vector3(0.45, 0.9, 1.0))
		h = 2.6
	elif k == "HOUND" or k == "CERBERUS":
		Models.add_box(hip, Vector3(0.9, 0.8, 1.8), m_body, Vector3(0, 0.8, -0.1))
		for hd in range(3):
			var hx: float = (float(hd) - 1.0) * 0.42
			Models.add_box(hip, Vector3(0.34, 0.36, 0.5), m_dark, Vector3(hx, 1.15, 0.95 + absf(hx) * -0.2))
			Models.add_sphere(hip, 0.05, m_glow, Vector3(hx - 0.09, 1.22, 1.18))
			Models.add_sphere(hip, 0.05, m_glow, Vector3(hx + 0.09, 1.22, 1.18))
			for e in [-1.0, 1.0]:
				var er: MeshInstance3D = Models.add_cone(hip, 0.05, 0.24, m_dark, Vector3(hx + 0.12 * e, 1.4, 0.92))
				er.rotation_degrees = Vector3(-10, 0, 18 * e)
		for s2 in [-1.0, 1.0]:
			Models.add_box(hip, Vector3(0.22, 0.75, 0.26), m_dark, Vector3(0.32 * s2, 0.38, 0.55))
			Models.add_box(hip, Vector3(0.22, 0.75, 0.26), m_dark, Vector3(0.32 * s2, 0.38, -0.65))
		h = 3.0
	elif k == "ANT" or k == "ANT QUEEN":
		var sc: float = 1.0 if k == "ANT" else 1.7
		Models.add_sphere(hip, 1.0 * sc, m_body, Vector3(0, 0.9 * sc, -1.2 * sc))
		Models.add_sphere(hip, 0.62 * sc, m_dark, Vector3(0, 0.85 * sc, -0.1 * sc))
		Models.add_box(hip, Vector3(0.5 * sc, 0.45 * sc, 0.6 * sc), m_body, Vector3(0, 0.95 * sc, 0.55 * sc))
		for s3 in [-1.0, 1.0]:
			for li2 in range(3):
				var ag: MeshInstance3D = Models.add_box(hip, Vector3(0.1 * sc, 1.1 * sc, 0.1 * sc), m_dark, Vector3(s3 * 0.7 * sc, 0.5 * sc, (0.2 - float(li2) * 0.5) * sc))
				ag.rotation_degrees = Vector3(0, 0, s3 * (24 + li2 * 10))
			Models.add_sphere(hip, 0.07 * sc, m_glow, Vector3(0.2 * s3 * sc, 1.12 * sc, 0.86 * sc))
			var mn: MeshInstance3D = Models.add_cone(hip, 0.09 * sc, 0.45 * sc, m_dark, Vector3(0.18 * s3 * sc, 0.82 * sc, 0.95 * sc))
			mn.rotation_degrees = Vector3(64, 0, 18 * s3)
		for ti in range(2):
			var tn: MeshInstance3D = Models.add_cone(hip, 0.04 * sc, 0.5 * sc, m_dark, Vector3((float(ti) - 0.5) * 0.2 * sc, 1.3 * sc, 0.6 * sc))
			tn.rotation_degrees = Vector3(-36, 0, 0)
		Models.add_box(arm, Vector3(0.16 * sc, 0.9 * sc, 0.16 * sc), m_dark, Vector3(0.7 * sc, 0.9 * sc, 0.7 * sc))
		h = 3.4 * sc
	elif k == "NAGA" or k == "NAGA BOSS":
		Models.add_cyl(hip, 0.42, 0.22, 2.2, m_body, Vector3(0, 0.3, -0.2))
		var tw: MeshInstance3D = Models.add_cone(hip, 0.4, 1.6, m_body, Vector3(0, 0.4, -1.5))
		tw.rotation_degrees = Vector3(74, 0, 0)
		Models.add_box(hip, Vector3(0.7, 0.8, 0.5), m_dark, Vector3(0, 1.7, 0.0))
		Models.add_box(hip, Vector3(0.42, 0.42, 0.42), m_body, Vector3(0, 2.3, 0.0))
		for s4 in [-1.0, 1.0]:
			Models.add_sphere(hip, 0.06, m_glow, Vector3(0.12 * s4, 2.36, 0.2))
			Models.add_box(arm, Vector3(0.2, 1.0, 0.2), m_dark, Vector3(s4 * 0.62, 1.7, 0.1))
		Models.add_box(arm, Vector3(0.07, 2.6, 0.07), m_dark, Vector3(0, 1.5, 0.3))
		for ti2 in range(3):
			var tr: MeshInstance3D = Models.add_cone(arm, 0.1, 0.5, m_glow, Vector3((float(ti2) - 1.0) * 0.22, 2.85, 0.3))
			tr.rotation_degrees = Vector3(-70, 0, 0)
		h = 3.0
	elif k == "GIANT":
		Models.add_box(hip, Vector3(1.6, 1.9, 1.1), m_body, Vector3(0, 1.2, 0))
		Models.add_box(hip, Vector3(0.7, 0.7, 0.7), m_dark, Vector3(0, 2.5, 0))
		for s5 in [-1.0, 1.0]:
			Models.add_box(hip, Vector3(0.5, 1.7, 0.5), m_body, Vector3(s5 * 1.1, 1.1, 0))
			Models.add_box(hip, Vector3(0.55, 1.6, 0.55), m_dark, Vector3(s5 * 0.45, -0.1, 0))
			Models.add_sphere(hip, 0.09, m_glow, Vector3(s5 * 0.2, 2.55, 0.36))
		Models.add_box(arm, Vector3(0.35, 2.0, 0.35), m_dark, Vector3(1.6, 1.3, 0.2))
		h = 4.6
	elif k == "KAMISH":
		Models.add_box(hip, Vector3(1.3, 1.1, 2.6), m_body, Vector3(0, 1.0, -0.2))
		var nk: MeshInstance3D = Models.add_box(hip, Vector3(0.55, 0.55, 1.7), m_body, Vector3(0, 1.5, 1.7))
		nk.rotation_degrees = Vector3(28, 0, 0)
		Models.add_box(hip, Vector3(0.65, 0.55, 0.9), m_dark, Vector3(0, 2.2, 2.5))
		for s6 in [-1.0, 1.0]:
			Models.add_sphere(hip, 0.08, m_glow, Vector3(0.2 * s6, 2.3, 2.86))
			var wg: MeshInstance3D = Models.add_box(hip, Vector3(3.6, 0.1, 2.0), m_dark, Vector3(1.9 * s6, 2.4, -0.2))
			wg.rotation_degrees = Vector3(0, 18 * s6, 22 * s6)
			Models.add_box(hip, Vector3(0.5, 0.9, 0.5), m_dark, Vector3(0.6 * s6, 0.2, 0.5))
		var tl: MeshInstance3D = Models.add_cone(hip, 0.45, 3.0, m_body, Vector3(0, 0.9, -2.4))
		tl.rotation_degrees = Vector3(104, 0, 0)
		Models.add_box(arm, Vector3(0.4, 0.4, 1.4), m_dark, Vector3(0, 1.2, 2.4))
		h = 4.2
	else:
		Models.add_box(hip, Vector3(0.9, 1.2, 0.9), m_body, Vector3(0, 0.9, 0))
		Models.add_sphere(hip, 0.3, m_dark, Vector3(0, 1.8, 0))
		h = 2.4
	root.set_meta("beast", k)
	return {"root": root, "hips": hip, "arm_r": arm, "mats": [m_body, m_dark, m_glow], "height": h}
