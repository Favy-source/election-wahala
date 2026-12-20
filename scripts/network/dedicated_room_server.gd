extends SceneTree
## Dedicated Headless Authoritative Godot ENet Server for Election Wahala.
##
## Run on any Linux/Windows server or VPS:
##   godot --headless --path . --script res://scripts/network/dedicated_room_server.gd -- --port=49740 --invite-only=true
##
## Enforces AuthService (real signed-up players only), InviteManager (WD04 invite codes),
## ElectionRoomAuthority (10 presidential slots, scoped group roles, secret ballots),
## synced 3D custom avatars, compact chat, and 3D proximity VoIP relay.

const AuthorityScript := preload("res://scripts/network/election_room_authority.gd")
const AuthServiceScript := preload("res://scripts/network/auth_service.gd")
const InviteManagerScript := preload("res://scripts/network/invite_manager.gd")

var port: int = 49740
var invite_only: bool = true
var max_players: int = 24
var authority: ElectionRoomAuthority
var auth_service: AuthService
var invite_manager: InviteManager
var peer: ENetMultiplayerPeer
var connected_peers: Dictionary = {} # peer_id -> { account_id, username, pos, yaw, appearance }
var primary_invite_code: String = ""


func _initialize() -> void:
	_parse_args()
	_start_server()


func _parse_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--port="):
			port = int(arg.substr(7))
		elif arg.begins_with("--invite-only="):
			invite_only = arg.substr(14).to_lower() in ["1", "true", "yes"]
		elif arg.begins_with("--max-players="):
			max_players = clampi(int(arg.substr(14)), 2, 64)


func _start_server() -> void:
	authority = AuthorityScript.new()
	authority.room_id = "dedicated_%d" % port
	auth_service = AuthServiceScript.new("user://dedicated_server_auth_%d.json" % port, true)
	invite_manager = InviteManagerScript.new()
	invite_manager.invite_only = invite_only
	invite_manager.host_account_id = "dedicated_host"

	if invite_only:
		var inv := invite_manager.create_invite("dedicated_host", max_players, "")
		primary_invite_code = String((inv.get("invite", {}) as Dictionary).get("code", ""))

	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(port, max_players)
	if err != OK:
		push_error("DedicatedRoomServer: failed to bind UDP port %d (err %d)" % [port, err])
		quit(1)
		return

	print("Election Wahala Dedicated Server listening on UDP :%d (invite_only=%s, code=%s)" % [
		port, str(invite_only), primary_invite_code if not primary_invite_code.is_empty() else "OPEN"
	])


func _process(_delta: float) -> bool:
	if peer == null:
		return false
	peer.poll()
	while peer.get_available_packet_count() > 0:
		var from_id := peer.get_packet_peer()
		var pkt: Variant = bytes_to_var(peer.get_packet())
		if pkt is Dictionary:
			_handle_packet(from_id, pkt as Dictionary)
	return false


