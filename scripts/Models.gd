extends RefCounted

const Lang = preload("res://scripts/Lang.gd")

# Original low-poly art built from primitives. Every character builds its own materials.

# 3.3: small procedural textures generated at boot so floors, stone, metal and cloth read less flat.
static var _tex_cache: Dictionary = {}

static func _hash2(x: int, y: int, seed_v: int) -> float:
	var h: int = (x * 374761393 + y * 668265263 + seed_v * 1442695041) & 0x7fffffff
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xffff) / 65535.0

static func tex(kind: String) -> ImageTexture:
	if _tex_cache.has(kind):
		return _tex_cache[kind]
	var sz: int = 64
	var img: Image = Image.create_empty(sz, sz, false, Image.FORMAT_RGB8)
	for y in range(sz):
		for x in range(sz):
			var n: float = _hash2(x, y, 1)
			var n2: float = _hash2(int(x / 2), int(y / 2), 2)
			var v: float = 0.74 + 0.16 * n + 0.10 * n2
			var r: float = v
			var g: float = v
			var b: float = v
			if kind == "stone":
				var row: int = int(y / 16)
				var xo: int = x + (8 if row % 2 == 1 else 0)
				var in_row: bool = (y % 16) < 2
				var in_col: bool = (xo % 32) < 2
				if in_row or in_col:
					r *= 0.44
					g *= 0.46
					b *= 0.52
				else:
					var edge: int = min(min(y % 16, 16 - y % 16), min(xo % 32, 32 - xo % 32))
					var bevel: float = 0.9 + 0.1 * clamp(float(edge) / 4.0, 0.0, 1.0)
					r *= bevel
					g *= bevel
					b *= bevel
				if n > 0.93:
					r *= 0.72
					g *= 0.72
					b *= 0.76
			elif kind == "ground":
				var gx: int = x % 32
				var gy: int = y % 32
				if gx < 2 or gy < 2:
					r *= 0.40
					g *= 0.42
					b *= 0.48
				elif abs(gx - gy) < 1 and n2 > 0.55:
					r *= 0.55
					g *= 0.57
					b *= 0.62
				if n > 0.9:
					r *= 0.7
					g *= 0.72
					b *= 0.78
				if n2 < 0.08:
					r *= 1.12
					g *= 1.12
					b *= 1.12
			elif kind == "metal":
				var line: float = 0.86 + 0.14 * sin(float(y) * 1.7 + n * 2.0)
				var band: float = 0.92 + 0.08 * sin(float(x) * 0.5)
				r *= line * band
				g *= line * band
				b *= line * band
				if (y % 16) == 0:
					r *= 0.6
					g *= 0.65
					b *= 0.72
			elif kind == "cloth":
				var weave: float = 0.84 + 0.16 * (0.5 + 0.5 * sin(float(x) * 1.9) * sin(float(y) * 1.9))
				r *= weave
				g *= weave
				b *= weave
				if (x % 16) == 0 or (y % 16) < 1:
					r *= 0.7
					g *= 0.72
					b *= 0.78
			img.set_pixel(x, y, Color(clamp(r, 0.0, 1.0), clamp(g, 0.0, 1.0), clamp(b, 0.0, 1.0)))
	img.generate_mipmaps()
	var t: ImageTexture = ImageTexture.create_from_image(img)
	_tex_cache[kind] = t
	return t

static func mat_tex(col: Color, tex_kind: String, tex_scale: float = 0.6, rough: float = 0.8, metal: float = 0.0, emis_e: float = 0.0, emis: Color = Color(0, 0, 0)) -> StandardMaterial3D:
	var m: StandardMaterial3D = mat(col, emis, emis_e, rough, metal)
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(tex_scale, tex_scale, tex_scale)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var setn: String = tex_alias(tex_kind)
	if setn != "":
		_register_mat(m, setn)
	return m


# 7.9: GRAPHICS OVERHAUL - authored texture sets (res://textures/<set>_<res>_albedo.png and
# _normal.png), cel shading, inverted-hull outlines and a quality tier that swaps them at runtime.
const TEX_SETS := ["stone_floor", "stone_floor_v2", "stone_floor_runes", "stone_wall", "stone_wall_v2", "dungeon_rock", "dungeon_rock_v2", "dirt_ground", "dirt_ground_v2", "metal_armor", "metal_armor_v2", "weapon_steel", "weapon_steel_v2", "cloth", "cloth_v2", "leather", "leather_v2", "wood", "wood_v2", "boss_armor", "boss_armor_v2", "gold_trim", "gold_trim_v2", "rune_stone", "crimson_plate", "shadow_silk", "arcane_cloth", "hide"]
static var _texsets: Dictionary = {}
static var q_mats: Array = []
static var outline_nodes: Array = []
static var tex_res_cur: int = 1024
static var cel_on: bool = true
static var outline_on: bool = true
static var tex_lod_cur: float = 0.0
static var _outline_shader: Shader = null
static var _blob_tex: Texture2D = null

# which material set each surface gets (see /textures)
static func tex_alias(kind: String) -> String:
	if kind == "ground" or kind == "dirt":
		return "dirt_ground"
	if kind == "stone":
		return "stone_wall"
	if kind == "rock":
		return "dungeon_rock"
	if kind == "metal":
		return "metal_armor"
	if kind == "gold":
		return "gold_trim"
	if kind == "portal" or kind == "none":
		return ""
	return kind

static func tex_set_tex(set_name: String, res: int, map: String) -> Texture2D:
	if res <= 0 or set_name == "":
		return null
	var key: String = "%s:%d:%s" % [set_name, res, map]
	if _texsets.has(key):
		return _texsets[key]
	var t: Texture2D = null
	var path: String = "res://textures/%s_%d_%s.png" % [set_name, res, map]
	if ResourceLoader.exists(path):
		t = load(path)
	_texsets[key] = t
	return t

static func _refresh_mat_tex(m: Material, set_name: String) -> void:
	var res: int = tex_res_cur
	if res <= 0:
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("use_tex", 0.0)
			(m as ShaderMaterial).set_shader_parameter("use_normal", 0.0)
			(m as ShaderMaterial).set_shader_parameter("use_emis", 0.0)
		elif m is StandardMaterial3D:
			(m as StandardMaterial3D).albedo_texture = null
			(m as StandardMaterial3D).normal_enabled = false
		return
	var r2: int = 1024 if res >= 1024 else 512
	if res >= 2048 and ResourceLoader.exists("res://textures/%s_2048_albedo.png" % set_name):
		r2 = 2048
	var alb: Texture2D = tex_set_tex(set_name, r2, "albedo")
	var nrm: Texture2D = tex_set_tex(set_name, r2, "normal")
	if alb == null:
		return
	if m is ShaderMaterial:
		var sm: ShaderMaterial = m
		sm.set_shader_parameter("albedo_tex", alb)
		sm.set_shader_parameter("use_tex", 1.0)
		if nrm != null:
			sm.set_shader_parameter("normal_tex", nrm)
			sm.set_shader_parameter("use_normal", 1.0)
		else:
			sm.set_shader_parameter("use_normal", 0.0)
		sm.set_shader_parameter("tex_lod", tex_lod_cur)
		sm.set_shader_parameter("cel_on", 1.0 if cel_on else 0.0)
		var emt: Texture2D = tex_set_tex(set_name, r2, "emissive")
		if emt != null:
			sm.set_shader_parameter("emis_tex", emt)
			sm.set_shader_parameter("use_emis", 1.0)
			sm.set_shader_parameter("emis_boost", 1.3 if tex_res_cur >= 2048 else (1.0 if tex_res_cur >= 1024 else 0.75))
		else:
			sm.set_shader_parameter("use_emis", 0.0)
	elif m is StandardMaterial3D:
		var st: StandardMaterial3D = m
		st.albedo_texture = alb
		if nrm != null:
			st.normal_enabled = true
			st.normal_texture = nrm
			st.normal_scale = 1.0
		else:
			st.normal_enabled = false

static func _register_mat(m: Material, set_name: String) -> void:
	if q_mats.size() > 1500:
		var live: Array = []
		for w in q_mats:
			if w != null and w.get_ref() != null:
				live.append(w)
		q_mats = live
	q_mats.append(weakref(m))
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("cel_on", 1.0 if cel_on else 0.0)
	if set_name != "":
		m.set_meta("tex_set", set_name)
		_refresh_mat_tex(m, set_name)

# Called by Main.apply_graphics on boot and on every quality change.
static func apply_quality_tier(tier_in: String) -> void:
	var t: String = tier_in.to_upper()
	if t == "VERY LOW" or t == "VERYLOW":
		tex_res_cur = 0
		cel_on = false
		outline_on = false
		tex_lod_cur = 0.0
	elif t == "LOW":
		tex_res_cur = 512
		cel_on = false
		outline_on = false
		tex_lod_cur = 0.0
	elif t == "HIGH":
		tex_res_cur = 2048
		cel_on = true
		outline_on = true
		tex_lod_cur = 0.0
	else:
		tex_res_cur = 1024
		cel_on = true
		outline_on = true
		tex_lod_cur = 0.0
	var live: Array = []
	for w in q_mats:
		if w == null:
			continue
		var m = w.get_ref()
		if m == null or not is_instance_valid(m):
			continue
		live.append(w)
		var setn: String = str(m.get_meta("tex_set", ""))
		if setn != "":
			_refresh_mat_tex(m, setn)
		elif m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("cel_on", 1.0 if cel_on else 0.0)
	q_mats = live
	var liveo: Array = []
	for w in outline_nodes:
		if w == null:
			continue
		var o = w.get_ref()
		if o == null or not is_instance_valid(o):
			continue
		liveo.append(w)
		if o is Node3D:
			(o as Node3D).visible = outline_on
	outline_nodes = liveo

# 7.9: shared spatial shader (world + characters) - triplanar authored albedo with the
# roughness packed in alpha, optional triplanar normal map, cel band lighting in light(),
# rim and environment fresnel in EMISSION. One body, four variants picked by the caller:
# opaque / fade, with the same uniforms.
static var _env_shader_opaque: Shader = null
static var _env_shader_alpha: Shader = null
static var _sh_surf: Shader = null
static var _sh_surf_a: Shader = null

const SHADER_COMMON := """
uniform vec4 tint : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform float alpha = 1.0;
uniform float rough = 0.6;
uniform float metal = 0.0;
uniform float noise_amt = 0.12;
uniform float noise_scale = 0.55;
uniform float rough_noise = 0.18;
uniform float use_tex = 0.0;
uniform float tex_scale = 0.5;
uniform float tex_lod = 0.0;
uniform float use_normal = 0.0;
uniform float nm_amt = 0.8;
uniform float cel_on = 0.0;
uniform float spec_amt = 0.22;
uniform vec4 emis_col : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emis_e = 0.0;
uniform float pat_mode = 0.0;
uniform float pat_amt = 0.0;
uniform float pat_scale = 1.0;
uniform float rim_amt = 0.0;
uniform vec4 rim_col : source_color = vec4(0.72, 0.86, 1.0, 1.0);
uniform float env_amt = 0.0;
uniform vec4 env_top : source_color = vec4(0.55, 0.72, 0.95, 1.0);
uniform vec4 env_bot : source_color = vec4(0.02, 0.02, 0.045, 1.0);
uniform float hit_amt = 0.0;
uniform vec4 hit_col : source_color = vec4(1.0, 0.94, 0.86, 1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D emis_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float use_emis = 0.0;
uniform float emis_boost = 1.0;

varying vec3 opos;
varying vec3 onrm;
varying vec3 wnrm;
varying vec3 wdir;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i);
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
		mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y), f.z);
}

void vertex() {
	opos = VERTEX;
	onrm = NORMAL;
	vec3 wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wcam = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	wdir = normalize(wcam - wpos);
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float d;
	if (cel_on > 0.5) {
		d = smoothstep(-0.22, -0.04, ndl) * 0.24 + smoothstep(0.22, 0.40, ndl) * 0.33 + smoothstep(0.66, 0.84, ndl) * 0.43;
	} else {
		d = clamp(ndl, 0.0, 1.0);
	}
	DIFFUSE_LIGHT += d * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float sp = pow(max(dot(NORMAL, h), 0.0), 24.0) * spec_amt;
	SPECULAR_LIGHT += sp * ATTENUATION * LIGHT_COLOR / PI;
}
"""

const SHADER_FRAG := """
void fragment() {
	vec3 an = abs(onrm) + vec3(0.0001);
	vec3 base = tint.rgb;
	float rtex = 0.6;
	if (use_tex > 0.5) {
		vec3 tp = opos * tex_scale;
		vec4 tx = textureLod(albedo_tex, tp.zy, tex_lod);
		vec4 ty = textureLod(albedo_tex, tp.xz, tex_lod);
		vec4 tz = textureLod(albedo_tex, tp.xy, tex_lod);
		vec4 tri = (tx * an.x + ty * an.y + tz * an.z) / (an.x + an.y + an.z);
		base *= tri.rgb * 1.32;
		rtex = tri.a;
	}
	vec3 p = opos * noise_scale;
	float n = vnoise(p) * 0.65 + vnoise(p * 3.1 + vec3(5.2)) * 0.35;
	float dp = 0.5;
	if (pat_mode > 1.5) {
		dp = vnoise(opos * (6.0 * pat_scale));
	} else if (pat_mode > 0.5) {
		float sc = pat_scale * 12.0;
		float cx = sin(opos.x * sc + opos.y * 2.0) * sin(opos.z * sc);
		float cy = sin(opos.y * sc) * sin(opos.x * sc * 1.3);
		dp = clamp(0.5 + 0.25 * cx + 0.25 * cy, 0.0, 1.0);
	} else {
		float ang = atan(opos.z, opos.x);
		float s1 = 0.5 + 0.5 * sin(ang * 16.0 + opos.y * 1.7);
		float s2 = vnoise(vec3(ang * 5.0, opos.y * 0.9 + 3.1, 1.7));
		dp = clamp(mix(s1, s2, 0.45), 0.0, 1.0);
	}
	float pat = 1.0 + (dp - 0.5) * 2.0 * pat_amt;
	float shade = (1.0 + (n - 0.5) * 2.0 * noise_amt) * pat;
	ALBEDO = clamp(base * shade, 0.0, 1.0);
	ROUGHNESS = clamp(rough * (0.50 + rtex * 0.85) + (n - 0.5) * rough_noise + (dp - 0.5) * 0.12, 0.05, 1.0);
	METALLIC = metal;
	SPECULAR = 0.5;
	if (use_normal > 0.5) {
		vec3 tp2 = opos * tex_scale;
		vec3 nx = textureLod(normal_tex, tp2.zy, tex_lod).xyz * 2.0 - 1.0;
		vec3 ny = textureLod(normal_tex, tp2.xz, tex_lod).xyz * 2.0 - 1.0;
		vec3 nz = textureLod(normal_tex, tp2.xy, tex_lod).xyz * 2.0 - 1.0;
		vec3 pn = vec3(nx.z, nx.y, nx.x) * an.x + vec3(ny.x, ny.z, ny.y) * an.y + vec3(nz.x, nz.y, nz.z) * an.z;
		pn = normalize(mix(normalize(onrm), normalize(pn), nm_amt));
		NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(pn, 0.0)).xyz);
	}
	float fres = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 1.85);
	vec3 refl = reflect(-normalize(wdir), normalize(wnrm));
	float upk = smoothstep(-0.35, 0.85, refl.y);
	vec3 envc = mix(env_bot.rgb, env_top.rgb, upk);
	vec3 emis_tex_col = vec3(0.0);
	if (use_emis > 0.5) {
		vec3 tp3 = opos * tex_scale;
		vec3 ex = textureLod(emis_tex, tp3.zy, tex_lod).rgb;
		vec3 ey = textureLod(emis_tex, tp3.xz, tex_lod).rgb;
		vec3 ez = textureLod(emis_tex, tp3.xy, tex_lod).rgb;
		emis_tex_col = (ex * an.x + ey * an.y + ez * an.z) / (an.x + an.y + an.z);
	}
	EMISSION = emis_col.rgb * emis_e + emis_tex_col * emis_boost * 1.5 + (envc * env_amt + rim_col.rgb * rim_amt * 1.15) * fres + hit_col.rgb * hit_amt * 0.22;
"""

static func _env_shader_code(fade: bool) -> String:
	var head: String = "shader_type spatial;\nrender_mode depth_prepass_alpha;\n" if fade else "shader_type spatial;\nrender_mode depth_draw_opaque;\n"
	var tail: String = "\tALPHA = clamp(tint.a * alpha, 0.0, 1.0);\n}\n" if fade else "}\n"
	return head + SHADER_COMMON + SHADER_FRAG + tail

static func env_shader(fade: bool = false) -> Shader:
	if fade:
		if _env_shader_alpha == null:
			_env_shader_alpha = Shader.new()
			_env_shader_alpha.code = _env_shader_code(true)
		return _env_shader_alpha
	if _env_shader_opaque == null:
		_env_shader_opaque = Shader.new()
		_env_shader_opaque.code = _env_shader_code(false)
	return _env_shader_opaque

# 5.7: count of surface shader materials made this boot (smoke marker)
static var surf_count: int = 0

static func mat_env(col: Color, tex_kind: String = "", tex_scale: float = 0.5, rough: float = 0.6, metal: float = 0.15, emis_e: float = 0.0, emis: Color = Color(0, 0, 0), noise_amt: float = 0.12, pat_mode: int = 0, pat_amt: float = 0.0, pat_scale: float = 1.0, rim_amt: float = 0.0, env_amt: float = 0.0, alpha: float = 1.0, fade: bool = false) -> ShaderMaterial:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = env_shader(fade)
	m.set_shader_parameter("tint", col)
	m.set_shader_parameter("alpha", alpha)
	m.set_shader_parameter("rough", rough)
	m.set_shader_parameter("metal", metal)
	m.set_shader_parameter("noise_amt", noise_amt)
	m.set_shader_parameter("noise_scale", 0.55 if tex_kind != "" else 0.85)
	m.set_shader_parameter("rough_noise", 0.18)
	m.set_shader_parameter("emis_col", emis)
	m.set_shader_parameter("emis_e", emis_e)
	m.set_shader_parameter("pat_mode", float(pat_mode))
	m.set_shader_parameter("pat_amt", pat_amt)
	m.set_shader_parameter("pat_scale", pat_scale)
	m.set_shader_parameter("rim_amt", rim_amt)
	m.set_shader_parameter("env_amt", env_amt)
	m.set_shader_parameter("tex_scale", tex_scale)
	m.set_shader_parameter("nm_amt", 0.85)
	m.set_meta("base_emis_e", emis_e)
	m.set_meta("base_emis_c", emis)
	m.set_meta("base_tint", col)
	m.set_meta("base_rough", rough)
	_register_mat(m, tex_alias(tex_kind) if tex_kind != "" else "")
	return m

