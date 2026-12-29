extends Node
# Gates 7.8: cloud accounts (nickname + passcode, progress restored after an update or a new phone)
# and co-op rooms (host a room, share the code, friends join and play the gate together).
# Offline play is untouched: nothing here runs unless you log in or open a room.

const SaveData = preload("res://scripts/SaveData.gd")

const SUPABASE_URL := "https://wwomsattpwhyddvweutj.supabase.co"
const SUPA_KEY := "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Ind3b21zYXR0cHdoeWRkdndldXRqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTcyNzMzNTQsImV4cCI6MjExMjg0OTM1NH0.mueDye9X5kfTfr4zJKzukoFoJgzoJZ2NBXBa6E8AATQ"
const ALPHA := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const ACC_PATH := "user://gates_account.json"
const MP_TIMEOUT_SEC := 12.0
const MP_SEND_SEC := 0.1
const MP_MAX_PLAYERS := 6
const COL_SYS := Color(0.45, 0.86, 1.0)
const COL_DIM := Color(0.66, 0.76, 0.88)

var main = null
var ready_ok: bool = false

# ---------------- account / cloud save ----------------
var logged_nick: String = ""
var acc_hash: String = ""
var acc_nick: String = ""
var http: HTTPRequest = null
var http_busy: bool = false
var pending_op: String = ""
var pending_nick: String = ""
var pending_pin: String = ""
var push_json: String = ""
var cloud_msg: String = ""
var cloud_last_json: String = ""
var cloud_dirty_t: float = 0.0
var acc_pending_save: Dictionary = {}
var fresh_install: bool = false

# ---------------- multiplayer ----------------
var mp_mode: String = ""          # "", "host", "client"
var in_gate: bool = false
var room_code: String = ""
var my_nick: String = "Hunter"
var my_ready: bool = false
var members: Dictionary = {}      # peer_id -> {"nick": String, "ready": bool}
var players_net: Dictionary = {}  # host truth: peer_id -> {"nick","px","py","pz","rot","hp","max_hp","alive"}
var avatars: Dictionary = {}      # peer_id -> MpAvatar (everyone except the local player)
var proxi: Dictionary = {}        # net id -> enemy proxy (client)
var proxi_miss: Dictionary = {}
var sel_idx: int = 0
var mp_status: String = ""
var send_t: float = 0.0
var snap_t: float = 0.0
var connect_t: float = 0.0
var connecting: bool = false
var upnp = null
var mp_port: int = 0
var mp_suppress: bool = false
var hud_t: float = 0.0

# ---------------- UI ----------------
var overlay: Control = null
var panel: Panel = null
var title_lbl: Label = null
var dyn: Control = null
var status_lbl: Label = null
var hud_lbl: Label = null
var acc_nick_edit: LineEdit = null
var acc_pin_edit: LineEdit = null
var join_code_edit: LineEdit = null
var panel_mode: String = ""
var online_btn: Button = null
var acc_btn: Button = null


class MpAvatar:
	extends Node3D
	var peer_id: int = 0
	var nick: String = ""
	var alive: bool = true
	var hp: float = 1.0
	var max_hp: float = 1.0
	var target_pos: Vector3 = Vector3.ZERO
	var target_rot: float = 0.0
	var have_target: bool = false
	var flash: float = 0.0
	var body: MeshInstance3D = null
	var mat: StandardMaterial3D = null
	var label: Label3D = null
	var base_col: Color = Color(0.55, 0.85, 1.0)

	func build(p: int, n: String, col: Color) -> void:
		peer_id = p
		nick = n
		base_col = col
		body = MeshInstance3D.new()
		var cap: CapsuleMesh = CapsuleMesh.new()
		cap.radius = 0.34
		cap.height = 1.72
		body.mesh = cap
		mat = StandardMaterial3D.new()
		mat.albedo_color = col
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 0.85
		body.material_override = mat
		body.position = Vector3(0, 0.9, 0)
		add_child(body)
		var sword: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.07, 1.05, 0.14)
		sword.mesh = bm
		var sm: StandardMaterial3D = StandardMaterial3D.new()
		sm.albedo_color = Color(0.85, 0.95, 1.0)
		sm.emission_enabled = true
		sm.emission = Color(0.55, 0.82, 1.0)
		sm.emission_energy_multiplier = 1.1
		sword.material_override = sm
		sword.position = Vector3(0.48, 0.98, 0.12)
		sword.rotation_degrees = Vector3(22, 0, -12)
		add_child(sword)
		label = Label3D.new()
		label.text = n
		label.font_size = 44
		label.pixel_size = 0.006
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position = Vector3(0, 2.4, 0)
		label.modulate = Color(0.78, 0.96, 1.0)
		label.outline_size = 12
		add_child(label)

	func set_state(x: float, y: float, z: float, rot: float, h: float, mh: float, al: bool) -> void:
		target_pos = Vector3(x, y, z)
		target_rot = rot
		hp = h
		max_hp = mh
		if not have_target:
			have_target = true
			global_position = target_pos
			rotation.y = target_rot
		if al != alive:
			alive = al
			if mat != null:
				mat.emission_energy_multiplier = 0.85 if alive else 0.1
				mat.albedo_color = base_col if alive else Color(0.25, 0.28, 0.32)
		if alive and h < mh and flash <= 0.0:
			flash = 0.18

	func tick(delta: float) -> void:
		if have_target:
			global_position = global_position.lerp(target_pos, clamp(12.0 * delta, 0.0, 1.0))
			rotation.y = lerp_angle(rotation.y, target_rot, clamp(12.0 * delta, 0.0, 1.0))
		if flash > 0.0:
			flash = max(0.0, flash - delta)


func setup(main_ref) -> void:
	main = main_ref
	fresh_install = not FileAccess.file_exists(SaveData.PATH)
	_load_account_file()
	http = HTTPRequest.new()
	http.timeout = 15.0
	add_child(http)
	http.request_completed.connect(_on_http)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_conn_failed)
	multiplayer.server_disconnected.connect(_on_server_disc)
	_build_ui()
	if logged_nick != "" and not main.test_mode:
		_boot_pull()
	ready_ok = panel != null and overlay != null

func _load_account_file() -> void:
	if not FileAccess.file_exists(ACC_PATH):
		return
	var f: FileAccess = FileAccess.open(ACC_PATH, FileAccess.READ)
	if f == null:
		return
	var txt: String = f.get_as_text()
	f.close()
	var p: Variant = JSON.parse_string(txt)
	if typeof(p) == TYPE_DICTIONARY:
		var d: Dictionary = p
		acc_nick = str(d.get("nick", ""))
		acc_hash = str(d.get("hash", ""))
		if acc_nick != "" and acc_hash != "":
			logged_nick = acc_nick

