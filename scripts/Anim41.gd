extends RefCounted
# ============================================================================
# Gates 4.1 - animation helpers: pose blending, cape sway, real stride rate
#
# Drop at scripts/Anim41.gd. Three independent helpers; use any or all.
#
# ---------------------------------------------------------------------------
# 1. PoseBlend - stops every state change from snapping in one frame
#
# Player and Enemy both write absolute rotations straight onto the bones, so a
# strike ending into a run teleports the arms. This captures the pose the
# moment the state changes, then eases the written pose out of it.
#
#   var blend := Anim41.PoseBlend.new()
#   # whenever you switch animation state (attack -> locomotion -> flinch ...):
#   blend.capture(model)
#   # at the END of _animate(), after every pose call:
#   blend.blend(model, delta)
#
# ---------------------------------------------------------------------------
# 2. CapeSway - the cape is welded to the hips today; this gives it lag
#
#   var sway := Anim41.CapeSway.new(cape_node)
#   # every frame, after the pose is written:
#   sway.update(delta, hips_velocity_world, player_basis)
#
# ---------------------------------------------------------------------------
# 3. Anim41.stride_rate - feet that match the ground
#
# stride = 7.5 + 4.2 * run uses a normalised speed, so at half speed the legs
# still cycle at a fixed rate and the feet skate. This gives the phase advance
# in radians per second for an actual ground speed.
#
#   gait_phase += Anim41.stride_rate(velocity.length(), 0.86) * delta
# ============================================================================

const PARTS: Array = ["hips", "head", "arm_l", "arm_r", "leg_l", "leg_r"]

# ---------------------------------------------------------------- PoseBlend
class PoseBlend:
	var _nodes: Array = []
	var _rot: Array = []
	var _pos: Array = []
	var _dur: float = 0.09
	var _t: float = 0.0

	func _init(dur: float = 0.09) -> void:
		_dur = maxf(0.01, dur)

	# Call the frame the animation state changes.
	func capture(md: Dictionary) -> void:
		_nodes.clear()
		_rot.clear()
		_pos.clear()
		for k in PARTS:
			if not md.has(k):
				continue
			var n = md[k]
			if n == null or not is_instance_valid(n) or not (n is Node3D):
				continue
			_nodes.append(n)
			_rot.append((n as Node3D).rotation)
			_pos.append((n as Node3D).position)
		_t = 0.0

	# Call after the pose functions have written the target pose.
	func blend(md: Dictionary, delta: float) -> void:
		if _nodes.is_empty():
			return
		if _t >= _dur:
			return
		_t += delta
		var w: float = clampf(_t / _dur, 0.0, 1.0)
		w = w * w * (3.0 - 2.0 * w)
		for i in range(_nodes.size()):
			var n = _nodes[i]
			if n == null or not is_instance_valid(n):
				continue
			var nn: Node3D = n
			nn.rotation = (_rot[i] as Vector3).lerp(nn.rotation, w)
			nn.position = (_pos[i] as Vector3).lerp(nn.position, w)

	func active() -> bool:
		return _t < _dur

# ---------------------------------------------------------------- CapeSway
class CapeSway:
	var node: Node3D = null
	var _ang: Vector2 = Vector2.ZERO      # x = pitch back, y = yaw
	var _vel: Vector2 = Vector2.ZERO
	var _rest: Vector3 = Vector3.ZERO

	const STIFF: float = 26.0
	const DAMP: float = 7.5
	const PITCH_MAX: float = 0.55
	const YAW_MAX: float = 0.42

	func _init(cape: Node3D) -> void:
		node = cape
		if node != null and is_instance_valid(node):
			_rest = node.rotation

	# velocity_world: the character's velocity. basis: the character's basis,
	# so the sway follows the body rather than the world.
	func update(delta: float, velocity_world: Vector3, basis: Basis) -> void:
		if node == null or not is_instance_valid(node):
			return
		var local_v: Vector3 = basis.inverse() * velocity_world
		# moving forward pushes the cape back; strafing swings it sideways
		var target: Vector2 = Vector2(
			clampf(local_v.z * 0.055, -PITCH_MAX, PITCH_MAX),
			clampf(-local_v.x * 0.045, -YAW_MAX, YAW_MAX))
		_vel += (target - _ang) * STIFF * delta
		_vel *= maxf(0.0, 1.0 - DAMP * delta)
		_ang += _vel * delta
		node.rotation = _rest + Vector3(_ang.x, _ang.y, 0.0)

# ---------------------------------------------------------------- stride
# Radians per second of gait phase for a real ground speed.
# leg_len is the distance from hip to foot in metres (0.86 on the hunter rig).
static func stride_rate(speed_mps: float, leg_len: float = 0.86) -> float:
	if leg_len <= 0.01:
		leg_len = 0.86
	# one full cycle covers roughly two strides, and a stride is about 1.6 legs
	var cycle_m: float = leg_len * 3.2
	var cycles_per_sec: float = maxf(0.0, speed_mps) / maxf(0.01, cycle_m)
	# a floor so a standing character still breathes rather than freezing
	return TAU * cycles_per_sec + 1.2
