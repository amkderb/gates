extends RefCounted

# 5.9: the one hologram pane shader the class cards and the ARISE hologram share:
# additive, unshaded, alpha driven by the caller (k), horizontal scanlines and thin corner
# brackets - no backing panel, no dark fill. Nothing here pulses or flashes; the callers only
# fade the k value softly.
const SYSTEM: Color = Color(0.45, 0.86, 1.0)
const GATE: Color = Color(0.72, 0.52, 1.0)
const GOLD: Color = Color(1.0, 0.84, 0.45)

const PANE_SHADER: String = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;\nuniform vec4 tint : source_color = vec4(0.45, 0.86, 1.0, 1.0);\nuniform float k = 0.0;\nuniform float brk = 1.0;\nuniform float scan_n = 46.0;\nuniform float arm_u = 0.16;\nuniform float arm_v = 0.115;\nuniform float thick_u = 0.012;\nuniform float thick_v = 0.008;\nvoid fragment() {\n\tvec2 uv = UV;\n\tfloat cx = min(uv.x, 1.0 - uv.x);\n\tfloat cy = min(uv.y, 1.0 - uv.y);\n\tfloat hbar = step(cy, thick_v) * step(cx, arm_u);\n\tfloat vbar = step(cx, thick_u) * step(cy, arm_v);\n\tfloat br = clamp(hbar + vbar, 0.0, 1.0);\n\tfloat sl = step(0.55, fract(uv.y * scan_n));\n\tfloat a = br * 0.62 * brk + sl * 0.09;\n\tALBEDO = tint.rgb * (1.0 + br * 0.9 * brk);\n\tALPHA = clamp(a * k, 0.0, 1.0);\n}\n"

static func pane_material(tint: Color) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = PANE_SHADER
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("k", 0.0)
	m.set_shader_parameter("brk", 1.0)
	return m