# 7.9: surface shader (armour / blade / cape / body / shells) - same body as the world shader,
# plus authored textures when a set is named (tex_set). The fade flag keeps capes and the
# hunter/monarch fade surfaces on the alpha variant. Meta values stay so hit tint, enrage,
# jitter and the ARISE ghost material keep working.
static func mat_surf(col: Color, pat: int = 0, rough: float = 0.8, metal: float = 0.0, emis_e: float = 0.0, emis: Color = Color(0, 0, 0), alpha: float = 1.0, pat_amt: float = 0.3, rim_amt: float = 0.45, env_amt: float = 0.45, pat_scale: float = 1.0, fade: bool = false, tex_set: String = "", tex_scale: float = 1.2) -> ShaderMaterial:
	surf_count += 1
	var use_alpha: bool = fade or alpha < 0.999
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = env_shader_alpha() if use_alpha else env_shader_opaque()
	m.set_shader_parameter("tint", col)
	if use_alpha:
		m.set_shader_parameter("alpha", alpha)
	m.set_shader_parameter("rough", rough)
	m.set_shader_parameter("metal", metal)
	m.set_shader_parameter("noise_amt", 0.12)
	m.set_shader_parameter("noise_scale", 0.85)
	m.set_shader_parameter("rough_noise", 0.18)
	m.set_shader_parameter("emis_col", emis)
	m.set_shader_parameter("emis_e", emis_e)
	m.set_shader_parameter("pat_mode", float(pat))
	m.set_shader_parameter("pat_amt", pat_amt)
	m.set_shader_parameter("pat_scale", pat_scale)
	m.set_shader_parameter("rim_amt", rim_amt)
	m.set_shader_parameter("env_amt", env_amt)
	m.set_shader_parameter("tex_scale", tex_scale)
	m.set_shader_parameter("nm_amt", 0.8)
	m.set_meta("base_emis_e", emis_e)
	m.set_meta("base_emis_c", emis)
	m.set_meta("base_tint", col)
	m.set_meta("base_rough", rough)
	_register_mat(m, tex_alias(tex_set) if tex_set != "" else "")
	return m

static func env_shader_opaque() -> Shader:
	if _sh_surf == null:
		var s := Shader.new()
		s.code = "shader_type spatial;\nrender_mode depth_draw_opaque;\n" + SHADER_COMMON + SHADER_FRAG + "}\n"
		_sh_surf = s
	return _sh_surf

static func env_shader_alpha() -> Shader:
	if _sh_surf_a == null:
		var s := Shader.new()
		s.code = "shader_type spatial;\nrender_mode depth_prepass_alpha;\n" + SHADER_COMMON + SHADER_FRAG + "\tALPHA = clamp(tint.a * alpha, 0.0, 1.0);\n}\n"
		_sh_surf_a = s
	return _sh_surf_a

# 7.9: inverted-hull ink outline - duplicate mesh drawn with the front faces culled and the
# vertices pushed out along their normals. Cheap, works on every renderer, toggled per tier.
static func outline_material() -> ShaderMaterial:
	if _outline_shader == null:
		_outline_shader = Shader.new()
		_outline_shader.code = "shader_type spatial;\nrender_mode cull_front, unshaded, depth_draw_opaque, shadows_disabled;\nuniform float width = 0.018;\nuniform vec4 ink : source_color = vec4(0.012, 0.016, 0.03, 1.0);\nvoid vertex() {\n\tVERTEX += NORMAL * width;\n}\nvoid fragment() {\n\tALBEDO = ink.rgb;\n}\n"
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = _outline_shader
	m.set_shader_parameter("width", 0.018)
	return m

static func _collect_meshes(node: Node, out: Array) -> void:
	for c in node.get_children():
		if c is MeshInstance3D:
			out.append(c)
		_collect_meshes(c, out)

static func add_outlines(root: Node3D, width: float = 0.018) -> void:
	if root == null:
		return
	var meshes: Array = []
	_collect_meshes(root, meshes)
	# one shared material per character, so width can be tuned per build
	var om: ShaderMaterial = outline_material()
	om.set_shader_parameter("width", width)
	for node in meshes:
		var mi: MeshInstance3D = node
		if mi.mesh == null:
			continue
		if mi.has_meta("no_outline") or mi.has_meta("outline"):
			continue
		var mo: Material = mi.material_override
		if mo is StandardMaterial3D and (mo as StandardMaterial3D).shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			continue
		var o: MeshInstance3D = MeshInstance3D.new()
		o.mesh = mi.mesh
		o.material_override = om
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.set_meta("outline", true)
		mi.add_child(o)
		o.visible = outline_on
		outline_nodes.append(weakref(o))

static func mat(col: Color, emis: Color = Color(0, 0, 0), emis_e: float = 0.0, rough: float = 0.85, metal: float = 0.0, alpha: float = 1.0, unshaded: bool = false) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, col.a * alpha)
	if alpha < 1.0 or col.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emis_e > 0.0:
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = emis_e
	m.roughness = rough
	m.metallic = metal
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.set_meta("base_emis_e", emis_e)
	m.set_meta("base_emis_c", emis)
	return m

# 5.7: set a base colour on either a StandardMaterial3D or a surface ShaderMaterial
static func set_albedo(m: Material, c: Color) -> void:
	if m == null or not is_instance_valid(m):
		return
	if m is StandardMaterial3D:
		(m as StandardMaterial3D).albedo_color = c
	elif m is ShaderMaterial:
		var sh: ShaderMaterial = m
		var a: float = c.a
		var cur: Variant = sh.get_shader_parameter("tint")
		if cur != null:
			var cc: Color = cur
			a = cc.a
		sh.set_shader_parameter("tint", Color(c.r, c.g, c.b, a))
		sh.set_meta("base_tint", Color(c.r, c.g, c.b, a))

# Soft hit tint: a slow, low-energy warm glow (never a harsh white/red flash).
# amount runs 0.0 (normal) to 1.0 (full tint). Callers fade it out gently.
static func set_hit_tint(mats: Array, amount: float) -> void:
	var a: float = clamp(amount, 0.0, 1.0)
	for m in mats:
		if m == null or not is_instance_valid(m):
			continue
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("hit_amt", a)
			continue
		if not (m is StandardMaterial3D):
			continue
		var mm: StandardMaterial3D = m
		var e: float = float(mm.get_meta("base_emis_e", 0.0)) * float(mm.get_meta("emis_scale", 1.0))
		var base_c: Color = mm.get_meta("base_emis_c", Color(0, 0, 0))
		if a > 0.01:
			mm.emission_enabled = true
			mm.emission = base_c.lerp(Color(1.0, 0.94, 0.86), 0.45)
			mm.emission_energy_multiplier = e + 0.3 * a
		else:
			mm.emission_enabled = e > 0.0
			mm.emission = base_c
			mm.emission_energy_multiplier = e

static func set_flash(mats: Array, on: bool) -> void:
	set_hit_tint(mats, 0.3 if on else 0.0)

# 5.4: slight per-instance colour and roughness jitter so a wave of enemies isn't identical clones
static func jitter_mats(mats: Array, seed_v: float, amt: float = 0.07) -> void:
	var i: int = 0
	for m in mats:
		i += 1
		if m == null or not is_instance_valid(m):
			continue
		if m is ShaderMaterial:
			var sh: ShaderMaterial = m
			if float(sh.get_meta("base_emis_e", 0.0)) > 0.5:
				continue
			var c0: Color = sh.get_meta("base_tint", Color(0.5, 0.5, 0.5, 1.0))
			var h1s: float = _hash2(int(seed_v * 997.0) + i * 17, i, 3)
			var h2s: float = _hash2(int(seed_v * 733.0) + i * 29, i, 5)
			var ks: float = 1.0 + (h1s - 0.5) * 2.0 * amt
			var warms: float = (h2s - 0.5) * 2.0 * amt * 0.5
			sh.set_shader_parameter("tint", Color(clamp(c0.r * ks + warms, 0.0, 1.0), clamp(c0.g * ks, 0.0, 1.0), clamp(c0.b * ks - warms, 0.0, 1.0), c0.a))
			var r0: float = float(sh.get_meta("base_rough", 0.6))
			sh.set_shader_parameter("rough", clamp(r0 + (h2s - 0.5) * 0.14, 0.08, 1.0))
			continue
		if not (m is StandardMaterial3D):
			continue
		var sm: StandardMaterial3D = m
		if sm.emission_enabled and sm.emission_energy_multiplier > 0.05:
			continue
		var c: Color = sm.albedo_color
		var h1: float = _hash2(int(seed_v * 997.0) + i * 17, i, 3)
		var h2: float = _hash2(int(seed_v * 733.0) + i * 29, i, 5)
		var k: float = 1.0 + (h1 - 0.5) * 2.0 * amt
		var warm: float = (h2 - 0.5) * 2.0 * amt * 0.5
		sm.albedo_color = Color(clamp(c.r * k + warm, 0.0, 1.0), clamp(c.g * k, 0.0, 1.0), clamp(c.b * k - warm, 0.0, 1.0), c.a)
		sm.roughness = clamp(sm.roughness + (h2 - 0.5) * 0.14, 0.08, 1.0)

static func set_alpha(mats: Array, alpha: float) -> void:
	for m in mats:
		if m == null or not is_instance_valid(m):
			continue
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("alpha", clamp(alpha, 0.0, 1.0))
			continue
		if not (m is StandardMaterial3D):
			continue
		var mm: StandardMaterial3D = m
		if alpha < 0.999:
			mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		else:
			mm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		var c: Color = mm.albedo_color
		c.a = alpha
		mm.albedo_color = c

static func _attach(parent: Node3D, mesh: Mesh, m: Material, pos: Vector3) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi

static func add_box(parent: Node3D, size: Vector3, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	return _attach(parent, mesh, m, pos)

static func add_sphere(parent: Node3D, radius: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	return _attach(parent, mesh, m, pos)

static func add_cyl(parent: Node3D, top_r: float, bot_r: float, height: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bot_r
	mesh.height = height
	mesh.radial_segments = 12
	return _attach(parent, mesh, m, pos)

static func add_cone(parent: Node3D, radius: float, height: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	return _attach(parent, mesh, m, pos)

static func add_quad(parent: Node3D, size: Vector2, m: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size
	var mi: MeshInstance3D = _attach(parent, mesh, m, pos)
	mi.rotation_degrees = rot_deg
	return mi

static func add_torus(parent: Node3D, inner_r: float, outer_r: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var mesh: TorusMesh = TorusMesh.new()
	mesh.inner_radius = inner_r
	mesh.outer_radius = outer_r
	mesh.rings = 24
	mesh.ring_segments = 8
	return _attach(parent, mesh, m, pos)

static func sprite_core_add(hips: Node3D, m_glow: Material) -> void:
	add_sphere(hips, 0.055, m_glow, Vector3(0, 0.12, 0.18))

static func add_blob(root: Node3D, size: float = 1.5, alpha: float = 0.42) -> MeshInstance3D:
	var m: StandardMaterial3D = mat(Color(0, 0, 0, 1), Color(0, 0, 0), 0.0, 1.0, 0.0, alpha, true)
	m.no_depth_test = false
	if _blob_tex == null and ResourceLoader.exists("res://textures/shadow_blob.png"):
		_blob_tex = load("res://textures/shadow_blob.png")
	if _blob_tex != null:
		m.albedo_texture = _blob_tex
		m.albedo_color = Color(0, 0, 0, alpha)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var mi: MeshInstance3D = add_quad(root, Vector2(size, size), m, Vector3(0, 0.04, 0), Vector3(-90, 0, 0))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_outline", true)
	return mi

# Generic armored humanoid (hunter / shadow / boss base).
static func _humanoid(body_col: Color, armor_col: Color, glow_col: Color, cape_col: Color, glow_e: float, blob: bool, fade_all: bool = false) -> Dictionary:
	var root: Node3D = Node3D.new()
	var m_body: Material = mat_surf(body_col, 2, 0.88, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.16, 0.30, 0.30, 1.0, fade_all)
	var m_armor: Material = mat_surf(armor_col, 0, 0.30, 0.55, 0.0, Color(0, 0, 0), 1.0, 0.34, 0.75, 0.80, 1.0, fade_all, "metal_armor", 1.6)
	var m_dark: Material = mat_surf(Color(0.05, 0.06, 0.09), 1, 0.78, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.28, 0.35, 0.35, 1.0, fade_all, "leather", 1.8)
	var m_cape: Material = mat_surf(cape_col, 1, 0.98, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.30, 0.30, 0.30, 1.0, true, "cloth", 1.4)
	var m_glow: StandardMaterial3D = mat(glow_col, glow_col, glow_e, 0.25, 0.0, 1.0, true)
	var m_blade: Material = mat_surf(Color(0.72, 0.82, 0.94), 0, 0.20, 0.8, 1.2, glow_col, 1.0, 0.30, 0.95, 0.90, 1.0, fade_all, "weapon_steel", 1.8)
	var mats: Array = [m_body, m_armor, m_dark, m_cape, m_blade]

	var hips: Node3D = Node3D.new()
	hips.position = Vector3(0, 0.92, 0)
	root.add_child(hips)

	add_box(hips, Vector3(0.62, 0.58, 0.34), m_armor, Vector3(0, 0.32, 0))
	add_box(hips, Vector3(0.12, 0.32, 0.03), m_glow, Vector3(0, 0.36, 0.18))
	add_box(hips, Vector3(0.66, 0.1, 0.37), m_dark, Vector3(0, 0.03, 0))
	add_box(hips, Vector3(0.22, 0.15, 0.32), m_armor, Vector3(-0.43, 0.56, 0))
	add_box(hips, Vector3(0.22, 0.15, 0.32), m_armor, Vector3(0.43, 0.56, 0))
	var cape_mi: MeshInstance3D = add_box(hips, Vector3(0.62, 0.86, 0.04), m_cape, Vector3(0, 0.2, -0.21))
	add_box(hips, Vector3(0.3, 0.14, 0.12), m_dark, Vector3(0, 0.62, 0.14))
	sprite_core_add(hips, m_glow)
	add_box(hips, Vector3(0.2, 0.045, 0.2), m_glow, Vector3(-0.43, 0.645, 0))
	add_box(hips, Vector3(0.2, 0.045, 0.2), m_glow, Vector3(0.43, 0.645, 0))

	var head: Node3D = Node3D.new()
	head.position = Vector3(0, 0.64, 0)
	hips.add_child(head)
	add_sphere(head, 0.19, m_body, Vector3(0, 0.06, 0))
	var hair: MeshInstance3D = add_sphere(head, 0.205, m_dark, Vector3(0, 0.14, -0.02))
	hair.scale = Vector3(1.0, 0.72, 1.0)
	add_box(head, Vector3(0.055, 0.035, 0.03), m_glow, Vector3(-0.075, 0.07, 0.17))
	add_box(head, Vector3(0.055, 0.035, 0.03), m_glow, Vector3(0.075, 0.07, 0.17))

	# 4.1: two-segment arms. The shoulder keeps the name arm_l/arm_r so every
	# existing pose still drives the whole limb; fore_l/fore_r is the new elbow.
	var arm_l: Node3D = Node3D.new()
	arm_l.position = Vector3(-0.44, 0.5, 0)
	hips.add_child(arm_l)
	add_box(arm_l, Vector3(0.15, 0.24, 0.15), m_body, Vector3(0, -0.12, 0))
	var fore_l: Node3D = Node3D.new()
	fore_l.position = Vector3(0, -0.24, 0)
	arm_l.add_child(fore_l)
	add_box(fore_l, Vector3(0.14, 0.24, 0.14), m_body, Vector3(0, -0.12, 0))
	add_box(fore_l, Vector3(0.13, 0.12, 0.13), m_dark, Vector3(0, -0.26, 0))

	var arm_r: Node3D = Node3D.new()
	arm_r.position = Vector3(0.44, 0.5, 0)
	hips.add_child(arm_r)
	add_box(arm_r, Vector3(0.15, 0.24, 0.15), m_body, Vector3(0, -0.12, 0))
	var fore_r: Node3D = Node3D.new()
	fore_r.position = Vector3(0, -0.24, 0)
	arm_r.add_child(fore_r)
	add_box(fore_r, Vector3(0.14, 0.24, 0.14), m_body, Vector3(0, -0.12, 0))
	add_box(fore_r, Vector3(0.13, 0.12, 0.13), m_dark, Vector3(0, -0.26, 0))

	var weapon: Node3D = Node3D.new()
	# on the forearm now, so the blade follows the wrist
	weapon.position = Vector3(0, -0.26, 0.05)
	weapon.rotation_degrees = Vector3(-55, 0, 0)
	fore_r.add_child(weapon)
	add_box(weapon, Vector3(0.06, 0.1, 1.05), m_blade, Vector3(0, 0, 0.52))
	add_box(weapon, Vector3(0.025, 0.12, 1.0), m_glow, Vector3(0, 0, 0.52))
	add_box(weapon, Vector3(0.3, 0.08, 0.07), m_dark, Vector3(0, 0, 0.02))
	add_box(weapon, Vector3(0.07, 0.07, 0.26), m_dark, Vector3(0, 0, -0.12))

	# 4.1: two-segment legs. leg_l/leg_r is still the hip; shin_l/shin_r the knee.
	var leg_l: Node3D = Node3D.new()
	leg_l.position = Vector3(-0.17, 0, 0)
	hips.add_child(leg_l)
	add_box(leg_l, Vector3(0.2, 0.41, 0.22), m_dark, Vector3(0, -0.205, 0))
	var shin_l: Node3D = Node3D.new()
	shin_l.position = Vector3(0, -0.41, 0)
	leg_l.add_child(shin_l)
	add_box(shin_l, Vector3(0.18, 0.41, 0.20), m_dark, Vector3(0, -0.205, 0))
	add_box(shin_l, Vector3(0.22, 0.12, 0.3), m_body, Vector3(0, -0.45, 0.04))

	var leg_r: Node3D = Node3D.new()
	leg_r.position = Vector3(0.17, 0, 0)
	hips.add_child(leg_r)
	add_box(leg_r, Vector3(0.2, 0.41, 0.22), m_dark, Vector3(0, -0.205, 0))
	var shin_r: Node3D = Node3D.new()
	shin_r.position = Vector3(0, -0.41, 0)
	leg_r.add_child(shin_r)
	add_box(shin_r, Vector3(0.18, 0.41, 0.20), m_dark, Vector3(0, -0.205, 0))
	add_box(shin_r, Vector3(0.22, 0.12, 0.3), m_body, Vector3(0, -0.45, 0.04))

	var blob_mi = null
	if blob:
		blob_mi = add_blob(root, 1.5, 0.42)

	return {
		"root": root, "hips": hips, "head": head,
		"arm_l": arm_l, "arm_r": arm_r, "leg_l": leg_l, "leg_r": leg_r,
		"fore_l": fore_l, "fore_r": fore_r, "shin_l": shin_l, "shin_r": shin_r,
		"weapon": weapon, "mats": mats, "glow": m_glow,
		"cape": cape_mi, "blob": blob_mi,
		"height": 1.85
	}

static func build_hunter(glow_col: Color = Color(0.35, 0.9, 1.0), weapon_kind: String = "worn") -> Dictionary:
	var d: Dictionary = _humanoid(Color(0.72, 0.62, 0.54), Color(0.1, 0.13, 0.2), glow_col, Color(0.06, 0.08, 0.14), 2.2, true, true)
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var mats: Array = d["mats"]
	var m_armor: Material = mats[1]
	var m_dark: Material = mats[2]
	var m_cape: Material = mats[3]
	var m_glow: StandardMaterial3D = d["glow"]
	var m_gold: StandardMaterial3D = mat(Color(0.85, 0.7, 0.38), Color(0.85, 0.7, 0.38), 0.8, 0.35, 0.6)
	mats.append(m_gold)
	# pauldrons: layered shoulder plates with a glowing edge
	for s in [-1.0, 1.0]:
		var pl: MeshInstance3D = add_sphere(hips, 0.17, m_armor, Vector3(0.47 * s, 0.6, 0.0))
		pl.scale = Vector3(1.15, 0.72, 1.05)
		add_box(hips, Vector3(0.2, 0.035, 0.2), m_gold, Vector3(0.47 * s, 0.69, 0.0))
		add_box(hips, Vector3(0.06, 0.2, 0.06), m_glow, Vector3(0.56 * s, 0.56, 0.0))
	# high collar and coat tails
	add_box(hips, Vector3(0.46, 0.12, 0.3), m_dark, Vector3(0, 0.66, -0.02))
	add_box(hips, Vector3(0.16, 0.6, 0.05), m_cape, Vector3(-0.2, -0.12, -0.26))
	add_box(hips, Vector3(0.16, 0.6, 0.05), m_cape, Vector3(0.2, -0.12, -0.26))
	# chest emblem and sash
	add_box(hips, Vector3(0.09, 0.09, 0.03), m_gold, Vector3(0, 0.5, 0.185))
	add_box(hips, Vector3(0.3, 0.05, 0.04), m_gold, Vector3(0, 0.14, 0.18))
	# crest
	add_box(head, Vector3(0.02, 0.12, 0.24), m_dark, Vector3(0, 0.26, -0.02))
	# knee guards
	if d.has("leg_l") and d.has("leg_r"):
		add_box(d["leg_l"], Vector3(0.22, 0.14, 0.26), m_armor, Vector3(0, -0.34, 0.02))
		add_box(d["leg_r"], Vector3(0.22, 0.14, 0.26), m_armor, Vector3(0, -0.34, 0.02))
	# 3.5: the hunter carries the dagger of his current gear tier
	build_weapon_visual(d["weapon"], weapon_kind, mats[4], m_glow, m_dark, m_gold)
	add_outlines(d["root"], 0.014)
	return d

# 3.5: manhwa-faithful weapon shapes (original primitives, no copied assets).
static func build_weapon_visual(parent: Node3D, kind: String, m_blade: Material, m_glow: Material, m_dark: Material, m_gold: Material) -> void:
	if parent == null:
		return
	for c in parent.get_children():
		c.queue_free()
	parent.scale = Vector3.ONE
	parent.rotation_degrees = Vector3(-55, 0, 0)
	if kind == "kasaka":
		# Kasaka's Venom Fang: a curved green fang
		var m_v: StandardMaterial3D = mat(Color(0.32, 0.62, 0.25), Color(0.5, 1.0, 0.36), 1.7, 0.3, 0.2, 1.0, true)
		add_box(parent, Vector3(0.07, 0.09, 0.22), m_dark, Vector3(0, 0, 0.1))
		var b1: MeshInstance3D = add_box(parent, Vector3(0.08, 0.06, 0.44), m_v, Vector3(0, 0.01, 0.42))
		b1.rotation_degrees = Vector3(0, 6, 0)
		var b2: MeshInstance3D = add_box(parent, Vector3(0.065, 0.05, 0.3), m_v, Vector3(0.03, 0.03, 0.76))
		b2.rotation_degrees = Vector3(0, 18, 0)
		add_cone(parent, 0.045, 0.22, m_v, Vector3(0.1, 0.05, 0.98)).rotation_degrees = Vector3(0, 34, 0)
		add_box(parent, Vector3(0.028, 0.03, 0.5), m_glow, Vector3(0.01, 0.02, 0.5))
	elif kind == "knight":
		# Knight Killer: a black serrated dagger
		var m_k: StandardMaterial3D = mat(Color(0.1, 0.1, 0.13), Color(0.45, 0.5, 0.62), 0.9, 0.3, 0.8)
		add_box(parent, Vector3(0.065, 0.075, 0.24), m_dark, Vector3(0, 0, 0.1))
		add_box(parent, Vector3(0.24, 0.055, 0.05), m_gold, Vector3(0, 0, 0.24))
		add_box(parent, Vector3(0.06, 0.04, 0.6), m_k, Vector3(0, 0, 0.56))
		for i in range(4):
			add_cone(parent, 0.028, 0.1, m_k, Vector3(0.045, 0, 0.4 + float(i) * 0.13)).rotation_degrees = Vector3(0, 0, -90)
		add_cone(parent, 0.04, 0.18, m_k, Vector3(0, 0, 0.94))
		add_box(parent, Vector3(0.02, 0.024, 0.58), m_glow, Vector3(0, 0.02, 0.56))
	elif kind == "baruka":
		# Baruka's Dagger: a pale ice shard blade
		var m_i: StandardMaterial3D = mat(Color(0.72, 0.9, 1.0), Color(0.6, 0.9, 1.0), 1.8, 0.2, 0.1, 1.0, true)
		add_box(parent, Vector3(0.065, 0.075, 0.2), m_dark, Vector3(0, 0, 0.08))
		add_box(parent, Vector3(0.2, 0.05, 0.05), m_i, Vector3(0, 0, 0.2))
		add_box(parent, Vector3(0.075, 0.045, 0.46), m_i, Vector3(0, 0, 0.44))
		add_box(parent, Vector3(0.05, 0.035, 0.3), m_i, Vector3(0.02, 0, 0.78)).rotation_degrees = Vector3(0, 12, 0)
		add_cone(parent, 0.04, 0.2, m_i, Vector3(0.06, 0, 0.98)).rotation_degrees = Vector3(0, 22, 0)
		add_box(parent, Vector3(0.02, 0.026, 0.7), m_glow, Vector3(0, 0.015, 0.52))
	elif kind == "demon":
		# the Demon King's twin daggers: dark purple-red curved blades
		var m_d: StandardMaterial3D = mat(Color(0.16, 0.05, 0.18), Color(0.75, 0.25, 0.95), 1.6, 0.25, 0.5)
		add_box(parent, Vector3(0.06, 0.07, 0.2), m_dark, Vector3(0, 0, 0.08))
		add_box(parent, Vector3(0.26, 0.05, 0.05), m_gold, Vector3(0, 0, 0.2))
		var bl: MeshInstance3D = add_box(parent, Vector3(0.07, 0.045, 0.52), m_d, Vector3(0.02, 0, 0.48))
		bl.rotation_degrees = Vector3(0, -8, 0)
		add_box(parent, Vector3(0.06, 0.04, 0.26), m_d, Vector3(-0.03, 0, 0.84)).rotation_degrees = Vector3(0, -24, 0)
		add_box(parent, Vector3(0.022, 0.028, 0.78), m_glow, Vector3(0.01, 0.015, 0.56))
		var bl2: MeshInstance3D = add_box(parent, Vector3(0.05, 0.04, 0.5), m_d, Vector3(0.05, 0.02, 0.46))
		bl2.rotation_degrees = Vector3(0, 14, 0)
		add_box(parent, Vector3(0.018, 0.024, 0.66), m_glow, Vector3(0.07, 0.03, 0.54))
	elif kind == "kamish":
		# Kamish's Wrath: a long blue-white fang blade with a crimson edge
		var m_kw: StandardMaterial3D = mat(Color(0.52, 0.66, 0.86), Color(0.45, 0.75, 1.0), 2.0, 0.2, 0.7)
		var m_red: StandardMaterial3D = mat(Color(0.75, 0.14, 0.14), Color(1.0, 0.25, 0.2), 1.8, 0.3, 0.2)
		add_box(parent, Vector3(0.07, 0.08, 0.26), m_dark, Vector3(0, 0, 0.1))
		add_box(parent, Vector3(0.32, 0.06, 0.06), m_gold, Vector3(0, 0, 0.26))
		add_box(parent, Vector3(0.1, 0.05, 0.76), m_kw, Vector3(0, 0.01, 0.64))
		var tip: MeshInstance3D = add_cone(parent, 0.07, 0.36, m_kw, Vector3(0, 0.01, 1.2))
		tip.rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.025, 0.03, 1.02), m_red, Vector3(0.055, 0.02, 0.66))
		add_box(parent, Vector3(0.02, 0.026, 0.92), m_glow, Vector3(-0.05, 0.02, 0.64))
	elif kind == "igris":
		# Igris's greatsword: long red-black blade
		var m_is: StandardMaterial3D = mat(Color(0.16, 0.05, 0.06), Color(1.0, 0.2, 0.18), 1.8, 0.25, 0.6)
		add_box(parent, Vector3(0.06, 0.07, 0.4), m_dark, Vector3(0, 0, 0.16))
		add_box(parent, Vector3(0.44, 0.07, 0.08), m_gold, Vector3(0, 0, 0.4))
		add_box(parent, Vector3(0.12, 0.05, 1.2), m_is, Vector3(0, 0, 1.04))
		add_cone(parent, 0.08, 0.34, m_is, Vector3(0, 0, 1.8)).rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.028, 0.03, 1.24), m_glow, Vector3(0, 0.02, 1.04))
	elif kind == "claw":
		# Beru's claws: three long dark talons
		var m_cl: StandardMaterial3D = mat(Color(0.1, 0.04, 0.05), Color(0.95, 0.2, 0.2), 1.6, 0.3, 0.4)
		for i in range(3):
			var off: float = (float(i) - 1.0) * 0.1
			add_box(parent, Vector3(0.05, 0.05, 0.42), m_cl, Vector3(off, 0, 0.2))
			add_cone(parent, 0.045, 0.3, m_cl, Vector3(off, 0, 0.56)).rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.3, 0.07, 0.1), m_dark, Vector3(0, 0, -0.02))
	else:
		# worn iron dagger: short plain steel blade
		add_box(parent, Vector3(0.055, 0.065, 0.2), m_dark, Vector3(0, 0, 0.08))
		add_box(parent, Vector3(0.055, 0.05, 0.52), m_blade, Vector3(0, 0, 0.44))
		add_cone(parent, 0.035, 0.16, m_blade, Vector3(0, 0, 0.78)).rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.018, 0.022, 0.5), m_glow, Vector3(0, 0.01, 0.44))