func _save_account_file() -> void:
	var f: FileAccess = FileAccess.open(ACC_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"nick": logged_nick, "hash": acc_hash}))
	f.close()

func _hash_pin(pin: String, nick: String) -> String:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(("gates-v1|" + nick.to_lower() + "|" + pin).to_utf8_buffer())
	return ctx.finish().hex_encode()

func _login_ok(nick: String, pin: String) -> void:
	logged_nick = nick
	acc_hash = _hash_pin(pin, nick)
	acc_nick = nick
	_save_account_file()

func _cloud_json(d: Dictionary) -> String:
	var c: Dictionary = d.duplicate(false)
	c.erase("settings")
	c.erase("eggs")
	return JSON.stringify(c)

func _supa_rpc(fn: String, payload: Dictionary, op: String) -> void:
	if http_busy or http == null:
		return
	http_busy = true
	pending_op = op
	var headers: PackedStringArray = PackedStringArray([
		"apikey: " + SUPA_KEY,
		"Authorization: Bearer " + SUPA_KEY,
		"Content-Type: application/json"
	])
	var url: String = SUPABASE_URL + "/rest/v1/rpc/" + fn
	var err: int = http.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		http_busy = false
		pending_op = ""
		cloud_msg = "Could not reach the cloud. Check the connection."
		_refresh_ui()

func _boot_pull() -> void:
	if logged_nick == "" or acc_hash == "" or http_busy:
		return
	_supa_rpc("gates_login", {"p_nick": logged_nick, "p_pin": acc_hash}, "boot")

