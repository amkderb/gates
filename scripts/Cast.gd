extends RefCounted

# 3.5: distinguishable original 3D characters for the Story stage.
# Built from the game's own primitives (no copied art): skin, hair, eye glow,
# outfit colours, silhouette and the weapon each one carries in the manhwa.

const Models = preload("res://scripts/Models.gd")

static func spec(who: String) -> Dictionary:
	var k: String = who.to_upper()
	if k == "JINWOO" or k == "SUNG JINWOO":
		return {"skin": Color(0.78, 0.66, 0.56), "armor": Color(0.08, 0.09, 0.14), "cape": Color(0.04, 0.05, 0.09), "glow": Color(0.65, 0.45, 1.0), "hair": Color(0.05, 0.05, 0.08), "style": "spiky", "weapon": "worn", "scale": 1.0, "aura": Color(0.45, 0.28, 0.95), "trim": Color(0.2, 0.24, 0.34)}
	if k == "JINAH" or k == "SUNG JINAH":
		return {"skin": Color(0.84, 0.72, 0.62), "armor": Color(0.2, 0.24, 0.34), "cape": Color(0.12, 0.14, 0.2), "glow": Color(0.6, 0.45, 0.35), "hair": Color(0.28, 0.19, 0.14), "style": "long", "weapon": "none", "scale": 0.92, "aura": Color(0.4, 0.5, 0.7), "trim": Color(0.86, 0.86, 0.9)}
	if k == "JINHO" or k == "YOO JINHO":
		return {"skin": Color(0.82, 0.72, 0.62), "armor": Color(0.78, 0.8, 0.84), "cape": Color(0.16, 0.24, 0.42), "glow": Color(0.45, 0.6, 0.95), "hair": Color(0.24, 0.17, 0.12), "style": "short", "weapon": "worn", "scale": 0.96, "aura": Color(0.45, 0.62, 1.0), "trim": Color(0.2, 0.32, 0.6)}
	if k == "CHA HAE-IN":
		return {"skin": Color(0.88, 0.78, 0.7), "armor": Color(0.82, 0.86, 0.92), "cape": Color(0.7, 0.76, 0.86), "glow": Color(1.0, 0.82, 0.45), "hair": Color(0.72, 0.56, 0.32), "style": "long", "weapon": "baruka", "scale": 0.98, "aura": Color(1.0, 0.85, 0.5), "trim": Color(0.9, 0.78, 0.45)}
	if k == "BAEK YOONHO" or k == "BAEK YOON-HO":
		return {"skin": Color(0.74, 0.62, 0.52), "armor": Color(0.82, 0.82, 0.86), "cape": Color(0.72, 0.72, 0.78), "glow": Color(1.0, 0.72, 0.25), "hair": Color(0.86, 0.86, 0.9), "style": "spiky", "weapon": "claw", "scale": 1.06, "aura": Color(1.0, 0.76, 0.3), "trim": Color(0.5, 0.5, 0.56)}
	if k == "CHOI JONG-IN":
		return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.1, 0.1, 0.13), "cape": Color(0.06, 0.06, 0.08), "glow": Color(1.0, 0.38, 0.2), "hair": Color(0.08, 0.08, 0.1), "style": "short", "weapon": "none", "scale": 1.04, "aura": Color(1.0, 0.4, 0.2), "trim": Color(0.55, 0.16, 0.12)}
	if k == "GO GUNHEE" or k == "GO GUN-HEE":
		return {"skin": Color(0.72, 0.62, 0.54), "armor": Color(0.82, 0.8, 0.76), "cape": Color(0.56, 0.54, 0.5), "glow": Color(0.72, 0.82, 1.0), "hair": Color(0.8, 0.8, 0.82), "style": "short", "weapon": "none", "scale": 1.08, "aura": Color(0.7, 0.82, 1.0), "trim": Color(0.75, 0.62, 0.3)}
	if k == "WOO JINCHUL":
		return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.16, 0.2, 0.28), "cape": Color(0.1, 0.12, 0.18), "glow": Color(0.5, 0.75, 1.0), "hair": Color(0.06, 0.06, 0.08), "style": "short", "weapon": "knight", "scale": 1.02, "aura": Color(0.45, 0.7, 1.0), "trim": Color(0.32, 0.42, 0.6)}
	if k == "HWANG DONGSU" or k == "HWANG DONG-SOO":
		return {"skin": Color(0.66, 0.54, 0.46), "armor": Color(0.26, 0.1, 0.1), "cape": Color(0.14, 0.06, 0.06), "glow": Color(1.0, 0.25, 0.2), "hair": Color(0.06, 0.06, 0.06), "style": "bald", "weapon": "igris", "scale": 1.12, "aura": Color(0.9, 0.2, 0.16), "trim": Color(0.5, 0.2, 0.16)}
	if k == "KIM SANGSHIK":
		return {"skin": Color(0.78, 0.66, 0.56), "armor": Color(0.36, 0.28, 0.2), "cape": Color(0.2, 0.16, 0.12), "glow": Color(0.8, 0.7, 0.5), "hair": Color(0.14, 0.1, 0.08), "style": "short", "weapon": "none", "scale": 0.98, "aura": Color(0.6, 0.5, 0.35), "trim": Color(0.45, 0.36, 0.24)}
	if k == "LEE JOOHEE":
		return {"skin": Color(0.86, 0.76, 0.68), "armor": Color(0.86, 0.9, 0.96), "cape": Color(0.6, 0.72, 0.86), "glow": Color(0.55, 0.85, 1.0), "hair": Color(0.3, 0.2, 0.14), "style": "long", "weapon": "none", "scale": 0.94, "aura": Color(0.55, 0.85, 1.0), "trim": Color(0.5, 0.7, 0.9)}
	if k == "SONG CHI-YUL":
		return {"skin": Color(0.72, 0.62, 0.54), "armor": Color(0.3, 0.3, 0.34), "cape": Color(0.18, 0.18, 0.2), "glow": Color(0.95, 0.75, 0.35), "hair": Color(0.62, 0.62, 0.64), "style": "short", "weapon": "worn", "scale": 1.0, "aura": Color(0.9, 0.75, 0.4), "trim": Color(0.4, 0.4, 0.44)}
	if k == "KIM CHUL":
		return {"skin": Color(0.76, 0.64, 0.54), "armor": Color(0.34, 0.26, 0.2), "cape": Color(0.2, 0.14, 0.1), "glow": Color(0.95, 0.55, 0.3), "hair": Color(0.2, 0.14, 0.1), "style": "short", "weapon": "worn", "scale": 1.0, "aura": Color(0.9, 0.5, 0.3), "trim": Color(0.48, 0.36, 0.26)}
	if k == "MIN BYUNG-GU" or k == "MIN BYUNGGU":
		return {"skin": Color(0.84, 0.74, 0.64), "armor": Color(0.88, 0.9, 0.94), "cape": Color(0.7, 0.78, 0.88), "glow": Color(0.6, 0.95, 0.8), "hair": Color(0.16, 0.12, 0.1), "style": "long", "weapon": "none", "scale": 1.0, "aura": Color(0.6, 0.95, 0.82), "trim": Color(0.78, 0.86, 0.8)}
	if k == "IGIRS":
		return {"skin": Color(0.12, 0.06, 0.06), "armor": Color(0.34, 0.06, 0.07), "cape": Color(0.2, 0.03, 0.04), "glow": Color(1.0, 0.26, 0.2), "hair": Color(0.1, 0.03, 0.03), "style": "helm", "weapon": "igris", "scale": 1.12, "aura": Color(1.0, 0.25, 0.2), "trim": Color(0.62, 0.12, 0.12)}
	if k == "BARUKA":
		return {"skin": Color(0.56, 0.72, 0.84), "armor": Color(0.4, 0.56, 0.72), "cape": Color(0.26, 0.4, 0.56), "glow": Color(0.8, 0.96, 1.0), "hair": Color(0.9, 0.95, 1.0), "style": "long", "weapon": "baruka", "scale": 1.08, "aura": Color(0.7, 0.92, 1.0), "trim": Color(0.7, 0.85, 0.95)}
	if k == "BERU":
		return {"skin": Color(0.1, 0.06, 0.08), "armor": Color(0.2, 0.08, 0.1), "cape": Color(0.08, 0.03, 0.04), "glow": Color(1.0, 0.22, 0.18), "hair": Color(0.06, 0.03, 0.04), "style": "antler", "weapon": "claw", "scale": 1.28, "aura": Color(1.0, 0.25, 0.2), "trim": Color(0.5, 0.14, 0.14)}
	if k == "ASHBORN":
		return {"skin": Color(0.08, 0.06, 0.12), "armor": Color(0.12, 0.08, 0.2), "cape": Color(0.05, 0.03, 0.1), "glow": Color(0.7, 0.4, 1.0), "hair": Color(0.04, 0.03, 0.06), "style": "spiky", "weapon": "demon", "scale": 1.14, "aura": Color(0.62, 0.36, 1.0), "trim": Color(0.4, 0.24, 0.6)}
	if k == "ARCHITECT":
		return {"skin": Color(0.86, 0.86, 0.9), "armor": Color(0.9, 0.9, 0.94), "cape": Color(0.72, 0.72, 0.78), "glow": Color(0.55, 0.85, 1.0), "hair": Color(0.9, 0.9, 0.94), "style": "hood", "weapon": "none", "scale": 1.2, "aura": Color(0.6, 0.85, 1.0), "trim": Color(0.7, 0.7, 0.78)}
	if k == "ANTARES":
		return {"skin": Color(0.24, 0.06, 0.04), "armor": Color(0.34, 0.06, 0.04), "cape": Color(0.2, 0.03, 0.02), "glow": Color(1.0, 0.45, 0.1), "hair": Color(0.12, 0.03, 0.02), "style": "helm", "weapon": "igris", "scale": 1.38, "aura": Color(1.0, 0.4, 0.1), "trim": Color(1.0, 0.62, 0.2)}
	if k == "SILLAD":
		return {"skin": Color(0.66, 0.8, 0.92), "armor": Color(0.46, 0.62, 0.8), "cape": Color(0.3, 0.44, 0.62), "glow": Color(0.7, 0.94, 1.0), "hair": Color(0.86, 0.94, 1.0), "style": "helm", "weapon": "baruka", "scale": 1.26, "aura": Color(0.65, 0.9, 1.0), "trim": Color(0.8, 0.92, 1.0)}
	if k == "RAKAN":
		return {"skin": Color(0.5, 0.34, 0.22), "armor": Color(0.38, 0.24, 0.14), "cape": Color(0.26, 0.16, 0.1), "glow": Color(1.0, 0.75, 0.3), "hair": Color(0.3, 0.2, 0.12), "style": "antler", "weapon": "claw", "scale": 1.26, "aura": Color(1.0, 0.76, 0.32), "trim": Color(0.58, 0.4, 0.22)}
	if k == "QUEREHSHA":
		return {"skin": Color(0.42, 0.52, 0.28), "armor": Color(0.3, 0.4, 0.22), "cape": Color(0.2, 0.28, 0.16), "glow": Color(0.7, 1.0, 0.4), "hair": Color(0.24, 0.3, 0.16), "style": "hood", "weapon": "none", "scale": 1.24, "aura": Color(0.66, 0.95, 0.35), "trim": Color(0.5, 0.6, 0.3)}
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
	elif style == "long":
		Models.add_box(head, Vector3(0.42, 0.72, 0.16), m_hair, Vector3(0, -0.24, -0.16))
		for sx2 in [-0.2, 0.2]:
			Models.add_box(head, Vector3(0.1, 0.5, 0.14), m_hair, Vector3(sx2, -0.14, -0.06))
	elif style == "helm":
		Models.add_sphere(head, 0.24, m_trim, Vector3(0, 0.1, 0))
		for s3 in [-1.0, 1.0]:
			var hn: MeshInstance3D = Models.add_cone(head, 0.06, 0.34, m_trim, Vector3(0.17 * s3, 0.3, -0.02))
			hn.rotation_degrees = Vector3(-12, 0, -26 * s3)
		Models.add_box(head, Vector3(0.03, 0.3, 0.06), m_aura, Vector3(0, 0.04, 0.23))
	elif style == "antler":
		for s4 in [-1.0, 1.0]:
			var an: MeshInstance3D = Models.add_cone(head, 0.05, 0.42, m_trim, Vector3(0.14 * s4, 0.36, 0))
			an.rotation_degrees = Vector3(-16, 0, -22 * s4)
			var an2: MeshInstance3D = Models.add_cone(head, 0.04, 0.26, m_trim, Vector3(0.24 * s4, 0.46, -0.04))
			an2.rotation_degrees = Vector3(-22, 0, -40 * s4)
		Models.add_sphere(head, 0.22, m_hair, Vector3(0, 0.14, -0.03))
	elif style == "hood":
		var hd: MeshInstance3D = Models.add_sphere(head, 0.27, mats[3], Vector3(0, 0.08, -0.04))
		hd.scale = Vector3(1.0, 1.05, 1.0)
	elif style == "bald":
		Models.add_box(head, Vector3(0.24, 0.05, 0.05), m_hair, Vector3(0, 0.16, 0.16))
	if style != "hood" and style != "long":
		for s5 in [-1.0, 1.0]:
			var pl: MeshInstance3D = Models.add_sphere(hips, 0.17, mats[1], Vector3(0.46 * s5, 0.6, 0))
			pl.scale = Vector3(1.15, 0.7, 1.05)
	Models.add_box(hips, Vector3(0.3, 0.06, 0.05), m_trim, Vector3(0, 0.52, 0.18))
	Models.add_box(hips, Vector3(0.12, 0.34, 0.04), m_aura, Vector3(0, 0.34, 0.185))
	var wk: String = str(sp["weapon"])
	if wk == "none":
		(d["weapon"] as Node3D).visible = false
	else:
		Models.build_weapon_visual(d["weapon"], wk, mats[4], m_aura, mats[2], m_trim)
	root.scale = Vector3(float(sp["scale"]), float(sp["scale"]), float(sp["scale"]))
	d["height"] = 1.85 * float(sp["scale"])
	d["aura"] = m_aura
	return d