# Lobby NPCs (original, built from the same primitives).
static func build_npc(kind: String) -> Dictionary:
	# 5.4: hub background figures are dark near-silhouettes with one dim accent colour each
	var d: Dictionary
	if kind == "keeper":
		d = _humanoid(Color(0.14, 0.155, 0.18), Color(0.075, 0.095, 0.14), Color(0.34, 0.62, 0.78), Color(0.03, 0.045, 0.085), 0.95, true)
		var hips: Node3D = d["hips"]
		var mats: Array = d["mats"]
		var m_armor: Material = mats[1]
		var m_dark: Material = mats[2]
		var m_glow: StandardMaterial3D = d["glow"]
		for s in [-1.0, 1.0]:
			var pl: MeshInstance3D = add_sphere(hips, 0.19, m_armor, Vector3(0.47 * s, 0.62, 0.0))
			pl.scale = Vector3(1.2, 0.75, 1.1)
		add_box(hips, Vector3(0.54, 0.7, 0.06), mats[3], Vector3(0, 0.12, -0.24))
		var arm_r: Node3D = d["arm_r"]
		add_cyl(arm_r, 0.035, 0.035, 2.3, m_dark, Vector3(0.05, -0.1, 0.12))
		add_cone(arm_r, 0.11, 0.42, m_glow, Vector3(0.05, 1.2, 0.12))
		add_box(arm_r, Vector3(0.3, 0.05, 0.05), m_glow, Vector3(0.05, 0.92, 0.12))
		(d["weapon"] as Node3D).visible = false
		(d["root"] as Node3D).scale = Vector3(0.94, 0.94, 0.94)
	elif kind == "staff":
		d = _humanoid(Color(0.135, 0.145, 0.17), Color(0.085, 0.1, 0.15), Color(0.68, 0.56, 0.32), Color(0.045, 0.055, 0.12), 0.9, true)
		var head2: Node3D = d["head"]
		var mats2: Array = d["mats"]
		var hood: MeshInstance3D = add_sphere(head2, 0.24, mats2[3], Vector3(0, 0.1, -0.03))
		hood.scale = Vector3(1.0, 0.95, 1.05)
		add_box(d["arm_l"], Vector3(0.34, 0.44, 0.08), mats2[1], Vector3(0, -0.46, 0.14))
		(d["weapon"] as Node3D).visible = false
		(d["root"] as Node3D).scale = Vector3(0.92, 0.92, 0.92)
	elif kind == "envoy":
		d = _humanoid(Color(0.07, 0.07, 0.11), Color(0.06, 0.065, 0.11), Color(0.55, 0.45, 0.82), Color(0.025, 0.028, 0.05), 1.1, true)
		var hips3: Node3D = d["hips"]
		var head3: Node3D = d["head"]
		var mats3: Array = d["mats"]
		var m_glow3: StandardMaterial3D = d["glow"]
		add_cone(head3, 0.09, 0.4, m_glow3, Vector3(0, 0.44, 0))
		var hl: MeshInstance3D = add_cone(head3, 0.06, 0.3, m_glow3, Vector3(-0.14, 0.36, 0))
		hl.rotation_degrees = Vector3(0, 0, 26)
		var hr: MeshInstance3D = add_cone(head3, 0.06, 0.3, m_glow3, Vector3(0.14, 0.36, 0))
		hr.rotation_degrees = Vector3(0, 0, -26)
		add_box(hips3, Vector3(0.7, 1.0, 0.05), mats3[3], Vector3(0, 0.0, -0.24))
		(d["weapon"] as Node3D).visible = false
		(d["root"] as Node3D).scale = Vector3(0.92, 0.98, 0.92)
	else:
		# 7.11: each hub hunter is visibly its own class (swordswoman, ranger, mage, spear)
		var gc: Color = Color(0.38, 0.55, 0.5)
		var ac: Color = Color(0.08, 0.11, 0.16)
		var cc: Color = Color(0.05, 0.06, 0.1)
		var set_a: String = "metal_armor"
		var set_c: String = "cloth"
		if kind == "hunter_b":
			gc = Color(0.62, 0.42, 0.32)
			ac = Color(0.14, 0.24, 0.18)
			cc = Color(0.08, 0.16, 0.1)
			set_a = "leather_v2"
			set_c = "cloth_v2"
		elif kind == "hunter_c":
			gc = Color(0.46, 0.4, 0.64)
			ac = Color(0.3, 0.18, 0.48)
			cc = Color(0.1, 0.07, 0.2)
			set_a = "arcane_cloth"
			set_c = "shadow_silk"
		elif kind == "hunter_d":
			gc = Color(0.85, 0.55, 0.35)
			ac = Color(0.36, 0.2, 0.14)
			cc = Color(0.24, 0.1, 0.08)
			set_a = "crimson_plate"
			set_c = "leather_v2"
		d = _humanoid(Color(0.13, 0.14, 0.17), ac, gc, cc, 0.9, true)
		var hips4: Node3D = d["hips"]
		var head4: Node3D = d["head"]
		var mats4: Array = d["mats"]
		_register_mat(mats4[1], set_a)
		_register_mat(mats4[3], set_c)
		add_box(hips4, Vector3(0.3, 0.6, 0.05), mats4[3], Vector3(0, -0.1, -0.26))
		var pl2: MeshInstance3D = add_sphere(hips4, 0.16, mats4[1], Vector3(0.46, 0.6, 0.0))
		pl2.scale = Vector3(1.1, 0.7, 1.0)
		var wk4: Node3D = d["weapon"]
		if kind == "hunter_b":
			# hooded ranger with a bow and quiver
			var hd4: MeshInstance3D = add_sphere(head4, 0.25, mats4[3], Vector3(0, 0.12, -0.05))
			hd4.scale = Vector3(1.05, 0.95, 1.1)
			wk4.visible = false
			var bow4: MeshInstance3D = add_torus(d["fore_l"], 0.22, 0.26, mats4[2], Vector3(0, -0.24, 0.18))
			bow4.rotation_degrees = Vector3(0, 0, 90)
			bow4.scale = Vector3(0.7, 1.3, 0.7)
			add_box(d["fore_l"], Vector3(0.012, 0.56, 0.012), d["glow"], Vector3(0, -0.24, 0.06))
			add_cyl(hips4, 0.08, 0.07, 0.6, mats4[2], Vector3(0.24, 0.34, -0.26)).rotation_degrees = Vector3(0, 0, -20)
		elif kind == "hunter_c":
			# mage with a long robe and staff orb
			add_cyl(hips4, 0.3, 0.44, 0.95, mats4[1], Vector3(0, -0.44, 0))
			var hood4: MeshInstance3D = add_sphere(head4, 0.27, mats4[3], Vector3(0, 0.14, -0.04))
			hood4.scale = Vector3(1.05, 1.15, 1.05)
			build_weapon_class(wk4, "spear", mats4[4], d["glow"], mats4[2], mats4[1])
			add_sphere(wk4, 0.13, d["glow"], Vector3(0, 1.1, 0))
		elif kind == "hunter_d":
			# greatsword knight with crest
			build_weapon_class(wk4, "longsword", mats4[4], d["glow"], mats4[2], mats4[1])
			wk4.scale = Vector3(1.25, 1.25, 1.25)
			add_cone(head4, 0.06, 0.34, d["glow"], Vector3(0, 0.44, -0.02))
		else:
			# swordswoman with ponytail
			var tail4: MeshInstance3D = add_cone(head4, 0.1, 0.62, mats4[2], Vector3(0, 0.06, -0.3))
			tail4.rotation_degrees = Vector3(-115, 0, 0)
		(d["root"] as Node3D).scale = Vector3(0.92, 0.92, 0.92)
	return d