func _handle_packet(from_id: int, cmd: Dictionary) -> void:
	var action := String(cmd.get("cmd", ""))
	if action == "auth_signup" or action == "auth_login":
		var res := auth_service.sign_up(
			String(cmd.get("username", "")),
			String(cmd.get("email", "")),
			String(cmd.get("password", "")),
			cmd.get("appearance", {}) as Dictionary
		) if action == "auth_signup" else auth_service.sign_in(
			String(cmd.get("username", "")),
			String(cmd.get("password", ""))
		)
		if not bool(res.get("ok")):
			_send(from_id, {"type": "auth_join_result", "ok": false, "reason": String(res.get("reason", "auth_failed")), "message": String(res.get("message", "Auth failed."))})
			return
		var aid := String(res.account_id)
		var uname := String(res.username)
		var adm := invite_manager.validate_and_redeem(String(cmd.get("invite_code", "")), aid, uname)
		if not bool(adm.get("ok")):
			_send(from_id, {"type": "auth_join_result", "ok": false, "reason": String(adm.get("reason", "invite_denied")), "message": String(adm.get("message", "Invite denied."))})
			return
		authority.register_or_reconnect(aid, uname, from_id)
		connected_peers[from_id] = {
			"account_id": aid,
			"username": uname,
			"pos": cmd.get("pos", [0.0, 1.0, 9.5]),
			"yaw": float(cmd.get("yaw", 0.0)),
			"appearance": cmd.get("appearance", res.get("appearance", {})),
		}
		_send(from_id, {"type": "auth_join_result", "ok": true, "account_id": aid, "username": uname, "session_token": String(res.session_token), "invite_code": primary_invite_code})
		_broadcast_room_state()
		return

	var info: Dictionary = connected_peers.get(from_id, {})
	if info.is_empty():
		return
	var aid := String(info.account_id)
	var uname := String(info.username)

	if action == "avatar":
		info["pos"] = cmd.get("pos", info.pos)
		info["yaw"] = float(cmd.get("yaw", info.yaw))
		_broadcast({"type": "avatar_update", "account_id": aid, "display_name": uname, "pos": info.pos, "yaw": info.yaw}, from_id)
	elif action == "appearance":
		info["appearance"] = cmd.get("appearance", {})
		_broadcast({"type": "appearance_update", "account_id": aid, "appearance": info.appearance}, from_id)
	elif action == "chat":
		var txt := String(cmd.get("text", "")).strip_edges()
		if not txt.is_empty():
			_broadcast({"type": "chat_msg", "sender": uname, "text": txt})
	elif action == "voice":
		_broadcast({"type": "voice_frame", "account_id": aid, "sender": uname, "pcm": cmd.get("pcm"), "channel": int(cmd.get("channel", 0)), "pos": cmd.get("pos", info.pos)}, from_id)
	else:
		var out := _run_authority(aid, cmd)
		_send(from_id, {"type": "action_result", "cmd": action, "result": out})
		_broadcast_room_state()


func _run_authority(aid: String, cmd: Dictionary) -> Dictionary:
	match String(cmd.get("cmd", "")):
		"reserve_slot":
			return authority.reserve_presidential_slot(aid)
		"create_group":
			return authority.create_group(String(cmd.get("group_id", "peoples_tomorrow")), aid)
		"apply_role":
			return authority.apply_for_role(aid, String(cmd.get("group_id", "peoples_tomorrow")), String(cmd.get("role", "campaign_manager")))
		"review_role":
			return authority.review_role_application(aid, String(cmd.get("application_id", "")), bool(cmd.get("approve", false)))
		"revoke_role":
			return authority.revoke_role(aid, String(cmd.get("target_account_id", "")), String(cmd.get("group_id", "peoples_tomorrow")))
		"complete_task":
			return authority.complete_shared_task(aid, String(cmd.get("group_id", "peoples_tomorrow")), String(cmd.get("task_id", "town_hall")), String(cmd.get("idempotency_key", "")))
		"submit_ballot":
			return authority.submit_secret_ballot(aid, String(cmd.get("candidate_id", "")), String(cmd.get("idempotency_key", "")))
		"inspect_ballot":
			return authority.inspect_voter_ballot(aid, String(cmd.get("target_account_id", "")))
		_:
			return {"ok": false, "reason": "unknown_cmd"}


func _broadcast_room_state() -> void:
	var accounts_pub: Array[Dictionary] = []
	for aid: String in authority.accounts:
		accounts_pub.append(authority.get_account_snapshot(aid))
	_broadcast({
		"type": "room_state",
		"state": {
			"room_id": authority.room_id,
			"invite_code": primary_invite_code,
			"invite_only": invite_only,
			"accounts": accounts_pub,
			"presidential_slots": authority.presidential_slots.duplicate(),
			"presidential_slots_max": AuthorityScript.MAX_PRESIDENTIAL_SLOTS,
			"tally": authority.get_deterministic_tally(),
		},
	})


func _send(target_peer: int, data: Dictionary) -> void:
	if peer == null:
		return
	peer.set_target_peer(target_peer)
	peer.put_packet(var_to_bytes(data))


func _broadcast(data: Dictionary, exclude_peer: int = -1) -> void:
	if peer == null:
		return
	var raw := var_to_bytes(data)
	for pid_var: Variant in connected_peers.keys():
		var pid := int(pid_var)
		if pid != exclude_peer:
			peer.set_target_peer(pid)
			peer.put_packet(raw)
