class_name CloudBackendClient
extends Node
## Native Godot HTTP + WebSocket client for Election Wahala Cloud Backend.
##
## Enables cross-network multiplayer with zero LAN IP or router port-forwarding:
## - Real cloud account Sign Up / Sign In (PBKDF2-HMAC-SHA256 + Bearer token)
## - Online Public Room Discovery (GET /api/v1/rooms)
## - Friend Invite Code Creation & Resolution (POST /api/v1/rooms/resolve)
## - Full-duplex WebSocketPeer relay (/ws) for 3D avatars, custom outfits,
##   authoritative Election Room actions, compact 12px chat, and 3D proximity VoIP.

signal relay_connected
signal relay_disconnected(reason: String)
signal relay_packet_received(pkt: Dictionary)

const DEFAULT_BASE_URL := "http://127.0.0.1:8780"

var base_url: String = DEFAULT_BASE_URL
var session_token: String = ""
var is_relay_connected: bool = false

var _ws: WebSocketPeer
var _pending_join_payload: Dictionary = {}
var _join_dispatched: bool = false


func _exit_tree() -> void:
	disconnect_relay()


func _process(_delta: float) -> void:
	if _ws == null:
		return
	_ws.poll()
	var state := _ws.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if not is_relay_connected:
			is_relay_connected = true
			relay_connected.emit()
		if not _join_dispatched and not _pending_join_payload.is_empty():
			_join_dispatched = true
			send_json(_pending_join_payload)
		while _ws != null and _ws.get_available_packet_count() > 0:
			var raw := _ws.get_packet().get_string_from_utf8()
			var parsed: Variant = JSON.parse_string(raw)
			if parsed is Dictionary:
				relay_packet_received.emit(parsed as Dictionary)
	elif state == WebSocketPeer.STATE_CLOSED:
		var was_open := is_relay_connected
		is_relay_connected = false
		_ws = null
		_join_dispatched = false
		relay_disconnected.emit("closed" if was_open else "connect_failed")


func sign_up(username: String, email: String, password: String, appearance: Dictionary = {}) -> Dictionary:
	var res := await _http_json(
		_endpoint("/api/v1/auth/signup"),
		HTTPClient.METHOD_POST,
		{"username": username, "email": email, "password": password, "appearance": appearance}
	)
	if bool(res.get("ok")):
		session_token = String(res.get("session_token", ""))
	return res


func sign_in(identifier: String, password: String) -> Dictionary:
	var res := await _http_json(
		_endpoint("/api/v1/auth/login"),
		HTTPClient.METHOD_POST,
		{"identifier": identifier, "password": password}
	)
	if bool(res.get("ok")):
		session_token = String(res.get("session_token", ""))
	return res


func update_appearance(appearance: Dictionary) -> Dictionary:
	return await _http_json(
		_endpoint("/api/v1/auth/appearance"),
		HTTPClient.METHOD_PATCH,
		{"appearance": appearance},
		true
	)


func create_room(room_name: String, invite_only: bool = true, max_players: int = 16, state_id: String = "lagos") -> Dictionary:
	return await _http_json(
		_endpoint("/api/v1/rooms"),
		HTTPClient.METHOD_POST,
		{"room_name": room_name, "invite_only": invite_only, "max_players": max_players, "state_id": state_id.strip_edges().to_lower()},
		true
	)


func list_public_rooms() -> Dictionary:
	return await _http_json(_endpoint("/api/v1/rooms"), HTTPClient.METHOD_GET)


func fetch_national_collation() -> Dictionary:
	return await _http_json(_endpoint("/api/v1/collation/national"), HTTPClient.METHOD_GET)


func resolve_invite(invite_code: String, room_id: String = "") -> Dictionary:
	return await _http_json(
		_endpoint("/api/v1/rooms/resolve"),
		HTTPClient.METHOD_POST,
		{"invite_code": invite_code.strip_edges().to_upper(), "room_id": room_id},
		true
	)


func create_room_invite(room_id: String, max_uses: int = 4, target_handle: String = "") -> Dictionary:
	return await _http_json(
		_endpoint("/api/v1/rooms/%s/invites" % room_id),
		HTTPClient.METHOD_POST,
		{"max_uses": max_uses, "target_handle": target_handle},
		true
	)


func connect_relay(ws_url: String, join_payload: Dictionary) -> Error:
	disconnect_relay()
	_ws = WebSocketPeer.new()
	_ws.inbound_buffer_size = 524288
	_ws.outbound_buffer_size = 524288
	_pending_join_payload = join_payload.duplicate(true)
	_join_dispatched = false
	is_relay_connected = false
	var target_url := ws_url.strip_edges()
	if target_url.is_empty():
		target_url = http_to_ws_url(base_url)
	var err := _ws.connect_to_url(target_url)
	if err != OK:
		_ws = null
	return err


func send_json(data: Dictionary) -> bool:
	if _ws == null or _ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return false
	return _ws.send_text(JSON.stringify(data)) == OK


func disconnect_relay() -> void:
	if _ws != null:
		_ws.close()
		_ws = null
	is_relay_connected = false
	_join_dispatched = false
	_pending_join_payload.clear()


static func http_to_ws_url(http_url: String) -> String:
	var clean := http_url.strip_edges().trim_suffix("/")
	if clean.begins_with("https://"):
		return "wss://" + clean.substr(8) + "/ws"
	if clean.begins_with("http://"):
		return "ws://" + clean.substr(7) + "/ws"
	return "ws://" + clean + "/ws"


func _endpoint(path: String) -> String:
	return base_url.strip_edges().trim_suffix("/") + path


func _http_json(url: String, method: HTTPClient.Method, payload: Variant = null, use_auth: bool = false) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = 8.0
	add_child(req)

	var headers := PackedStringArray(["Content-Type: application/json"])
	if use_auth and not session_token.is_empty():
		headers.append("Authorization: Bearer %s" % session_token)

	var body_str := JSON.stringify(payload) if payload != null else ""
	var start_err := req.request(url, headers, method, body_str)
	if start_err != OK:
		req.queue_free()
		return {"ok": false, "reason": "http_request_error", "message": "Could not reach cloud server (%s)." % url}

	var completed: Array = await req.request_completed
	req.queue_free()

	var result_code: int = int(completed[0])
	var http_status: int = int(completed[1])
	var resp_body: PackedByteArray = completed[3]
	if result_code != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "reason": "network_unreachable", "message": "Cloud server unreachable at %s. Is backend/server.py running?" % base_url}

	var parsed: Variant = JSON.parse_string(resp_body.get_string_from_utf8())
	if parsed is Dictionary:
		var dict: Dictionary = parsed as Dictionary
		dict["http_status"] = http_status
		return dict
	return {"ok": false, "reason": "invalid_response", "http_status": http_status}