# The Shadow Monarch silhouette that appears over a boss ARISE.
static func build_monarch() -> Dictionary:
	var d: Dictionary = _humanoid(Color(0.07, 0.05, 0.12), Color(0.1, 0.07, 0.18), Color(0.62, 0.36, 1.0), Color(0.03, 0.02, 0.05), 3.0, false, true)
	var root: Node3D = d["root"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var mats: Array = d["mats"]
	var m_armor: Material = mats[1]
	var m_cape: Material = mats[3]
	var m_glow: StandardMaterial3D = d["glow"]
	root.scale = Vector3(1.55, 1.62, 1.55)
	add_cone(head, 0.1, 0.5, m_glow, Vector3(0, 0.5, 0))
	var cl: MeshInstance3D = add_cone(head, 0.07, 0.36, m_glow, Vector3(-0.15, 0.42, 0))
	cl.rotation_degrees = Vector3(0, 0, 30)
	var cr: MeshInstance3D = add_cone(head, 0.07, 0.36, m_glow, Vector3(0.15, 0.42, 0))
	cr.rotation_degrees = Vector3(0, 0, -30)
	add_box(hips, Vector3(1.15, 1.25, 0.06), m_cape, Vector3(0, 0.05, -0.3))
	add_box(hips, Vector3(0.34, 0.36, 0.06), m_cape, Vector3(-0.42, -0.66, -0.3))
	add_box(hips, Vector3(0.34, 0.36, 0.06), m_cape, Vector3(0.42, -0.66, -0.3))
	for s in [-1.0, 1.0]:
		var sp: MeshInstance3D = add_cone(hips, 0.11, 0.44, m_armor, Vector3(0.5 * s, 0.78, 0.0))
		sp.rotation_degrees = Vector3(0, 0, 22.0 * s)
	add_sphere(hips, 0.13, m_glow, Vector3(0, 0.42, 0.2))
	return d

static func make_label(parent: Node3D, txt: String, pos: Vector3, size: float = 0.012, col: Color = Color(0.8, 0.95, 1.0)) -> Label3D:
	var l: Label3D = Label3D.new()
	l.text = txt
	l.position = pos
	l.pixel_size = size
	l.font = Lang.serif_font()
	l.font_size = 48
	l.modulate = col
	l.outline_size = 10
	l.outline_modulate = Color(0.02, 0.03, 0.06, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	l.render_priority = 1
	parent.add_child(l)
	return l

# Compact billboard name plate with a dark pill backing (hub NPC names, gate rank badges).
static func make_pill(parent: Node3D, txt: String, pos: Vector3, size: float = 0.0052, col: Color = Color(0.9, 0.97, 1.0)) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.position = pos
	parent.add_child(root)
	var tw: float = float(txt.length()) * 48.0 * 0.68 * size + 0.26
	var pm: StandardMaterial3D = StandardMaterial3D.new()
	pm.albedo_color = Color(0.02, 0.03, 0.06, 0.78)
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	pm.no_depth_test = true
	pm.render_priority = 2
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(tw, 48.0 * size * 1.55 + 0.05)
	var quad: MeshInstance3D = MeshInstance3D.new()
	quad.mesh = qm
	quad.material_override = pm
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(quad)
	var l: Label3D = make_label(root, txt, Vector3.ZERO, size, col)
	l.no_depth_test = true
	l.render_priority = 3
	l.outline_size = 4
	l.outline_modulate = Color(0.0, 0.0, 0.0, 0.55)
	return {"root": root, "label": l, "quad": quad, "mat": pm}

static func build_shadow(glow_col: Color = Color(0.3, 0.85, 1.0), variant: int = 0, tier: int = 1) -> Dictionary:
	var d: Dictionary = _humanoid(Color(0.06, 0.05, 0.1), Color(0.09, 0.07, 0.14), glow_col, Color(0.02, 0.02, 0.04), 2.6, true)
	var root: Node3D = d["root"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var m_edge: StandardMaterial3D = mat(glow_col, glow_col, 2.4, 0.25, 0.0, 1.0, true)
	var m_dark: StandardMaterial3D = mat(Color(0.04, 0.04, 0.07), Color(0, 0, 0), 0.0, 0.6, 0.4)
	(d["mats"] as Array).append(m_edge)
	(d["mats"] as Array).append(m_dark)
	if variant == 1:
		# Ice warden shade: frost horns and shoulder shards
		var hl: MeshInstance3D = add_cone(head, 0.06, 0.34, m_edge, Vector3(-0.14, 0.3, -0.02))
		hl.rotation_degrees = Vector3(0, 0, 28)
		var hr: MeshInstance3D = add_cone(head, 0.06, 0.34, m_edge, Vector3(0.14, 0.3, -0.02))
		hr.rotation_degrees = Vector3(0, 0, -28)
		for k in range(3):
			var sa: float = (float(k) - 1.0) * 0.5
			var sp: MeshInstance3D = add_cone(hips, 0.07, 0.36, m_edge, Vector3(sin(sa) * 0.4, 0.66, -0.2))
			sp.rotation_degrees = Vector3(-24, 0, -sin(sa) * 34)
	elif variant == 2:
		# Behemoth shade: broad rock shoulders and back spikes
		var m_rock: StandardMaterial3D = mat(Color(0.14, 0.11, 0.1), Color(0, 0, 0), 0.0, 0.65, 0.35)
		(d["mats"] as Array).append(m_rock)
		add_box(hips, Vector3(0.86, 0.16, 0.4), m_rock, Vector3(0, 0.62, -0.02))
		for i in range(3):
			var bs: MeshInstance3D = add_cone(hips, 0.09, 0.38, m_rock, Vector3((float(i) - 1.0) * 0.24, 0.74, -0.26))
			bs.rotation_degrees = Vector3(-32, 0, 0)
		add_box(d["arm_r"], Vector3(0.26, 0.26, 0.26), m_rock, Vector3(0, -0.56, 0))
		add_box(d["arm_l"], Vector3(0.26, 0.26, 0.26), m_rock, Vector3(0, -0.56, 0))
		root.scale = Vector3(1.12, 1.12, 1.12)
	elif variant == 3:
		# Echo shade: hooded wraith, no running legs, orbiting shards
		(d["leg_l"] as Node3D).visible = false
		(d["leg_r"] as Node3D).visible = false
		var hood: MeshInstance3D = add_sphere(head, 0.24, m_dark, Vector3(0, 0.1, -0.03))
		hood.scale = Vector3(1.0, 0.95, 1.05)
		for i in range(3):
			var sa2: float = float(i) / 3.0 * TAU
			var shard: MeshInstance3D = add_box(root, Vector3(0.08, 0.4, 0.05), m_edge, Vector3(cos(sa2) * 0.68, 1.5 + float(i) * 0.2, sin(sa2) * 0.68))
			shard.rotation_degrees = Vector3(0, rad_to_deg(sa2), 18)
		hips.position.y = 1.12
		(d["hips"] as Node3D).position.y = 1.12
		root.scale = Vector3(1.0, 1.08, 1.0)
		d["float"] = true
	elif variant == 4:
		# Storm sovereign shade: halo and wing slabs
		var halo: MeshInstance3D = add_torus(head, 0.24, 0.29, m_edge, Vector3(0, 0.34, -0.12))
		halo.rotation_degrees = Vector3(90, 0, 0)
		var wl: MeshInstance3D = add_box(hips, Vector3(0.66, 0.06, 0.3), m_edge, Vector3(-0.6, 0.6, -0.1))
		wl.rotation_degrees = Vector3(0, 0, 28)
		var wr: MeshInstance3D = add_box(hips, Vector3(0.66, 0.06, 0.3), m_edge, Vector3(0.6, 0.6, -0.1))
		wr.rotation_degrees = Vector3(0, 0, -28)
		(d["weapon"] as Node3D).scale = Vector3(1.2, 1.2, 1.2)
	elif variant == 5:
		# Monarch shade: crown and chest core
		var crown: MeshInstance3D = add_cone(head, 0.08, 0.44, m_dark, Vector3(0, 0.44, 0))
		crown.rotation_degrees = Vector3.ZERO
		var kl: MeshInstance3D = add_cone(head, 0.06, 0.32, m_dark, Vector3(-0.16, 0.32, 0))
		kl.rotation_degrees = Vector3(0, 0, 26)
		var kr: MeshInstance3D = add_cone(head, 0.06, 0.32, m_dark, Vector3(0.16, 0.32, 0))
		kr.rotation_degrees = Vector3(0, 0, -26)
		add_sphere(hips, 0.15, m_edge, Vector3(0, 0.42, 0.2))
		root.scale = Vector3(1.1, 1.1, 1.1)
	var tsc: float = 1.0 + 0.045 * float(clamp(tier - 1, 0, 6))
	root.scale = root.scale * tsc
	add_outlines(d["root"], 0.016)
	return d

static func build_boss(glow_col: Color = Color(1.0, 0.25, 0.2)) -> Dictionary:
	var d: Dictionary = _humanoid(Color(0.16, 0.14, 0.18), Color(0.2, 0.08, 0.08), glow_col, Color(0.25, 0.03, 0.05), 2.6, true)
	var root: Node3D = d["root"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var m_horn: Material = mat_surf(Color(0.1, 0.08, 0.1), 0, 0.5, 0.5, 0.0, Color(0, 0, 0), 1.0, 0.30, 0.55, 0.50, 1.0, false, "boss_armor", 1.5)
	(d["mats"] as Array).append(m_horn)
	var horn_l: MeshInstance3D = add_cone(head, 0.09, 0.45, m_horn, Vector3(-0.22, 0.32, 0))
	horn_l.rotation_degrees = Vector3(0, 0, 28)
	var horn_r: MeshInstance3D = add_cone(head, 0.09, 0.45, m_horn, Vector3(0.22, 0.32, 0))
	horn_r.rotation_degrees = Vector3(0, 0, -28)
	var m_core: StandardMaterial3D = mat(glow_col, glow_col, 3.0, 0.2, 0.0, 1.0, true)
	add_sphere(hips, 0.14, m_core, Vector3(0, 0.4, 0.2))
	var sp_l: MeshInstance3D = add_cone(hips, 0.1, 0.32, m_horn, Vector3(-0.5, 0.72, 0))
	sp_l.rotation_degrees = Vector3(0, 0, 30)
	var sp_r: MeshInstance3D = add_cone(hips, 0.1, 0.32, m_horn, Vector3(0.5, 0.72, 0))
	sp_r.rotation_degrees = Vector3(0, 0, -30)
	var weapon: Node3D = d["weapon"]
	weapon.scale = Vector3(1.5, 1.5, 1.5)
	root.scale = Vector3(1.55, 1.55, 1.55)
	d["height"] = 1.85 * 1.55
	return d

static func build_goblin(skin_col: Color = Color(0.28, 0.55, 0.3), eye_col: Color = Color(1.0, 0.3, 0.2), look: String = "") -> Dictionary:
	var root: Node3D = Node3D.new()
	var m_skin: Material = mat_surf(skin_col, 2, 0.9, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.22, 0.22, 0.25)
	var m_cloth: Material = mat_surf(Color(0.22, 0.16, 0.12), 1, 0.95, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.32, 0.18, 0.20, 1.0, false, "cloth", 1.6)
	var m_wood: Material = mat_surf(Color(0.35, 0.22, 0.12), 0, 0.9, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.30, 0.20, 0.20, 1.0, false, "wood", 1.5)
	var m_eye: StandardMaterial3D = mat(eye_col, eye_col, 2.6, 0.2, 0.0, 1.0, true)
	var mats: Array = [m_skin, m_cloth, m_wood]

	var hips: Node3D = Node3D.new()
	hips.position = Vector3(0, 0.62, 0)
	root.add_child(hips)
	add_box(hips, Vector3(0.62, 0.52, 0.42), m_skin, Vector3(0, 0.26, 0))
	add_box(hips, Vector3(0.68, 0.24, 0.46), m_cloth, Vector3(0, 0.02, 0))

	var head: Node3D = Node3D.new()
	head.position = Vector3(0, 0.56, 0)
	hips.add_child(head)
	add_sphere(head, 0.27, m_skin, Vector3(0, 0.2, 0))
	var ear_l: MeshInstance3D = add_cone(head, 0.1, 0.36, m_skin, Vector3(-0.36, 0.26, 0))
	ear_l.rotation_degrees = Vector3(0, 0, 70)
	var ear_r: MeshInstance3D = add_cone(head, 0.1, 0.36, m_skin, Vector3(0.36, 0.26, 0))
	ear_r.rotation_degrees = Vector3(0, 0, -70)
	add_sphere(head, 0.05, m_eye, Vector3(-0.1, 0.24, 0.23))
	add_sphere(head, 0.05, m_eye, Vector3(0.1, 0.24, 0.23))
	add_box(head, Vector3(0.16, 0.04, 0.04), m_cloth, Vector3(0, 0.06, 0.25))

	var arm_l: Node3D = Node3D.new()
	arm_l.position = Vector3(-0.4, 0.42, 0)
	hips.add_child(arm_l)
	add_box(arm_l, Vector3(0.14, 0.42, 0.14), m_skin, Vector3(0, -0.2, 0))

	var arm_r: Node3D = Node3D.new()
	arm_r.position = Vector3(0.4, 0.42, 0)
	hips.add_child(arm_r)
	add_box(arm_r, Vector3(0.14, 0.42, 0.14), m_skin, Vector3(0, -0.2, 0))
	var weapon: Node3D = Node3D.new()
	weapon.position = Vector3(0, -0.4, 0.04)
	weapon.rotation_degrees = Vector3(-50, 0, 0)
	arm_r.add_child(weapon)
	add_box(weapon, Vector3(0.1, 0.1, 0.5), m_wood, Vector3(0, 0, 0.25))
	add_box(weapon, Vector3(0.24, 0.24, 0.24), m_wood, Vector3(0, 0, 0.56))

	var leg_l: Node3D = Node3D.new()
	leg_l.position = Vector3(-0.17, 0, 0)
	hips.add_child(leg_l)
	add_box(leg_l, Vector3(0.2, 0.5, 0.22), m_skin, Vector3(0, -0.27, 0))
	var leg_r: Node3D = Node3D.new()
	leg_r.position = Vector3(0.17, 0, 0)
	hips.add_child(leg_r)
	add_box(leg_r, Vector3(0.2, 0.5, 0.22), m_skin, Vector3(0, -0.27, 0))

	var blob_mi: MeshInstance3D = add_blob(root, 1.2, 0.4)
	var gd: Dictionary = {
		"root": root, "hips": hips, "head": head,
		"arm_l": arm_l, "arm_r": arm_r, "leg_l": leg_l, "leg_r": leg_r,
		"weapon": weapon, "mats": mats, "glow": m_eye,
		"blob": blob_mi,
		"height": 1.3
	}
	_enemy_flair(gd, look, "goblin")
	return gd

static func build_shaman(robe_col: Color = Color(0.35, 0.2, 0.55), glow_col: Color = Color(0.4, 0.8, 1.0), look: String = "") -> Dictionary:
	var root: Node3D = Node3D.new()
	var m_robe: Material = mat_surf(robe_col, 1, 0.9, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.32, 0.24, 0.26, 1.0, false, "cloth", 1.4)
	var m_trim: Material = mat_surf(Color(0.08, 0.07, 0.12), 1, 0.8, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.30, 0.20, 0.22, 1.0, false, "leather", 1.6)
	var m_skin: Material = mat_surf(Color(0.55, 0.6, 0.7), 2, 0.9, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.18, 0.22, 0.25)
	var m_wood: Material = mat_surf(Color(0.28, 0.2, 0.14), 0, 0.9, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.30, 0.20, 0.20, 1.0, false, "wood", 1.5)
	var m_eye: StandardMaterial3D = mat(glow_col, glow_col, 2.8, 0.2, 0.0, 1.0, true)
	var mats: Array = [m_robe, m_trim, m_skin, m_wood]

	var hips: Node3D = Node3D.new()
	hips.position = Vector3(0, 0.0, 0)
	root.add_child(hips)
	add_cyl(hips, 0.16, 0.42, 1.05, m_robe, Vector3(0, 0.53, 0))
	add_cyl(hips, 0.42, 0.44, 0.1, m_trim, Vector3(0, 0.05, 0))
	add_sphere(hips, 0.2, m_skin, Vector3(0, 1.22, 0))
	var hood: MeshInstance3D = add_sphere(hips, 0.24, m_trim, Vector3(0, 1.28, -0.03))
	hood.scale = Vector3(1.0, 0.85, 1.0)
	add_sphere(hips, 0.045, m_eye, Vector3(-0.078, 1.23, 0.17))
	add_sphere(hips, 0.045, m_eye, Vector3(0.078, 1.23, 0.17))
	add_box(hips, Vector3(0.3, 0.14, 0.3), m_robe, Vector3(0, 0.92, 0))
	add_box(hips, Vector3(0.22, 0.12, 0.2), m_trim, Vector3(0, 1.06, 0))

	var arm_l: Node3D = Node3D.new()
	arm_l.position = Vector3(-0.28, 0.9, 0)
	hips.add_child(arm_l)
	add_box(arm_l, Vector3(0.12, 0.42, 0.12), m_robe, Vector3(0, -0.2, 0))

	var arm_r: Node3D = Node3D.new()
	arm_r.position = Vector3(0.28, 0.9, 0)
	hips.add_child(arm_r)
	add_box(arm_r, Vector3(0.12, 0.42, 0.12), m_robe, Vector3(0, -0.2, 0))
	var weapon: Node3D = Node3D.new()
	weapon.position = Vector3(0, -0.4, 0.05)
	weapon.rotation_degrees = Vector3(-15, 0, 0)
	arm_r.add_child(weapon)
	add_cyl(weapon, 0.035, 0.035, 1.5, m_wood, Vector3(0, 0.3, 0))
	add_sphere(weapon, 0.12, m_eye, Vector3(0, 1.1, 0))
	var ring: MeshInstance3D = add_torus(weapon, 0.13, 0.17, m_eye, Vector3(0, 1.1, 0))
	ring.rotation_degrees = Vector3(90, 0, 0)

	var blob_mi: MeshInstance3D = add_blob(root, 1.2, 0.4)
	var sd: Dictionary = {
		"root": root, "hips": hips, "head": hips,
		"arm_l": arm_l, "arm_r": arm_r, "leg_l": hips, "leg_r": hips,
		"weapon": weapon, "mats": mats, "glow": m_eye,
		"blob": blob_mi,
		"height": 1.6
	}
	_enemy_flair(sd, look, "shaman")
	return sd

static func _build_boss_variant_base(variant: String, glow_col: Color = Color(1.0, 0.25, 0.2)) -> Dictionary:
	if variant == "warden":
		var d: Dictionary = _humanoid(Color(0.36, 0.47, 0.58), Color(0.18, 0.3, 0.46), glow_col, Color(0.06, 0.12, 0.2), 2.6, true)
		var root: Node3D = d["root"]
		var hips: Node3D = d["hips"]
		var head: Node3D = d["head"]
		var m_ice: StandardMaterial3D = mat(Color(0.62, 0.86, 1.0), glow_col, 1.3, 0.2, 0.1, 1.0, true)
		(d["mats"] as Array).append(m_ice)
		for i in range(5):
			var ang: float = (float(i) - 2.0) * 0.42
			var sp: MeshInstance3D = add_cone(hips, 0.11, 0.56 - absf(ang) * 0.22, m_ice, Vector3(sin(ang) * 0.42, 0.64, -0.24 + cos(ang) * 0.1))
			sp.rotation_degrees = Vector3(-26, 0, -sin(ang) * 38)
		add_cone(head, 0.12, 0.5, m_ice, Vector3(0, 0.42, 0))
		var cl: MeshInstance3D = add_cone(head, 0.08, 0.34, m_ice, Vector3(-0.18, 0.32, 0))
		cl.rotation_degrees = Vector3(0, 0, 24)
		var cr: MeshInstance3D = add_cone(head, 0.08, 0.34, m_ice, Vector3(0.18, 0.32, 0))
		cr.rotation_degrees = Vector3(0, 0, -24)
		root.scale = Vector3(1.55, 1.55, 1.55)
		d["weapon"].scale = Vector3(1.35, 1.35, 1.35)
		d["height"] = 1.85 * 1.55
		return d
	if variant == "behemoth":
		var d2: Dictionary = _humanoid(Color(0.32, 0.21, 0.16), Color(0.3, 0.1, 0.06), glow_col, Color(0.22, 0.05, 0.02), 3.0, true)
		var root2: Node3D = d2["root"]
		var hips2: Node3D = d2["hips"]
		var m_rock: Material = mat_surf(Color(0.15, 0.11, 0.1), 0, 0.6, 0.4, 0.0, Color(0, 0, 0), 1.0, 0.34, 0.45, 0.45, 1.0, false, "dungeon_rock", 0.9)
		(d2["mats"] as Array).append(m_rock)
		add_box(hips2, Vector3(0.86, 0.16, 0.4), m_rock, Vector3(0, 0.62, -0.02))
		for i in range(3):
			var back_sp: MeshInstance3D = add_cone(hips2, 0.1, 0.42, m_rock, Vector3((float(i) - 1.0) * 0.24, 0.72, -0.26))
			back_sp.rotation_degrees = Vector3(-32, 0, 0)
		add_box(d2["arm_r"], Vector3(0.3, 0.3, 0.3), m_rock, Vector3(0, -0.58, 0))
		add_box(d2["arm_l"], Vector3(0.3, 0.3, 0.3), m_rock, Vector3(0, -0.58, 0))
		var m_core2: StandardMaterial3D = mat(glow_col, glow_col, 3.2, 0.2, 0.0, 1.0, true)
		add_sphere(hips2, 0.19, m_core2, Vector3(0, 0.38, 0.22))
		root2.scale = Vector3(1.85, 1.8, 1.85)
		d2["weapon"].scale = Vector3(1.8, 1.8, 1.8)
		d2["height"] = 1.85 * 1.8
		return d2
	if variant == "echo":
		var d3: Dictionary = _humanoid(Color(0.08, 0.06, 0.13), Color(0.16, 0.09, 0.25), glow_col, Color(0.03, 0.02, 0.06), 2.8, true)
		var root3: Node3D = d3["root"]
		var head3: Node3D = d3["head"]
		var m_sh: StandardMaterial3D = mat(glow_col, glow_col, 2.6, 0.25, 0.0, 1.0, true)
		(d3["mats"] as Array).append(m_sh)
		for i in range(3):
			var sa: float = float(i) / 3.0 * TAU
			var shard: MeshInstance3D = add_box(root3, Vector3(0.09, 0.44, 0.05), m_sh, Vector3(cos(sa) * 0.72, 1.5 + float(i) * 0.22, sin(sa) * 0.72))
			shard.rotation_degrees = Vector3(0, rad_to_deg(sa), 18)
		add_box(head3, Vector3(0.34, 0.05, 0.04), m_sh, Vector3(0, 0.14, 0.17))
		root3.scale = Vector3(1.45, 1.5, 1.45)
		d3["weapon"].scale = Vector3(1.45, 1.45, 1.45)
		d3["height"] = 1.85 * 1.5
		return d3
	if variant == "sovereign":
		var d4: Dictionary = _humanoid(Color(0.32, 0.33, 0.4), Color(0.22, 0.24, 0.35), glow_col, Color(0.1, 0.12, 0.22), 3.2, true)
		var root4: Node3D = d4["root"]
		var hips4: Node3D = d4["hips"]
		var head4: Node3D = d4["head"]
		var m_halo: StandardMaterial3D = mat(glow_col, glow_col, 3.0, 0.2, 0.0, 1.0, true)
		(d4["mats"] as Array).append(m_halo)
		var halo: MeshInstance3D = add_torus(head4, 0.26, 0.31, m_halo, Vector3(0, 0.36, -0.12))
		halo.rotation_degrees = Vector3(90, 0, 0)
		var wl: MeshInstance3D = add_box(hips4, Vector3(0.72, 0.07, 0.34), m_halo, Vector3(-0.66, 0.62, -0.1))
		wl.rotation_degrees = Vector3(0, 0, 28)
		var wr: MeshInstance3D = add_box(hips4, Vector3(0.72, 0.07, 0.34), m_halo, Vector3(0.66, 0.62, -0.1))
		wr.rotation_degrees = Vector3(0, 0, -28)
		add_box(d4["weapon"], Vector3(0.05, 0.05, 1.5), m_halo, Vector3(0, 0, 1.35))
		root4.scale = Vector3(1.62, 1.62, 1.62)
		d4["weapon"].scale = Vector3(1.5, 1.5, 1.5)
		d4["height"] = 1.85 * 1.62
		return d4
	if variant == "monarch":
		var d5: Dictionary = _humanoid(Color(0.13, 0.07, 0.09), Color(0.22, 0.06, 0.1), glow_col, Color(0.18, 0.02, 0.05), 3.2, true)
		var root5: Node3D = d5["root"]
		var head5: Node3D = d5["head"]
		var hips5: Node3D = d5["hips"]
		var m_crown: Material = mat_surf(Color(0.09, 0.06, 0.08), 0, 0.45, 0.6, 0.0, Color(0, 0, 0), 1.0, 0.32, 0.65, 0.65, 1.0, false, "boss_armor", 1.2)
		(d5["mats"] as Array).append(m_crown)
		var m_edge: StandardMaterial3D = mat(glow_col, glow_col, 3.0, 0.2, 0.0, 1.0, true)
		(d5["mats"] as Array).append(m_edge)
		add_cone(head5, 0.1, 0.56, m_crown, Vector3(0, 0.48, 0))
		var kl: MeshInstance3D = add_cone(head5, 0.08, 0.4, m_crown, Vector3(-0.19, 0.36, 0))
		kl.rotation_degrees = Vector3(0, 0, 26)
		var kr: MeshInstance3D = add_cone(head5, 0.08, 0.4, m_crown, Vector3(0.19, 0.36, 0))
		kr.rotation_degrees = Vector3(0, 0, -26)
		add_sphere(hips5, 0.2, m_edge, Vector3(0, 0.42, 0.2))
		root5.scale = Vector3(1.7, 1.7, 1.7)
		d5["weapon"].scale = Vector3(1.7, 1.7, 1.7)
		d5["height"] = 1.85 * 1.7
		return d5
	if variant == "emperor":
		var d6: Dictionary = _humanoid(Color(0.16, 0.11, 0.05), Color(0.3, 0.2, 0.06), glow_col, Color(0.24, 0.12, 0.02), 3.4, true)
		var root6: Node3D = d6["root"]
		var head6: Node3D = d6["head"]
		var hips6: Node3D = d6["hips"]
		var m_gold: StandardMaterial3D = mat(Color(0.75, 0.56, 0.18), glow_col, 1.6, 0.35, 0.7)
		(d6["mats"] as Array).append(m_gold)
		var m_edge6: StandardMaterial3D = mat(glow_col, glow_col, 3.2, 0.2, 0.0, 1.0, true)
		(d6["mats"] as Array).append(m_edge6)
		add_cone(head6, 0.1, 0.58, m_gold, Vector3(0, 0.5, 0))
		var el6: MeshInstance3D = add_cone(head6, 0.08, 0.42, m_gold, Vector3(-0.2, 0.38, 0))
		el6.rotation_degrees = Vector3(0, 0, 28)
		var er6: MeshInstance3D = add_cone(head6, 0.08, 0.42, m_gold, Vector3(0.2, 0.38, 0))
		er6.rotation_degrees = Vector3(0, 0, -28)
		var halo6: MeshInstance3D = add_torus(head6, 0.3, 0.36, m_edge6, Vector3(0, 0.34, -0.14))
		halo6.rotation_degrees = Vector3(90, 0, 0)
		for i6 in range(4):
			var pa6: float = float(i6) / 4.0 * TAU
			var spike6: MeshInstance3D = add_cone(hips6, 0.08, 0.46, m_gold, Vector3(cos(pa6) * 0.44, 0.72, sin(pa6) * 0.3 - 0.08))
			spike6.rotation_degrees = Vector3(-22, 0, 0)
		add_sphere(hips6, 0.22, m_edge6, Vector3(0, 0.44, 0.22))
		add_box(hips6, Vector3(0.44, 0.06, 0.12), m_edge6, Vector3(0, 0.66, 0.3))
		root6.scale = Vector3(1.85, 1.85, 1.85)
		d6["weapon"].scale = Vector3(1.9, 1.9, 1.9)
		d6["height"] = 1.85 * 1.85
		return d6
	if variant == "cardinal":
		var d7: Dictionary = _humanoid(Color(0.12, 0.3, 0.36), Color(0.08, 0.24, 0.32), glow_col, Color(0.04, 0.16, 0.22), 3.0, true)
		var root7: Node3D = d7["root"]
		var head7: Node3D = d7["head"]
		var hips7: Node3D = d7["hips"]
		var m_water: StandardMaterial3D = mat(glow_col, glow_col, 2.8, 0.2, 0.0, 1.0, true)
		(d7["mats"] as Array).append(m_water)
		add_cone(head7, 0.12, 0.62, m_water, Vector3(0, 0.5, 0))
		for i7 in range(3):
			var oa7: float = float(i7) / 3.0 * TAU
			add_sphere(hips7, 0.12, m_water, Vector3(cos(oa7) * 0.78, 0.58 + float(i7) * 0.12, sin(oa7) * 0.78))
		var h7: MeshInstance3D = add_torus(head7, 0.26, 0.34, m_water, Vector3(0, 0.36, -0.12))
		h7.rotation_degrees = Vector3(90, 0, 0)
		root7.scale = Vector3(1.7, 1.7, 1.7)
		d7["weapon"].scale = Vector3(1.6, 1.6, 1.6)
		d7["height"] = 1.85 * 1.7
		return d7
	if variant == "colossus":
		var d8: Dictionary = _humanoid(Color(0.28, 0.14, 0.1), Color(0.2, 0.08, 0.05), glow_col, Color(0.16, 0.04, 0.02), 3.2, true)
		var root8: Node3D = d8["root"]
		var hips8: Node3D = d8["hips"]
		var m_lava: StandardMaterial3D = mat(glow_col, glow_col, 3.4, 0.2, 0.0, 1.0, true)
		(d8["mats"] as Array).append(m_lava)
		var m_rock8: Material = mat_surf(Color(0.14, 0.09, 0.07), 0, 0.6, 0.4, 0.0, Color(0, 0, 0), 1.0, 0.34, 0.45, 0.45, 1.0, false, "dungeon_rock", 0.9)
		(d8["mats"] as Array).append(m_rock8)
		add_box(hips8, Vector3(0.92, 0.2, 0.48), m_rock8, Vector3(0, 0.64, 0))
		add_box(hips8, Vector3(0.36, 0.36, 0.36), m_rock8, Vector3(-0.56, 0.56, 0))
		add_box(hips8, Vector3(0.36, 0.36, 0.36), m_rock8, Vector3(0.56, 0.56, 0))
		add_sphere(hips8, 0.22, m_lava, Vector3(0, 0.38, 0.22))
		add_sphere(hips8, 0.12, m_lava, Vector3(0, 0.68, 0.2))
		for i8 in range(4):
			var ia8: float = float(i8) / 4.0 * TAU
			var cr8: MeshInstance3D = add_cone(hips8, 0.1, 0.46, m_lava, Vector3(cos(ia8) * 0.42, 0.82, sin(ia8) * 0.28))
			cr8.rotation_degrees = Vector3(-20, 0, 0)
		root8.scale = Vector3(2.0, 1.95, 2.0)
		d8["weapon"].scale = Vector3(2.0, 2.0, 2.0)
		d8["height"] = 1.85 * 1.95
		return d8
	if variant == "tyrant":
		var d9: Dictionary = _humanoid(Color(0.36, 0.48, 0.58), Color(0.24, 0.38, 0.52), glow_col, Color(0.06, 0.14, 0.24), 3.0, true)
		var root9: Node3D = d9["root"]
		var head9: Node3D = d9["head"]
		var shoulders9: Node3D = d9["hips"]
		var m_frost: StandardMaterial3D = mat(Color(0.7, 0.9, 1.0), glow_col, 2.2, 0.2, 0.1, 1.0, true)
		(d9["mats"] as Array).append(m_frost)
		for i9 in range(5):
			var fa9: float = (float(i9) - 2.0) * 0.36
			var sp9: MeshInstance3D = add_cone(head9, 0.09, 0.62 - absf(fa9) * 0.2, m_frost, Vector3(sin(fa9) * 0.3, 0.44, -0.04 + cos(fa9) * 0.06))
			sp9.rotation_degrees = Vector3(-10, 0, -sin(fa9) * 30)
		add_cone(shoulders9, 0.14, 0.5, m_frost, Vector3(-0.6, 0.72, 0))
		add_cone(shoulders9, 0.14, 0.5, m_frost, Vector3(0.6, 0.72, 0))
		add_box(d9["weapon"], Vector3(0.06, 0.06, 1.7), m_frost, Vector3(0, 0, 1.45))
		root9.scale = Vector3(1.8, 1.8, 1.8)
		d9["weapon"].scale = Vector3(1.8, 1.8, 1.8)
		d9["height"] = 1.85 * 1.8
		return d9
	if variant == "seraph":
		var d10: Dictionary = _humanoid(Color(0.14, 0.08, 0.24), Color(0.2, 0.12, 0.36), glow_col, Color(0.06, 0.03, 0.12), 3.4, true)
		var root10: Node3D = d10["root"]
		var hips10: Node3D = d10["hips"]
		var head10: Node3D = d10["head"]
		var m_void: StandardMaterial3D = mat(glow_col, glow_col, 3.2, 0.2, 0.0, 1.0, true)
		(d10["mats"] as Array).append(m_void)
		for i10 in range(6):
			var wa: float = -0.9 + float(i10) * 0.36
			var wing: MeshInstance3D = add_box(hips10, Vector3(0.06, 0.66, 0.24), m_void, Vector3(sin(wa) * 0.86, 0.86 + cos(wa) * 0.1, -0.3))
			wing.rotation_degrees = Vector3(0, 0, rad_to_deg(wa) * 0.7)
		var halo10: MeshInstance3D = add_torus(head10, 0.32, 0.4, m_void, Vector3(0, 0.42, -0.1))
		halo10.rotation_degrees = Vector3(90, 0, 0)
		add_sphere(hips10, 0.16, m_void, Vector3(0, 0.42, 0.24))
		root10.scale = Vector3(1.72, 1.72, 1.72)
		d10["weapon"].scale = Vector3(1.6, 1.6, 1.6)
		d10["height"] = 1.85 * 1.72
		return d10
	if variant == "architect":
		var d11: Dictionary = _humanoid(Color(0.44, 0.44, 0.52), Color(0.3, 0.3, 0.38), glow_col, Color(0.16, 0.16, 0.22), 3.0, true)
		var root11: Node3D = d11["root"]
		var hips11: Node3D = d11["hips"]
		var head11: Node3D = d11["head"]
		var m_geo: StandardMaterial3D = mat(glow_col, glow_col, 3.0, 0.2, 0.2, 1.0, true)
		(d11["mats"] as Array).append(m_geo)
		for i11 in range(4):
			var ga: float = float(i11) / 4.0 * TAU
			var cb: MeshInstance3D = add_box(root11, Vector3(0.26, 0.26, 0.26), m_geo, Vector3(cos(ga) * 1.0, 1.5 + sin(ga) * 0.3, sin(ga) * 0.7))
			cb.rotation_degrees = Vector3(35, rad_to_deg(ga) * 2.0, 20)
		var frame: MeshInstance3D = add_torus(head11, 0.34, 0.42, m_geo, Vector3(0, 0.36, 0))
		frame.rotation_degrees = Vector3(90, 0, 0)
		var frame2: MeshInstance3D = add_torus(head11, 0.34, 0.42, m_geo, Vector3(0, 0.36, 0))
		frame2.rotation_degrees = Vector3(0, 0, 0)
		root11.scale = Vector3(1.78, 1.78, 1.78)
		d11["weapon"].scale = Vector3(1.7, 1.7, 1.7)
		d11["height"] = 1.85 * 1.78
		return d11
	if variant == "serpent":
		var d20: Dictionary = _humanoid(Color(0.2, 0.36, 0.2), Color(0.12, 0.24, 0.12), glow_col, Color(0.06, 0.12, 0.06), 2.4, true)
		var root20: Node3D = d20["root"]
		var hips20: Node3D = d20["hips"]
		var head20: Node3D = d20["head"]
		var m_sc: Material = mat_surf(Color(0.18, 0.34, 0.16), 0, 0.5, 0.2, 0.0, Color(0, 0, 0), 1.0, 0.34, 0.55, 0.55, 1.0, false, "dungeon_rock", 0.8)
		var m_belly: Material = mat_surf(Color(0.45, 0.42, 0.22), 1, 0.7, 0.0, 0.0, Color(0, 0, 0), 1.0, 0.24, 0.30, 0.30, 1.0, false, "leather", 1.2)
		(d20["mats"] as Array).append(m_sc)
		(d20["mats"] as Array).append(m_belly)
		for i20 in range(6):
			var seg: MeshInstance3D = add_sphere(hips20, 0.5 - float(i20) * 0.055, m_sc, Vector3(0, 0.2 + float(i20) * 0.16, -0.5 - float(i20) * 0.55))
			seg.scale = Vector3(1.25, 0.9, 1.0)
		add_sphere(head20, 0.32, m_sc, Vector3(0, 0.12, 0.26))
		for s20 in [-1.0, 1.0]:
			var fang20: MeshInstance3D = add_cone(head20, 0.06, 0.34, m_belly, Vector3(0.16 * s20, 0.22, 0.34))
			fang20.rotation_degrees = Vector3(20, 0, -18 * s20)
			add_box(head20, Vector3(0.07, 0.05, 0.04), d20["glow"], Vector3(0.13 * s20, 0.16, 0.52))
		(d20["weapon"] as Node3D).visible = false
		root20.scale = Vector3(1.9, 1.9, 1.9)
		d20["height"] = 1.85 * 1.9
		return d20
	if variant == "wyvern":
		var d21: Dictionary = _humanoid(Color(0.22, 0.18, 0.3), Color(0.14, 0.1, 0.22), glow_col, Color(0.07, 0.05, 0.12), 2.6, true)
		var root21: Node3D = d21["root"]
		var hips21: Node3D = d21["hips"]
		var head21: Node3D = d21["head"]
		var m_w: Material = mat_surf(Color(0.2, 0.16, 0.28), 0, 0.6, 0.3, 0.0, Color(0, 0, 0), 1.0, 0.34, 0.55, 0.55, 1.0, false, "boss_armor", 0.9)
		var m_mem: StandardMaterial3D = mat(Color(0.36, 0.26, 0.44), glow_col, 0.5, 0.7, 0.0, 0.9)
		(d21["mats"] as Array).append(m_w)
		(d21["mats"] as Array).append(m_mem)
		for s21 in [-1.0, 1.0]:
			var wing: MeshInstance3D = add_box(hips21, Vector3(1.5, 0.06, 0.9), m_mem, Vector3(0.95 * s21, 0.62, -0.2))
			wing.rotation_degrees = Vector3(0, 0, 24 * s21)
			add_box(hips21, Vector3(0.06, 0.5, 0.06), m_w, Vector3(1.55 * s21, 0.78, -0.2)).rotation_degrees = Vector3(0, 0, 40 * s21)
			var horn21: MeshInstance3D = add_cone(head21, 0.05, 0.34, m_w, Vector3(0.13 * s21, 0.34, 0))
			horn21.rotation_degrees = Vector3(-18, 0, -28 * s21)
		add_cone(head21, 0.1, 0.26, m_w, Vector3(0, 0.1, 0.24)).rotation_degrees = Vector3(90, 0, 0)
		add_box(head21, Vector3(0.06, 0.04, 0.03), d21["glow"], Vector3(-0.08, 0.14, 0.19))
		add_box(head21, Vector3(0.06, 0.04, 0.03), d21["glow"], Vector3(0.08, 0.14, 0.19))
		for i21 in range(4):
			var tail: MeshInstance3D = add_box(hips21, Vector3(0.16 - float(i21) * 0.03, 0.16 - float(i21) * 0.03, 0.42), m_w, Vector3(0, 0.1 - float(i21) * 0.04, -0.55 - float(i21) * 0.38))
			tail.rotation_degrees = Vector3(12, 0, 0)
		build_weapon_visual(d21["weapon"], "claw", d21["mats"][4], d21["glow"], d21["mats"][2], d21["mats"][1])
		root21.scale = Vector3(1.7, 1.7, 1.7)
		d21["height"] = 1.85 * 1.7
		return d21
	if variant == "stone_colossus":
		var d22: Dictionary = _humanoid(Color(0.36, 0.38, 0.42), Color(0.24, 0.26, 0.3), glow_col, Color(0.12, 0.13, 0.16), 2.2, true)
		var root22: Node3D = d22["root"]
		var hips22: Node3D = d22["hips"]
		var head22: Node3D = d22["head"]
		var m_st: StandardMaterial3D = mat_tex(Color(0.3, 0.32, 0.36), "dungeon_rock", 1.2, 0.9, 0.0)
		(d22["mats"] as Array).append(m_st)
		add_box(hips22, Vector3(1.05, 0.75, 0.72), m_st, Vector3(0, 0.66, 0))
		add_box(hips22, Vector3(0.5, 0.42, 0.46), m_st, Vector3(0, 0.88, -0.02))
		for s22 in [-1.0, 1.0]:
			add_box(hips22, Vector3(0.42, 0.72, 0.5), m_st, Vector3(0.78 * s22, 0.74, 0))
			add_box(head22, Vector3(0.09, 0.07, 0.05), d22["glow"], Vector3(0.13 * s22, 0.08, 0.2))
		var core22: MeshInstance3D = add_sphere(hips22, 0.18, d22["glow"], Vector3(0, 0.66, 0.36))
		core22.scale = Vector3(1.0, 1.0, 0.5)
		for i22 in range(4):
			var ang22: float = float(i22) / 4.0 * TAU + 0.6
			add_cone(head22, 0.07, 0.32 + 0.1 * float(i22 % 2), m_st, Vector3(cos(ang22) * 0.2, 0.28, sin(ang22) * 0.2))
		(d22["weapon"] as Node3D).visible = false
		root22.scale = Vector3(2.05, 2.05, 2.05)
		d22["height"] = 1.85 * 2.05
		return d22
	if variant == "igris":
		# 7.0: BLOOD-RED COMMANDER IGRIS - the crimson greatsword knight of the throne room
		var d_ig: Dictionary = _humanoid(Color(0.34, 0.07, 0.08), Color(0.48, 0.1, 0.1), glow_col, Color(0.2, 0.03, 0.04), 2.4, true)
		var root_ig: Node3D = d_ig["root"]
		var hips_ig: Node3D = d_ig["hips"]
		var head_ig: Node3D = d_ig["head"]
		var m_ig_arm: Material = mat_surf(Color(0.42, 0.07, 0.08), 0, 0.32, 0.62, 0.0, Color(0, 0, 0), 1.0, 0.34, 0.78, 0.82, 1.0, false, "boss_armor", 1.4)
		(d_ig["mats"] as Array).append(m_ig_arm)
		for s_ig in [-1.0, 1.0]:
			add_box(hips_ig, Vector3(0.3, 0.22, 0.36), m_ig_arm, Vector3(0.46 * s_ig, 0.58, 0))
			add_box(head_ig, Vector3(0.08, 0.28, 0.3), m_ig_arm, Vector3(0.2 * s_ig, 0.2, 0))
			var horn_ig: MeshInstance3D = add_cone(head_ig, 0.055, 0.42, m_ig_arm, Vector3(0.16 * s_ig, 0.4, 0))
			horn_ig.rotation_degrees = Vector3(0, 0, -22 * s_ig)
		add_cone(head_ig, 0.09, 0.5, m_ig_arm, Vector3(0.0, 0.46, 0))
		var crest_ig: MeshInstance3D = add_box(head_ig, Vector3(0.05, 0.34, 0.42), m_ig_arm, Vector3(0.0, 0.3, -0.04))
		crest_ig.rotation_degrees = Vector3(18, 0, 0)
		add_box(hips_ig, Vector3(0.7, 0.5, 0.08), m_ig_arm, Vector3(0.0, 0.42, 0.2))
		(d_ig["weapon"] as Node3D).scale = Vector3(1.7, 1.7, 1.7)
		root_ig.scale = Vector3(1.22, 1.22, 1.22)
		d_ig["height"] = 1.85 * 1.22
		return d_ig
	if variant == "absolute":
		var d12: Dictionary = _humanoid(Color(0.3, 0.22, 0.1), Color(0.46, 0.34, 0.14), glow_col, Color(0.28, 0.16, 0.04), 3.6, true)
		var root12: Node3D = d12["root"]
		var hips12: Node3D = d12["hips"]
		var head12: Node3D = d12["head"]
		var m_abs: StandardMaterial3D = mat(glow_col, glow_col, 3.8, 0.2, 0.0, 1.0, true)
		(d12["mats"] as Array).append(m_abs)
		var m_gold12: StandardMaterial3D = mat(Color(0.85, 0.66, 0.24), glow_col, 2.0, 0.3, 0.8)
		(d12["mats"] as Array).append(m_gold12)
		for i12 in range(7):
			var ca12: float = float(i12) / 7.0 * TAU
			var spike: MeshInstance3D = add_cone(head12, 0.07, 0.58, m_gold12, Vector3(cos(ca12) * 0.24, 0.44, sin(ca12) * 0.24))
			spike.rotation_degrees = Vector3(sin(ca12) * 26, 0, -cos(ca12) * 26)
		var halo12: MeshInstance3D = add_torus(hips12, 0.52, 0.6, m_abs, Vector3(0, 0.52, -0.2))
		halo12.rotation_degrees = Vector3(90, 0, 0)
		for i13 in range(4):
			var ka13: float = float(i13) / 4.0 * TAU
			var blade: MeshInstance3D = add_box(hips12, Vector3(0.08, 0.8, 0.26), m_abs, Vector3(cos(ka13) * 0.86, 0.78, sin(ka13) * 0.4 - 0.12))
			blade.rotation_degrees = Vector3(0, rad_to_deg(ka13), 0)
		add_sphere(hips12, 0.26, m_abs, Vector3(0, 0.44, 0.24))
		root12.scale = Vector3(2.05, 2.05, 2.05)
		d12["weapon"].scale = Vector3(2.1, 2.1, 2.1)
		d12["height"] = 1.85 * 2.05
		return d12
	return build_boss(glow_col)

static func build_fp_blade(glow_col: Color = Color(0.35, 0.9, 1.0)) -> Dictionary:
	var root: Node3D = Node3D.new()
	var m_glove: StandardMaterial3D = mat(Color(0.1, 0.12, 0.18), Color(0, 0, 0), 0.0, 0.7)
	var m_sleeve: StandardMaterial3D = mat(Color(0.05, 0.07, 0.12), Color(0, 0, 0), 0.0, 0.85)
	var m_blade: StandardMaterial3D = mat(Color(0.74, 0.84, 0.95), glow_col, 1.2, 0.25, 0.7)
	var m_glow: StandardMaterial3D = mat(glow_col, glow_col, 2.4, 0.25, 0.0, 1.0, true)
	var m_dark: StandardMaterial3D = mat(Color(0.05, 0.06, 0.09), Color(0, 0, 0), 0.0, 0.78)
	var forearm: Node3D = Node3D.new()
	forearm.position = Vector3(0.05, -0.05, 0.34)
	forearm.rotation_degrees = Vector3(18, -10, 0)
	root.add_child(forearm)
	add_box(forearm, Vector3(0.12, 0.12, 0.46), m_sleeve, Vector3.ZERO)
	add_box(forearm, Vector3(0.15, 0.15, 0.16), m_glove, Vector3(0, 0.005, -0.26))
	add_box(forearm, Vector3(0.16, 0.035, 0.1), m_glow, Vector3(0, 0.07, -0.16))
	var weapon: Node3D = Node3D.new()
	weapon.position = Vector3(0, 0.0, -0.2)
	weapon.rotation_degrees = Vector3(-8, 0, 0)
	root.add_child(weapon)
	add_box(weapon, Vector3(0.055, 0.06, 0.34), m_dark, Vector3(0, 0, -0.16))
	add_box(weapon, Vector3(0.2, 0.07, 0.06), m_dark, Vector3(0, 0, 0.0))
	add_box(weapon, Vector3(0.07, 0.028, 0.98), m_blade, Vector3(0, 0.0, -0.8))
	add_box(weapon, Vector3(0.024, 0.034, 0.92), m_glow, Vector3(0, 0.0, -0.82))
	add_cone(weapon, 0.045, 0.16, m_blade, Vector3(0, 0.0, -1.36))
	add_box(weapon, Vector3(0.06, 0.06, 0.14), m_dark, Vector3(0, 0, 0.12))
	var mats: Array = [m_glove, m_sleeve, m_blade, m_dark]
	return {"root": root, "weapon": weapon, "mats": mats, "glow": m_glow}

# 4.0: weapon class shapes (longsword, dual blades, scythe, spear) built from primitives.
static func build_weapon_class(parent: Node3D, cls: String, m_blade: Material, m_glow: Material, m_dark: Material, m_gold: Material) -> void:
	if parent == null:
		return
	for c in parent.get_children():
		c.queue_free()
	parent.scale = Vector3.ONE
	parent.rotation_degrees = Vector3(-55, 0, 0)
	if cls == "longsword":
		var m_ls: StandardMaterial3D = mat(Color(0.7, 0.72, 0.78), Color(1.0, 0.92, 0.6), 1.5, 0.25, 0.7)
		add_box(parent, Vector3(0.06, 0.07, 0.34), m_dark, Vector3(0, 0, 0.14))
		add_box(parent, Vector3(0.36, 0.06, 0.06), m_gold, Vector3(0, 0, 0.34))
		add_box(parent, Vector3(0.1, 0.045, 0.9), m_ls, Vector3(0, 0, 0.84))
		add_cone(parent, 0.07, 0.3, m_ls, Vector3(0, 0, 1.42)).rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.024, 0.03, 0.86), m_glow, Vector3(0, 0.02, 0.84))
	elif cls == "dual":
		# 4.0 Part 2: ONE blade for the right hand. The second blade is built on the left hand.
		var m_db: StandardMaterial3D = mat(Color(0.45, 0.16, 0.12), Color(1.0, 0.5, 0.22), 1.6, 0.25, 0.5)
		add_box(parent, Vector3(0.05, 0.06, 0.18), m_dark, Vector3(0, 0, 0.08))
		add_box(parent, Vector3(0.18, 0.045, 0.045), m_gold, Vector3(0, 0, 0.18))
		add_box(parent, Vector3(0.06, 0.035, 0.5), m_db, Vector3(0, 0, 0.44))
		add_cone(parent, 0.04, 0.22, m_db, Vector3(0, 0, 0.8)).rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.02, 0.024, 0.46), m_glow, Vector3(0, 0.015, 0.44))
	elif cls == "scythe":
		var m_sy: StandardMaterial3D = mat(Color(0.14, 0.18, 0.16), Color(0.5, 1.0, 0.62), 1.5, 0.3, 0.5)
		add_cyl(parent, 0.035, 0.04, 1.5, m_dark, Vector3(0, 0, 0.62)).rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.06, 0.06, 0.12), m_gold, Vector3(0, 0, 1.34))
		var blade: MeshInstance3D = add_box(parent, Vector3(0.05, 0.09, 0.86), m_sy, Vector3(0.36, 0.0, 1.3))
		blade.rotation_degrees = Vector3(0, -72, 0)
		add_cone(parent, 0.06, 0.3, m_sy, Vector3(0.74, 0.0, 1.16)).rotation_degrees = Vector3(0, -150, 0)
		add_box(parent, Vector3(0.02, 0.03, 0.8), m_glow, Vector3(0.36, 0.03, 1.3)).rotation_degrees = Vector3(0, -72, 0)
	elif cls == "spear":
		var m_sp: StandardMaterial3D = mat(Color(0.5, 0.62, 0.78), Color(0.4, 0.75, 1.0), 1.6, 0.25, 0.6)
		add_cyl(parent, 0.03, 0.03, 2.1, m_dark, Vector3(0, 0, 0.86)).rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.16, 0.05, 0.06), m_gold, Vector3(0, 0, 1.86))
		add_box(parent, Vector3(0.08, 0.05, 0.34), m_sp, Vector3(0, 0, 2.04))
		add_cone(parent, 0.05, 0.3, m_sp, Vector3(0, 0, 2.34)).rotation_degrees = Vector3(90, 0, 0)
		add_box(parent, Vector3(0.02, 0.026, 0.4), m_glow, Vector3(0, 0.02, 2.04))
	else:
		build_weapon_visual(parent, "worn", m_blade, m_glow, m_dark, m_gold)

