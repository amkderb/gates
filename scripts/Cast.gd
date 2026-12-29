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
	if k == "IGRIS" or k == "IGIRS":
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

# 3.7: silhouette profiles. Real proportions and an outfit per character, so two
# people in the same frame never read as the same model recoloured.
static func _prof(who: String, sp: Dictionary) -> Dictionary:
	var k: String = who.to_upper()
	var p: Dictionary = {}
	if k == "JINWOO":
		p = {"h": 1.03, "w": 0.88, "outfit": "armor_dark", "prop": "", "head": 1.0}
	elif k == "JINAH":
		p = {"h": 0.86, "w": 0.82, "outfit": "uniform_school", "prop": "bag", "head": 1.06}
	elif k == "KYUNG-HYE":
		p = {"h": 0.89, "w": 0.86, "outfit": "gown", "prop": "", "head": 1.0}
	elif k == "IL-HWAN":
		p = {"h": 1.02, "w": 1.0, "outfit": "casual", "prop": "", "head": 1.0}
	elif k == "WOO JINCHUL":
		p = {"h": 1.12, "w": 1.02, "outfit": "suit_black", "prop": "glasses", "head": 0.96}
	elif k == "LEE JOOHEE":
		p = {"h": 0.95, "w": 0.86, "outfit": "healer", "prop": "", "head": 1.0}
	elif k == "SONG CHI-YUL":
		p = {"h": 1.0, "w": 0.98, "outfit": "leather", "prop": "beard", "head": 1.02}
	elif k == "KIM SANGSHIK":
		p = {"h": 1.06, "w": 1.18, "outfit": "leather", "prop": "beard", "head": 1.02}
	elif k == "PARK BEOM-SHIK":
		p = {"h": 0.9, "w": 0.84, "outfit": "hood", "prop": "", "head": 0.98}
	elif k == "JOO JAE-HWAN":
		p = {"h": 1.1, "w": 1.3, "outfit": "brute", "prop": "", "head": 0.94}
	elif k == "KANG JEONGHO":
		p = {"h": 1.02, "w": 1.0, "outfit": "armor_tint", "prop": "", "head": 1.0}
	elif k == "YOO JINHO":
		p = {"h": 0.98, "w": 0.96, "outfit": "armor_light", "prop": "", "head": 1.02}
	elif k == "JINHO":
		p = {"h": 0.98, "w": 0.96, "outfit": "armor_light", "prop": "", "head": 1.02}
	elif k == "HWANG DONGSUK" or k == "HWANG DONGSU":
		p = {"h": 1.04, "w": 1.16, "outfit": "armor_dark", "prop": "beard", "head": 0.98}
	elif k == "CHO KYUHWAN":
		p = {"h": 1.0, "w": 1.04, "outfit": "assassin", "prop": "", "head": 1.0}
	elif k == "KANG TAESHIK":
		p = {"h": 1.03, "w": 0.92, "outfit": "assassin", "prop": "", "head": 1.0}
	elif k == "GO GUNHEE":
		p = {"h": 1.1, "w": 1.12, "outfit": "armor_light", "prop": "", "head": 0.98}
	elif k == "CHOI JONG-IN":
		p = {"h": 1.08, "w": 1.14, "outfit": "suit_black", "prop": "", "head": 1.0}
	elif k == "CHA HAE-IN":
		p = {"h": 0.97, "w": 0.84, "outfit": "armor_light", "prop": "", "head": 1.0}
	elif k == "BAEK YOONHO":
		p = {"h": 1.1, "w": 1.0, "outfit": "royal", "prop": "", "head": 0.98}
	elif k == "MIN BYUNG-GYU" or k == "MIN BYUNG-GU":
		p = {"h": 1.0, "w": 1.02, "outfit": "healer", "prop": "beard", "head": 1.0}
	elif k == "HWANG DONGSOO":
		p = {"h": 1.18, "w": 1.22, "outfit": "brute", "prop": "", "head": 0.96}
	elif k == "GOO JUNTAE":
		p = {"h": 1.02, "w": 1.1, "outfit": "armor_tint", "prop": "", "head": 1.0}
	elif k == "LEE CHUL-JIN":
		p = {"h": 1.0, "w": 0.94, "outfit": "robe", "prop": "", "head": 1.0}
	elif k == "KIM CHUL":
		p = {"h": 1.09, "w": 1.14, "outfit": "brute", "prop": "beard", "head": 1.0}
	elif k == "AHN SANGMIN":
		p = {"h": 0.97, "w": 0.9, "outfit": "casual", "prop": "", "head": 1.0}
	elif k == "HAN SONG-YI":
		p = {"h": 0.93, "w": 0.84, "outfit": "leather", "prop": "", "head": 1.0}
	elif k == "PARK HEEJIN":
		p = {"h": 0.97, "w": 0.86, "outfit": "coat", "prop": "", "head": 1.0}
	elif k == "YOON KIJOONG":
		p = {"h": 0.98, "w": 0.92, "outfit": "leather", "prop": "", "head": 1.0}
	elif k == "GO MYUNG-HWAN":
		p = {"h": 1.0, "w": 0.96, "outfit": "leather", "prop": "", "head": 1.0}
	elif k == "ESIL RADIRU":
		p = {"h": 0.88, "w": 0.82, "outfit": "robe", "prop": "", "head": 1.08}
	elif k == "BARUKA":
		p = {"h": 1.12, "w": 1.02, "outfit": "assassin", "prop": "", "head": 1.0}
	elif k == "IGRIS" or k == "IGIRS":
		p = {"h": 1.14, "w": 1.1, "outfit": "brute", "prop": "", "head": 1.0}
	elif k == "KARGALGAN":
		p = {"h": 1.22, "w": 1.26, "outfit": "brute", "prop": "", "head": 1.0}
	elif k == "VULCAN":
		p = {"h": 1.2, "w": 1.24, "outfit": "brute", "prop": "", "head": 1.0}
	elif k == "METUS":
		p = {"h": 1.1, "w": 0.94, "outfit": "hood", "prop": "", "head": 1.0}
	elif k == "BARAN":
		p = {"h": 1.2, "w": 1.08, "outfit": "royal", "prop": "", "head": 1.0}
	elif k == "BERU":
		p = {"h": 1.3, "w": 0.96, "outfit": "assassin", "prop": "", "head": 1.0}
	elif k == "GOTO RYUJI":
		p = {"h": 1.08, "w": 1.06, "outfit": "suit_black", "prop": "", "head": 0.98}
	elif k == "THOMAS ANDRE":
		p = {"h": 1.34, "w": 1.32, "outfit": "brute", "prop": "", "head": 0.96}
	elif k == "LIU ZHIGANG":
		p = {"h": 1.12, "w": 1.06, "outfit": "suit_black", "prop": "", "head": 0.98}
	elif k == "CHRISTOPHER REED":
		p = {"h": 1.06, "w": 1.06, "outfit": "armor_light", "prop": "", "head": 1.0}
	elif k == "NORMA SELNER":
		p = {"h": 0.94, "w": 0.84, "outfit": "coat", "prop": "", "head": 1.0}
	elif k == "ADAM WHITE":
		p = {"h": 1.04, "w": 0.98, "outfit": "coat", "prop": "glasses", "head": 1.0}
	elif k == "LENNART NIERMANN":
		p = {"h": 1.16, "w": 1.12, "outfit": "royal", "prop": "beard", "head": 0.96}
	elif k == "SILLAD" or k == "LEGIA":
		p = {"h": 1.28, "w": 0.94, "outfit": "royal", "prop": "", "head": 0.98}
	elif k == "RAKAN" or k == "QUEREHSHA" or k == "TARNAK" or k == "YOGUMUNT":
		p = {"h": 1.28, "w": 1.16, "outfit": "brute", "prop": "", "head": 0.98}
	elif k == "ANTARES":
		p = {"h": 1.44, "w": 1.18, "outfit": "royal", "prop": "", "head": 0.96}
	elif k == "ASHBORN":
		p = {"h": 1.3, "w": 0.98, "outfit": "royal", "prop": "", "head": 0.98}
	elif k == "BELLION":
		p = {"h": 1.2, "w": 1.1, "outfit": "brute", "prop": "", "head": 0.98}
	elif k == "KANDIARU":
		p = {"h": 1.06, "w": 0.9, "outfit": "robe", "prop": "beard", "head": 1.0}
	elif k == "LEE BORA":
		p = {"h": 0.94, "w": 0.84, "outfit": "uniform_school", "prop": "bag", "head": 1.04}
	elif k == "LIM TAE-GYU":
		p = {"h": 1.0, "w": 0.96, "outfit": "casual", "prop": "", "head": 1.0}
	elif k == "SON KIHOON":
		p = {"h": 1.02, "w": 1.02, "outfit": "leather", "prop": "", "head": 1.0}
	elif k == "YOO MYUNGHAN":
		p = {"h": 1.0, "w": 1.08, "outfit": "armor_dark", "prop": "", "head": 1.0}
	elif k == "YOO SOOHYUN":
		p = {"h": 0.96, "w": 0.9, "outfit": "casual", "prop": "", "head": 1.02}
	if p.is_empty():
		# stable per-name variation: no two background cast members share a silhouette
		var hsh: int = abs(hash(k))
		var oh: float = 0.92 + float(hsh % 5) * 0.04
		var ow: float = 0.84 + float((hsh / 7) % 5) * 0.07
		var st: String = str(sp["style"])
		var of: String = "armor_tint"
		if st == "hood":
			of = "hood"
		elif st == "crown" or st == "helm":
			of = "royal"
		elif st == "long" or st == "ponytail":
			of = "robe"
		elif st == "mask":
			of = "assassin"
		elif st == "tusk" or st == "antler":
			of = "brute"
		elif st == "bun":
			of = "coat"
		p = {"h": oh, "w": ow, "outfit": of, "prop": "", "head": 1.0 + float((hsh / 13) % 3) * 0.03}
	return p

