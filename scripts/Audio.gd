extends Node

# All sound and music in Gates is synthesized at runtime, sample by sample.
# No audio files are bundled.

const SFX_RATE: int = 16000
const MUSIC_RATE: int = 8000
const POOL: int = 12

var main = null
var streams: Dictionary = {}
var players: Array = []
var next_player: int = 0
var music_player: AudioStreamPlayer = null
var sfx_vol: float = 0.8
var music_vol: float = 0.45
var music_started: bool = false
var queue: Array = []
var last_play_ms: Dictionary = {}

func setup(main_ref) -> void:
	main = main_ref
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_streams()
	for i in range(POOL):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		players.append(p)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	music_player.stream = streams["music"]
	add_child(music_player)

func _wav(data: PackedByteArray, rate: int, loop: bool = false) -> AudioStreamWAV:
	var w: AudioStreamWAV = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(data.size() / 2)
	else:
		w.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return w

func _tone(f0: float, f1: float, dur: float, vol: float, wave: String, attack: float = 0.004, shape: float = 1.0, vib: float = 0.0, vibf: float = 0.0) -> AudioStreamWAV:
	var rate: int = SFX_RATE
	var n: int = int(max(1.0, dur * float(rate)))
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 2)
	var phase: float = 0.0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 9001
	for i in range(n):
		var t: float = float(i) / float(rate)
		var u: float = float(i) / float(n)
		var f: float = lerpf(f0, f1, u)
		if vib > 0.0 and vibf > 0.0:
			f += sin(TAU * vibf * t) * vib
		phase += f / float(rate)
		var x: float = 0.0
		if wave == "sine":
			x = sin(TAU * phase)
		elif wave == "saw":
			x = 2.0 * (phase - floorf(phase + 0.5))
		elif wave == "square":
			x = 1.0 if sin(TAU * phase) >= 0.0 else -1.0
		elif wave == "tri":
			x = 4.0 * absf(phase - floorf(phase + 0.5)) - 1.0
		else:
			x = rng.randf_range(-1.0, 1.0)
		var env: float = 1.0
		if attack > 0.0 and t < attack:
			env = t / attack
		env *= pow(clampf(1.0 - u, 0.0, 1.0), shape)
		var v: float = clampf(x * vol * env, -1.0, 1.0)
		data.encode_s16(i * 2, int(round(v * 32767.0)))
	return _wav(data, rate, false)

func _noise_sweep(dur: float, vol: float, f0: float, f1: float, shape: float = 1.4) -> AudioStreamWAV:
	var rate: int = SFX_RATE
	var n: int = int(max(1.0, dur * float(rate)))
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 777
	var lp: float = 0.0
	for i in range(n):
		var u: float = float(i) / float(n)
		var fc: float = lerpf(f0, f1, u)
		var a: float = clampf(TAU * fc / float(rate), 0.0, 1.0)
		lp += (rng.randf_range(-1.0, 1.0) - lp) * a
		var env: float = clampf(u / 0.03, 0.0, 1.0) * pow(clampf(1.0 - u, 0.0, 1.0), shape)
		var v: float = clampf(lp * vol * env, -1.0, 1.0)
		data.encode_s16(i * 2, int(round(v * 32767.0)))
	return _wav(data, rate, false)

func _osc_init(freq: float, rate: int) -> Array:
	var w: float = TAU * freq / float(rate)
	return [1.0, 0.0, cos(w), sin(w)]

func _adv(osc: Array) -> float:
	var nx: float = float(osc[0]) * float(osc[2]) - float(osc[1]) * float(osc[3])
	osc[1] = float(osc[0]) * float(osc[3]) + float(osc[1]) * float(osc[2])
	osc[0] = nx
	return float(osc[1])

func _build_music() -> AudioStreamWAV:
	var rate: int = MUSIC_RATE
	var dur: float = 8.0
	var n: int = int(dur * float(rate))
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4242
	var lp: float = 0.0
	var na: float = clampf(TAU * 320.0 / float(rate), 0.0, 1.0)
	var o1: Array = _osc_init(55.0, rate)
	var o2: Array = _osc_init(82.5, rate)
	var o3: Array = _osc_init(110.0, rate)
	var l1: Array = _osc_init(0.25, rate)
	var l2: Array = _osc_init(0.125, rate)
	var pulse_w: float = TAU * 41.25 / float(rate)
	var pulse_cs: float = cos(pulse_w)
	var pulse_sn: float = sin(pulse_w)
	var px: float = 1.0
	var py: float = 0.0
	var pp: int = 0
	var period: int = int(2.0 * float(rate))
	var plen: int = int(0.075 * float(rate))
	for i in range(n):
		var u: float = float(i) / float(n)
		var v: float = _adv(o1) * 0.22
		v += _adv(o2) * 0.10 * (0.65 + 0.35 * _adv(l1))
		v += _adv(o3) * 0.055 * (0.5 + 0.5 * _adv(l2))
		lp += (rng.randf_range(-1.0, 1.0) - lp) * na
		v += lp * 0.055 * sin(PI * u)
		if pp < plen:
			var nx: float = px * pulse_cs - py * pulse_sn
			py = px * pulse_sn + py * pulse_cs
			px = nx
			v += py * 0.16 * exp(-float(pp) * 8.0 / float(rate))
		pp += 1
		if pp >= period:
			pp = 0
			px = 1.0
			py = 0.0
		var iv: int = int(round(clampf(v, -1.0, 1.0) * 32767.0))
		data.encode_s16(i * 2, iv)
	return _wav(data, rate, true)