# 4.0 Part 2: left-hand blade for dual-wield (one blade in each hand).
static func build_dual_offhand(parent: Node3D, m_blade: Material, m_glow: Material, m_dark: Material, m_gold: Material) -> void:
	if parent == null:
		return
	for c in parent.get_children():
		c.queue_free()
	parent.scale = Vector3.ONE
	parent.rotation_degrees = Vector3(-55, 0, 0)
	var m_db: StandardMaterial3D = mat(Color(0.45, 0.16, 0.12), Color(1.0, 0.5, 0.22), 1.6, 0.25, 0.5)
	add_box(parent, Vector3(0.05, 0.06, 0.18), m_dark, Vector3(0, 0, 0.08))
	add_box(parent, Vector3(0.18, 0.045, 0.045), m_gold, Vector3(0, 0, 0.18))
	add_box(parent, Vector3(0.06, 0.035, 0.5), m_db, Vector3(0, 0, 0.44))
	add_cone(parent, 0.04, 0.22, m_db, Vector3(0, 0, 0.8)).rotation_degrees = Vector3(90, 0, 0)
	add_box(parent, Vector3(0.02, 0.024, 0.46), m_glow, Vector3(0, 0.015, 0.44))

# 4.0 Part 2: recolor a hunter model for playable hunter mode and add a signature piece.
static func _hs(n: MeshInstance3D) -> MeshInstance3D:
	if n != null:
		n.set_meta("hstyle", true)
	return n