func _on_http(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	http_busy = false
	var op: String = pending_op
	pending_op = ""
	var txt: String = body.get_string_from_utf8()
	var parsed: Variant = null
	if txt != "":
		parsed = JSON.parse_string(txt)
	if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
		if op == "push":
			cloud_msg = ""
		elif op != "boot":
			cloud_msg = "Cloud error (%d). Check the connection and try again." % code
			_refresh_ui()
		return
	var resp: Dictionary = {}
	if typeof(parsed) == TYPE_DICTIONARY:
		resp = parsed
	var okv: bool = bool(resp.get("ok", false))
	var errv: String = str(resp.get("err", ""))
	if op == "login":
		if okv:
			_login_ok(pending_nick, pending_pin)
			var cs: Variant = resp.get("save", {})
			if typeof(cs) == TYPE_DICTIONARY and (cs as Dictionary).has("level") and (cs as Dictionary).has("gold"):
				acc_pending_save = cs
				cloud_msg = "Logged in as %s. Cloud save found - load it or keep this phone's." % logged_nick
			else:
				acc_pending_save = {}
				cloud_msg = "Logged in as %s. No cloud save yet - upload this phone's progress." % logged_nick
		else:
			if errv == "bad_pin":
				cloud_msg = "Wrong passcode for that nickname."
			elif errv == "not_found":
				cloud_msg = "No account with that nickname. Tap CREATE ACCOUNT to make it."
			else:
				cloud_msg = "Login failed."
	elif op == "register":
		if okv:
			_login_ok(pending_nick, pending_pin)
			acc_pending_save = {}
			cloud_msg = "Account created. Saving this phone's progress to the cloud..."
			_push_cloud(_cloud_json(main.save))
		else:
			if errv == "exists":
				cloud_msg = "That nickname is taken. Log in with your passcode instead."
			elif errv == "bad_nick":
				cloud_msg = "Nickname: 3-16 letters or numbers (a-z, 0-9, _) only."
			else:
				cloud_msg = "Could not create the account."
	elif op == "pull":
		if okv:
			var cs2: Variant = resp.get("save", {})
			if typeof(cs2) == TYPE_DICTIONARY and (cs2 as Dictionary).has("level") and (cs2 as Dictionary).has("gold"):
				_apply_cloud_save(cs2)
			else:
				cloud_msg = "No cloud save on this account yet."
		else:
			cloud_msg = "Wrong passcode for this account." if errv == "bad_pin" else "Could not load the cloud save."
	elif op == "push":
		if okv:
			cloud_last_json = push_json
			if cloud_msg == "" or cloud_msg.begins_with("Saving"):
				cloud_msg = "Synced to the cloud."
		else:
			cloud_msg = "Cloud save refused (wrong passcode). Log in again."
	elif op == "boot":
		if okv:
			var bs: Variant = resp.get("save", {})
			if typeof(bs) == TYPE_DICTIONARY and (bs as Dictionary).has("level") and (bs as Dictionary).has("gold"):
				if fresh_install:
					_apply_cloud_save(bs)
				else:
					cloud_last_json = _cloud_json(main.save)
			else:
				cloud_last_json = _cloud_json(main.save)
	_refresh_ui()

func _apply_cloud_save(d: Dictionary) -> void:
	if main == null or main.save.is_empty():
		return
	if main.state != "menu":
		cloud_msg = "Return to the hub first, then load the cloud save."
		return
	if not d.has("level") or not d.has("gold"):
		cloud_msg = "Cloud save is empty."
		return
	var keep_settings: Dictionary = {}
	if typeof(main.save.get("settings")) == TYPE_DICTIONARY:
		keep_settings = (main.save["settings"] as Dictionary).duplicate(true)
	var s: Dictionary = SaveData.normalize_cloud(d)
	if not keep_settings.is_empty():
		s["settings"] = keep_settings
	main.save = s
	SaveData.save_data(main.save)
	cloud_last_json = _cloud_json(main.save)
	acc_pending_save = {}
	cloud_msg = "Cloud save loaded: level %d, %d gold." % [int(s.get("level", 1)), int(s.get("gold", 0))]
	main.show_menu()

func _push_cloud(cj: String) -> void:
	if logged_nick == "" or acc_hash == "" or http_busy or pending_op != "":
		return
	var parsed: Variant = JSON.parse_string(cj)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	push_json = cj
	_supa_rpc("gates_save", {"p_nick": logged_nick, "p_pin": acc_hash, "p_save": parsed}, "push")

func _cloud_tick(delta: float) -> void:
	if logged_nick == "" or acc_hash == "" or http_busy or pending_op != "":
		return
	if main == null or main.save.is_empty():
		return
	if main.state == "gate":
		return
	if cloud_last_json == "":
		return
	var cj: String = _cloud_json(main.save)
	if cj != cloud_last_json:
		cloud_dirty_t += delta
		if cloud_dirty_t >= 3.0:
			cloud_dirty_t = 0.0
			_push_cloud(cj)
	else:
		cloud_dirty_t = 0.0

func on_pause() -> void:
	if logged_nick != "" and acc_hash != "" and cloud_last_json != "" and main != null and not main.save.is_empty():
		var cj: String = _cloud_json(main.save)
		if cj != cloud_last_json:
			_push_cloud(cj)

# ---------------- room code ----------------
func _num_bits(n: int, w: int) -> String:
	var s: String = ""
	var v: int = n
	for i in range(w):
		s = ("1" if (v & 1) == 1 else "0") + s
		v = v >> 1
	return s

func _encode_code(ip: String, port: int) -> String:
	var parts: PackedStringArray = ip.split(".")
	if parts.size() != 4:
		return ""
	var bytes: Array = []
	for i in range(4):
		var v: int = int(parts[i])
		if v < 0 or v > 255:
			return ""
		bytes.append(v)
	bytes.append((port >> 8) & 255)
	bytes.append(port & 255)
	var bitstr: String = ""
	for b in bytes:
		bitstr += _num_bits(int(b), 8)
	var out: String = ""
	for i in range(0, 45, 5):
		out += ALPHA.substr(bitstr.substr(i, 5).bin_to_int(), 1)
	out += ALPHA.substr(bitstr.substr(45, 3).bin_to_int() << 2, 1)
	return out.substr(0, 5) + "-" + out.substr(5, 5)

func _decode_code(code: String) -> Dictionary:
	var c: String = code.to_upper().strip_edges().replace("-", "").replace(" ", "")
	if c.length() != 10:
		return {}
	var bitstr: String = ""
	for i in range(10):
		var idx: int = ALPHA.find(c.substr(i, 1))
		if idx < 0:
			return {}
		bitstr += _num_bits(idx, 5)
	bitstr = bitstr.substr(0, 48)
	var ip: String = "%d.%d.%d.%d" % [bitstr.substr(0, 8).bin_to_int(), bitstr.substr(8, 8).bin_to_int(), bitstr.substr(16, 8).bin_to_int(), bitstr.substr(24, 8).bin_to_int()]
	var port: int = (bitstr.substr(32, 8).bin_to_int() << 8) | bitstr.substr(40, 8).bin_to_int()
	if port < 1024 or port > 65535:
		return {}
	return {"ip": ip, "port": port}

func _local_ip() -> String:
	var list: PackedStringArray = IP.get_local_addresses()
	var fallback: String = ""
	for a in list:
		if a.find(":") >= 0:
			continue
		if a.begins_with("127."):
			continue
		if a.begins_with("192.168.") or a.begins_with("10."):
			return a
		if a.begins_with("172."):
			var seg: PackedStringArray = a.split(".")
			if seg.size() == 4 and int(seg[1]) >= 16 and int(seg[1]) <= 31:
				return a
		if fallback == "":
			fallback = a
	return fallback

# ---------------- host / join ----------------
func create_room() -> void:
	if mp_mode != "":
		return
	_close_peer()
	mp_port = 40000 + (randi() % 5000)
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: int = peer.create_server(mp_port, MP_MAX_PLAYERS - 1)
	if err != OK:
		mp_status = "Could not open a room on this device."
		_refresh_ui()
		return
	multiplayer.multiplayer_peer = peer
	mp_mode = "host"
	in_gate = false
	my_ready = true
	members = {1: {"nick": my_nick, "ready": true}}
	players_net = {}
	avatars = {}
	proxi.clear()
	proxi_miss.clear()
	sel_idx = int(main.selected_gate)
	# try to open the port on the router so friends on other Wi-Fi / mobile data can join
	var pub_ip: String = ""
	var ext_ok: bool = false
	upnp = UPNP.new()
	var derr: int = upnp.discover(1800, 2, "InternetGatewayDevice")
	if derr == UPNP.UPNP_RESULT_SUCCESS:
		var gw: UPNPDevice = upnp.get_gateway()
		if gw != null and gw.is_valid_gateway():
			var merr: int = upnp.add_port_mapping(mp_port, mp_port, "Gates 7.8", "UDP", 0)
			if merr == UPNP.UPNP_RESULT_SUCCESS:
				pub_ip = gw.get_external_address()
				if pub_ip != "":
					ext_ok = true
	var lip: String = _local_ip()
	var use_ip: String = pub_ip if ext_ok else lip
	room_code = _encode_code(use_ip, mp_port)
	if room_code == "":
		room_code = "ERROR"
	mp_status = ("Room open (internet + same Wi-Fi)." if ext_ok else "Room open for the same Wi-Fi or hotspot. (The router would not open the port for internet play.)")
	panel_mode = "lobby"
	_refresh_ui()

func join_room(code: String) -> void:
	if mp_mode != "" or connecting:
		return
	var d: Dictionary = _decode_code(code)
	if d.is_empty():
		mp_status = "That room code looks wrong. Copy it exactly, like ABCDE-FGHIJ."
		_refresh_ui()
		return
	_close_peer()
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: int = peer.create_client(str(d["ip"]), int(d["port"]))
	if err != OK:
		mp_status = "Could not start the connection."
		_refresh_ui()
		return
	multiplayer.multiplayer_peer = peer
	connecting = true
	connect_t = MP_TIMEOUT_SEC
	mp_status = "Connecting to the room..."
	_refresh_ui()

func _leave_room(tell_others: bool = true) -> void:
	if mp_mode == "host" and tell_others:
		for pid in members.keys():
			if int(pid) != 1:
				rpc_id(int(pid), "c_end", 0)
	if mp_mode == "host" and upnp != null and mp_port > 0:
		upnp.delete_port_mapping(mp_port, "UDP")
	upnp = null
	_close_peer()
	mp_mode = ""
	in_gate = false
	connecting = false
	members = {}
	players_net = {}
	avatars = {}
	proxi.clear()
	proxi_miss.clear()
	room_code = ""
	mp_status = ""
	if panel_mode == "lobby":
		panel_mode = "friends"
	_refresh_ui()

func _close_peer() -> void:
	var mp: MultiplayerAPI = multiplayer
	if mp != null:
		mp.multiplayer_peer = OfflineMultiplayerPeer.new()
	connecting = false

func is_host() -> bool:
	return mp_mode == "host"

func in_mp() -> bool:
	return mp_mode != ""

func mp_is_client() -> bool:
	return mp_mode == "client" and in_gate

func _on_peer_connected(_id: int) -> void:
	pass

func _on_peer_disconnected(id: int) -> void:
	if mp_mode == "host":
		members.erase(id)
		players_net.erase(id)
		var av = avatars.get(id)
		if av != null and is_instance_valid(av):
			av.queue_free()
		avatars.erase(id)
		_push_lobby()
		_refresh_ui()
	elif mp_mode == "client":
		if connecting or in_gate:
			mp_status = "Disconnected from the host."
			in_gate = false
			_close_peer()
			mp_mode = ""
			members = {}
			players_net = {}
			avatars = {}
			proxi.clear()
			if main != null and main.state == "gate":
				main.show_menu()
			panel_mode = "friends"
			_refresh_ui()

func _on_connected() -> void:
	connecting = false
	mp_mode = "client"
	in_gate = false
	my_ready = false
	mp_status = "Connected. Waiting for the room list..."
	rpc_id(1, "s_hello", my_nick)
	panel_mode = "lobby"
	_refresh_ui()

func _on_conn_failed() -> void:
	connecting = false
	mp_mode = ""
	_close_peer()
	mp_status = "Could not reach that room. Same Wi-Fi or hotspot: check the code. Different networks: the host's router needs UPnP, or share a hotspot."
	_refresh_ui()

func _on_server_disc() -> void:
	connecting = false
	mp_mode = ""
	in_gate = false
	members = {}
	players_net = {}
	avatars = {}
	proxi.clear()
	_close_peer()
	if main != null and main.state == "gate":
		main.show_menu()
	mp_status = "The host closed the room."
	panel_mode = "friends"
	_refresh_ui()

func _push_lobby() -> void:
	if mp_mode != "host":
		return
	for pid in members.keys():
		if int(pid) != 1:
			rpc_id(int(pid), "c_lobby", members, sel_idx)
	_refresh_ui()

# ---------------- RPCs ----------------
@rpc("any_peer", "call_remote", "reliable")
func s_hello(nick: String) -> void:
	if mp_mode != "host":
		return
	var pid: int = multiplayer.get_remote_sender_id()
	if members.size() >= MP_MAX_PLAYERS:
		rpc_id(pid, "c_end", 2)
		return
	if in_gate:
		rpc_id(pid, "c_end", 1)
		return
	var n: String = nick.strip_edges().substr(0, 14)
	if n == "":
		n = "Hunter"
	members[pid] = {"nick": n, "ready": false}
	players_net[pid] = {"nick": n, "px": 0.0, "py": 0.0, "pz": 5.0, "rot": 0.0, "hp": 100.0, "max_hp": 100.0, "alive": true}
	_push_lobby()

@rpc("authority", "call_remote", "reliable")
func c_lobby(m: Dictionary, gate_idx: int) -> void:
	if mp_mode != "client":
		return
	members = m.duplicate(true)
	sel_idx = int(gate_idx)
	_refresh_ui()

@rpc("any_peer", "call_remote", "reliable")
func s_ready(r: bool) -> void:
	if mp_mode != "host":
		return
	var pid: int = multiplayer.get_remote_sender_id()
	if members.has(pid):
		var mm: Dictionary = members[pid]
		mm["ready"] = bool(r)
		members[pid] = mm
		_push_lobby()

@rpc("authority", "call_remote", "reliable")
func c_start(idx: int) -> void:
	if mp_mode != "client":
		return
	_close_panel()
	in_gate = true
	proxi.clear()
	proxi_miss.clear()
	avatars = {}
	main.tutorial_practice = false
	main.class_gate = false
	main.tower = false
	main.endless = false
	main.boss_rush = false
	main.challenge_mode = ""
	main.extra_mode = ""
	main.selected_gate = int(clamp(idx, 0, main.GATES.size() - 1))
	main.start_gate(main.selected_gate)
	mp_status = ""
	_update_hud_label()

@rpc("authority", "call_remote", "reliable")
func c_gate_end(with_shadow: bool) -> void:
	if mp_mode != "client":
		return
	in_gate = false
	proxi.clear()
	proxi_miss.clear()
	if main == null or main.state != "gate":
		return
	mp_suppress = true
	main._complete_gate(with_shadow)
	mp_suppress = false

@rpc("authority", "call_remote", "reliable")
func c_end(reason: int) -> void:
	# 0 host closed / left, 1 host is mid-gate, 2 room full
	if mp_mode != "client":
		return
	connecting = false
	in_gate = false
	_close_peer()
	mp_mode = ""
	members = {}
	players_net = {}
	avatars = {}
	proxi.clear()
	panel_mode = "friends"
	if main != null and main.state == "gate":
		main.show_menu()
	if reason == 2:
		mp_status = "That room is full."
	elif reason == 1:
		mp_status = "That room is in the middle of a gate. Try again when it ends."
	else:
		mp_status = "The host closed the room."
	_refresh_ui()

@rpc("any_peer", "call_remote", "unreliable_ordered")
func s_player(x: float, y: float, z: float, rot: float, hp: float, mhp: float, alive: bool) -> void:
	if mp_mode != "host" or not in_gate:
		return
	var pid: int = multiplayer.get_remote_sender_id()
	if not players_net.has(pid):
		var nm: String = "Hunter"
		if members.has(pid):
			nm = str((members[pid] as Dictionary).get("nick", "Hunter"))
		players_net[pid] = {"nick": nm, "px": x, "py": y, "pz": z, "rot": rot, "hp": hp, "max_hp": mhp, "alive": alive}
	else:
		var st: Dictionary = players_net[pid]
		st["px"] = x
		st["py"] = y
		st["pz"] = z
		st["rot"] = rot
		st["hp"] = hp
		st["max_hp"] = mhp
		st["alive"] = alive
		players_net[pid] = st

@rpc("any_peer", "call_remote", "reliable")
func s_dmg(net_id: int, dmg: float, crit: bool, fx: float, fz: float, source: String) -> void:
	if mp_mode != "host" or not in_gate:
		return
	var pid: int = multiplayer.get_remote_sender_id()
	if not players_net.has(pid):
		return
	if main == null or main.state != "gate":
		return
	for e in main.enemies:
		if is_instance_valid(e) and e.get_instance_id() == net_id:
			if e.alive:
				main.damage_enemy(e, float(dmg), bool(crit), Vector3(fx, 0.0, fz), source, false, "")
			return

@rpc("authority", "call_remote", "unreliable_ordered")
func c_snap(pstates: Array, es: Array) -> void:
	if mp_mode != "client" or not in_gate:
		return
	var myid: int = multiplayer.get_unique_id()
	for ps in pstates:
		var pid: int = int(ps[0])
		if pid == myid:
			continue
		_avatar_update(pid, str(ps[1]), float(ps[2]), float(ps[3]), float(ps[4]), float(ps[5]), float(ps[6]), float(ps[7]), bool(ps[8]))
	_apply_enemy_snap(es)

@rpc("authority", "call_remote", "reliable")
func c_hurt(dmg: float, px: float, pz: float) -> void:
	if mp_mode != "client" or not in_gate:
		return
	if main == null or main.state != "gate" or main.player == null or not is_instance_valid(main.player):
		return
	if main.player.alive:
		main.player.take_damage(float(dmg), Vector3(float(px), 0.0, float(pz)))

# ---------------- in-game ----------------
func host_start_gate() -> void:
	if mp_mode != "host" or in_gate:
		return
	if members.size() < 2:
		mp_status = "Wait for at least one friend to join before starting."
		_refresh_ui()
		return
	for pid in members.keys():
		if int(pid) == 1:
			continue
		if not bool((members[pid] as Dictionary).get("ready", false)):
			mp_status = "Everyone has to tap READY before the gate opens."
			_refresh_ui()
			return
	in_gate = true
	mp_status = ""
	proxi.clear()
	avatars = {}
	main.tutorial_practice = false
	main.class_gate = false
	main.tower = false
	main.endless = false
	main.boss_rush = false
	main.challenge_mode = ""
	main.extra_mode = ""
	main.selected_gate = int(clamp(sel_idx, 0, main.GATES.size() - 1))
	for pid in members.keys():
		if int(pid) != 1:
			rpc_id(int(pid), "c_start", main.selected_gate)
	_close_panel()
	main.start_gate(main.selected_gate)
	_update_hud_label()

func request_enemy_damage(e, dmg: float, crit: bool, from_pos: Vector3, source: String) -> void:
	if mp_mode != "client" or not in_gate:
		return
	if e == null or not is_instance_valid(e):
		return
	var nid: int = int(e.get("mp_net_id"))
	if nid == 0:
		return
	if main.state != "gate":
		return
	rpc_id(1, "s_dmg", nid, float(dmg), bool(crit), from_pos.x, from_pos.z, str(source))

func mp_on_gate_complete(with_shadow: bool) -> void:
	if mp_mode == "" or not in_gate:
		return
	if mp_mode == "host":
		for pid in members.keys():
			if int(pid) != 1:
				rpc_id(int(pid), "c_gate_end", with_shadow)
	in_gate = false
	proxi.clear()
	proxi_miss.clear()

func mp_on_player_dead() -> void:
	if mp_mode == "host" and in_gate:
		for pid in members.keys():
			if int(pid) != 1:
				rpc_id(int(pid), "c_end", 0)

func mp_on_menu() -> void:
	in_gate = false
	proxi.clear()
	proxi_miss.clear()
	avatars = {}
	_update_hud_label()

func mp_damage_avatars(pos: Vector3, radius: float, dmg: float) -> void:
	if mp_mode != "host" or not in_gate:
		return
	for pid in players_net.keys():
		var ipid: int = int(pid)
		if ipid == 1:
			continue
		var st: Dictionary = players_net[ipid]
		if not bool(st.get("alive", true)):
			continue
		var dx: float = float(st.get("px", 0.0)) - pos.x
		var dz: float = float(st.get("pz", 0.0)) - pos.z
		if sqrt(dx * dx + dz * dz) <= radius:
			rpc_id(ipid, "c_hurt", float(dmg), pos.x, pos.z)

func nearest_avatar(pos: Vector3, max_d: float):
	var best = null
	var bd: float = max_d
	for pid in avatars.keys():
		var av = avatars[pid]
		if av == null or not is_instance_valid(av) or not av.alive:
			continue
		var dd: float = av.global_position.distance_to(pos)
		if dd < bd:
			bd = dd
			best = av
	return best

func _avatar_update(pid: int, nick: String, x: float, y: float, z: float, rot: float, hp: float, mhp: float, alive: bool) -> void:
	if not in_gate or main == null or main.world == null or not is_instance_valid(main.world):
		return
	var av = avatars.get(pid)
	if av == null or not is_instance_valid(av):
		av = MpAvatar.new()
		var cols: Array = [Color(0.55, 0.85, 1.0), Color(1.0, 0.72, 0.4), Color(0.7, 1.0, 0.62), Color(1.0, 0.6, 0.85), Color(0.85, 0.75, 1.0)]
		av.build(pid, nick, cols[abs(pid) % cols.size()])
		main.world.add_child(av)
		avatars[pid] = av
	av.set_state(x, y, z, rot, hp, mhp, alive)

func _avatars_tick(delta: float) -> void:
	for pid in avatars.keys():
		var av = avatars[pid]
		if av == null or not is_instance_valid(av):
			avatars.erase(pid)
			continue
		av.tick(delta)

func _apply_enemy_snap(es: Array) -> void:
	if main == null or main.world == null or not is_instance_valid(main.world):
		return
	var seen: Dictionary = {}
	for row in es:
		if typeof(row) != TYPE_ARRAY:
			continue
		var arr: Array = row
		if arr.size() < 10:
			continue
		var id: int = int(arr[0])
		var kind: String = str(arr[1])
		var px: float = float(arr[2])
		var py: float = float(arr[3])
		var pz: float = float(arr[4])
		var rot: float = float(arr[5])
		var hp: float = float(arr[6])
		var mhp: float = float(arr[7])
		var flags: int = int(arr[8])
		var alive: bool = bool(arr[9])
		seen[id] = true
		proxi_miss.erase(id)
		var e = proxi.get(id)
		if e != null and not is_instance_valid(e):
			proxi.erase(id)
			e = null
		if e == null:
			if not alive:
				continue
			e = main._spawn_enemy(kind, Vector3(px, py, pz), (flags & 2) != 0, (flags & 1) != 0)
			if e == null:
				continue
			e.set("mp_frozen", true)
			e.set("mp_net_id", id)
			e.global_position = Vector3(px, py, pz)
			proxi[id] = e
			if e.has_method("_update_hp_bar"):
				e._update_hp_bar()
			continue
		if not alive:
			if e.alive:
				e.hp = 0.0
				e.alive = false
				e.dead = true
				e.set("mp_frozen", false)
			continue
		if e.alive:
			e.global_position = e.global_position.lerp(Vector3(px, py, pz), 0.5)
			e.rotation.y = rot
			e.hp = hp
			e.max_hp = mhp
			if e.has_method("_update_hp_bar"):
				e._update_hp_bar()
	for id in proxi.keys():
		if seen.has(id):
			continue
		proxi_miss[id] = int(proxi_miss.get(id, 0)) + 1
		if int(proxi_miss[id]) > 8:
			var pe = proxi[id]
			if pe != null and is_instance_valid(pe):
				pe.queue_free()
			proxi.erase(id)
			proxi_miss.erase(id)

func _host_send(delta: float) -> void:
	snap_t += delta
	if snap_t < MP_SEND_SEC:
		return
	snap_t = 0.0
	var pstates: Array = []
	if main.player != null and is_instance_valid(main.player):
		var p = main.player
		pstates.append([1, my_nick, p.global_position.x, p.global_position.y, p.global_position.z, p.rotation.y, float(p.hp), float(p.max_hp), bool(p.alive)])
	for pid in players_net.keys():
		var ipid: int = int(pid)
		if ipid == 1:
			continue
		var st: Dictionary = players_net[ipid]
		var px: float = float(st.get("px", 0.0))
		var py: float = float(st.get("py", 0.0))
		var pz: float = float(st.get("pz", 5.0))
		var rot: float = float(st.get("rot", 0.0))
		pstates.append([ipid, str(st.get("nick", "Hunter")), px, py, pz, rot, float(st.get("hp", 100.0)), float(st.get("max_hp", 100.0)), bool(st.get("alive", true))])
		_avatar_update(ipid, str(st.get("nick", "Hunter")), px, py, pz, rot, float(st.get("hp", 100.0)), float(st.get("max_hp", 100.0)), bool(st.get("alive", true)))
	var es: Array = []
	for e in main.enemies:
		if not is_instance_valid(e):
			continue
		if not e.alive and float(e.get("dead_t")) > 1.2:
			continue
		var flags: int = 0
		if bool(e.get("is_elite")):
			flags += 1
		if bool(e.get("boss")):
			flags += 2
		es.append([e.get_instance_id(), str(e.get("kind")), e.global_position.x, e.global_position.y, e.global_position.z, e.rotation.y, float(e.hp), float(e.max_hp), flags, bool(e.alive)])
	for pid in members.keys():
		if int(pid) != 1:
			rpc_id(int(pid), "c_snap", pstates, es)

func _client_send(delta: float) -> void:
	send_t += delta
	if send_t < MP_SEND_SEC:
		return
	send_t = 0.0
	if main.player == null or not is_instance_valid(main.player):
		return
	var p = main.player
	rpc_id(1, "s_player", p.global_position.x, p.global_position.y, p.global_position.z, p.rotation.y, float(p.hp), float(p.max_hp), bool(p.alive))

func _process(delta: float) -> void:
	_avatars_tick(delta)
	if logged_nick != "" and main != null and not main.test_mode:
		_cloud_tick(delta)
	if connecting:
		connect_t -= delta
		if connect_t <= 0.0:
			_on_conn_failed()
	if mp_mode == "host" and in_gate:
		_host_send(delta)
	elif mp_mode == "client" and in_gate:
		_client_send(delta)
	hud_t -= delta
	if hud_t <= 0.0:
		hud_t = 0.5
		_update_hud_label()
	if hud_lbl != null and not (in_mp() and in_gate):
		hud_lbl.visible = false

func _update_hud_label() -> void:
	if hud_lbl == null:
		return
	if mp_mode == "" or not in_gate:
		hud_lbl.visible = false
		return
	var n: int = members.size()
	if n < 1:
		n = 1
	hud_lbl.text = "CO-OP ROOM %s  -  %d hunters" % [room_code, n]
	hud_lbl.visible = true

# ---------------- UI ----------------
func _build_ui() -> void:
	if main == null or main.ui == null:
		return
	var host_ctrl: Control = main.ui.scaled_root
	overlay = Control.new()
	overlay.position = Vector2.ZERO
	overlay.size = Vector2(1280, 720)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host_ctrl.add_child(overlay)

	panel = Panel.new()
	panel.position = Vector2(190, 40)
	panel.size = Vector2(900, 620)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.025, 0.05, 0.1, 0.985)
	sb.border_color = Color(0.35, 0.85, 1.0, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", sb)
	panel.visible = false
	overlay.add_child(panel)

	title_lbl = _mkl(panel, "", 26, 12, 760, 22, COL_SYS, HORIZONTAL_ALIGNMENT_LEFT)
	_mkb(panel, "X", 842, 10, 44, 40, Callable(self, "_on_close_panel"), 18)

	dyn = Control.new()
	dyn.position = Vector2.ZERO
	dyn.size = Vector2(900, 620)
	dyn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(dyn)

	acc_nick_edit = _mk_edit("e.g. ace_hunter", false)
	panel.add_child(acc_nick_edit)
	acc_pin_edit = _mk_edit("passcode (4+ characters)", true)
	panel.add_child(acc_pin_edit)
	join_code_edit = _mk_edit("ABCDE-FGHIJ", false)
	panel.add_child(join_code_edit)

	status_lbl = _mkl(panel, "", 26, 566, 848, 15, COL_DIM, HORIZONTAL_ALIGNMENT_LEFT)

	hud_lbl = Label.new()
	hud_lbl.position = Vector2(340, 68)
	hud_lbl.size = Vector2(600, 24)
	hud_lbl.add_theme_font_size_override("font_size", 15)
	hud_lbl.add_theme_color_override("font_color", COL_SYS)
	hud_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_lbl.visible = false
	overlay.add_child(hud_lbl)

	# hub buttons on the main menu (right-hand column, between ACTIVITY and GATES)
	if main.ui.menu_root != null:
		online_btn = main.ui._mk_button(main.ui.menu_root, "PLAY WITH FRIENDS", Vector2(1092, 412), Vector2(176, 50), 11, Callable(self, "open_friends"))
		acc_btn = main.ui._mk_button(main.ui.menu_root, "ACCOUNT", Vector2(1092, 466), Vector2(176, 46), 12, Callable(self, "open_account"))

func _mk_edit(ph: String, secret: bool) -> LineEdit:
	var e: LineEdit = LineEdit.new()
	e.placeholder_text = ph
	e.secret = secret
	e.max_length = 24
	e.size = Vector2(320, 42)
	e.add_theme_font_size_override("font_size", 17)
	e.visible = false
	return e

func _mkl(parent: Node, txt: String, x: float, y: float, w: float, fs: int, col: Color = Color(0.86, 0.94, 1.0), align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l: Label = Label.new()
	l.text = txt
	l.position = Vector2(x, y)
	l.size = Vector2(w, fs + 12)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func _mkb(parent: Node, txt: String, x: float, y: float, w: float, h: float, cb: Callable, fs: int = 16) -> Button:
	var b: Button = Button.new()
	b.text = txt
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.add_theme_font_size_override("font_size", fs)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _close_panel() -> void:
	panel_mode = ""
	_refresh_ui()

func _on_close_panel() -> void:
	_close_panel()

func open_friends() -> void:
	panel_mode = "lobby" if mp_mode != "" else "friends"
	mp_status = ""
	_refresh_ui()

func open_account() -> void:
	panel_mode = "account"
	_refresh_ui()

func _refresh_ui() -> void:
	if panel == null:
		return
	if acc_nick_edit != null:
		acc_nick_edit.visible = false
	if acc_pin_edit != null:
		acc_pin_edit.visible = false
	if join_code_edit != null:
		join_code_edit.visible = false
	if panel_mode == "":
		panel.visible = false
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return
	panel.visible = true
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	for c in dyn.get_children():
		c.queue_free()
	if mp_status != "":
		status_lbl.text = mp_status
	else:
		status_lbl.text = cloud_msg
	if panel_mode == "account":
		title_lbl.text = "ACCOUNT & CLOUD SAVE"
		_build_account_view()
	elif panel_mode == "friends":
		title_lbl.text = "PLAY WITH FRIENDS"
		_build_friends_view()
	else:
		title_lbl.text = "CO-OP ROOM"
		_build_lobby_view()

func _build_account_view() -> void:
	var y: float = 70.0
	if logged_nick == "":
		_mkl(dyn, "Pick a nickname and a passcode. Your progress is saved to the cloud, so updating the game, reinstalling or moving to another phone keeps it. Offline play and the save on this phone stay as they are.", 26, y, 840, 15, COL_DIM)
		y += 78.0
		_mkl(dyn, "NICKNAME", 26, y, 200, 14, COL_SYS)
		_mkl(dyn, "PASSCODE", 380, y, 200, 14, COL_SYS)
		y += 26.0
		acc_nick_edit.visible = true
		acc_nick_edit.position = Vector2(26, y)
		acc_nick_edit.size = Vector2(330, 44)
		acc_pin_edit.visible = true
		acc_pin_edit.position = Vector2(380, y)
		acc_pin_edit.size = Vector2(330, 44)
		y += 62.0
		_mkb(dyn, "LOG IN", 26, y, 250, 50, Callable(self, "_on_acc_login"), 18)
		_mkb(dyn, "CREATE ACCOUNT", 290, y, 300, 50, Callable(self, "_on_acc_register"), 18)
		y += 64.0
		_mkl(dyn, "Forgot the passcode? Nobody can read it, not even the server - make a new account with another nickname.", 26, y, 840, 13, COL_DIM)
	else:
		_mkl(dyn, "LOGGED IN AS  %s" % logged_nick.to_upper(), 26, y, 840, 20, Color(0.6, 1.0, 0.75))
		y += 40.0
		_mkl(dyn, "Your save syncs to the cloud a few seconds after it changes. This phone can play offline at any time.", 26, y, 840, 15, COL_DIM)
		y += 56.0
		_mkb(dyn, "SYNC NOW", 26, y, 220, 50, Callable(self, "_on_acc_push"), 17)
		_mkb(dyn, "LOAD CLOUD SAVE", 262, y, 260, 50, Callable(self, "_on_acc_pull"), 17)
		_mkb(dyn, "LOG OUT", 538, y, 180, 50, Callable(self, "_on_acc_logout"), 17)
		y += 70.0
		if not acc_pending_save.is_empty():
			var lv: int = int(acc_pending_save.get("level", 1))
			var gd: int = int(acc_pending_save.get("gold", 0))
			_mkl(dyn, "CLOUD SAVE FOUND:  level %d  -  %d gold" % [lv, gd], 26, y, 840, 18, Color(1.0, 0.88, 0.5))
			y += 38.0
			_mkb(dyn, "LOAD THAT SAVE (this phone is replaced)", 26, y, 400, 52, Callable(self, "_on_acc_use_cloud"), 15)
			_mkb(dyn, "KEEP THIS PHONE (upload it)", 444, y, 380, 52, Callable(self, "_on_acc_keep_local"), 15)
			y += 66.0
		_mkl(dyn, "Different phone with the same nickname and passcode? Log in there and tap LOAD CLOUD SAVE.", 26, y, 840, 13, COL_DIM)

func _build_friends_view() -> void:
	var y: float = 70.0
	_mkl(dyn, "PLAY TOGETHER IN A ROOM", 26, y, 840, 20, COL_SYS)
	y += 40.0
	_mkl(dyn, "1. One player taps CREATE ROOM and gets a room code.\n2. Friends tap JOIN ROOM and type the code.\n3. The host opens a gate when everyone is READY.\n\nSame Wi-Fi or a phone hotspot: always works. Different Wi-Fi or mobile data: works when the host's router lets UPnP open the port; if not, the host shares a hotspot and friends join that.", 26, y, 840, 15, COL_DIM)
	y += 200.0
	_mkb(dyn, "CREATE ROOM", 26, y, 300, 56, Callable(self, "_on_create_room"), 19)
	y += 80.0
	_mkl(dyn, "ROOM CODE", 26, y, 200, 14, COL_SYS)
	y += 26.0
	join_code_edit.visible = true
	join_code_edit.position = Vector2(26, y)
	join_code_edit.size = Vector2(340, 46)
	_mkb(dyn, "JOIN ROOM", 380, y - 2, 240, 50, Callable(self, "_on_join_room"), 18)

func _build_lobby_view() -> void:
	var y: float = 70.0
	if mp_mode == "host":
		_mkl(dyn, "ROOM CODE  (share it with your friends)", 26, y, 840, 16, COL_DIM)
		y += 30.0
		_mkl(dyn, room_code, 26, y, 840, 44, Color(1.0, 0.92, 0.55))
		y += 70.0
		_mkl(dyn, "Everyone joins with JOIN ROOM, taps READY, then you open the gate.", 26, y, 840, 14, COL_DIM)
		y += 40.0
		var i: int = 0
		for pid in members.keys():
			var mm: Dictionary = members[pid]
			var nm: String = str(mm.get("nick", "Hunter"))
			var rd: bool = bool(mm.get("ready", false))
			var line: String = "%s%s   -   %s" % [nm, " (host, you)" if int(pid) == 1 else "", "READY" if rd else "not ready"]
			_mkl(dyn, line, 26, y, 840, 17, Color(0.6, 1.0, 0.75) if rd else Color(0.9, 0.92, 0.96))
			y += 30.0
			i += 1
			if i >= 6:
				break
		y += 14.0
		_mkl(dyn, "GATE", 26, y, 100, 14, COL_SYS)
		_mkb(dyn, "<", 26, y + 24, 60, 50, Callable(self, "_on_gate_prev"), 22)
		var gname: String = str(main.GATES[int(clamp(sel_idx, 0, main.GATES.size() - 1))].get("name", "Gate"))
		_mkl(dyn, gname, 96, y + 34, 440, 20, Color(0.9, 0.95, 1.0))
		_mkb(dyn, ">", 546, y + 24, 60, 50, Callable(self, "_on_gate_next"), 22)
		y += 92.0
		_mkb(dyn, "START GATE", 26, y, 300, 56, Callable(self, "_on_host_start"), 19)
		_mkb(dyn, "CLOSE ROOM", 346, y, 240, 56, Callable(self, "_on_leave_room"), 16)
	else:
		_mkl(dyn, "ROOM %s" % room_code, 26, y, 840, 24, Color(1.0, 0.92, 0.55))
		y += 46.0
		_mkl(dyn, "Tap READY. The host opens the gate for everyone.", 26, y, 840, 15, COL_DIM)
		y += 44.0
		var i2: int = 0
		for pid in members.keys():
			var mm2: Dictionary = members[pid]
			var nm2: String = str(mm2.get("nick", "Hunter"))
			var rd2: bool = bool(mm2.get("ready", false))
			_mkl(dyn, "%s%s   -   %s" % [nm2, " (host)" if int(pid) == 1 else "", "READY" if rd2 else "not ready"], 26, y, 840, 17, Color(0.6, 1.0, 0.75) if rd2 else Color(0.9, 0.92, 0.96))
			y += 30.0
			i2 += 1
			if i2 >= 6:
				break
		y += 20.0
		_mkb(dyn, "NOT READY  (tap to ready up)" if not my_ready else "READY  (tap to cancel)", 26, y, 360, 56, Callable(self, "_on_toggle_ready"), 17)
		_mkb(dyn, "LEAVE ROOM", 404, y, 240, 56, Callable(self, "_on_leave_room"), 16)

# ---------------- button handlers ----------------
func _on_create_room() -> void:
	if mp_mode != "":
		return
	my_nick = logged_nick if logged_nick != "" else "Hunter"
	mp_status = ""
	create_room()

func _on_join_room() -> void:
	if mp_mode != "":
		return
	var code: String = join_code_edit.text
	my_nick = logged_nick if logged_nick != "" else "Hunter"
	mp_status = ""
	join_room(code)

func _on_leave_room() -> void:
	_leave_room(true)

func _on_toggle_ready() -> void:
	my_ready = not my_ready
	if mp_mode == "client":
		rpc_id(1, "s_ready", my_ready)
	_refresh_ui()

func _on_host_start() -> void:
	host_start_gate()

func _on_gate_prev() -> void:
	_step_gate(-1)

func _on_gate_next() -> void:
	_step_gate(1)

func _step_gate(d: int) -> void:
	if mp_mode != "host":
		return
	var n: int = main.GATES.size()
	var v: int = int(clamp(sel_idx, 0, n - 1))
	for i in range(n):
		v = (v + d + n) % n
		if main.gate_unlocked(v) or v == 0:
			break
	sel_idx = v
	_push_lobby()

func _on_acc_login() -> void:
	if http_busy:
		return
	var nick: String = acc_nick_edit.text.strip_edges().to_lower()
	var pin: String = acc_pin_edit.text
	if nick.length() < 3 or nick.length() > 16:
		cloud_msg = "Nickname: 3-16 characters (a-z, 0-9, _)."
		_refresh_ui()
		return
	if pin.length() < 4:
		cloud_msg = "Passcode: at least 4 characters."
		_refresh_ui()
		return
	pending_nick = nick
	pending_pin = pin
	cloud_msg = "Logging in..."
	_refresh_ui()
	_supa_rpc("gates_login", {"p_nick": nick, "p_pin": _hash_pin(pin, nick)}, "login")

func _on_acc_register() -> void:
	if http_busy:
		return
	var nick: String = acc_nick_edit.text.strip_edges().to_lower()
	var pin: String = acc_pin_edit.text
	if nick.length() < 3 or nick.length() > 16 or nick.find(" ") >= 0:
		cloud_msg = "Nickname: 3-16 characters, no spaces (a-z, 0-9, _)."
		_refresh_ui()
		return
	if pin.length() < 4:
		cloud_msg = "Passcode: at least 4 characters."
		_refresh_ui()
		return
	pending_nick = nick
	pending_pin = pin
	cloud_msg = "Creating the account..."
	_refresh_ui()
	var cj: String = _cloud_json(main.save)
	var parsed: Variant = JSON.parse_string(cj)
	var save_obj: Variant = parsed if typeof(parsed) == TYPE_DICTIONARY else {}
	_supa_rpc("gates_register", {"p_nick": nick, "p_pin": _hash_pin(pin, nick), "p_save": save_obj}, "register")

func _on_acc_logout() -> void:
	logged_nick = ""
	acc_hash = ""
	acc_nick = ""
	cloud_last_json = ""
	acc_pending_save = {}
	if FileAccess.file_exists(ACC_PATH):
		DirAccess.remove_absolute(ACC_PATH)
	cloud_msg = "Logged out. The save stays on this phone."
	_refresh_ui()

func _on_acc_pull() -> void:
	if http_busy or logged_nick == "":
		return
	if main.state != "menu":
		cloud_msg = "Return to the hub first, then load the cloud save."
		_refresh_ui()
		return
	cloud_msg = "Loading the cloud save..."
	_refresh_ui()
	_supa_rpc("gates_login", {"p_nick": logged_nick, "p_pin": acc_hash}, "pull")

func _on_acc_push() -> void:
	if http_busy or logged_nick == "" or acc_hash == "":
		return
	cloud_msg = "Saving to the cloud..."
	_refresh_ui()
	_push_cloud(_cloud_json(main.save))

func _on_acc_use_cloud() -> void:
	if acc_pending_save.is_empty():
		return
	_apply_cloud_save(acc_pending_save)
	_refresh_ui()

func _on_acc_keep_local() -> void:
	acc_pending_save = {}
	cloud_msg = "Saving this phone's progress to the cloud..."
	_refresh_ui()
	_push_cloud(_cloud_json(main.save))