func _build_streams() -> void:
	streams["music"] = _build_music()
	queue = ["click", "back", "swing", "hit", "crit", "kill", "hurt", "dodge", "skill", "ruler", "stealth", "dash", "bloodlust", "rush", "domain", "arise", "rise", "pickup", "gold", "boss", "slam", "clear", "levelup", "rankup", "quest", "ach", "deny", "combo", "defeat", "ult", "step", "break", "rune", "summon", "support", "open", "close", "artifact", "milestone", "hunter"]
	for nm in ["click", "back", "swing", "hit", "pickup", "gold", "hurt", "kill"]:
		_build_named(nm)
		queue.erase(nm)

func _process(_delta: float) -> void:
	if queue.is_empty():
		return
	_build_named(str(queue.pop_front()))

func _build_named(sname: String) -> void:
	if streams.has(sname):
		return
	if sname == "click":
		streams[sname] = _tone(1150.0, 920.0, 0.055, 0.42, "sine", 0.003, 2.0)
	elif sname == "back":
		streams[sname] = _tone(620.0, 430.0, 0.07, 0.4, "sine", 0.003, 2.0)
	elif sname == "swing":
		streams[sname] = _noise_sweep(0.13, 0.5, 900.0, 320.0, 1.2)
	elif sname == "hit":
		streams[sname] = _noise_sweep(0.10, 0.7, 750.0, 220.0, 1.8)
	elif sname == "crit":
		streams[sname] = _tone(1600.0, 950.0, 0.16, 0.55, "tri", 0.002, 2.2)
	elif sname == "kill":
		streams[sname] = _tone(330.0, 70.0, 0.24, 0.55, "saw", 0.003, 1.6)
	elif sname == "hurt":
		streams[sname] = _tone(210.0, 82.0, 0.2, 0.6, "saw", 0.003, 1.5)
	elif sname == "dodge":
		streams[sname] = _noise_sweep(0.14, 0.45, 420.0, 1700.0, 1.0)
	elif sname == "skill":
		streams[sname] = _noise_sweep(0.24, 0.5, 320.0, 1150.0, 1.0)
	elif sname == "ruler":
		streams[sname] = _tone(230.0, 72.0, 0.42, 0.6, "saw", 0.012, 1.3, 9.0, 13.0)
	elif sname == "stealth":
		streams[sname] = _noise_sweep(0.4, 0.5, 1500.0, 240.0, 1.0)
	elif sname == "dash":
		streams[sname] = _tone(1450.0, 180.0, 0.18, 0.5, "sine", 0.003, 1.4)
	elif sname == "bloodlust":
		streams[sname] = _tone(96.0, 122.0, 0.5, 0.62, "saw", 0.03, 1.0, 14.0, 22.0)
	elif sname == "rush":
		streams[sname] = _noise_sweep(0.22, 0.5, 600.0, 1800.0, 1.2)
	elif sname == "domain":
		streams[sname] = _tone(72.0, 42.0, 0.8, 0.68, "sine", 0.05, 1.0, 3.0, 4.0)
	elif sname == "arise":
		streams[sname] = _tone(98.0, 33.0, 1.0, 0.72, "saw", 0.12, 1.0, 2.0, 3.5)
	elif sname == "rise":
		streams[sname] = _tone(180.0, 520.0, 0.45, 0.48, "tri", 0.05, 1.2)
	elif sname == "pickup":
		streams[sname] = _tone(1250.0, 1600.0, 0.065, 0.3, "sine", 0.003, 2.0)
	elif sname == "gold":
		streams[sname] = _tone(1500.0, 2000.0, 0.11, 0.32, "tri", 0.003, 2.0)
	elif sname == "boss":
		streams[sname] = _tone(82.0, 43.0, 1.1, 0.8, "saw", 0.1, 1.0, 9.0, 17.0)
	elif sname == "slam":
		streams[sname] = _tone(80.0, 30.0, 0.4, 0.8, "sine", 0.004, 1.4)
	elif sname == "clear":
		streams[sname] = _tone(523.0, 784.0, 0.8, 0.48, "tri", 0.02, 1.2)
	elif sname == "levelup":
		streams[sname] = _tone(440.0, 880.0, 0.6, 0.42, "tri", 0.02, 1.2)
	elif sname == "rankup":
		streams[sname] = _tone(62.0, 165.0, 1.3, 0.66, "saw", 0.15, 1.0, 6.0, 5.0)
	elif sname == "quest":
		streams[sname] = _tone(700.0, 1050.0, 0.35, 0.42, "tri", 0.02, 1.6)
	elif sname == "ach":
		streams[sname] = _tone(880.0, 1320.0, 0.45, 0.42, "tri", 0.02, 1.6)
	elif sname == "deny":
		streams[sname] = _tone(200.0, 155.0, 0.14, 0.36, "square", 0.004, 1.5)
	elif sname == "combo":
		streams[sname] = _tone(980.0, 1240.0, 0.06, 0.32, "sine", 0.002, 2.0)
	elif sname == "defeat":
		streams[sname] = _tone(140.0, 45.0, 1.0, 0.65, "saw", 0.02, 1.2)
	elif sname == "ult":
		streams[sname] = _tone(180.0, 58.0, 0.9, 0.62, "tri", 0.05, 1.1, 7.0, 11.0)
	elif sname == "step":
		streams[sname] = _tone(1250.0, 300.0, 0.2, 0.46, "sine", 0.002, 1.6)
	elif sname == "break":
		streams[sname] = _noise_sweep(0.3, 0.6, 2300.0, 380.0, 1.5)
	elif sname == "rune":
		streams[sname] = _tone(880.0, 1480.0, 0.32, 0.4, "tri", 0.01, 1.7)
	elif sname == "summon":
		streams[sname] = _tone(150.0, 420.0, 0.5, 0.52, "tri", 0.04, 1.2, 5.0, 8.0)
	elif sname == "support":
		streams[sname] = _tone(660.0, 990.0, 0.28, 0.4, "tri", 0.01, 1.5)
	elif sname == "open":
		streams[sname] = _tone(520.0, 760.0, 0.09, 0.34, "sine", 0.004, 2.0)
	elif sname == "close":
		streams[sname] = _tone(720.0, 480.0, 0.09, 0.32, "sine", 0.004, 2.0)
	elif sname == "artifact":
		streams[sname] = _tone(740.0, 1180.0, 0.42, 0.42, "tri", 0.02, 1.8, 4.0, 7.0)
	elif sname == "milestone":
		streams[sname] = _tone(523.0, 1046.0, 0.55, 0.42, "tri", 0.02, 1.5)
	elif sname == "hunter":
		streams[sname] = _tone(392.0, 784.0, 0.36, 0.4, "tri", 0.02, 1.6)