static func _clear_hstyle(node: Node) -> void:
	if node == null:
		return
	for c in node.get_children():
		if c.has_meta("hstyle"):
			c.queue_free()

static func style_hunter(model: Dictionary, hid: String, col_in: Color, glow_col: Color, look: Dictionary = {}) -> void:
	if model.is_empty() or not model.has("mats"):
		return
	var mats: Array = model["mats"]
	var armor_c: Color = look.get("armor", col_in.darkened(0.45))
	var cape_c: Color = look.get("cape", col_in.darkened(0.55))
	var body_c: Color = look.get("body", Color(0.72, 0.62, 0.54))
	var set_a: String = str(look.get("tex_armor", "metal_armor"))
	var set_c: String = str(look.get("tex_cape", "cloth"))
	if mats.size() >= 4:
		_retex(mats[1], armor_c, set_a)
		_retex(mats[3], cape_c, set_c)
		set_albedo(mats[0], body_c)
		set_albedo(mats[2], col_in.darkened(0.6))
	if model.has("glow") and model["glow"] != null:
		var gm: StandardMaterial3D = model["glow"]
		gm.albedo_color = glow_col
		gm.emission = glow_col
	if not model.has("hips") or not model.has("head"):
		return
	var hips: Node3D = model["hips"]
	var head: Node3D = model["head"]
	var root: Node3D = model["root"]
	_clear_hstyle(hips)
	_clear_hstyle(head)
	_clear_hstyle(root)
	var hgt: float = float(look.get("height", 1.0))
	root.scale = Vector3.ONE * hgt
	var m_ha: StandardMaterial3D = mat(col_in.darkened(0.2), Color(0, 0, 0), 0.0, 0.85)
	var m_acc: StandardMaterial3D = mat(col_in, col_in, 0.9, 0.35, 0.4)
	var m_metal: Material = mat_surf(armor_c.lightened(0.12), 0, 0.3, 0.6, 0.0, Color(0, 0, 0), 1.0, 0.34, 0.75, 0.8, 1.0, false, set_a, 1.6)
	var sh_w: float = float(look.get("build", 1.0))
	if sh_w != 1.0:
		_hs(add_box(hips, Vector3(0.62 * (sh_w - 1.0) * 2.0, 0.3, 0.34), m_metal, Vector3(0, 0.52, 0)))
	# ---- signature pieces per hunter (original primitives) ----
	if hid == "cha_hae_in":
		var tail: MeshInstance3D = _hs(add_cone(head, 0.12, 0.78, m_ha, Vector3(0, 0.04, -0.34)))
		tail.rotation_degrees = Vector3(-118, 0, 0)
		_hs(add_box(head, Vector3(0.32, 0.05, 0.06), mat(col_in, col_in, 1.0, 0.4, 0.4), Vector3(0, 0.2, 0.16)))
		_hs(add_box(hips, Vector3(0.12, 0.14, 0.04), mat(col_in, col_in, 1.2, 0.35, 0.5), Vector3(0, 0.46, 0.19)))
	elif hid == "baek_yoonho":
		_hs(add_sphere(head, 0.25, mat(Color(0.92, 0.9, 0.86), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.16, -0.04))).scale = Vector3(1.25, 0.95, 1.25)
		for s0 in [-1.0, 1.0]:
			var ear: MeshInstance3D = _hs(add_cone(head, 0.06, 0.22, m_ha, Vector3(0.17 * s0, 0.34, 0)))
			ear.rotation_degrees = Vector3(0, 0, -24.0 * s0)
		_hs(add_box(hips, Vector3(0.6, 0.18, 0.38), mat(Color(0.9, 0.88, 0.82), Color(0.95, 0.85, 0.55), 0.5, 0.5), Vector3(0, 0.62, 0.02)))
	elif hid == "choi_jong_in":
		_hs(add_box(hips, Vector3(0.5, 0.1, 0.34), mat(Color(0.8, 0.14, 0.12), Color(1.0, 0.4, 0.15), 0.6, 0.6), Vector3(0, 0.62, 0.02)))
		for k0 in range(3):
			var fl2: MeshInstance3D = _hs(add_cone(head, 0.05, 0.26, mat(Color(1.0, 0.5, 0.15), Color(1.0, 0.45, 0.12), 1.8, 0.3), Vector3((float(k0) - 1.0) * 0.11, 0.38, -0.02)))
			fl2.rotation_degrees = Vector3(0, 0, -(float(k0) - 1.0) * 14.0)
		_hs(add_box(hips, Vector3(0.08, 0.36, 0.05), mat(Color(0.85, 0.15, 0.15), Color(0.85, 0.15, 0.15), 0.6, 0.4), Vector3(0, 0.36, 0.2)))
	elif hid == "min_byung_gu":
		_hs(add_sphere(head, 0.26, mat(Color(0.85, 0.95, 1.0), Color(0.5, 0.9, 1.0), 0.8, 0.6), Vector3(0, 0.2, -0.03))).scale = Vector3(1.05, 0.9, 1.05)
		var halo: MeshInstance3D = _hs(add_torus(head, 0.24, 0.29, mat(Color(0.8, 0.95, 1.0), Color(0.5, 0.9, 1.0), 1.6, 0.3), Vector3(0, 0.42, -0.08)))
		halo.rotation_degrees = Vector3(90, 0, 0)
	elif hid == "yoo_jinho":
		_hs(add_box(hips, Vector3(0.16, 0.14, 0.05), mat(col_in, col_in, 1.0, 0.4, 0.5), Vector3(0, 0.5, 0.19)))
	elif hid == "woo_jinchul":
		_hs(add_box(hips, Vector3(0.56, 0.14, 0.36), mat(Color(0.08, 0.09, 0.13), Color(0, 0, 0), 0.0, 0.55), Vector3(0, 0.64, 0)))
		_hs(add_box(hips, Vector3(0.07, 0.3, 0.04), mat(Color(0.3, 0.65, 1.0), Color(0.4, 0.75, 1.0), 0.9, 0.4), Vector3(0, 0.38, 0.19)))
		var shd: MeshInstance3D = _hs(add_box(hips, Vector3(0.08, 0.78, 0.56), m_metal, Vector3(-0.46, 0.28, 0.05)))
		shd.rotation_degrees = Vector3(0, 0, 6)
		_hs(add_box(hips, Vector3(0.03, 0.34, 0.2), m_acc, Vector3(-0.505, 0.3, 0.05)))
	elif hid == "hwang_dongsoo":
		for s1 in [-1.0, 1.0]:
			_hs(add_sphere(hips, 0.2, m_metal, Vector3(0.48 * s1, 0.62, 0))).scale = Vector3(1.2, 0.8, 1.1)
			_hs(add_sphere(hips, 0.11, mat(Color(0.12, 0.1, 0.1), Color(1.0, 0.35, 0.15), 0.6, 0.4, 0.6), Vector3(0.44 * s1, 0.34, 0.02)))
		_hs(add_box(head, Vector3(0.34, 0.06, 0.06), mat(Color(0.8, 0.15, 0.12), Color(0.9, 0.2, 0.15), 0.7, 0.4), Vector3(0, 0.24, 0.14)))
		_hs(add_box(hips, Vector3(0.58, 0.3, 0.36), mat(Color(0.36, 0.08, 0.07), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.46, 0)))
	elif hid == "go_gunhee":
		_hs(add_sphere(head, 0.23, mat(Color(0.86, 0.86, 0.88), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.18, -0.03))).scale = Vector3(1.02, 0.8, 1.02)
		_hs(add_box(hips, Vector3(0.66, 0.62, 0.4), mat(Color(0.9, 0.9, 0.88), Color(0, 0, 0), 0.0, 0.75), Vector3(0, 0.2, -0.02)))
		_hs(add_box(hips, Vector3(0.3, 0.1, 0.06), mat(Color(0.86, 0.7, 0.3), Color(0.9, 0.75, 0.35), 0.9, 0.35, 0.6), Vector3(0, 0.56, 0.2)))
		_hs(add_sphere(hips, 0.17, m_metal, Vector3(0.47, 0.62, 0))).scale = Vector3(1.2, 0.78, 1.1)
	elif hid == "thomas_andre":
		_hs(add_sphere(head, 0.25, mat(Color(0.88, 0.78, 0.5), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.18, -0.04))).scale = Vector3(1.15, 0.9, 1.15)
		for s2 in [-1.0, 1.0]:
			_hs(add_box(hips, Vector3(0.3, 0.28, 0.36), mat(Color(0.8, 0.62, 0.24), Color(1.0, 0.8, 0.35), 0.7, 0.3, 0.8), Vector3(0.5 * s2, 0.6, 0)))
			_hs(add_box(hips, Vector3(0.28, 0.28, 0.3), mat(Color(0.8, 0.62, 0.24), Color(1.0, 0.8, 0.35), 0.7, 0.3, 0.8), Vector3(0.46 * s2, 0.3, 0.02)))
		_hs(add_box(hips, Vector3(0.5, 0.4, 0.36), mat(Color(0.16, 0.15, 0.16), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.42, 0)))
	elif hid == "liu_zhigang":
		_hs(add_sphere(head, 0.1, m_ha, Vector3(0, 0.32, -0.08)))
		_hs(add_box(hips, Vector3(0.56, 1.0, 0.06), mat(Color(0.1, 0.16, 0.3), Color(0.2, 0.4, 0.9), 0.35, 0.85), Vector3(0, 0.02, -0.26)))
		_hs(add_box(hips, Vector3(0.34, 0.07, 0.06), mat(Color(0.86, 0.7, 0.3), Color(0.9, 0.75, 0.35), 0.9, 0.35, 0.6), Vector3(0, 0.44, 0.19)))
	elif hid == "goto_ryuji":
		_hs(add_box(head, Vector3(0.42, 0.07, 0.3), mat(Color(0.7, 0.1, 0.1), Color(0, 0, 0), 0.0, 0.7), Vector3(0, 0.28, 0)))
		_hs(add_box(hips, Vector3(0.6, 0.6, 0.38), mat(Color(0.08, 0.08, 0.1), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.28, 0)))
		_hs(add_box(hips, Vector3(0.16, 0.5, 0.05), mat(Color(0.5, 0.1, 0.1), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.1, 0.22)))
	elif hid == "sung_il_hwan":
		var hood0: MeshInstance3D = _hs(add_sphere(head, 0.25, mat(Color(0.06, 0.07, 0.1), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.14, -0.05)))
		hood0.scale = Vector3(1.05, 1.0, 1.1)
		_hs(add_box(hips, Vector3(0.62, 1.05, 0.06), mat(Color(0.06, 0.07, 0.1), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.02, -0.25)))
		_hs(add_box(hips, Vector3(0.14, 0.14, 0.05), mat(Color(0.5, 0.55, 0.7), Color(0.6, 0.7, 0.9), 0.8, 0.4, 0.5), Vector3(0, 0.46, 0.19)))
	elif hid == "ahn_sangmin":
		_hs(add_box(head, Vector3(0.24, 0.05, 0.04), mat(Color(0.4, 0.85, 1.0), Color(0.4, 0.85, 1.0), 1.2, 0.3), Vector3(0, 0.12, 0.17)))
		_hs(add_box(hips, Vector3(0.42, 0.5, 0.07), mat(Color(0.2, 0.24, 0.3), Color(0.4, 0.8, 1.0), 0.4, 0.5), Vector3(0, 0.34, 0.2)))
		_hs(add_box(hips, Vector3(0.5, 0.14, 0.34), mat(Color(0.3, 0.34, 0.4), Color(0, 0, 0), 0.0, 0.7), Vector3(0, 0.62, 0)))
	elif hid == "kanae_tawata":
		var tail2: MeshInstance3D = _hs(add_cone(head, 0.1, 0.6, m_ha, Vector3(0, 0.06, -0.3)))
		tail2.rotation_degrees = Vector3(-112, 0, 0)
		for s3 in [-1.0, 1.0]:
			_hs(add_box(hips, Vector3(0.26, 0.24, 0.28), mat(Color(0.85, 0.85, 0.9), Color(0.7, 0.9, 1.0), 0.5, 0.3, 0.7), Vector3(0.44 * s3, 0.32, 0.04)))
	elif hid == "kang_taeshik":
		var hood1: MeshInstance3D = _hs(add_sphere(head, 0.25, m_ha, Vector3(0, 0.14, -0.05)))
		hood1.scale = Vector3(1.05, 1.0, 1.1)
		_hs(add_box(head, Vector3(0.26, 0.1, 0.05), mat(Color(0.08, 0.08, 0.1), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.06, 0.16)))
		_hs(add_box(hips, Vector3(0.4, 0.1, 0.34), mat(Color(0.5, 0.1, 0.12), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.6, 0.02)))
	elif hid == "lee_ju_hee":
		_hs(add_box(hips, Vector3(0.56, 0.1, 0.34), mat(Color(0.9, 0.9, 0.95), Color(0.6, 0.9, 1.0), 0.5, 0.5), Vector3(0, 0.62, 0.02)))
		var halo3: MeshInstance3D = _hs(add_torus(head, 0.22, 0.27, mat(Color(0.9, 0.95, 1.0), Color(0.55, 0.9, 1.0), 1.2, 0.3), Vector3(0, 0.4, -0.08)))
		halo3.rotation_degrees = Vector3(90, 0, 0)
	elif hid == "song_chi_yul":
		_hs(add_sphere(head, 0.2, mat(Color(0.72, 0.72, 0.72), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.16, -0.02))).scale = Vector3(1.02, 0.8, 1.02)
		_hs(add_box(hips, Vector3(0.22, 0.16, 0.34), m_metal, Vector3(-0.44, 0.58, 0)))
		_hs(add_box(hips, Vector3(0.5, 0.1, 0.34), mat(Color(0.5, 0.34, 0.16), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.58, 0.02)))
	elif hid == "hwang_dongsuk":
		_hs(add_sphere(hips, 0.26, mat(Color(0.3, 0.2, 0.14), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.36, 0.12)))
		_hs(add_box(hips, Vector3(0.5, 0.16, 0.36), mat(Color(0.4, 0.26, 0.16), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.6, 0)))
	elif hid == "jo_gyu_hwan":
		_hs(add_box(hips, Vector3(0.44, 0.12, 0.34), mat(Color(0.24, 0.4, 0.48), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.6, 0.02)))
		_hs(add_box(hips, Vector3(0.14, 0.42, 0.04), mat(Color(0.24, 0.4, 0.48), Color(0, 0, 0), 0.0, 0.8), Vector3(0.2, 0.12, -0.22)))
	elif hid == "kim_sangshik":
		_hs(add_box(head, Vector3(0.42, 0.1, 0.36), mat(Color(0.34, 0.28, 0.18), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.26, 0)))
		_hs(add_sphere(head, 0.19, mat(Color(0.7, 0.7, 0.7), Color(0, 0, 0), 0.0, 0.85), Vector3(0, 0.1, 0.05))).scale = Vector3(0.9, 0.7, 0.9)

