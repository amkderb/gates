extends Node3D

# 6.1: the hunter's own shadow pool - a flat elliptical ink disc on the ground under the
# hunter that widens to call the squad out and returns to its idle size after. Near-black
# core with a faint violet edge and soft concentric scan rings, in the same in-world
# hologram/ink language as Holo.gd. One flat quad, no backing panel, no new lights, no
# texture files. Static at rest; the caller only eases the width, depth and alpha.

const POOL_SHADER: String = "shader_type spatial;\nrender_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;\nuniform vec4 core : source_color = vec4(0.015, 0.012, 0.035, 1.0);\nuniform vec4 edge : source_color = vec4(0.42, 0.26, 0.82, 1.0);\nuniform float k = 0.0;\nuniform float fx = 0.0;\nvoid fragment() {\n\tvec2 p = (UV - vec2(0.5)) * 2.0;\n\tfloat r = length(p);\n\tfloat disc = clamp(1.0 - smoothstep(0.80, 1.0, r), 0.0, 1.0);\n\tfloat rim = smoothstep(0.62, 0.93, r) * (1.0 - smoothstep(0.93, 1.0, r));\n\tfloat scan = step(0.62, fract(r * 6.0)) * 0.10;\n\tALBEDO = mix(core.rgb, edge.rgb, clamp((rim * 0.75 + scan) * fx, 0.0, 1.0));\n\tALPHA = clamp(disc * k, 0.0, 1.0);\n}\n"

const CORE_COL: Color = Color(0.015, 0.012, 0.035, 1.0)
const EDGE_COL: Color = Color(0.42, 0.26, 0.82, 1.0)

var mat: ShaderMaterial = null
var quad: MeshInstance3D = null

func build() -> void:
	var sh: Shader = Shader.new()
	sh.code = POOL_SHADER
	mat = ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("core", CORE_COL)
	mat.set_shader_parameter("edge", EDGE_COL)
	mat.set_shader_parameter("k", 0.0)
	mat.set_shader_parameter("fx", 0.0)
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	quad = MeshInstance3D.new()
	quad.mesh = qm
	quad.material_override = mat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	quad.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	quad.position = Vector3(0.0, 0.05, 0.0)
	add_child(quad)

func apply(width: float, depth: float, alpha_k: float, fx_k: float = 0.0) -> void:
	if quad == null or not is_instance_valid(quad):
		return
	quad.scale = Vector3(max(width, 0.05), max(depth, 0.05), 1.0)
	if mat != null:
		mat.set_shader_parameter("k", clampf(alpha_k, 0.0, 1.0))
		mat.set_shader_parameter("fx", clampf(fx_k, 0.0, 1.0))