func _db(v: float) -> float:
	if v <= 0.001:
		return -80.0
	return linear_to_db(clampf(v, 0.001, 1.0))

func set_volumes(sfx: float, music: float) -> void:
	sfx_vol = clampf(sfx, 0.0, 1.0)
	music_vol = clampf(music, 0.0, 1.0)
	if music_player != null:
		music_player.volume_db = _db(music_vol)
		if music_vol <= 0.001:
			if music_player.playing:
				music_player.stop()
			music_started = false
		elif not music_player.playing:
			music_player.play()
			music_started = true

func play_music() -> void:
	if music_player == null:
		return
	if music_vol <= 0.001:
		return
	music_player.volume_db = _db(music_vol)
	if not music_player.playing:
		music_player.play()
		music_started = true

func play(sname: String, pitch: float = 1.0, vol: float = 1.0) -> void:
	if sfx_vol <= 0.001:
		return
	if not streams.has(sname):
		return
	if players.is_empty():
		return
	# audio polish: never stack the same cue within 25 ms (avoids clipping on big hits)
	var now_ms: int = Time.get_ticks_msec()
	if int(last_play_ms.get(sname, -1000)) > now_ms - 25:
		return
	last_play_ms[sname] = now_ms
	var p: AudioStreamPlayer = players[next_player]
	next_player = (next_player + 1) % players.size()
	if p == null or not is_instance_valid(p):
		return
	p.stream = streams[sname]
	p.volume_db = _db(sfx_vol * clampf(vol, 0.0, 1.0))
	p.pitch_scale = clampf(pitch, 0.4, 2.2)
	p.play()
	if main != null and main.has_method("on_audio_cue"):
		main.on_audio_cue(sname)