# 4.0 Part 2: boss-set armor look on the hunter (tints armor and cape, optional crown).
# 7.11: put a styled hunter model back to the default Jinwoo look before another style is applied.
static func reset_hunter_style(model: Dictionary) -> void:
	if model.is_empty() or not model.has("mats"):
		return
	var mats: Array = model["mats"]
	if mats.size() >= 5:
		_retex(mats[1], Color(0.1, 0.13, 0.2), "metal_armor")
		_retex(mats[2], Color(0.05, 0.06, 0.09), "leather")
		_retex(mats[3], Color(0.06, 0.08, 0.14), "cloth")
		_retex(mats[4], Color(0.72, 0.82, 0.94), "weapon_steel")
		set_albedo(mats[0], Color(0.72, 0.62, 0.54))
	if model.has("glow") and model["glow"] != null:
		var gm: StandardMaterial3D = model["glow"]
		gm.albedo_color = Color(0.35, 0.9, 1.0)
		gm.emission = Color(0.35, 0.9, 1.0)
	_clear_hstyle(model.get("hips"))
	_clear_hstyle(model.get("head"))
	_clear_hstyle(model.get("root"))
	if model.has("root") and model["root"] != null:
		(model["root"] as Node3D).scale = Vector3.ONE

static func tint_armor(model: Dictionary, armor_col: Color, cape_col: Color, crown_col: Color) -> void:
	if model.is_empty() or not model.has("mats"):
		return
	var mats: Array = model["mats"]
	if mats.size() >= 4:
		set_albedo(mats[1], armor_col)
		set_albedo(mats[3], cape_col)
	if crown_col.a > 0.0 and model.has("head"):
		var head: Node3D = model["head"]
		var cm: StandardMaterial3D = mat(crown_col, crown_col, 1.6, 0.3, 0.5)
		for k in range(3):
			var ang: float = -0.55 + 0.55 * float(k)
			var sp: MeshInstance3D = add_cone(head, 0.045, 0.26, cm, Vector3(sin(ang) * 0.16, 0.34, 0.0))
			sp.rotation_degrees = Vector3(0, 0, -rad_to_deg(ang) * 1.3)


# ================= 7.11: CHARACTER VARIETY, TEXTURE FLAIR HELPERS =================

static func set_tex_set(m: Material, set_name: String) -> void:
	if m == null:
		return
	_register_mat(m, set_name)

static func _retex(m: Material, col: Color, set_name: String) -> void:
	if m == null:
		return
	set_albedo(m, col)
	if m is ShaderMaterial:
		set_tex_set(m, set_name)