static func build_character(who: String, variant: String = "") -> Dictionary:
	var sp: Dictionary = spec(who)
	var pr: Dictionary = _prof(who, sp)
	var outfit: String = variant if variant != "" else str(pr["outfit"])
	var d: Dictionary = Models._humanoid(sp["skin"], sp["armor"], sp["glow"], sp["cape"], 1.9, true)
	var root: Node3D = d["root"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var arm_l: Node3D = d["arm_l"]
	var arm_r: Node3D = d["arm_r"]
	var leg_l: Node3D = d["leg_l"]
	var leg_r: Node3D = d["leg_r"]
	var mats: Array = d["mats"]
	var m_hair: StandardMaterial3D = Models.mat(sp["hair"], Color(0, 0, 0), 0.0, 0.9)
	var m_trim: StandardMaterial3D = Models.mat(sp["trim"], sp["trim"], 0.6, 0.4, 0.5)
	var m_aura: StandardMaterial3D = Models.mat(sp["aura"], sp["aura"], 2.2, 0.3, 0.0, 1.0, true)
	var m_white: StandardMaterial3D = Models.mat(Color(0.9, 0.92, 0.95), Color(0, 0, 0), 0.0, 0.62)
	var m_cloth: StandardMaterial3D = Models.mat(sp["armor"], Color(0, 0, 0), 0.0, 0.94)
	var m_navy: StandardMaterial3D = Models.mat(Color(0.09, 0.13, 0.28), Color(0, 0, 0), 0.0, 0.86)
	var m_red: StandardMaterial3D = Models.mat(Color(0.72, 0.12, 0.14), Color(0, 0, 0), 0.0, 0.7)
	var m_gown: StandardMaterial3D = Models.mat(Color(0.78, 0.87, 0.94), Color(0, 0, 0), 0.0, 0.9)
	mats.append(m_hair)
	mats.append(m_trim)
	mats.append(m_aura)
	mats.append(m_white)
	# 7.11: authored texture sets per character kind so story figures read rich and distinct
	var wset: String = who.to_upper()
	if wset == "IGRIS" or wset == "IGIRS" or wset == "BARAN" or wset == "ANTARES" or wset == "BELLION":
		Models._register_mat(mats[1], "crimson_plate")
		Models._register_mat(mats[3], "shadow_silk")
	elif outfit == "robe" or outfit == "healer":
		Models._register_mat(mats[1], "arcane_cloth" if outfit == "robe" else "cloth")
		Models._register_mat(mats[3], "cloth_v2")
	elif outfit == "assassin" or outfit == "hood":
		Models._register_mat(mats[1], "leather_v2")
		Models._register_mat(mats[3], "shadow_silk")
	elif outfit == "leather" or outfit == "casual":
		Models._register_mat(mats[1], "leather")
		Models._register_mat(mats[3], "cloth_v2")
	elif outfit == "suit" or outfit == "suit_black":
		Models._register_mat(mats[1], "cloth_v2")
		Models._register_mat(mats[3], "cloth")
	elif outfit == "royal" or outfit == "brute":
		Models._register_mat(mats[1], "boss_armor")
		Models._register_mat(mats[3], "crimson_plate")
	elif outfit == "armor_light":
		Models._register_mat(mats[1], "metal_armor")
		Models._register_mat(mats[3], "cloth_v2")
	else:
		Models._register_mat(mats[1], "metal_armor_v2")
		Models._register_mat(mats[3], "cloth")
	if outfit == "armor_dark":
		Models._register_mat(mats[1], "boss_armor_v2")

	# ---- outfits: each one changes the outline, not only the colour ----
	if outfit == "gown":
		Models.add_box(hips, Vector3(0.56, 0.62, 0.34), m_gown, Vector3(0, 0.32, 0))
		Models.add_box(hips, Vector3(0.62, 0.36, 0.38), m_gown, Vector3(0, -0.12, 0))
		Models.add_box(hips, Vector3(0.5, 0.08, 0.02), m_white, Vector3(0, 0.56, 0.18))
		# bandaged forearm and temple
		Models.add_box(arm_l, Vector3(0.17, 0.3, 0.17), m_white, Vector3(0, -0.26, 0))
		Models.add_box(head, Vector3(0.34, 0.06, 0.34), m_white, Vector3(0, 0.2, 0.01))
	elif outfit == "uniform_school":
		# navy blazer, white shirt collar, red ribbon, pleated skirt, knee socks
		Models.add_box(hips, Vector3(0.64, 0.56, 0.36), m_navy, Vector3(0, 0.31, 0))
		Models.add_box(hips, Vector3(0.18, 0.34, 0.02), m_white, Vector3(0, 0.42, 0.185))
		Models.add_box(hips, Vector3(0.2, 0.06, 0.03), m_red, Vector3(0, 0.5, 0.19))
		Models.add_box(hips, Vector3(0.08, 0.16, 0.03), m_red, Vector3(0, 0.42, 0.195))
		Models.add_box(hips, Vector3(0.66, 0.06, 0.38), m_white, Vector3(0, 0.06, 0))
		var skirt: MeshInstance3D = Models.add_cyl(hips, 0.34, 0.5, 0.44, m_navy, Vector3(0, -0.16, 0))
		skirt.scale = Vector3(1.0, 1.0, 0.72)
		for lg in [leg_l, leg_r]:
			var lgn: Node3D = lg
			Models.add_box(lgn, Vector3(0.215, 0.2, 0.235), m_white, Vector3(0, -0.7, 0))
			Models.add_box(lgn, Vector3(0.24, 0.1, 0.32), m_cloth, Vector3(0, -0.85, 0.04))
	elif outfit == "suit" or outfit == "suit_black":
		# sharp suit: jacket, white shirt V, tie, long trousers, dress shoes, no pauldrons
		var suit_m: StandardMaterial3D = m_cloth
		if outfit == "suit_black":
			suit_m = Models.mat(Color(0.04, 0.045, 0.06), Color(0, 0, 0), 0.0, 0.55, 0.2)
		Models.add_box(hips, Vector3(0.66, 0.6, 0.37), suit_m, Vector3(0, 0.3, 0))
		Models.add_box(hips, Vector3(0.17, 0.42, 0.03), m_white, Vector3(0, 0.42, 0.19))
		Models.add_box(hips, Vector3(0.06, 0.34, 0.035), m_trim if outfit == "suit" else m_red, Vector3(0, 0.36, 0.2))
		for sx in [-1.0, 1.0]:
			var lap: MeshInstance3D = Models.add_box(hips, Vector3(0.08, 0.36, 0.03), suit_m, Vector3(0.12 * sx, 0.44, 0.195))
			lap.rotation_degrees = Vector3(0, 0, 14 * sx)
		for lg2 in [leg_l, leg_r]:
			var lgn2: Node3D = lg2
			Models.add_box(lgn2, Vector3(0.215, 0.64, 0.235), suit_m, Vector3(0, -0.36, 0))
			Models.add_box(lgn2, Vector3(0.25, 0.1, 0.34), Models.mat(Color(0.03, 0.03, 0.04), Color(0, 0, 0), 0.0, 0.4), Vector3(0, -0.85, 0.05))
	elif outfit == "coat":
		# long open coat with tails and a raised collar
		Models.add_box(hips, Vector3(0.66, 0.62, 0.36), m_cape_mat(sp), Vector3(0, 0.3, 0))
		for sx2 in [-1.0, 1.0]:
			Models.add_box(hips, Vector3(0.22, 0.7, 0.1), m_cape_mat(sp), Vector3(0.2 * sx2, -0.2, 0.09))
		Models.add_box(hips, Vector3(0.46, 0.14, 0.1), m_trim, Vector3(0, 0.58, 0.14))
		Models.add_box(hips, Vector3(0.18, 0.4, 0.03), m_white, Vector3(0, 0.42, 0.185))
	elif outfit == "healer":
		# white healer robe with long hem, soft sash and a luminous cross
		Models.add_box(hips, Vector3(0.6, 0.6, 0.36), m_white, Vector3(0, 0.3, 0))
		var hem: MeshInstance3D = Models.add_cyl(hips, 0.32, 0.52, 0.74, m_white, Vector3(0, -0.3, 0))
		hem.scale = Vector3(1.0, 1.0, 0.78)
		Models.add_box(hips, Vector3(0.62, 0.08, 0.38), m_trim, Vector3(0, 0.1, 0))
		Models.add_box(hips, Vector3(0.06, 0.26, 0.03), m_aura, Vector3(0, 0.42, 0.19))
		Models.add_box(hips, Vector3(0.2, 0.06, 0.03), m_aura, Vector3(0, 0.46, 0.19))
		Models.add_box(hips, Vector3(0.56, 0.36, 0.42), m_white, Vector3(0, 0.6, -0.04))
	elif outfit == "robe":
		# long sorcerer robe: hem to the floor, wide sleeves, trim band
		Models.add_box(hips, Vector3(0.64, 0.6, 0.36), m_cloth, Vector3(0, 0.3, 0))
		var hem2: MeshInstance3D = Models.add_cyl(hips, 0.34, 0.62, 0.9, m_cloth, Vector3(0, -0.4, 0))
		hem2.scale = Vector3(1.0, 1.0, 0.8)
		Models.add_box(hips, Vector3(0.66, 0.08, 0.44), m_trim, Vector3(0, 0.1, 0))
		Models.add_box(hips, Vector3(0.72, 0.06, 0.5), m_trim, Vector3(0, -0.82, 0))
		for ar in [arm_l, arm_r]:
			var arn: Node3D = ar
			Models.add_box(arn, Vector3(0.28, 0.46, 0.28), m_cloth, Vector3(0, -0.26, 0))
	elif outfit == "hood":
		# heavy hooded cloak, no shoulder pads
		Models.add_box(hips, Vector3(0.7, 0.9, 0.12), m_cape_mat(sp), Vector3(0, 0.12, -0.24))
		Models.add_box(hips, Vector3(0.6, 0.5, 0.36), m_cape_mat(sp), Vector3(0, 0.32, 0))
		Models.add_box(hips, Vector3(0.24, 0.5, 0.1), m_cape_mat(sp), Vector3(-0.2, 0.18, 0.16))
		Models.add_box(hips, Vector3(0.24, 0.5, 0.1), m_cape_mat(sp), Vector3(0.2, 0.18, 0.16))
	elif outfit == "leather":
		# hunter leathers: tunic, one shoulder guard, cross strap, belt pouch
		Models.add_box(hips, Vector3(0.62, 0.62, 0.36), m_cloth, Vector3(0, 0.3, 0))
		var strap: MeshInstance3D = Models.add_box(hips, Vector3(0.08, 0.76, 0.03), m_trim, Vector3(0, 0.34, 0.19))
		strap.rotation_degrees = Vector3(0, 0, 34)
		var pad: MeshInstance3D = Models.add_sphere(arm_r, 0.2, mats[1], Vector3(0, 0.02, 0))
		pad.scale = Vector3(1.2, 0.7, 1.15)
		Models.add_box(hips, Vector3(0.16, 0.24, 0.12), m_trim, Vector3(0.3, 0.1, 0.12))
	elif outfit == "assassin":
		# fitted dark leathers, scarf around the neck, wrapped forearms, no pads
		Models.add_box(hips, Vector3(0.56, 0.58, 0.32), m_cloth, Vector3(0, 0.3, 0))
		Models.add_box(hips, Vector3(0.5, 0.14, 0.4), m_trim, Vector3(0, 0.58, 0.02))
		Models.add_box(hips, Vector3(0.16, 0.5, 0.08), m_cape_mat(sp), Vector3(0.14, 0.34, -0.24))
		Models.add_box(hips, Vector3(0.16, 0.4, 0.08), m_cape_mat(sp), Vector3(-0.14, 0.38, -0.24))
		for ar2 in [arm_l, arm_r]:
			var arn2: Node3D = ar2
			Models.add_box(arn2, Vector3(0.17, 0.34, 0.17), m_cloth, Vector3(0, -0.28, 0))
		for lg3 in [leg_l, leg_r]:
			var lgn3: Node3D = lg3
			Models.add_box(lgn3, Vector3(0.21, 0.3, 0.23), m_cloth, Vector3(0, -0.6, 0))
	elif outfit == "brute":
		# huge pauldrons, thick gauntlets, heavy chest plate
		for s9 in [-1.0, 1.0]:
			var bp: MeshInstance3D = Models.add_sphere(hips, 0.27, mats[1], Vector3(0.46 * s9, 0.62, 0))
			bp.scale = Vector3(1.25, 0.85, 1.2)
		Models.add_box(hips, Vector3(0.7, 0.42, 0.42), mats[1], Vector3(0, 0.4, 0))
		Models.add_box(hips, Vector3(0.16, 0.42, 0.16), m_cloth, Vector3(0.0, 0.36, 0.0))
		for ar3 in [arm_l, arm_r]:
			var arn3: Node3D = ar3
			Models.add_box(arn3, Vector3(0.23, 0.34, 0.23), mats[1], Vector3(0, -0.34, 0))
		Models.add_box(hips, Vector3(0.72, 0.1, 0.4), m_trim, Vector3(0, 0.03, 0))
	elif outfit == "royal":
		# monarch's coat: floor-length cape, gold epaulettes, sash, high collar
		var cape_m: StandardMaterial3D = m_cape_mat(sp)
		Models.add_box(hips, Vector3(0.84, 1.2, 0.1), cape_m, Vector3(0, -0.1, -0.26))
		Models.add_box(hips, Vector3(0.64, 0.62, 0.38), m_cloth, Vector3(0, 0.3, 0))
		for s10 in [-1.0, 1.0]:
			Models.add_box(hips, Vector3(0.3, 0.1, 0.34), m_trim, Vector3(0.46 * s10, 0.64, 0))
			var fr: MeshInstance3D = Models.add_box(hips, Vector3(0.22, 0.8, 0.1), m_cloth, Vector3(0.2 * s10, -0.2, 0.1))
			fr.rotation_degrees = Vector3(0, 0, 0)
		var sash: MeshInstance3D = Models.add_box(hips, Vector3(0.1, 0.84, 0.04), m_trim, Vector3(0, 0.34, 0.2))
		sash.rotation_degrees = Vector3(0, 0, 32)
		Models.add_box(hips, Vector3(0.56, 0.16, 0.36), m_trim, Vector3(0, 0.6, 0))
	elif outfit == "armor_light":
		Models.add_box(hips, Vector3(0.68, 0.4, 0.4), m_white, Vector3(0, 0.42, 0))
		for s11 in [-1.0, 1.0]:
			var lp: MeshInstance3D = Models.add_sphere(hips, 0.2, m_white, Vector3(0.46 * s11, 0.62, 0))
			lp.scale = Vector3(1.15, 0.75, 1.1)
		Models.add_box(hips, Vector3(0.64, 0.1, 0.38), m_trim, Vector3(0, 0.08, 0))
		Models.add_box(hips, Vector3(0.14, 0.3, 0.04), m_aura, Vector3(0, 0.38, 0.21))
	elif outfit == "armor_dark":
		Models.add_box(hips, Vector3(0.68, 0.42, 0.4), mats[1], Vector3(0, 0.42, 0))
		for s12 in [-1.0, 1.0]:
			var dp2: MeshInstance3D = Models.add_sphere(hips, 0.2, mats[1], Vector3(0.46 * s12, 0.62, 0))
			dp2.scale = Vector3(1.18, 0.78, 1.12)
			Models.add_box(hips, Vector3(0.16, 0.42, 0.36), m_cloth, Vector3(0.3 * s12, -0.04, 0))
		Models.add_box(hips, Vector3(0.66, 0.1, 0.38), m_trim, Vector3(0, 0.08, 0))
	elif outfit == "casual":
		Models.add_box(hips, Vector3(0.62, 0.6, 0.36), m_cloth, Vector3(0, 0.3, 0))
		Models.add_box(hips, Vector3(0.3, 0.16, 0.04), m_cloth, Vector3(0, 0.16, 0.19))
		Models.add_box(hips, Vector3(0.4, 0.12, 0.34), m_cloth, Vector3(0, 0.6, -0.04))
	# default: pauldrons on the armored outfits only (suits, robes and gowns stay slim)

	if outfit == "suit" or outfit == "suit_black" or outfit == "gown" or outfit == "uniform_school" or outfit == "robe" or outfit == "healer" or outfit == "coat" or outfit == "hood" or outfit == "assassin" or outfit == "casual" or outfit == "leather":
		pass
	elif outfit == "brute" or outfit == "royal" or outfit == "armor_light" or outfit == "armor_dark":
		pass
	else:
		for s13 in [-1.0, 1.0]:
			var pl: MeshInstance3D = Models.add_sphere(hips, 0.17, mats[1], Vector3(0.46 * s13, 0.6, 0))
			pl.scale = Vector3(1.15, 0.7, 1.05)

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
	if style != "hood" and style != "long" and outfit != "hood":
		pass

	# ---- props: a carried object per character ----
	var prop: String = str(pr["prop"])
	if prop == "bag":
		var bstrap: MeshInstance3D = Models.add_box(hips, Vector3(0.07, 0.78, 0.03), m_trim, Vector3(0, 0.34, 0.19))
		bstrap.rotation_degrees = Vector3(0, 0, -32)
		Models.add_box(hips, Vector3(0.12, 0.3, 0.32), m_cloth, Vector3(-0.36, 0.02, 0.02))
		Models.add_box(hips, Vector3(0.13, 0.05, 0.1), m_trim, Vector3(-0.36, 0.14, 0.02))
	elif prop == "glasses":
		Models.add_box(head, Vector3(0.3, 0.07, 0.06), Models.mat(Color(0.03, 0.04, 0.06), Color(0, 0, 0), 0.0, 0.25, 0.5), Vector3(0, 0.09, 0.165))
		Models.add_box(head, Vector3(0.02, 0.03, 0.2), m_trim, Vector3(-0.155, 0.1, 0.06))
		Models.add_box(head, Vector3(0.02, 0.03, 0.2), m_trim, Vector3(0.155, 0.1, 0.06))
	elif prop == "beard":
		Models.add_box(head, Vector3(0.24, 0.14, 0.14), m_hair, Vector3(0, -0.06, 0.11))
		Models.add_box(head, Vector3(0.16, 0.08, 0.1), m_hair, Vector3(0, -0.15, 0.1))
	elif prop == "hat":
		Models.add_cyl(head, 0.2, 0.5, 0.06, m_cloth, Vector3(0, 0.26, 0))
		Models.add_cyl(head, 0.14, 0.17, 0.16, m_cloth, Vector3(0, 0.36, 0))
	elif prop == "headband":
		Models.add_box(head, Vector3(0.38, 0.06, 0.38), m_trim, Vector3(0, 0.16, 0))
	elif prop == "scarf":
		Models.add_box(head, Vector3(0.36, 0.14, 0.36), m_trim, Vector3(0, -0.04, 0.0))
		Models.add_box(hips, Vector3(0.12, 0.62, 0.06), m_trim, Vector3(0.14, 0.3, -0.22))
	elif prop == "clipboard":
		Models.add_box(arm_l, Vector3(0.2, 0.28, 0.04), m_trim, Vector3(0, -0.62, 0.14))
		Models.add_box(arm_l, Vector3(0.15, 0.2, 0.02), m_white, Vector3(0, -0.6, 0.16))

	if int(sp.get("wings", 0)) > 0:
		for s8 in [-1.0, 1.0]:
			var wg: MeshInstance3D = Models.add_box(hips, Vector3(0.9, 0.06, 0.55), mats[3], Vector3(0.62 * s8, 0.5, -0.34))
			wg.rotation_degrees = Vector3(18, 26 * s8, -22 * s8)
			var wg2: MeshInstance3D = Models.add_box(hips, Vector3(0.5, 0.05, 0.4), mats[3], Vector3(1.05 * s8, 0.16, -0.62))
			wg2.rotation_degrees = Vector3(30, 26 * s8, -32 * s8)
	Models.add_box(hips, Vector3(0.3, 0.06, 0.05), m_trim, Vector3(0, 0.52, 0.18))
	Models.add_box(hips, Vector3(0.12, 0.34, 0.04), m_aura, Vector3(0, 0.34, 0.185))
	var wk: String = str(sp["weapon"])
	if wk == "none" or outfit == "gown":
		(d["weapon"] as Node3D).visible = false
	elif wk == "shield":
		Models.build_weapon_visual(d["weapon"], "worn", mats[4], m_aura, mats[2], m_trim)
		Models.add_box(arm_l, Vector3(0.46, 0.7, 0.1), mats[1], Vector3(0, -0.5, 0.12))
		Models.add_box(arm_l, Vector3(0.32, 0.05, 0.03), m_trim, Vector3(0, -0.5, 0.18))
	elif wk == "staff":
		Models.add_box(arm_r, Vector3(0.05, 1.7, 0.05), m_trim, Vector3(0, -0.6, 0.1))
		Models.add_sphere(arm_r, 0.13, m_aura, Vector3(0, -1.48, 0.1))
	elif wk == "spear":
		Models.add_box(arm_r, Vector3(0.045, 2.0, 0.045), m_trim, Vector3(0, -0.7, 0.1))
		Models.add_cone(arm_r, 0.08, 0.38, m_aura, Vector3(0, -1.74, 0.1))
	elif wk == "axe":
		Models.add_box(arm_r, Vector3(0.06, 1.1, 0.06), m_trim, Vector3(0, -0.5, 0.05))
		Models.add_box(arm_r, Vector3(0.46, 0.38, 0.06), mats[1], Vector3(0.22, -1.0, 0.05))
		Models.add_box(arm_r, Vector3(0.4, 0.04, 0.07), m_aura, Vector3(0.22, -1.0, 0.06))
	elif wk == "dual":
		Models.build_weapon_visual(d["weapon"], "worn", mats[4], m_aura, mats[2], m_trim)
		Models.add_box(arm_l, Vector3(0.06, 0.06, 0.62), mats[4], Vector3(0, -0.5, 0.4))
		Models.add_box(arm_l, Vector3(0.02, 0.03, 0.5), m_aura, Vector3(0, -0.5, 0.42))
	elif wk == "bow":
		var bw: MeshInstance3D = Models.add_torus(arm_l, 0.32, 0.36, m_trim, Vector3(0, -0.5, 0.16))
		bw.rotation_degrees = Vector3(90, 0, 0)
		Models.add_box(arm_l, Vector3(0.02, 0.64, 0.02), m_aura, Vector3(0, -0.5, 0.16))
	else:
		Models.build_weapon_visual(d["weapon"], wk, mats[4], m_aura, mats[2], m_trim)
	# 3.7: non-uniform body scale gives every character a real height and build
	var sw: float = float(sp["scale"]) * float(pr["w"])
	var sh: float = float(sp["scale"]) * float(pr["h"])
	root.scale = Vector3(sw, sh, sw)
	var hd_scale: float = float(pr.get("head", 1.0))
	head.scale = Vector3(hd_scale, hd_scale, hd_scale)
	d["height"] = 1.85 * sh
	d["aura"] = m_aura
	d["spec"] = sp
	d["outfit"] = outfit
	return d

static func m_cape_mat(sp: Dictionary) -> StandardMaterial3D:
	return Models.mat(sp["cape"], Color(0, 0, 0), 0.0, 0.92)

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