# 7.11: class-specific shadow soldiers - knight, assassin, ranger, mage; Igris blood-red.
static func build_shadow_class(glow_col: Color = Color(0.3, 0.85, 1.0), sclass: String = "knight", variant: int = 0, tier: int = 1, igris: bool = false, evo: int = 0) -> Dictionary:
	var body_col: Color = Color(0.07, 0.07, 0.12)
	var armor_col: Color = Color(0.10, 0.12, 0.20)
	var cape_col: Color = Color(0.03, 0.03, 0.07)
	if sclass == "assassin":
		body_col = Color(0.09, 0.08, 0.11)
		armor_col = Color(0.08, 0.08, 0.13)
		cape_col = Color(0.04, 0.03, 0.02)
	elif sclass == "ranger":
		body_col = Color(0.10, 0.10, 0.15)
		armor_col = Color(0.10, 0.14, 0.18)
		cape_col = Color(0.05, 0.08, 0.06)
	elif sclass == "mage":
		body_col = Color(0.10, 0.08, 0.18)
		armor_col = Color(0.16, 0.11, 0.30)
		cape_col = Color(0.05, 0.03, 0.12)
	var d: Dictionary = _humanoid(body_col, armor_col, glow_col, cape_col, 2.6, true)
	var root: Node3D = d["root"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var matsd: Array = d["mats"]
	var m_armor: Material = matsd[1]
	var m_dark: Material = matsd[2]
	var m_cape: Material = matsd[3]
	var m_glow: StandardMaterial3D = d["glow"]
	var m_edge: StandardMaterial3D = mat(glow_col, glow_col, 2.6, 0.25, 0.0, 1.0, true)
	var m_dk: StandardMaterial3D = mat(Color(0.04, 0.04, 0.07), Color(0, 0, 0), 0.0, 0.6, 0.4)
	matsd.append(m_edge)
	matsd.append(m_dk)
	var m_gold: StandardMaterial3D = mat(Color(0.72, 0.58, 0.28), glow_col, 0.8, 0.3, 0.6)
	matsd.append(m_gold)
	var wk: Node3D = d["weapon"]
	if igris:
		# Blood-Red Commander: crimson lacquer plates, red glow, black trim, horned helm, greatsword
		_retex(m_armor, Color(0.62, 0.12, 0.10), "crimson_plate")
		_retex(m_cape, Color(0.34, 0.04, 0.05), "cloth")
		_retex(m_dark, Color(0.12, 0.07, 0.07), "leather_v2")
		_retex(matsd[4], Color(0.55, 0.14, 0.12), "weapon_steel_v2")
		m_glow.albedo_color = Color(1.0, 0.28, 0.2)
		m_glow.emission = Color(1.0, 0.28, 0.2)
		m_edge.albedo_color = Color(1.0, 0.3, 0.22)
		m_edge.emission = Color(1.0, 0.3, 0.22)
		# horned crest and plume
		for s in [-1.0, 1.0]:
			var hn: MeshInstance3D = add_cone(head, 0.07, 0.5, m_gold, Vector3(0.17 * s, 0.4, 0.0))
			hn.rotation_degrees = Vector3(0, 0, -26.0 * s)
			add_box(hips, Vector3(0.24, 0.2, 0.36), m_armor, Vector3(0.47 * s, 0.62, 0.0))
			var spike: MeshInstance3D = add_cone(hips, 0.08, 0.36, m_gold, Vector3(0.56 * s, 0.8, 0.0))
			spike.rotation_degrees = Vector3(0, 0, -30.0 * s)
		add_cone(head, 0.1, 0.62, m_edge, Vector3(0.0, 0.62, -0.04))
		add_box(hips, Vector3(0.66, 1.05, 0.05), m_cape, Vector3(0.0, 0.1, -0.24))
		# greatsword: long red-black blade
		build_weapon_visual(wk, "igris", matsd[4], m_glow, m_dark, m_gold)
		wk.scale = Vector3(1.35, 1.35, 1.35)
		root.scale = Vector3(1.16, 1.18, 1.16)
		add_outlines(root, 0.017)
		var tsc_i: float = 1.0 + 0.04 * float(clamp(tier - 1, 0, 6))
		root.scale = root.scale * tsc_i
		return d
	if sclass == "knight":
		# plate armour, visored helm, pauldrons, tower-style shield, longsword
		_retex(m_armor, Color(0.24, 0.3, 0.44), "metal_armor_v2")
		_retex(m_cape, Color(0.10, 0.12, 0.22), "cloth")
		_retex(m_dark, Color(0.10, 0.1, 0.13), "leather_v2")
		build_weapon_class(wk, "longsword", matsd[4], m_glow, m_dark, m_gold)
		wk.scale = Vector3(1.1, 1.1, 1.1)
		add_box(head, Vector3(0.42, 0.16, 0.36), m_armor, Vector3(0, 0.2, 0))
		add_box(head, Vector3(0.34, 0.06, 0.1), m_edge, Vector3(0, 0.14, 0.16))
		add_cone(head, 0.06, 0.32, m_edge, Vector3(0, 0.44, -0.02))
		for s2 in [-1.0, 1.0]:
			var pl: MeshInstance3D = add_sphere(hips, 0.19, m_armor, Vector3(0.48 * s2, 0.6, 0.0))
			pl.scale = Vector3(1.2, 0.75, 1.1)
			add_box(hips, Vector3(0.22, 0.05, 0.22), m_gold, Vector3(0.48 * s2, 0.7, 0.0))
		# shield on the left forearm
		var fore_l: Node3D = d["fore_l"]
		add_box(fore_l, Vector3(0.06, 0.62, 0.46), m_armor, Vector3(-0.11, -0.1, 0.04))
		add_box(fore_l, Vector3(0.03, 0.24, 0.16), m_edge, Vector3(-0.145, -0.1, 0.04))
	elif sclass == "assassin":
		# lean hooded killer with scarf and twin daggers
		_retex(m_armor, Color(0.16, 0.15, 0.2), "leather_v2")
		_retex(m_cape, Color(0.09, 0.05, 0.08), "shadow_silk")
		build_weapon_class(wk, "dual", matsd[4], m_glow, m_dark, m_gold)
		var hood_a: MeshInstance3D = add_sphere(head, 0.24, m_cape, Vector3(0, 0.12, -0.04))
		hood_a.scale = Vector3(1.05, 0.95, 1.05)
		add_box(hips, Vector3(0.42, 0.1, 0.34), m_cape, Vector3(0, 0.58, 0.02))
		add_box(hips, Vector3(0.16, 0.5, 0.05), m_cape, Vector3(0.2, 0.0, -0.24))
		var off_n: Node3D = Node3D.new()
		off_n.position = Vector3(0, -0.26, 0.05)
		off_n.rotation_degrees = Vector3(-55, 0, 0)
		(d["fore_l"] as Node3D).add_child(off_n)
		build_dual_offhand(off_n, matsd[4], m_glow, m_dark, m_gold)
		root.scale = Vector3(0.95, 0.98, 0.95)
	elif sclass == "ranger":
		# hooded archer with quiver, cloak and bow
		_retex(m_armor, Color(0.16, 0.22, 0.2), "leather")
		_retex(m_cape, Color(0.08, 0.14, 0.1), "cloth_v2")
		var hood_r: MeshInstance3D = add_sphere(head, 0.25, m_cape, Vector3(0, 0.12, -0.05))
		hood_r.scale = Vector3(1.05, 0.95, 1.1)
		add_box(hips, Vector3(0.5, 0.72, 0.06), m_cape, Vector3(0, 0.08, -0.24))
		# quiver on the back
		var qv: Node3D = Node3D.new()
		qv.position = Vector3(0.24, 0.34, -0.26)
		qv.rotation_degrees = Vector3(0, 0, -22)
		hips.add_child(qv)
		add_cyl(qv, 0.09, 0.08, 0.62, m_dark, Vector3(0, 0, 0))
		for k in range(3):
			add_box(qv, Vector3(0.025, 0.3, 0.025), m_edge, Vector3(-0.04 + 0.04 * float(k), 0.36, 0.0))
		# bow in the left hand, blade hidden
		wk.visible = false
		var bow: MeshInstance3D = add_torus(d["fore_l"], 0.22, 0.26, m_dark, Vector3(-0.02, -0.24, 0.18))
		bow.rotation_degrees = Vector3(0, 0, 90)
		bow.scale = Vector3(0.7, 1.3, 0.7)
		add_box(d["fore_l"], Vector3(0.012, 0.56, 0.012), m_edge, Vector3(-0.02, -0.24, 0.06))
		root.scale = Vector3(0.97, 1.0, 0.97)
	else:
		# mage: long robe skirt, deep hood, arcane staff with floating rune ring
		_retex(m_armor, Color(0.3, 0.2, 0.5), "arcane_cloth")
		_retex(m_cape, Color(0.08, 0.06, 0.18), "shadow_silk")
		_retex(m_dark, Color(0.14, 0.1, 0.22), "cloth")
		build_weapon_class(wk, "spear", matsd[4], m_glow, m_dark, m_gold)
		if (d["leg_l"] as Node3D) != hips:
			(d["leg_l"] as Node3D).visible = false
			(d["leg_r"] as Node3D).visible = false
		add_cyl(hips, 0.32, 0.46, 1.25, m_armor, Vector3(0, 0.12, 0))
		var hood_m: MeshInstance3D = add_sphere(head, 0.27, m_cape, Vector3(0, 0.14, -0.04))
		hood_m.scale = Vector3(1.05, 1.15, 1.05)
		var rg: MeshInstance3D = add_torus(head, 0.24, 0.29, m_edge, Vector3(0, 0.36, -0.1))
		rg.rotation_degrees = Vector3(90, 0, 0)
		add_sphere(d["weapon"], 0.14, m_glow, Vector3(0, 1.1, 0))
		root.scale = Vector3(1.0, 1.04, 1.0)
	# variant accents (gate element / boss origin)
	if variant == 1:
		for s3 in [-1.0, 1.0]:
			var sp: MeshInstance3D = add_cone(head, 0.06, 0.34, m_edge, Vector3(0.16 * s3, 0.36, -0.02))
			sp.rotation_degrees = Vector3(0, 0, -28.0 * s3)
	elif variant == 2:
		var m_rk: Material = mat_surf(Color(0.2, 0.16, 0.14), 0, 0.65, 0.35, 0.0, Color(0, 0, 0), 1.0, 0.3, 0.4, 0.4, 1.0, false, "dungeon_rock", 1.0)
		add_box(hips, Vector3(0.84, 0.16, 0.4), m_rk, Vector3(0, 0.62, -0.02))
		matsd.append(m_rk)
		root.scale = root.scale * Vector3(1.1, 1.08, 1.1)
	elif variant == 4:
		var halo4: MeshInstance3D = add_torus(head, 0.26, 0.31, m_edge, Vector3(0, 0.36, -0.12))
		halo4.rotation_degrees = Vector3(90, 0, 0)
	elif variant == 5:
		add_cone(head, 0.09, 0.46, m_dk, Vector3(0, 0.46, 0))
		add_sphere(hips, 0.15, m_edge, Vector3(0, 0.42, 0.2))
		root.scale = root.scale * Vector3(1.08, 1.08, 1.08)
	var tsc: float = 1.0 + 0.045 * float(clamp(tier - 1, 0, 6))
	root.scale = root.scale * tsc
	add_outlines(d["root"], 0.016)
	return d

# 7.11: enemy silhouette variation per enemy kind (goblin family + shaman family).
static func _enemy_flair(d: Dictionary, look: String, family: String) -> void:
	if look == "" or not d.has("hips"):
		return
	var root: Node3D = d["root"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var mats: Array = d["mats"]
	var m_glow: StandardMaterial3D = d["glow"]
	var m_dark: StandardMaterial3D = mat(Color(0.06, 0.06, 0.08), Color(0, 0, 0), 0.0, 0.8, 0.2)
	mats.append(m_dark)
	if family == "goblin":
		var m_cloth: Material = mats[1]
		var m_wood: Material = mats[2]
		if look == "brute":
			var m_rock: Material = mat_surf(Color(0.2, 0.18, 0.16), 0, 0.7, 0.3, 0.0, Color(0, 0, 0), 1.0, 0.3, 0.35, 0.35, 1.0, false, "dungeon_rock_v2", 1.2)
			mats.append(m_rock)
			add_box(hips, Vector3(0.86, 0.2, 0.46), m_rock, Vector3(0, 0.56, 0))
			for s in [-1.0, 1.0]:
				add_box(hips, Vector3(0.28, 0.28, 0.3), m_rock, Vector3(0.46 * s, 0.5, 0))
				var tusk: MeshInstance3D = add_cone(head, 0.05, 0.24, m_wood, Vector3(0.14 * s, 0.06, 0.22))
				tusk.rotation_degrees = Vector3(0, 0, -20.0 * s)
			# heavy iron-bound club
			add_box(d["weapon"], Vector3(0.34, 0.34, 0.34), m_wood, Vector3(0, 0, 0.6))
			add_cone(d["weapon"], 0.05, 0.18, m_dark, Vector3(0.14, 0, 0.72)).rotation_degrees = Vector3(0, 0, -90)
			add_cone(d["weapon"], 0.05, 0.18, m_dark, Vector3(-0.14, 0, 0.72)).rotation_degrees = Vector3(0, 0, 90)
		elif look == "assassin":
			var hood: MeshInstance3D = add_sphere(head, 0.3, m_cloth, Vector3(0, 0.2, -0.04))
			hood.scale = Vector3(1.05, 0.95, 1.1)
			add_box(hips, Vector3(0.52, 0.1, 0.4), m_cloth, Vector3(0, 0.5, 0.02))
			add_box(hips, Vector3(0.16, 0.42, 0.04), m_cloth, Vector3(0.22, 0.1, -0.2))
			(d["weapon"] as Node3D).visible = false
			var ml: StandardMaterial3D = mat(Color(0.6, 0.7, 0.82), m_glow.emission, 0.8, 0.2, 0.8)
			add_box(d["arm_r"], Vector3(0.05, 0.05, 0.42), ml, Vector3(0, -0.4, 0.26))
			add_box(d["arm_l"], Vector3(0.05, 0.05, 0.42), ml, Vector3(0, -0.4, 0.26))
			root.scale = Vector3(0.8, 0.92, 0.8)
		elif look == "knight":
			var m_steel: Material = mat_surf(Color(0.34, 0.38, 0.48), 0, 0.32, 0.7, 0.0, Color(0, 0, 0), 1.0, 0.3, 0.7, 0.7, 1.0, false, "metal_armor_v2", 1.6)
			mats.append(m_steel)
			add_box(hips, Vector3(0.66, 0.54, 0.46), m_steel, Vector3(0, 0.28, 0))
			add_box(head, Vector3(0.56, 0.34, 0.44), m_steel, Vector3(0, 0.24, 0))
			add_box(head, Vector3(0.34, 0.06, 0.06), m_glow, Vector3(0, 0.22, 0.24))
			add_cone(head, 0.07, 0.4, m_glow, Vector3(0, 0.56, -0.02))
			for s2 in [-1.0, 1.0]:
				add_box(hips, Vector3(0.26, 0.18, 0.34), m_steel, Vector3(0.42 * s2, 0.48, 0))
			# sword instead of club + round shield
			(d["weapon"] as Node3D).visible = false
			var sw: Node3D = Node3D.new()
			sw.position = Vector3(0, -0.44, 0.06)
			sw.rotation_degrees = Vector3(-50, 0, 0)
			(d["arm_r"] as Node3D).add_child(sw)
			add_box(sw, Vector3(0.08, 0.08, 0.24), m_dark, Vector3(0, 0, 0.1))
			add_box(sw, Vector3(0.34, 0.07, 0.06), m_wood, Vector3(0, 0, 0.26))
			add_box(sw, Vector3(0.12, 0.05, 0.95), m_steel, Vector3(0, 0, 0.74))
			add_cone(sw, 0.07, 0.24, m_steel, Vector3(0, 0, 1.3)).rotation_degrees = Vector3(90, 0, 0)
			add_cyl(d["arm_l"], 0.34, 0.34, 0.08, m_steel, Vector3(-0.16, -0.44, 0.06)).rotation_degrees = Vector3(0, 0, 90)
			var boss: MeshInstance3D = add_sphere(d["arm_l"], 0.09, m_glow, Vector3(-0.22, -0.44, 0.06))
			boss.scale = Vector3(0.5, 1.0, 1.0)
		elif look == "scout":
			var feather: MeshInstance3D = add_cone(head, 0.05, 0.34, mats[1], Vector3(0.16, 0.32, -0.04))
			feather.rotation_degrees = Vector3(0, 0, -30)
	else:
		var m_robe: Material = mats[0]
		var m_trim: Material = mats[1]
		var m_wood: Material = mats[3]
		if look == "caster":
			var hat: MeshInstance3D = add_cone(hips, 0.3, 0.56, m_robe, Vector3(0, 1.58, 0))
			hat.rotation_degrees = Vector3(-8, 0, 6)
			add_sphere(hips, 0.11, m_glow, Vector3(0.34, 0.94, 0.24))
			_retex(m_robe, Color(0.24, 0.16, 0.42), "arcane_cloth")
		elif look == "wraith":
			var wisp: MeshInstance3D = add_cone(hips, 0.3, 0.7, m_robe, Vector3(0, 0.2, 0))
			wisp.rotation_degrees = Vector3(180, 0, 0)
			add_torus(hips, 0.34, 0.39, m_glow, Vector3(0, 0.86, 0)).rotation_degrees = Vector3(90, 0, 0)
			_retex(m_robe, Color(0.34, 0.44, 0.56), "shadow_silk")
		elif look == "specter":
			for s in [-1.0, 1.0]:
				add_cone(hips, 0.08, 0.4, m_trim, Vector3(0.24 * s, 1.5, 0)).rotation_degrees = Vector3(0, 0, 26.0 * s)
			add_sphere(hips, 0.1, m_glow, Vector3(-0.3, 0.9, 0.2))
			add_sphere(hips, 0.08, m_glow, Vector3(0.34, 1.1, 0.16))
			_retex(m_robe, Color(0.16, 0.12, 0.28), "cloth")
		elif look == "seer":
			var eye3: MeshInstance3D = add_sphere(hips, 0.06, m_glow, Vector3(0, 1.38, 0.19))
			for k in range(5):
				var ang2: float = float(k) / 5.0 * TAU
				add_cone(hips, 0.04, 0.2, m_glow, Vector3(cos(ang2) * 0.2, 1.46, sin(ang2) * 0.2)).rotation_degrees = Vector3(sin(ang2) * 30, 0, -cos(ang2) * 30)
			_retex(m_robe, Color(0.2, 0.34, 0.44), "arcane_cloth")
		elif look == "summoner":
			for s2 in [-1.0, 1.0]:
				add_cone(hips, 0.06, 0.38, m_trim, Vector3(0.14 * s2, 1.48, 0)).rotation_degrees = Vector3(0, 0, -24.0 * s2)
			add_box(hips, Vector3(0.42, 0.5, 0.06), m_trim, Vector3(0, 0.86, -0.26))
			add_sphere(d["weapon"], 0.06, m_glow, Vector3(0, 0.7, 0.1))
			_retex(m_robe, Color(0.32, 0.16, 0.12), "cloth_v2")
		elif look == "magi":
			var big_hood: MeshInstance3D = add_sphere(hips, 0.29, m_trim, Vector3(0, 1.3, -0.05))
			big_hood.scale = Vector3(1.0, 1.2, 1.05)
			add_box(hips, Vector3(0.06, 0.4, 0.04), m_glow, Vector3(0, 0.9, 0.29))
			add_box(hips, Vector3(0.2, 0.05, 0.04), m_glow, Vector3(0, 0.98, 0.29))
			_retex(m_robe, Color(0.1, 0.08, 0.14), "shadow_silk")
		elif look == "reaper":
			_retex(m_robe, Color(0.06, 0.06, 0.08), "shadow_silk")
			(d["weapon"] as Node3D).visible = false
			var sc_n: Node3D = Node3D.new()
			sc_n.position = Vector3(0, -0.4, 0.05)
			sc_n.rotation_degrees = Vector3(-35, 0, 0)
			(d["arm_r"] as Node3D).add_child(sc_n)
			add_cyl(sc_n, 0.035, 0.04, 1.7, m_wood, Vector3(0, 0.4, 0))
			var blade: MeshInstance3D = add_box(sc_n, Vector3(0.06, 0.1, 1.1), m_glow, Vector3(0.4, 1.22, 0))
			blade.rotation_degrees = Vector3(0, 0, 18)
			add_cone(sc_n, 0.05, 0.3, m_glow, Vector3(0.9, 1.05, 0)).rotation_degrees = Vector3(0, 0, 120)
			var skull: MeshInstance3D = add_sphere(head, 0.14, mat(Color(0.8, 0.78, 0.7), Color(0, 0, 0), 0.0, 0.6), Vector3(0, 1.26, 0.16))
			skull.scale = Vector3(0.9, 1.0, 0.7)

# 7.11: per-boss texture sets and signature extras on top of the base boss builds.
static func _boss_flair(d: Dictionary, variant: String) -> void:
	if d.is_empty() or not d.has("mats"):
		return
	var mats: Array = d["mats"]
	var hips: Node3D = d["hips"]
	var head: Node3D = d["head"]
	var m_armor: Material = mats[1]
	var m_cape: Material = mats[3]
	var m_blade: Material = mats[4]
	var m_dark: Material = mats[2]
	var set_a: String = "boss_armor"
	var set_b: String = "boss_armor_v2"
	var set_c: String = "cloth"
	var set_d: String = "weapon_steel"
	if variant == "warden" or variant == "tyrant":
		set_a = "metal_armor_v2"
		set_b = "rune_stone"
		set_c = "cloth_v2"
	if variant == "chief":
		set_a = "hide"
		set_b = "hide"
		set_c = "cloth"
	if variant == "behemoth" or variant == "colossus":
		set_a = "dungeon_rock_v2"
		set_b = "boss_armor"
		set_c = "cloth"
	if variant == "cardinal" or variant == "seraph":
		set_a = "arcane_cloth"
		set_b = "shadow_silk"
		set_c = "shadow_silk"
	if variant == "echo" or variant == "monarch" or variant == "absolute":
		set_a = "boss_armor_v2"
		set_c = "shadow_silk"
	if variant == "architect" or variant == "stone_colossus":
		set_a = "rune_stone"
		set_b = "rune_stone"
		set_c = "cloth_v2"
	if variant == "serpent" or variant == "wyvern":
		set_a = "hide"
		set_b = "hide"
		set_c = "leather"
	if variant == "igris":
		set_a = "crimson_plate"
		set_b = "crimson_plate"
		set_c = "cloth"
		set_d = "weapon_steel_v2"
	_retex(m_armor, Color(1.0, 1.0, 1.0).lerp(mat_armor_tint(variant), 0.85), set_a)
	if mats.size() >= 6:
		_retex(mats[5], mat_armor_tint(variant), set_b)
	_retex(m_cape, mat_cape_tint(variant), set_c)
	if mats.size() >= 5:
		_retex(m_blade, Color(1.0, 1.0, 1.0), set_d)
	# signature extras
	if variant == "chief":
		add_box(hips, Vector3(0.18, 0.16, 0.1), mat(Color(0.85, 0.8, 0.66), Color(0, 0, 0), 0.0, 0.6), Vector3(0, 0.56, 0.22))
		add_cone(head, 0.1, 0.5, mat(Color(0.75, 0.68, 0.5), Color(0, 0, 0), 0.0, 0.7), Vector3(0, 0.4, 0))
	elif variant == "behemoth":
		for s in [-1.0, 1.0]:
			var bhorn: MeshInstance3D = add_cone(head, 0.08, 0.44, m_dark, Vector3(0.2 * s, 0.36, 0.02))
			bhorn.rotation_degrees = Vector3(0, 0, -32.0 * s)
		add_box(hips, Vector3(0.5, 0.5, 0.06), m_cape, Vector3(0, -0.2, -0.3))
	elif variant == "echo":
		var eh: MeshInstance3D = add_sphere(head, 0.28, m_cape, Vector3(0, 0.14, -0.04))
		eh.scale = Vector3(1.05, 1.05, 1.1)
	elif variant == "sovereign":
		add_box(hips, Vector3(0.62, 0.92, 0.06), m_cape, Vector3(0, 0.05, -0.26))
	elif variant == "monarch":
		for k in range(2):
			var sgn: float = -1.0 if k == 0 else 1.0
			add_cone(head, 0.07, 0.54, m_armor, Vector3(0.16 * sgn, 0.46, 0))
		add_box(hips, Vector3(0.86, 1.15, 0.07), m_cape, Vector3(0, 0.08, -0.3))
	elif variant == "cardinal":
		for i in range(4):
			var ang: float = (float(i) - 1.5) * 0.5
			var ten: MeshInstance3D = add_cyl(hips, 0.03, 0.1, 0.6, m_cape, Vector3(sin(ang) * 0.36, 0.16, 0.3 + cos(ang) * 0.14))
			ten.rotation_degrees = Vector3(60.0 + 8.0 * float(i), 0, 0)
		add_cone(head, 0.06, 0.5, m_cape, Vector3(0, 0.52, -0.14)).rotation_degrees = Vector3(-32, 0, 0)
	elif variant == "tyrant":
		add_box(hips, Vector3(0.86, 0.96, 0.07), m_cape, Vector3(0, 0.08, -0.3))
		for s2 in [-1.0, 1.0]:
			add_cone(hips, 0.06, 0.44, m_armor, Vector3(0.5 * s2, 0.72, 0.04)).rotation_degrees = Vector3(0, 0, -24.0 * s2)
	elif variant == "seraph":
		add_box(hips, Vector3(0.44, 1.0, 0.06), m_cape, Vector3(0, 0.06, -0.3))
		add_cone(head, 0.07, 0.4, m_cape, Vector3(0, 0.44, 0))
	elif variant == "architect":
		add_box(hips, Vector3(0.56, 0.07, 0.4), m_armor, Vector3(0, 0.68, 0))
		add_box(head, Vector3(0.4, 0.06, 0.3), m_armor, Vector3(0, 0.3, 0))
	elif variant == "absolute":
		add_box(hips, Vector3(0.96, 1.25, 0.07), m_cape, Vector3(0, 0.08, -0.32))
		add_box(head, Vector3(0.46, 0.1, 0.08), m_armor, Vector3(0, 0.38, 0.18))
	elif variant == "igris":
		add_box(hips, Vector3(0.8, 1.2, 0.07), m_cape, Vector3(0.0, 0.08, -0.26))
	elif variant == "serpent":
		for i2 in range(4):
			add_cone(head, 0.06, 0.32, m_cape, Vector3(0, 0.26, -0.2 - 0.28 * float(i2))).rotation_degrees = Vector3(-70, 0, 0)
	elif variant == "wyvern":
		add_box(hips, Vector3(0.3, 0.3, 0.7), m_cape, Vector3(0, 0.2, -1.9))

static func mat_armor_tint(variant: String) -> Color:
	if variant == "warden":
		return Color(0.55, 0.8, 1.0)
	if variant == "tyrant":
		return Color(0.6, 0.86, 1.0)
	if variant == "behemoth":
		return Color(0.9, 0.36, 0.18)
	if variant == "colossus":
		return Color(0.95, 0.4, 0.16)
	if variant == "echo":
		return Color(0.62, 0.4, 0.95)
	if variant == "sovereign":
		return Color(0.9, 0.86, 0.5)
	if variant == "monarch":
		return Color(0.85, 0.26, 0.3)
	if variant == "emperor":
		return Color(1.0, 0.76, 0.3)
	if variant == "cardinal":
		return Color(0.2, 0.72, 0.82)
	if variant == "seraph":
		return Color(0.65, 0.42, 1.0)
	if variant == "architect":
		return Color(0.8, 0.8, 0.9)
	if variant == "absolute":
		return Color(1.0, 0.72, 0.32)
	if variant == "igris":
		return Color(0.72, 0.14, 0.12)
	if variant == "serpent":
		return Color(0.34, 0.62, 0.3)
	if variant == "wyvern":
		return Color(0.44, 0.3, 0.6)
	if variant == "chief":
		return Color(0.42, 0.62, 0.34)
	return Color(0.8, 0.8, 0.85)

static func mat_cape_tint(variant: String) -> Color:
	if variant == "warden" or variant == "tyrant":
		return Color(0.16, 0.28, 0.46)
	if variant == "behemoth" or variant == "colossus":
		return Color(0.3, 0.1, 0.04)
	if variant == "echo" or variant == "seraph" or variant == "monarch":
		return Color(0.1, 0.06, 0.18)
	if variant == "emperor":
		return Color(0.34, 0.2, 0.06)
	if variant == "cardinal":
		return Color(0.06, 0.2, 0.26)
	if variant == "absolute":
		return Color(0.36, 0.24, 0.08)
	if variant == "igris":
		return Color(0.34, 0.05, 0.06)
	return Color(0.12, 0.14, 0.22)

static func build_boss_variant(variant: String, glow_col: Color = Color(1.0, 0.25, 0.2)) -> Dictionary:
	var d: Dictionary = _build_boss_variant_base(variant, glow_col)
	_boss_flair(d, variant)
	return d
