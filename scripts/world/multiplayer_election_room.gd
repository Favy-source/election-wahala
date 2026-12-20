extends Node3D
## Playable Authoritative Multiplayer Election Room with Real Auth, Friend Invites & Live VoIP.
##
## Features:
## - Real player accounts via AuthService (salted SHA-256, session tokens, zero mock players)
## - Cryptographic Friend Invite Codes via InviteManager (Invite-Only or Open rooms)
## - Live Voice Chat (VoIP) via VoiceComms (AudioStreamMicrophone -> 16 kHz mono PCM over ENet
##   -> per-peer AudioStreamGenerator playback, Push-to-Talk [V], Open Mic, Self/Peer Mute)
## - Compact CoD/PUBG/LoL-style 12px corner comms HUD (text chat + live speakers + invite code)
## - Live 3D synced player avatars + server-authoritative ElectionRoomAuthority (10 presidential
##   slots, scoped political group roles, idempotent tasks, strictly secret ballots)

const AuthorityScript := preload("res://scripts/network/election_room_authority.gd")
const AuthServiceScript := preload("res://scripts/network/auth_service.gd")
const InviteManagerScript := preload("res://scripts/network/invite_manager.gd")
const VoiceCommsScript := preload("res://scripts/network/voice_comms.gd")
const CloudClientScript := preload("res://scripts/network/cloud_backend_client.gd")
const StateArenaScript := preload("res://scripts/world/multiplayer_state_arena.gd")
const StatesCatalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const CityMiniMapScript := preload("res://scripts/ui/city_minimap.gd")
const CollationEngineScript := preload("res://scripts/multiplayer/national_collation_engine.gd")
const CollationBoardScript := preload("res://scripts/ui/national_collation_board.gd")
const CollationBoardScene := preload("res://scenes/ui/national_collation_board.tscn")
const GameStateScript := preload("res://scripts/story/game_state.gd")
const SliceNPCScene := preload("res://scenes/characters/slice_npc.tscn")
const PlayerControls := preload("res://player.gd")
const TITLE_SCENE_PATH := "res://scenes/world/election_day_slice.tscn"
const DEFAULT_PORT: int = 49740
const DEFAULT_GROUP_ID := "peoples_tomorrow"
const AVATAR_SYNC_INTERVAL: float = 0.065

enum NetMode { DISCONNECTED, HOST, CLIENT, ONLINE_CLOUD }

var net_mode: NetMode = NetMode.DISCONNECTED
var authority: ElectionRoomAuthority
var auth_service: AuthService
var invite_manager: InviteManager
var voice_comms: VoiceComms
var cloud_client: CloudBackendClient
var cloud_room_id: String = ""
var online_mode_enabled: bool = true
var selected_state_id: String = "lagos"
var state_arena: StateArenaScript
var minimap: CityMiniMap
var collation_board: CollationBoardScript
var collation_open: bool = false
var _state_option_ids: Array[String] = []

# v18 Interactive World Activities (In-World Voting, Civic Rally Podium, Shared Drivable Transit)
var active_activity_modal: String = "" # "", "polling_booth", "rally"
var active_polling_venue_title: String = ""
var nearby_activity: Dictionary = {}
var local_vehicle_role: String = "" # "", "driver", "passenger"
var vehicle_speed: float = 0.0
var vehicle_state: Dictionary = {
	"pos": Vector3(20.0, 0.0, 14.0),
	"yaw": -PI * 0.5,
	"driver_id": "",
	"driver_name": "",
	"passengers": [],
}
var last_rally_banner_text: String = ""
var _vehicle_sync_accum: float = 0.0
var _rally_banner_timer: float = 0.0

var local_account_id: String = ""
var local_display_name: String = ""
var local_session_token: String = ""
var local_authenticated: bool = false
var local_appearance: Dictionary = {
	"skin": "rich_mahogany",
	"outfit": "casual_teal",
	"headwear": "none",
	"eyewear": "none",
	"build": "average",
}
var peer_appearances: Dictionary = {} # account_id -> sanitized appearance Dictionary
var room_snapshot: Dictionary = {}
var last_action_feedback: String = ""
var dashboard_open: bool = false
var room_invite_code: String = ""
var voice_ptt_active: bool = false
var chat_open: bool = false
var chat_history: Array[String] = []

var _peer: ENetMultiplayerPeer
var _connected_peers: Dictionary = {} # peer_id -> account_id
var _remote_avatars: Dictionary = {} # account_id -> { node: SliceNPC, target_pos: Vector3, target_yaw: float }
var _sync_accum: float = 0.0
var _join_sent: bool = false
var _task_seq: int = 1
var _ballot_idem_key: String = ""
var _auth_mode_signup: bool = true
var _pending_remote_auth: Dictionary = {} # Used when client authenticates against host over ENet
var _pending_invite_code: String = ""

@onready var _player: PlayerControls = $PollingUnit/Player
@onready var _spawn_marker: Marker3D = $SpawnMarker
@onready var _remote_avatars_root: Node3D = $RemoteAvatars
@onready var _audio: SliceAudio = $SliceAudio
@onready var _ui_layer: CanvasLayer = $UILayer

# UI nodes constructed in _build_ui()
var _lobby_panel: Control
var _auth_mode_btn: Button
var _transport_mode_btn: Button
var _state_selector: OptionButton
var _user_input: LineEdit
var _email_label: Label
var _email_input: LineEdit
var _pass_input: LineEdit
var _auth_status_label: Label
var _cloud_url_label: Label
var _cloud_url_input: LineEdit
var _lan_ip_label: Label
var _lan_ip_row: HBoxContainer
var _ip_input: LineEdit
var _port_input: LineEdit
var _invite_input: LineEdit
var _invite_only_check: CheckBox
var _browse_rooms_btn: Button
var _public_rooms_box: VBoxContainer
var _lobby_status: Label

var _hud_bar: PanelContainer
var _hud_status_label: Label
var _hud_hint_label: Label

# Compact CoD/PUBG/LoL-style corner comms (12px crisp text + live speakers + Voice PTT/Mode)
var _comms_panel: PanelContainer
var _comms_feed: RichTextLabel
var _comms_input: LineEdit
var _voice_badge: Label
var _channel_btn: Button
var _speakers_label: Label
var _avatar_summary_label: Label

var _dashboard_panel: Control
var _dash_summary_label: Label
var _dash_feedback_label: Label
var _citizens_list: RichTextLabel
var _slots_label: Label
var _claim_slot_btn: Button
var _invite_code_label: Label
var _group_status_label: Label
var _create_group_btn: Button
var _apply_role_btn: Button
var _complete_task_btn: Button
var _apps_container: VBoxContainer
var _voice_peers_container: VBoxContainer
var _ballot_status_label: Label
var _tally_label: Label
var _audit_list: RichTextLabel

var _interact_prompt_panel: PanelContainer
var _interact_prompt_label: Label
var _rally_banner_panel: PanelContainer
var _rally_banner_label: Label
var _activity_modal_panel: Control
var _activity_modal_title: Label
var _activity_modal_body: Label
var _activity_modal_buttons: VBoxContainer


func _ready() -> void:
	auth_service = AuthServiceScript.new()
	invite_manager = InviteManagerScript.new()
	voice_comms = VoiceCommsScript.new()
	voice_comms.name = "VoiceComms"
	add_child(voice_comms)
	voice_comms.voice_frame_ready.connect(_on_local_voice_frame)
	voice_comms.speakers_changed.connect(_refresh_voice_ui)

	cloud_client = CloudClientScript.new()
	cloud_client.name = "CloudBackendClient"
	add_child(cloud_client)
	cloud_client.relay_packet_received.connect(_handle_client_packet)
	cloud_client.relay_disconnected.connect(_on_cloud_relay_disconnected)

	if SliceSession.active_state != null:
		if not SliceSession.active_state.citizen_name.strip_edges().is_empty():
			local_display_name = SliceSession.active_state.citizen_name
		local_appearance = sanitize_appearance(_capture_local_appearance_dict())
	_prepare_multi_state_arena_root()
	_apply_local_player_appearance()
	_build_ui()
	var init_state := SliceSession.multiplayer_state_id if not SliceSession.multiplayer_state_id.is_empty() else "lagos"
	select_state_arena(init_state, true)
	_refresh_avatar_lobby_label()
	_set_lobby_visible(true)
	_sync_controls()


func _exit_tree() -> void:
	_close_network()


func _unhandled_input(event: InputEvent) -> void:
	if net_mode == NetMode.DISCONNECTED:
		return
	if event is InputEventKey:
		var key_ev := event as InputEventKey
		if key_ev.keycode == KEY_V and not chat_open:
			set_voice_ptt_active(key_ev.pressed)
			get_viewport().set_input_as_handled()
			return
		if key_ev.pressed and not key_ev.echo:
			if chat_open:
				if key_ev.keycode == KEY_ESCAPE:
					_set_chat_input_open(false)
					get_viewport().set_input_as_handled()
				return
			if key_ev.keycode == KEY_E and not dashboard_open:
				if not active_activity_modal.is_empty():
					close_activity_modal()
					get_viewport().set_input_as_handled()
					return
				if not local_vehicle_role.is_empty():
					exit_shared_vehicle()
					get_viewport().set_input_as_handled()
					return
				if not nearby_activity.is_empty():
					interact_with_nearby_activity()
					get_viewport().set_input_as_handled()
					return
			if key_ev.keycode == KEY_H and local_vehicle_role == "driver" and not dashboard_open and active_activity_modal.is_empty():
				honk_shared_vehicle()
				get_viewport().set_input_as_handled()
				return
			if key_ev.keycode == KEY_T or key_ev.keycode == KEY_ENTER:
				if not dashboard_open and active_activity_modal.is_empty():
					_set_chat_input_open(true)
					get_viewport().set_input_as_handled()
					return
			if key_ev.keycode == KEY_N and not chat_open:
				if collation_open:
					close_national_collation()
				else:
					open_national_collation()
				get_viewport().set_input_as_handled()
				return
			if key_ev.keycode == KEY_M or key_ev.keycode == KEY_TAB:
				if collation_open:
					close_national_collation()
				if not active_activity_modal.is_empty():
					close_activity_modal()
				if dashboard_open:
					close_dashboard()
				else:
					open_dashboard()
				get_viewport().set_input_as_handled()
			elif key_ev.keycode == KEY_ESCAPE:
				if collation_open:
					close_national_collation()
				elif not active_activity_modal.is_empty():
					close_activity_modal()
				elif dashboard_open:
					close_dashboard()
				else:
					open_dashboard()
				get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_poll_network()
	_interpolate_remote_avatars(delta)
	_update_shared_vehicle(delta)
	_update_nearby_activity_prompt()
	if _rally_banner_timer > 0.0:
		_rally_banner_timer = maxf(0.0, _rally_banner_timer - delta)
		if _rally_banner_timer <= 0.0 and _rally_banner_panel != null:
			_rally_banner_panel.hide()
	if voice_comms != null and _player != null:
		voice_comms.set_listener_position(_player.global_position)
	if minimap != null and minimap.visible and _player != null:
		var yaw := _player.camera_pivot.rotation.y if _player.camera_pivot != null else 0.0
		minimap.update_player(_player.global_position, yaw)
		var peers_radar: Array[Dictionary] = []
		for aid: String in _remote_avatars:
			var entry: Dictionary = _remote_avatars[aid]
			var rnode: SliceNPC = entry.get("node")
			if rnode != null and is_instance_valid(rnode):
				peers_radar.append({"name": rnode.display_name, "pos": rnode.global_position})
		minimap.set_remote_players(peers_radar)
		if state_arena != null and state_arena.shared_vehicle != null and is_instance_valid(state_arena.shared_vehicle):
			minimap.set_vehicle_marker(state_arena.shared_vehicle.global_position, not String(vehicle_state.get("driver_id", "")).is_empty())
	if net_mode != NetMode.DISCONNECTED:
		_sync_accum += delta
		if _sync_accum >= AVATAR_SYNC_INTERVAL:
			_sync_accum = 0.0
			_send_local_avatar_transform()


# ------------------------------------------------------------------------------
# Real Account Authentication & Friend Invites Public API
# ------------------------------------------------------------------------------

func sign_up_local(username: String, email: String, password: String) -> Dictionary:
	var appearance := sanitize_appearance(local_appearance)
	var res := auth_service.sign_up(username, email, password, appearance)
	if bool(res.get("ok")):
		local_account_id = String(res.account_id)
		local_display_name = String(res.username)
		local_session_token = String(res.session_token)
		local_authenticated = true
		_ballot_idem_key = "ballot_%s" % local_account_id
		_set_auth_status("Signed in as @%s (real account created)." % local_display_name)
	else:
		_set_auth_status("Sign up failed: %s" % String(res.get("message", res.get("reason", "error"))))
	return res


func sign_in_local(identifier: String, password: String) -> Dictionary:
	var res := auth_service.sign_in(identifier, password)
	if bool(res.get("ok")):
		local_account_id = String(res.account_id)
		local_display_name = String(res.username)
		local_session_token = String(res.session_token)
		local_authenticated = true
		_ballot_idem_key = "ballot_%s" % local_account_id
		var saved_app: Dictionary = res.get("appearance", {})
		if not saved_app.is_empty():
			set_local_appearance(saved_app)
		_set_auth_status("Signed in as @%s." % local_display_name)
	else:
		_set_auth_status("Sign in failed: %s" % String(res.get("message", res.get("reason", "error"))))
	return res


func set_local_appearance(new_appearance: Dictionary) -> void:
	local_appearance = sanitize_appearance(new_appearance)
	_apply_local_player_appearance()
	_refresh_avatar_lobby_label()
	if local_authenticated and not local_session_token.is_empty() and auth_service != null:
		auth_service.update_appearance(local_session_token, local_appearance)
	if net_mode == NetMode.HOST and not local_account_id.is_empty():
		peer_appearances[local_account_id] = local_appearance.duplicate(true)
		_broadcast_appearance(1, local_account_id, local_appearance)
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
		cloud_client.send_json({"cmd": "appearance", "appearance": local_appearance})
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _join_sent:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes({
			"cmd": "appearance",
			"account_id": local_account_id,
			"appearance": local_appearance,
		}))


# ------------------------------------------------------------------------------
# Online Cloud Mode API (Zero LAN IP Setup — HTTP Auth + Room Discovery + WS Relay)
# ------------------------------------------------------------------------------

func cloud_sign_up(cloud_url: String, username: String, email: String, password: String) -> Dictionary:
	cloud_client.base_url = cloud_url.strip_edges()
	var res := await cloud_client.sign_up(username, email, password, sanitize_appearance(local_appearance))
	if bool(res.get("ok")):
		local_account_id = String(res.get("account_id", ""))
		local_display_name = String(res.get("username", username))
		local_session_token = String(res.get("session_token", ""))
		local_authenticated = true
		_ballot_idem_key = "ballot_%s" % local_account_id
		_set_auth_status("Cloud account created: @%s" % local_display_name)
	else:
		_set_auth_status("Cloud sign up failed: %s" % String(res.get("message", res.get("reason", "error"))))
	return res


func cloud_sign_in(cloud_url: String, identifier: String, password: String) -> Dictionary:
	cloud_client.base_url = cloud_url.strip_edges()
	var res := await cloud_client.sign_in(identifier, password)
	if bool(res.get("ok")):
		local_account_id = String(res.get("account_id", ""))
		local_display_name = String(res.get("username", identifier))
		local_session_token = String(res.get("session_token", ""))
		local_authenticated = true
		_ballot_idem_key = "ballot_%s" % local_account_id
		var saved_app: Variant = res.get("appearance")
		if saved_app is Dictionary and not (saved_app as Dictionary).is_empty():
			set_local_appearance(saved_app as Dictionary)
		_set_auth_status("Cloud signed in as @%s" % local_display_name)
	else:
		_set_auth_status("Cloud sign in failed: %s" % String(res.get("message", res.get("reason", "error"))))
	return res


func cloud_host_room(room_name: String = "", invite_only: bool = true, state_id: String = "") -> Dictionary:
	if not local_authenticated or cloud_client.session_token.is_empty():
		return {"ok": false, "reason": "auth_required", "message": "Sign up or sign in to Cloud Server first."}
	var target_state := state_id.strip_edges().to_lower() if not state_id.strip_edges().is_empty() else selected_state_id
	if target_state != selected_state_id:
		select_state_arena(target_state, true)
	var res := await cloud_client.create_room(room_name, invite_only, 16, selected_state_id)
	if not bool(res.get("ok")):
		_set_lobby_status("Could not create online room: %s" % String(res.get("message", res.get("reason", "error"))))
		return res
	cloud_room_id = String(res.get("room_id", ""))
	room_invite_code = String(res.get("invite_code", ""))
	var ws_url := String(res.get("relay_ws_url", CloudClientScript.http_to_ws_url(cloud_client.base_url)))
	var err := _connect_cloud_ws(ws_url, cloud_room_id, room_invite_code)
	if err != OK:
		return {"ok": false, "reason": "ws_connect_failed"}
	return res


func select_state_arena(state_id: String, reposition_player: bool = true) -> Dictionary:
	if state_arena == null:
		_prepare_multi_state_arena_root()
	var info := state_arena.load_state_arena(state_id)
	selected_state_id = String(info.get("state_id", "lagos"))
	SliceSession.multiplayer_state_id = selected_state_id
	local_vehicle_role = ""
	vehicle_speed = 0.0
	vehicle_state = {
		"pos": state_arena.vehicle_home_pos,
		"yaw": state_arena.vehicle_home_yaw,
		"driver_id": "",
		"driver_name": "",
		"passengers": [],
	}
	close_activity_modal()
	var spawn_pos: Vector3 = info.get("spawn_pos", Vector3(0.0, 1.0, 24.0))
	if _spawn_marker != null:
		_spawn_marker.global_position = spawn_pos
	if _player != null:
		_player.respawn_marker_path = _player.get_path_to(_spawn_marker)
		_player.respawn_position = spawn_pos
		if reposition_player:
			_player.global_position = spawn_pos
			_player.velocity = Vector3.ZERO
			if _player.camera_pivot != null:
				_player.camera_pivot.rotation = Vector3(-0.08, 0.0, 0.0)
	_apply_arena_sky(info.get("sky_top", Color(0.24, 0.56, 0.84, 1.0)), info.get("sky_horizon", Color(0.88, 0.86, 0.78, 1.0)))
	if minimap != null:
		minimap.configure(String(info.get("state_name", "Lagos")), StateArenaScript.WORLD_HALF_EXTENT, info.get("venues", []))
		minimap.set_hint_text("M: Dashboard • N: 37-State Collation • V: Voice")
	if _state_selector != null:
		var idx := _state_option_ids.find(selected_state_id)
		if idx >= 0 and _state_selector.selected != idx:
			_state_selector.select(idx)
	_refresh_ui()
	return info


func _prepare_multi_state_arena_root() -> void:
	# Preserve $PollingUnit/Player + lighting/WorldEnvironment for full backwards compatibility,
	# while clearing the tiny legacy courtyard geometry so our 160m x 160m State Playground shines.
	var pu := get_node_or_null("PollingUnit")
	if pu != null:
		for child: Node in pu.get_children():
			if child.name == "Player" or child is WorldEnvironment or child is DirectionalLight3D:
				continue
			child.queue_free()
	var cam := _player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if cam != null:
		cam.far = 360.0
	if state_arena == null:
		state_arena = StateArenaScript.new()
		state_arena.name = "MultiplayerStateArena"
		add_child(state_arena)


func _apply_arena_sky(sky_top: Color, sky_horizon: Color) -> void:
	var pu := get_node_or_null("PollingUnit")
	if pu == null:
		return
	for child: Node in pu.get_children():
		if child is WorldEnvironment:
			var env := (child as WorldEnvironment).environment
			if env != null and env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
				var mat := env.sky.sky_material as ProceduralSkyMaterial
				mat.sky_top_color = sky_top
				mat.sky_horizon_color = sky_horizon
				mat.ground_horizon_color = sky_horizon
			break


func cloud_join_by_invite(invite_code: String, room_id: String = "") -> Dictionary:
	if not local_authenticated or cloud_client.session_token.is_empty():
		return {"ok": false, "reason": "auth_required", "message": "Sign up or sign in to Cloud Server first."}
	var res := await cloud_client.resolve_invite(invite_code, room_id)
	if not bool(res.get("ok")):
		last_action_feedback = String(res.get("reason", "invite_denied"))
		_set_lobby_status(String(res.get("message", "Invite code rejected.")))
		return res
	cloud_room_id = String(res.get("room_id", ""))
	room_invite_code = String(res.get("invite_code", invite_code.strip_edges().to_upper()))
	var ws_url := String(res.get("relay_ws_url", CloudClientScript.http_to_ws_url(cloud_client.base_url)))
	var err := _connect_cloud_ws(ws_url, cloud_room_id, room_invite_code)
	if err != OK:
		return {"ok": false, "reason": "ws_connect_failed"}
	return res


func cloud_list_public_rooms() -> Array[Dictionary]:
	var res := await cloud_client.list_public_rooms()
	var out: Array[Dictionary] = []
	if bool(res.get("ok")):
		for item: Variant in res.get("rooms", []):
			if item is Dictionary:
				out.append(item as Dictionary)
	return out


func _connect_cloud_ws(ws_url: String, room_id: String, invite_code: String) -> Error:
	_close_network()
	net_mode = NetMode.ONLINE_CLOUD
	cloud_room_id = room_id
	room_invite_code = invite_code
	var join_payload := {
		"cmd": "ws_join",
		"session_token": cloud_client.session_token,
		"room_id": room_id,
		"invite_code": invite_code,
		"appearance": sanitize_appearance(local_appearance),
		"pos": _vec3_to_array(_player.global_position),
		"yaw": _get_local_visual_yaw(),
	}
	var err := cloud_client.connect_relay(ws_url, join_payload)
	if err != OK:
		net_mode = NetMode.DISCONNECTED
		_set_lobby_status("Could not connect to Cloud WebSocket relay (%s)." % ws_url)
	else:
		_set_lobby_status("Joining online room %s via Cloud Relay..." % invite_code)
	return err


func _on_cloud_relay_disconnected(_reason: String) -> void:
	if net_mode == NetMode.ONLINE_CLOUD:
		net_mode = NetMode.DISCONNECTED
		_set_lobby_visible(true)
		_set_lobby_status("Disconnected from Cloud Relay.")
		_sync_controls()


func host_authenticated_room(port: int = DEFAULT_PORT, invite_only: bool = true) -> Dictionary:
	if not local_authenticated:
		return {"ok": false, "reason": "auth_required", "message": "Sign up or sign in before hosting a room."}
	var err := _start_host_internal(local_account_id, local_display_name, port, invite_only)
	if err != OK:
		return {"ok": false, "reason": "bind_failed", "error": err}
	return {"ok": true, "invite_code": room_invite_code, "invite_only": invite_only}


func join_authenticated_room(
	host_ip: String,
	port: int,
	invite_code: String,
	auth_action: String,
	username: String,
	email: String,
	password: String
) -> Error:
	_close_network()
	_pending_invite_code = invite_code.strip_edges().to_upper()
	_pending_remote_auth = {
		"action": auth_action,
		"username": username.strip_edges(),
		"email": email.strip_edges(),
		"password": password,
	}
	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_client(host_ip.strip_edges(), port)
	if err != OK:
		_peer = null
		_set_lobby_status("Could not connect to %s:%d (error %d)." % [host_ip, port, err])
		return err
	net_mode = NetMode.CLIENT
	_join_sent = false
	_set_lobby_status("Connecting to %s:%d & verifying account..." % [host_ip, port])
	return OK


func generate_friend_invite(max_uses: int = 4, target_handle: String = "") -> Dictionary:
	if net_mode != NetMode.HOST or invite_manager == null:
		return {"ok": false, "reason": "host_only"}
	var res := invite_manager.create_invite(local_account_id, max_uses, target_handle)
	if bool(res.get("ok")):
		var inv: Dictionary = res.invite
		room_invite_code = String(inv.code)
		_append_comms_line("[color=#9de0b6][Invite][/color] New Friend Invite Code: [b]%s[/b] (%d uses)" % [room_invite_code, max_uses])
		_refresh_ui()
		_refresh_voice_ui()
	return res


func revoke_friend_invite(code: String) -> Dictionary:
	if net_mode != NetMode.HOST or invite_manager == null:
		return {"ok": false, "reason": "host_only"}
	var res := invite_manager.revoke_invite(local_account_id, code)
	if bool(res.get("ok")):
		_append_comms_line("[color=#f5a67c][Invite][/color] Revoked invite code [b]%s[/b]." % code)
		_refresh_ui()
	return res


func copy_invite_code() -> void:
	if room_invite_code.is_empty():
		return
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(room_invite_code)
	last_action_feedback = "Copied Invite Code %s to clipboard — share it with a friend!" % room_invite_code
	_append_comms_line("[color=#9de0b6][Invite][/color] Copied [b]%s[/b] to clipboard." % room_invite_code)
	_refresh_ui()


# ------------------------------------------------------------------------------
# Quick LAN / Direct API (compatible with existing v5/v7 automated checks)
# ------------------------------------------------------------------------------

func host_room(citizen_name: String, port: int = DEFAULT_PORT) -> Error:
	var clean_name := citizen_name.strip_edges()
	if clean_name.is_empty():
		clean_name = "HostCitizen"
	var aid := _make_account_id(clean_name, 1)
	return _start_host_internal(aid, clean_name, port, false)


func join_room(citizen_name: String, host_ip: String = "127.0.0.1", port: int = DEFAULT_PORT, invite_code: String = "") -> Error:
	_close_network()
	local_display_name = citizen_name.strip_edges()
	if local_display_name.is_empty():
		local_display_name = "GuestCitizen"
	local_account_id = _make_account_id(local_display_name, randi_range(100, 999))
	_ballot_idem_key = "ballot_%s" % local_account_id
	_pending_remote_auth = {}
	_pending_invite_code = invite_code.strip_edges().to_upper()

	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_client(host_ip.strip_edges(), port)
	if err != OK:
		_peer = null
		_set_lobby_status("Could not start connection to %s:%d (error %d)." % [host_ip, port, err])
		return err

	net_mode = NetMode.CLIENT
	room_invite_code = _pending_invite_code if not _pending_invite_code.is_empty() else "UNIT001-%d" % port
	_join_sent = false
	_set_lobby_status("Connecting to %s:%d as %s..." % [host_ip, port, local_display_name])
	return OK


func _start_host_internal(aid: String, disp_name: String, port: int, invite_only: bool) -> Error:
	_close_network()
	local_account_id = aid
	local_display_name = disp_name
	_ballot_idem_key = "ballot_%s" % local_account_id

	authority = AuthorityScript.new()
	authority.room_id = "unit_001_live"

	invite_manager = InviteManagerScript.new()
	invite_manager.invite_only = invite_only
	invite_manager.host_account_id = local_account_id

	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_server(port, 16)
	if err != OK:
		_peer = null
		authority = null
		_set_lobby_status("Could not host on port %d (error %d). Try another port." % [port, err])
		return err

	net_mode = NetMode.HOST
	if invite_only:
		var inv_res := invite_manager.create_invite(local_account_id, 8, "")
		room_invite_code = String((inv_res.get("invite", {}) as Dictionary).get("code", "WD04-OPEN"))
	else:
		room_invite_code = "UNIT001-%d" % port

	_join_sent = true
	authority.register_or_reconnect(local_account_id, local_display_name, 1)
	_connected_peers[1] = local_account_id
	peer_appearances[local_account_id] = sanitize_appearance(local_appearance)
	_apply_room_snapshot(_build_public_room_state())
	var privacy_tag := "Invite-Only" if invite_only else "Open LAN"
	_append_comms_line("[color=#9de0b6][Room][/color] %s • Invite Code: [b]%s[/b] — real human players only." % [privacy_tag, room_invite_code])
	last_action_feedback = "Hosting %s Election Room on port %d (Invite: %s)." % [privacy_tag, port, room_invite_code]
	_set_lobby_visible(false)
	dashboard_open = false
	_dashboard_panel.hide()
	_refresh_ui()
	_refresh_voice_ui()
	_sync_controls()
	_audio.play_ui_chime()
	return OK


func leave_room() -> void:
	_close_network()
	_clear_remote_avatars()
	if voice_comms != null:
		voice_comms.clear_remote_peers()
	room_snapshot.clear()
	local_vehicle_role = ""
	vehicle_speed = 0.0
	close_activity_modal()
	close_national_collation()
	dashboard_open = false
	_dashboard_panel.hide()
	_set_lobby_visible(true)
	_set_lobby_status("Left Election Room. Host or join again anytime.")
	_sync_controls()


func open_dashboard() -> void:
	if net_mode == NetMode.DISCONNECTED:
		return
	dashboard_open = true
	_dashboard_panel.show()
	if _hud_bar != null:
		_hud_bar.hide()
	if minimap != null:
		minimap.hide()
	_refresh_ui()
	_sync_controls()


func close_dashboard() -> void:
	dashboard_open = false
	_dashboard_panel.hide()
	if _hud_bar != null and net_mode != NetMode.DISCONNECTED and not collation_open:
		_hud_bar.show()
	if minimap != null and net_mode != NetMode.DISCONNECTED and not collation_open:
		minimap.show()
	_sync_controls()


func open_national_collation() -> void:
	if collation_board == null:
		return
	if not active_activity_modal.is_empty():
		close_activity_modal()
	collation_open = true
	collation_board.visible = true
	collation_board.select_state(selected_state_id)
	if _hud_bar != null:
		_hud_bar.hide()
	if minimap != null:
		minimap.hide()
	_sync_controls()
	refresh_national_collation()


func close_national_collation() -> void:
	if not collation_open and (collation_board == null or not collation_board.visible):
		return
	collation_open = false
	if collation_board != null:
		collation_board.visible = false
	if _hud_bar != null and net_mode != NetMode.DISCONNECTED and not dashboard_open:
		_hud_bar.show()
	if minimap != null and net_mode != NetMode.DISCONNECTED and not dashboard_open:
		minimap.show()
	_sync_controls()


func refresh_national_collation() -> void:
	if collation_board == null:
		return
	var cur_tally: Dictionary = room_snapshot.get("tally", {}) if room_snapshot.get("tally") is Dictionary else {}
	if not cur_tally.is_empty():
		SliceSession.record_state_tally(selected_state_id, cur_tally)
	var merged := SliceSession.national_state_tallies.duplicate(true)
	var src_lbl := "LIVE LAN + SESSION" if net_mode != NetMode.ONLINE_CLOUD else "LIVE CLOUD COLLATION"
	collation_board.apply_tallies(merged, src_lbl)
	if cloud_client != null and (net_mode == NetMode.ONLINE_CLOUD or online_mode_enabled):
		cloud_client.base_url = _cloud_url_input.text.strip_edges() if _cloud_url_input != null and not _cloud_url_input.text.strip_edges().is_empty() else CloudClientScript.DEFAULT_BASE_URL
		var cloud_res := await cloud_client.fetch_national_collation()
		if bool(cloud_res.get("ok", false)) and cloud_res.get("state_tallies") is Dictionary:
			var cloud_tallies: Dictionary = cloud_res.get("state_tallies", {})
			for sid: Variant in cloud_tallies.keys():
				if cloud_tallies[sid] is Dictionary:
					SliceSession.record_state_tally(String(sid), cloud_tallies[sid] as Dictionary)
			merged = CollationEngineScript.merge_state_tallies(merged, cloud_tallies)
			if collation_board != null and is_instance_valid(collation_board):
				collation_board.apply_tallies(merged, "LIVE CLOUD COLLATION")


func send_room_command(cmd: Dictionary) -> void:
	if net_mode == NetMode.DISCONNECTED:
		return
	var payload := cmd.duplicate(true)
	payload["account_id"] = local_account_id
	if net_mode == NetMode.HOST:
		var resp := _process_authority_command(1, payload)
		_handle_action_response(String(payload.get("cmd", "")), resp)
		_broadcast_room_state()
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
		cloud_client.send_json(payload)
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes(payload))


func send_chat_message(raw_text: String) -> void:
	var msg := raw_text.strip_edges()
	if msg.is_empty() or net_mode == NetMode.DISCONNECTED:
		return
	if msg.length() > 140:
		msg = msg.substr(0, 140)
	if net_mode == NetMode.HOST:
		_append_comms_line("[color=#f2d980][b]%s:[/b][/color] %s" % [local_display_name, msg])
		_broadcast_chat(local_display_name, msg)
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
		cloud_client.send_json({"cmd": "chat", "text": msg})
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes({
			"cmd": "chat",
			"account_id": local_account_id,
			"sender": local_display_name,
			"text": msg,
		}))


func set_voice_ptt_active(active: bool) -> void:
	voice_ptt_active = active
	if voice_comms != null:
		voice_comms.set_ptt_active(active)
	_refresh_voice_ui()


func _on_local_voice_frame(pcm_bytes: PackedByteArray, _rms: float) -> void:
	if net_mode == NetMode.DISCONNECTED or pcm_bytes.is_empty():
		return
	var ch := int(voice_comms.voice_channel)
	var pos_arr := _vec3_to_array(_player.global_position)
	if net_mode == NetMode.HOST:
		_broadcast_voice(1, local_account_id, local_display_name, pcm_bytes, ch, pos_arr)
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
		cloud_client.send_json({
			"cmd": "voice",
			"pcm_b64": Marshalls.raw_to_base64(pcm_bytes),
			"channel": ch,
			"pos": pos_arr,
		})
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _join_sent:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes({
			"cmd": "voice",
			"account_id": local_account_id,
			"sender": local_display_name,
			"pcm": pcm_bytes,
			"channel": ch,
			"pos": pos_arr,
		}))


# ------------------------------------------------------------------------------
# Network Polling & Authoritative Server Handling
# ------------------------------------------------------------------------------

func _poll_network() -> void:
	if _peer == null:
		return
	_peer.poll()

	if net_mode == NetMode.HOST:
		while _peer.get_available_packet_count() > 0:
			var from_peer := _peer.get_packet_peer()
			var pkt: Variant = bytes_to_var(_peer.get_packet())
			if pkt is Dictionary:
				_handle_server_packet(from_peer, pkt as Dictionary)
	elif net_mode == NetMode.CLIENT:
		var status := _peer.get_connection_status()
		if status == MultiplayerPeer.CONNECTION_CONNECTED and not _join_sent:
			_join_sent = true
			if not _pending_remote_auth.is_empty():
				_peer.set_target_peer(1)
				_peer.put_packet(var_to_bytes({
					"cmd": String(_pending_remote_auth.get("action", "auth_login")),
					"username": String(_pending_remote_auth.get("username", "")),
					"email": String(_pending_remote_auth.get("email", "")),
					"password": String(_pending_remote_auth.get("password", "")),
					"invite_code": _pending_invite_code,
					"appearance": sanitize_appearance(local_appearance),
					"pos": _vec3_to_array(_player.global_position),
					"yaw": _get_local_visual_yaw(),
				}))
			else:
				_peer.set_target_peer(1)
				_peer.put_packet(var_to_bytes({
					"cmd": "join",
					"account_id": local_account_id,
					"display_name": local_display_name,
					"session_token": local_session_token,
					"invite_code": _pending_invite_code,
					"appearance": sanitize_appearance(local_appearance),
					"pos": _vec3_to_array(_player.global_position),
					"yaw": _get_local_visual_yaw(),
				}))
		elif status == MultiplayerPeer.CONNECTION_DISCONNECTED:
			_close_network()
			_set_lobby_visible(true)
			_set_lobby_status("Disconnected from host. Check IP/port and try again.")
			_sync_controls()
			return

		while _peer != null and _peer.get_available_packet_count() > 0:
			var pkt: Variant = bytes_to_var(_peer.get_packet())
			if pkt is Dictionary:
				_handle_client_packet(pkt as Dictionary)


func _handle_server_packet(from_peer: int, cmd: Dictionary) -> void:
	var action := String(cmd.get("cmd", ""))
	if action == "auth_signup" or action == "auth_login":
		var incoming_app := sanitize_appearance(cmd.get("appearance", {}))
		var auth_res := auth_service.sign_up(
			String(cmd.get("username", "")),
			String(cmd.get("email", "")),
			String(cmd.get("password", "")),
			incoming_app
		) if action == "auth_signup" else auth_service.sign_in(
			String(cmd.get("username", "")),
			String(cmd.get("password", ""))
		)
		if not bool(auth_res.get("ok")):
			_send_packet_to_peer(from_peer, {"type": "auth_join_result", "ok": false, "reason": String(auth_res.get("reason", "auth_failed")), "message": String(auth_res.get("message", "Authentication failed."))})
			return
		var aid := String(auth_res.account_id)
		var uname := String(auth_res.username)
		var inv_res := invite_manager.validate_and_redeem(String(cmd.get("invite_code", "")), aid, uname)
		if not bool(inv_res.get("ok")):
			_send_packet_to_peer(from_peer, {"type": "auth_join_result", "ok": false, "reason": String(inv_res.get("reason", "invite_denied")), "message": String(inv_res.get("message", "Invite code rejected."))})
			return
		var resolved_app: Dictionary = sanitize_appearance(auth_res.get("appearance", incoming_app))
		if cmd.has("appearance") and not (cmd.get("appearance") as Dictionary).is_empty():
			resolved_app = incoming_app
			auth_service.update_appearance(String(auth_res.session_token), resolved_app)
		cmd["appearance"] = resolved_app
		var join_res := authority.register_or_reconnect(aid, uname, from_peer)
		_admit_peer_after_join(from_peer, aid, uname, cmd)
		_send_packet_to_peer(from_peer, {
			"type": "auth_join_result",
			"ok": true,
			"account_id": aid,
			"username": uname,
			"session_token": String(auth_res.session_token),
			"invite_code": room_invite_code,
			"appearance": resolved_app,
			"join": join_res,
		})
		_broadcast_room_state()
		return

	if action == "appearance":
		var aid := String(cmd.get("account_id", ""))
		var clean_app := sanitize_appearance(cmd.get("appearance", {}))
		peer_appearances[aid] = clean_app
		_apply_appearance_to_remote_avatar(aid, clean_app)
		_broadcast_appearance(from_peer, aid, clean_app)
		return

	if action == "voice":
		var aid := String(cmd.get("account_id", ""))
		var sender := String(cmd.get("sender", "Citizen"))
		var pcm: Variant = cmd.get("pcm")
		var ch := int(cmd.get("channel", VoiceCommsScript.VoiceChannel.PROXIMITY))
		var pos_var: Variant = cmd.get("pos")
		var has_pos := pos_var is Array and (pos_var as Array).size() >= 3
		var speaker_pos := _array_to_vec3(pos_var) if has_pos else Vector3.ZERO
		if pcm is PackedByteArray and not (pcm as PackedByteArray).is_empty():
			voice_comms.receive_remote_voice(aid, sender, pcm as PackedByteArray, ch, has_pos, speaker_pos)
			_broadcast_voice(from_peer, aid, sender, pcm as PackedByteArray, ch, pos_var if has_pos else _vec3_to_array(speaker_pos))
		return

	if action == "chat":
		var sender := String(cmd.get("sender", "Citizen"))
		var text := String(cmd.get("text", "")).strip_edges()
		if not text.is_empty():
			_append_comms_line("[color=#8fd4ff][b]%s:[/b][/color] %s" % [sender, text])
			_broadcast_chat(sender, text)
		return

	if action == "world_rally":
		var sender := String(cmd.get("sender", "Citizen"))
		var speech := String(cmd.get("speech", "Stand together for a peaceful election!")).strip_edges()
		_handle_world_rally_event(sender, speech)
		_broadcast_generic_packet(from_peer, {"type": "world_rally", "sender": sender, "speech": speech, "state_id": selected_state_id})
		return

	if action == "vehicle_enter":
		var aid := String(cmd.get("account_id", ""))
		var disp := String(authority.accounts.get(aid, {}).get("display_name", "Citizen"))
		_server_handle_vehicle_enter(aid, disp)
		_broadcast_vehicle_state()
		return

	if action == "vehicle_exit":
		var aid := String(cmd.get("account_id", ""))
		_server_handle_vehicle_exit(aid)
		_broadcast_vehicle_state()
		return

	if action == "vehicle_update":
		var aid := String(cmd.get("account_id", ""))
		if String(vehicle_state.get("driver_id", "")) == aid:
			vehicle_state["pos"] = _array_to_vec3(cmd.get("pos", _vec3_to_array(vehicle_state["pos"])))
			vehicle_state["yaw"] = float(cmd.get("yaw", vehicle_state["yaw"]))
			_broadcast_vehicle_state(from_peer)
		return

	if action == "vehicle_horn":
		var sender := String(cmd.get("sender", "Driver"))
		_handle_vehicle_horn_event(sender)
		_broadcast_generic_packet(from_peer, {"type": "vehicle_horn", "sender": sender})
		return

	if action == "avatar":
		var aid := String(cmd.get("account_id", ""))
		var pos := _array_to_vec3(cmd.get("pos", [0.0, 1.0, 9.0]))
		var yaw := float(cmd.get("yaw", 0.0))
		var disp := String(authority.accounts.get(aid, {}).get("display_name", "Citizen"))
		_update_remote_avatar(aid, disp, pos, yaw)
		_broadcast_avatar_to_others(from_peer, aid, disp, pos, yaw)
		return

	if action == "join":
		var aid := String(cmd.get("account_id", ""))
		var uname := String(cmd.get("display_name", "Citizen"))
		var inv_res := invite_manager.validate_and_redeem(String(cmd.get("invite_code", "")), aid, uname)
		if not bool(inv_res.get("ok")):
			_send_packet_to_peer(from_peer, {"type": "auth_join_result", "ok": false, "reason": String(inv_res.get("reason", "invite_denied")), "message": String(inv_res.get("message", "Invite required."))})
			return
		var resp := _process_authority_command(from_peer, cmd)
		if bool(resp.get("ok")):
			_admit_peer_after_join(from_peer, aid, uname, cmd)
		_send_packet_to_peer(from_peer, {"type": "auth_join_result", "ok": bool(resp.get("ok")), "account_id": aid, "username": uname, "invite_code": room_invite_code})
		_send_packet_to_peer(from_peer, {"type": "action_result", "cmd": action, "result": resp})
		_broadcast_room_state()
		return

	var resp := _process_authority_command(from_peer, cmd)
	_send_packet_to_peer(from_peer, {"type": "action_result", "cmd": action, "result": resp})
	_broadcast_room_state()


func _admit_peer_after_join(from_peer: int, aid: String, display_name: String, cmd: Dictionary) -> void:
	_connected_peers[from_peer] = aid
	var pos := _array_to_vec3(cmd.get("pos", [2.5, 1.0, 9.0]))
	var yaw := float(cmd.get("yaw", 0.0))
	var app := sanitize_appearance(cmd.get("appearance", {}))
	peer_appearances[aid] = app
	_update_remote_avatar(aid, display_name, pos, yaw, app)
	_append_comms_line("[color=#9de0b6][Room][/color] [b]%s[/b] joined polling courtyard." % display_name)
	# Share Host avatar + custom appearance with newly joined peer
	_send_packet_to_peer(from_peer, {
		"type": "avatar_update",
		"account_id": local_account_id,
		"display_name": local_display_name,
		"pos": _vec3_to_array(_player.global_position),
		"yaw": _get_local_visual_yaw(),
		"appearance": sanitize_appearance(local_appearance),
	})
	# Share any other connected peers' avatars + appearances with newly joined peer
	for other_aid: String in _remote_avatars:
		if other_aid == aid:
			continue
		var entry: Dictionary = _remote_avatars[other_aid]
		var other_node: SliceNPC = entry.node
		_send_packet_to_peer(from_peer, {
			"type": "avatar_update",
			"account_id": other_aid,
			"display_name": other_node.display_name if other_node != null else "Citizen",
			"pos": _vec3_to_array(entry.target_pos),
			"yaw": float(entry.target_yaw),
			"appearance": peer_appearances.get(other_aid, {}),
		})
	# Broadcast newcomer's appearance to any other connected peers
	_broadcast_appearance(from_peer, aid, app)


func _process_authority_command(peer_id: int, cmd: Dictionary) -> Dictionary:
	if authority == null:
		return {"ok": false, "reason": "no_authority"}
	var action := String(cmd.get("cmd", ""))
	var aid := String(cmd.get("account_id", ""))
	match action:
		"join":
			return authority.register_or_reconnect(aid, String(cmd.get("display_name", "Citizen")), peer_id)
		"reserve_slot":
			return authority.reserve_presidential_slot(aid)
		"create_group":
			return authority.create_group(String(cmd.get("group_id", DEFAULT_GROUP_ID)), aid)
		"apply_role":
			return authority.apply_for_role(aid, String(cmd.get("group_id", DEFAULT_GROUP_ID)), String(cmd.get("role", "campaign_manager")))
		"review_role":
			return authority.review_role_application(aid, String(cmd.get("application_id", "")), bool(cmd.get("approve", false)))
		"revoke_role":
			return authority.revoke_role(aid, String(cmd.get("target_account_id", "")), String(cmd.get("group_id", DEFAULT_GROUP_ID)))
		"complete_task":
			return authority.complete_shared_task(aid, String(cmd.get("group_id", DEFAULT_GROUP_ID)), String(cmd.get("task_id", "town_hall")), String(cmd.get("idempotency_key", "")))
		"submit_ballot":
			return authority.submit_secret_ballot(aid, String(cmd.get("candidate_id", "")), String(cmd.get("idempotency_key", "")))
		"inspect_ballot":
			return authority.inspect_voter_ballot(aid, String(cmd.get("target_account_id", "")))
		_:
			return {"ok": false, "reason": "unknown_cmd"}


func _handle_client_packet(pkt: Dictionary) -> void:
	var ptype := String(pkt.get("type", ""))
	if ptype == "auth_join_result":
		if bool(pkt.get("ok")):
			local_account_id = String(pkt.get("account_id", local_account_id))
			local_display_name = String(pkt.get("username", local_display_name))
			local_session_token = String(pkt.get("session_token", local_session_token))
			local_authenticated = true
			_ballot_idem_key = "ballot_%s" % local_account_id
			var srv_code := String(pkt.get("invite_code", ""))
			if not srv_code.is_empty():
				room_invite_code = srv_code
			var srv_state := String(pkt.get("state_id", ""))
			if not srv_state.is_empty() and srv_state != selected_state_id:
				select_state_arena(srv_state, true)
			_set_lobby_visible(false)
			_refresh_voice_ui()
			_sync_controls()
			_audio.play_ui_chime()
			_append_comms_line("[color=#9de0b6][Room][/color] Authenticated as [b]%s[/b]. Press T to chat or hold V to talk." % local_display_name)
		else:
			last_action_feedback = String(pkt.get("reason", "join_denied"))
			var msg := String(pkt.get("message", "Could not join room: %s" % last_action_feedback))
			_close_network()
			_set_lobby_visible(true)
			_set_lobby_status(msg)
			_sync_controls()
	elif ptype == "room_state":
		_apply_room_snapshot(pkt.get("state", {}))
	elif ptype == "action_result":
		_handle_action_response(String(pkt.get("cmd", "")), pkt.get("result", {}))
	elif ptype == "chat_msg":
		var sender := String(pkt.get("sender", "Citizen"))
		var text := String(pkt.get("text", ""))
		if not text.is_empty():
			_append_comms_line("[color=#8fd4ff][b]%s:[/b][/color] %s" % [sender, text])
	elif ptype == "world_rally":
		_handle_world_rally_event(String(pkt.get("sender", "Citizen")), String(pkt.get("speech", "")))
	elif ptype == "vehicle_state":
		_apply_remote_vehicle_state(pkt.get("vehicle", {}))
	elif ptype == "vehicle_horn":
		_handle_vehicle_horn_event(String(pkt.get("sender", "Driver")))
	elif ptype == "voice_frame":
		var aid := String(pkt.get("account_id", ""))
		var sender := String(pkt.get("sender", "Citizen"))
		var pcm: Variant = pkt.get("pcm")
		if not (pcm is PackedByteArray) and pkt.has("pcm_b64"):
			pcm = Marshalls.base64_to_raw(String(pkt.get("pcm_b64", "")))
		var ch := int(pkt.get("channel", VoiceCommsScript.VoiceChannel.PROXIMITY))
		var pos_var: Variant = pkt.get("pos")
		var has_pos := pos_var is Array and (pos_var as Array).size() >= 3
		var speaker_pos := _array_to_vec3(pos_var) if has_pos else Vector3.ZERO
		if aid != local_account_id and pcm is PackedByteArray:
			voice_comms.receive_remote_voice(aid, sender, pcm as PackedByteArray, ch, has_pos, speaker_pos)
	elif ptype == "appearance_update":
		var aid := String(pkt.get("account_id", ""))
		if aid != local_account_id:
			var clean_app := sanitize_appearance(pkt.get("appearance", {}))
			peer_appearances[aid] = clean_app
			_apply_appearance_to_remote_avatar(aid, clean_app)
	elif ptype == "avatar_update":
		var aid := String(pkt.get("account_id", ""))
		if aid != local_account_id:
			var app_var: Variant = pkt.get("appearance")
			var app_dict: Dictionary = sanitize_appearance(app_var) if (app_var is Dictionary and not (app_var as Dictionary).is_empty()) else {}
			_update_remote_avatar(
				aid,
				String(pkt.get("display_name", "Citizen")),
				_array_to_vec3(pkt.get("pos", [0.0, 1.0, 9.0])),
				float(pkt.get("yaw", 0.0)),
				app_dict
			)


func _send_local_avatar_transform() -> void:
	var pos := _player.global_position
	var yaw := _get_local_visual_yaw()
	if net_mode == NetMode.HOST:
		_broadcast_avatar_to_others(1, local_account_id, local_display_name, pos, yaw)
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected and not _lobby_panel.visible:
		cloud_client.send_json({"cmd": "avatar", "pos": _vec3_to_array(pos), "yaw": yaw})
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _join_sent and not _lobby_panel.visible:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes({
			"cmd": "avatar",
			"account_id": local_account_id,
			"pos": _vec3_to_array(pos),
			"yaw": yaw,
		}))


func _broadcast_room_state() -> void:
	if net_mode != NetMode.HOST or authority == null:
		return
	var pub := _build_public_room_state()
	_apply_room_snapshot(pub)
	if _peer == null:
		return
	var packet := var_to_bytes({"type": "room_state", "state": pub})
	for peer_id_var: Variant in _connected_peers.keys():
		var pid := int(peer_id_var)
		if pid != 1:
			_peer.set_target_peer(pid)
			_peer.put_packet(packet)


func _broadcast_avatar_to_others(exclude_peer: int, account_id: String, display_name: String, pos: Vector3, yaw: float) -> void:
	if _peer == null:
		return
	var packet := var_to_bytes({
		"type": "avatar_update",
		"account_id": account_id,
		"display_name": display_name,
		"pos": _vec3_to_array(pos),
		"yaw": yaw,
	})
	for peer_id_var: Variant in _connected_peers.keys():
		var pid := int(peer_id_var)
		if pid != 1 and pid != exclude_peer:
			_peer.set_target_peer(pid)
			_peer.put_packet(packet)


func _broadcast_chat(sender: String, text: String) -> void:
	if _peer == null or net_mode != NetMode.HOST:
		return
	var packet := var_to_bytes({"type": "chat_msg", "sender": sender, "text": text})
	for peer_id_var: Variant in _connected_peers.keys():
		var pid := int(peer_id_var)
		if pid != 1:
			_peer.set_target_peer(pid)
			_peer.put_packet(packet)


func _broadcast_voice(exclude_peer: int, account_id: String, sender: String, pcm_bytes: PackedByteArray, channel: int = 0, pos_arr: Array = []) -> void:
	if _peer == null or net_mode != NetMode.HOST:
		return
	var packet := var_to_bytes({
		"type": "voice_frame",
		"account_id": account_id,
		"sender": sender,
		"pcm": pcm_bytes,
		"channel": channel,
		"pos": pos_arr,
	})
	for peer_id_var: Variant in _connected_peers.keys():
		var pid := int(peer_id_var)
		if pid != 1 and pid != exclude_peer:
			_peer.set_target_peer(pid)
			_peer.put_packet(packet)


func _broadcast_appearance(exclude_peer: int, account_id: String, appearance: Dictionary) -> void:
	if _peer == null or net_mode != NetMode.HOST:
		return
	var packet := var_to_bytes({
		"type": "appearance_update",
		"account_id": account_id,
		"appearance": appearance,
	})
	for peer_id_var: Variant in _connected_peers.keys():
		var pid := int(peer_id_var)
		if pid != 1 and pid != exclude_peer:
			_peer.set_target_peer(pid)
			_peer.put_packet(packet)


func _send_packet_to_peer(peer_id: int, data: Dictionary) -> void:
	if _peer == null:
		return
	_peer.set_target_peer(peer_id)
	_peer.put_packet(var_to_bytes(data))


func _build_public_room_state() -> Dictionary:
	var accounts_pub: Array[Dictionary] = []
	for aid: String in authority.accounts:
		accounts_pub.append(authority.get_account_snapshot(aid))

	var pending_apps: Array[Dictionary] = []
	for app_id: String in authority.applications:
		var app: Dictionary = authority.applications[app_id]
		if String(app.get("status", "")) == "submitted":
			var applicant_name := String(authority.accounts.get(String(app.account_id), {}).get("display_name", String(app.account_id)))
			pending_apps.append({
				"id": String(app.id),
				"account_id": String(app.account_id),
				"display_name": applicant_name,
				"group_id": String(app.group_id),
				"role": String(app.role),
			})

	var group_info := {}
	if authority.groups.has(DEFAULT_GROUP_ID):
		var grp: Dictionary = authority.groups[DEFAULT_GROUP_ID]
		group_info = {
			"exists": true,
			"group_id": DEFAULT_GROUP_ID,
			"leader_id": String(grp.leader_id),
			"leader_name": String(authority.accounts.get(String(grp.leader_id), {}).get("display_name", "Leader")),
			"members": grp.members.duplicate(true),
		}
	else:
		group_info = {"exists": false}

	var recent_audit: Array[Dictionary] = []
	var start_idx := maxi(0, authority.audit_log.size() - 8)
	for i: int in range(start_idx, authority.audit_log.size()):
		recent_audit.append(authority.audit_log[i].duplicate(true))

	return {
		"room_id": authority.room_id,
		"state_id": selected_state_id,
		"invite_code": room_invite_code,
		"invite_only": invite_manager.invite_only if invite_manager != null else false,
		"accounts": accounts_pub,
		"presidential_slots": authority.presidential_slots.duplicate(),
		"presidential_slots_max": AuthorityScript.MAX_PRESIDENTIAL_SLOTS,
		"group": group_info,
		"pending_applications": pending_apps,
		"tally": authority.get_deterministic_tally(),
		"audit_log": recent_audit,
	}


func _apply_room_snapshot(snap: Dictionary) -> void:
	room_snapshot = snap.duplicate(true)
	var snap_state := String(room_snapshot.get("state_id", ""))
	if not snap_state.is_empty() and snap_state != selected_state_id:
		select_state_arena(snap_state, true)
	var snap_tally: Variant = room_snapshot.get("tally", {})
	if snap_tally is Dictionary and not (snap_tally as Dictionary).is_empty():
		SliceSession.record_state_tally(selected_state_id, snap_tally as Dictionary)
		if collation_open and collation_board != null:
			collation_board.apply_tallies(SliceSession.national_state_tallies, "LIVE CLOUD COLLATION" if net_mode == NetMode.ONLINE_CLOUD else "LIVE LAN + SESSION")
	_refresh_ui()


func _handle_action_response(cmd_name: String, res: Dictionary) -> void:
	var ok := bool(res.get("ok", false))
	var reason := String(res.get("reason", ""))
	if ok:
		match cmd_name:
			"join":
				last_action_feedback = "Connected to authoritative Election Room."
			"reserve_slot":
				last_action_feedback = "Presidential Candidate Slot #%d reserved atomically!" % int(res.get("slot_number", 0))
			"create_group":
				last_action_feedback = "Founded People's Tomorrow political group as Leader."
			"apply_role":
				last_action_feedback = "Submitted application (%s) for Campaign Manager." % String(res.get("application_id", ""))
			"review_role":
				last_action_feedback = "Application reviewed: %s." % String(res.get("status", ""))
			"revoke_role":
				last_action_feedback = "Revoked role (%s) immediately." % String(res.get("revoked_role", ""))
			"complete_task":
				if bool(res.get("duplicate", false)):
					last_action_feedback = "Task already rewarded (idempotency protected — wallet ₦%d)." % int(res.get("cash_naira", 0))
				else:
					last_action_feedback = "Shared task completed! +₦500 earned (wallet ₦%d)." % int(res.get("cash_naira", 0))
			"submit_ballot":
				last_action_feedback = "Secret ballot accepted! Generic receipt: %s (choice never stored against your name)." % String(res.get("receipt", "ok"))
			_:
				last_action_feedback = "Action '%s' succeeded." % cmd_name
	else:
		match reason:
			"ballot_secrecy_enforced":
				last_action_feedback = "BLOCKED BY SERVER: ballot_secrecy_enforced — no leader or citizen can inspect another voter's ballot."
			"unauthorized":
				last_action_feedback = "DENIED BY SERVER: unauthorized — only the group leader can approve or revoke roles."
			"already_voted":
				last_action_feedback = "DENIED BY SERVER: already_voted — one secret ballot per citizen."
			"slots_full":
				last_action_feedback = "DENIED BY SERVER: all 10 presidential slots are already claimed."
			"already_reserved":
				last_action_feedback = "You already hold Presidential Slot #%d." % int(res.get("slot_number", 0))
			_:
				last_action_feedback = "Server rejected '%s': %s." % [cmd_name, reason]
	_refresh_ui()


func _close_network() -> void:
	if _peer != null:
		_peer.close()
		_peer = null
	if cloud_client != null:
		cloud_client.disconnect_relay()
	net_mode = NetMode.DISCONNECTED
	authority = null
	_connected_peers.clear()
	_join_sent = false


# ------------------------------------------------------------------------------
# Remote 3D Avatars
# ------------------------------------------------------------------------------

func _update_remote_avatar(account_id: String, display_name: String, pos: Vector3, yaw: float, appearance: Dictionary = {}) -> void:
	if account_id.is_empty() or account_id == local_account_id:
		return
	var resolved_app: Dictionary = sanitize_appearance(appearance) if not appearance.is_empty() else sanitize_appearance(peer_appearances.get(account_id, {}))
	if not appearance.is_empty():
		peer_appearances[account_id] = resolved_app

	if not _remote_avatars.has(account_id):
		var avatar := SliceNPCScene.instantiate() as SliceNPC
		avatar.name = "Remote_%s" % account_id
		avatar.npc_id = StringName(account_id)
		avatar.display_name = display_name
		avatar.role_subtitle = "Live Player"
		avatar.interactable = false
		avatar.show_name_label = true
		_configure_npc_export_appearance(avatar, resolved_app)
		_remote_avatars_root.add_child(avatar)
		avatar.global_position = pos
		_remote_avatars[account_id] = {"node": avatar, "target_pos": pos, "target_yaw": yaw, "appearance": resolved_app}
	else:
		var entry: Dictionary = _remote_avatars[account_id]
		entry["target_pos"] = pos
		entry["target_yaw"] = yaw
		if not appearance.is_empty():
			entry["appearance"] = resolved_app
			_apply_appearance_to_remote_avatar(account_id, resolved_app)

	if voice_comms != null:
		voice_comms.update_peer_position(account_id, pos)


func _apply_appearance_to_remote_avatar(account_id: String, appearance: Dictionary) -> void:
	if not _remote_avatars.has(account_id):
		return
	var entry: Dictionary = _remote_avatars[account_id]
	var clean_app := sanitize_appearance(appearance)
	entry["appearance"] = clean_app
	var avatar: SliceNPC = entry.node
	if avatar == null or not is_instance_valid(avatar):
		return
	_configure_npc_export_appearance(avatar, clean_app)
	_apply_appearance_to_visual(avatar.visual, clean_app)


func _interpolate_remote_avatars(delta: float) -> void:
	for aid: String in _remote_avatars:
		var entry: Dictionary = _remote_avatars[aid]
		var avatar: SliceNPC = entry.node
		if avatar == null or not is_instance_valid(avatar):
			continue
		var target_pos: Vector3 = entry.target_pos
		var target_yaw: float = float(entry.target_yaw)
		var prev_pos := avatar.global_position
		avatar.global_position = prev_pos.lerp(target_pos, clampf(delta * 12.0, 0.0, 1.0))
		var vel := (avatar.global_position - prev_pos) / maxf(delta, 0.001)
		avatar.velocity = Vector3(vel.x, 0.0, vel.z)
		if avatar.visual != null:
			avatar.visual.rotation.y = lerp_angle(avatar.visual.rotation.y, target_yaw, clampf(delta * 10.0, 0.0, 1.0))
		if voice_comms != null:
			voice_comms.update_peer_position(aid, avatar.global_position)


func _clear_remote_avatars() -> void:
	for aid: String in _remote_avatars:
		var entry: Dictionary = _remote_avatars[aid]
		var avatar: SliceNPC = entry.node
		if avatar != null and is_instance_valid(avatar):
			avatar.queue_free()
	_remote_avatars.clear()


# ------------------------------------------------------------------------------
# UI Construction & Refresh
# ------------------------------------------------------------------------------

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(root)

	# 1. Compact Top Gameplay HUD Bar
	_hud_bar = PanelContainer.new()
	_hud_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hud_bar.offset_left = 18.0
	_hud_bar.offset_top = 12.0
	_hud_bar.offset_right = -18.0
	_hud_bar.offset_bottom = 76.0
	_hud_bar.add_theme_stylebox_override(&"panel", _make_panel_style(Color(0.08, 0.12, 0.10, 0.86), Color(0.24, 0.58, 0.40, 0.80)))
	root.add_child(_hud_bar)

	var hud_vbox := VBoxContainer.new()
	hud_vbox.add_theme_constant_override(&"separation", 2)
	_hud_bar.add_child(hud_vbox)
	_hud_status_label = Label.new()
	_hud_status_label.text = "MULTIPLAYER ELECTION ROOM  •  UNIT 001"
	_hud_status_label.add_theme_font_size_override(&"font_size", 14)
	_hud_status_label.add_theme_color_override(&"font_color", Color(0.95, 0.88, 0.56, 1.0))
	hud_vbox.add_child(_hud_status_label)

	_hud_hint_label = Label.new()
	_hud_hint_label.text = "WASD: Walk  •  E: Vote / Rally / Drive Bus  •  H: Honk  •  M/Tab: Dashboard  •  T: Chat  •  Hold V: Voice"
	_hud_hint_label.add_theme_font_size_override(&"font_size", 12)
	_hud_hint_label.add_theme_color_override(&"font_color", Color(0.86, 0.92, 0.88, 1.0))
	hud_vbox.add_child(_hud_hint_label)

	# 1b. Compact CoD/PUBG/LoL-style Bottom-Left Comms & Live VoIP Panel (11-12px)
	_comms_panel = PanelContainer.new()
	_comms_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_comms_panel.offset_left = 16.0
	_comms_panel.offset_top = -196.0
	_comms_panel.offset_right = 432.0
	_comms_panel.offset_bottom = -16.0
	var comms_sb := StyleBoxFlat.new()
	comms_sb.bg_color = Color(0.05, 0.08, 0.07, 0.64)
	comms_sb.border_color = Color(0.24, 0.58, 0.40, 0.55)
	comms_sb.set_border_width_all(1)
	comms_sb.set_corner_radius_all(6)
	comms_sb.set_content_margin_all(8)
	_comms_panel.add_theme_stylebox_override(&"panel", comms_sb)
	root.add_child(_comms_panel)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override(&"separation", 4)
	_comms_panel.add_child(cv)

	var voice_row := HBoxContainer.new()
	voice_row.add_theme_constant_override(&"separation", 6)
	cv.add_child(voice_row)

	_voice_badge = Label.new()
	_voice_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_voice_badge.add_theme_font_size_override(&"font_size", 11)
	_voice_badge.add_theme_color_override(&"font_color", Color(0.78, 0.88, 0.82, 0.94))
	_voice_badge.text = "○ PTT [V]  •  Invite: —"
	voice_row.add_child(_voice_badge)

	var mode_btn := Button.new()
	mode_btn.text = "Mic"
	mode_btn.add_theme_font_size_override(&"font_size", 11)
	mode_btn.pressed.connect(func() -> void:
		voice_comms.cycle_voice_mode()
		_refresh_voice_ui()
	)
	voice_row.add_child(mode_btn)

	_channel_btn = Button.new()
	_channel_btn.text = "PROX (14m)"
	_channel_btn.add_theme_font_size_override(&"font_size", 11)
	_channel_btn.pressed.connect(func() -> void:
		voice_comms.toggle_voice_channel()
		_refresh_voice_ui()
	)
	voice_row.add_child(_channel_btn)

	var copy_btn := Button.new()
	copy_btn.text = "Invite"
	copy_btn.add_theme_font_size_override(&"font_size", 11)
	copy_btn.pressed.connect(copy_invite_code)
	voice_row.add_child(copy_btn)

	_speakers_label = Label.new()
	_speakers_label.add_theme_font_size_override(&"font_size", 11)
	_speakers_label.add_theme_color_override(&"font_color", Color(0.54, 0.96, 0.70, 1.0))
	_speakers_label.visible = false
	cv.add_child(_speakers_label)

	_comms_feed = RichTextLabel.new()
	_comms_feed.bbcode_enabled = true
	_comms_feed.scroll_following = true
	_comms_feed.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_comms_feed.add_theme_font_size_override(&"normal_font_size", 12)
	_comms_feed.add_theme_font_size_override(&"bold_font_size", 12)
	_comms_feed.text = "[color=#9de0b6]Live comms ready (12px compact feed). Press T to chat or hold V to speak.[/color]"
	cv.add_child(_comms_feed)

	_comms_input = LineEdit.new()
	_comms_input.placeholder_text = "Type message to room (Enter to send, Esc to cancel)..."
	_comms_input.add_theme_font_size_override(&"font_size", 12)
	_comms_input.visible = false
	_comms_input.text_submitted.connect(func(txt: String) -> void:
		send_chat_message(txt)
		_comms_input.text = ""
		_set_chat_input_open(false)
	)
	cv.add_child(_comms_input)

	# 2. Real Account Auth + Friend Invite Lobby Overlay
	_lobby_panel = ColorRect.new()
	_lobby_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lobby_panel.color = Color(0.05, 0.08, 0.07, 0.84)
	root.add_child(_lobby_panel)

	var lobby_center := CenterContainer.new()
	lobby_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lobby_panel.add_child(lobby_center)

	var lobby_card := PanelContainer.new()
	lobby_card.custom_minimum_size = Vector2(620, 0)
	lobby_card.add_theme_stylebox_override(&"panel", _make_panel_style(Color(0.10, 0.14, 0.12, 0.96), Color(0.28, 0.66, 0.46, 0.95)))
	lobby_center.add_child(lobby_card)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override(&"separation", 6)
	lobby_card.add_child(lv)

	var title := Label.new()
	title.text = "MULTIPLAYER ELECTION WORLD  •  ONLINE & INVITES"
	title.add_theme_font_size_override(&"font_size", 19)
	title.add_theme_color_override(&"font_color", Color(0.96, 0.86, 0.46, 1.0))
	lv.add_child(title)

	var desc := Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override(&"font_size", 12)
	desc.text = "Real signed-up human players only — zero mock accounts. Host or join friends across any network via Cloud Invite Code (no LAN IP needed), or switch to Direct LAN."
	lv.add_child(desc)

	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override(&"separation", 6)
	lv.add_child(mode_row)

	_auth_mode_btn = Button.new()
	_auth_mode_btn.text = "Auth: Sign Up (Switch)"
	_auth_mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_auth_mode_btn.pressed.connect(_toggle_auth_mode)
	mode_row.add_child(_auth_mode_btn)

	_transport_mode_btn = Button.new()
	_transport_mode_btn.text = "Network: Online Cloud (Switch to LAN)"
	_transport_mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_transport_mode_btn.pressed.connect(_toggle_transport_mode)
	mode_row.add_child(_transport_mode_btn)

	var auth_grid := GridContainer.new()
	auth_grid.columns = 2
	auth_grid.add_theme_constant_override(&"h_separation", 10)
	auth_grid.add_theme_constant_override(&"v_separation", 6)
	lv.add_child(auth_grid)

	var l_user := Label.new()
	l_user.text = "Username:"
	auth_grid.add_child(l_user)
	_user_input = LineEdit.new()
	_user_input.placeholder_text = "e.g. favour_n (3-20 chars)"
	_user_input.text = local_display_name if local_display_name.length() >= 3 else ""
	_user_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auth_grid.add_child(_user_input)

	_email_label = Label.new()
	_email_label.text = "Email:"
	auth_grid.add_child(_email_label)
	_email_input = LineEdit.new()
	_email_input.placeholder_text = "you@example.com"
	_email_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auth_grid.add_child(_email_input)

	var l_pass := Label.new()
	l_pass.text = "Password:"
	auth_grid.add_child(l_pass)
	_pass_input = LineEdit.new()
	_pass_input.secret = true
	_pass_input.placeholder_text = "Min 6 characters (salted SHA-256)"
	_pass_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auth_grid.add_child(_pass_input)

	var auth_action_btn := Button.new()
	auth_action_btn.text = "Sign Up / Sign In"
	auth_action_btn.pressed.connect(_on_local_auth_pressed)
	lv.add_child(auth_action_btn)

	# Compact Avatar Preset Row (syncs across rooms & saves to your account!)
	var av_row := HBoxContainer.new()
	av_row.add_theme_constant_override(&"separation", 6)
	lv.add_child(av_row)
	_avatar_summary_label = Label.new()
	_avatar_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_avatar_summary_label.add_theme_font_size_override(&"font_size", 12)
	_avatar_summary_label.add_theme_color_override(&"font_color", Color(0.95, 0.88, 0.56, 1.0))
	av_row.add_child(_avatar_summary_label)

	for pair: Array in [["Skin", "skin"], ["Outfit", "outfit"], ["Headwear", "headwear"], ["Eyewear", "eyewear"]]:
		var abtn := Button.new()
		abtn.text = String(pair[0])
		abtn.add_theme_font_size_override(&"font_size", 11)
		var field := String(pair[1])
		abtn.pressed.connect(func() -> void: _cycle_avatar_field(field))
		av_row.add_child(abtn)

	_auth_status_label = Label.new()
	_auth_status_label.add_theme_font_size_override(&"font_size", 12)
	_auth_status_label.add_theme_color_override(&"font_color", Color(0.84, 0.96, 0.86, 1.0))
	_auth_status_label.text = "Not signed in yet. Sign up above to host, or enter Host IP + Invite Code to join."
	lv.add_child(_auth_status_label)

	var net_grid := GridContainer.new()
	net_grid.columns = 2
	net_grid.add_theme_constant_override(&"h_separation", 10)
	net_grid.add_theme_constant_override(&"v_separation", 5)
	lv.add_child(net_grid)

	var l_state := Label.new()
	l_state.text = "State Playground Arena:"
	net_grid.add_child(l_state)
	_state_selector = OptionButton.new()
	_state_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_state_option_ids.clear()
	for st: Dictionary in StatesCatalog.get_live_states():
		var sid := String(st.id)
		_state_option_ids.append(sid)
		_state_selector.add_item("★ %s (%s)" % [String(st.name), String(st.zone)])
	_state_selector.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < _state_option_ids.size():
			select_state_arena(_state_option_ids[idx], true)
	)
	net_grid.add_child(_state_selector)

	_cloud_url_label = Label.new()
	_cloud_url_label.text = "Cloud Server URL:"
	net_grid.add_child(_cloud_url_label)
	_cloud_url_input = LineEdit.new()
	_cloud_url_input.text = CloudClientScript.DEFAULT_BASE_URL
	_cloud_url_input.placeholder_text = "https://your-server.onrender.com"
	_cloud_url_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	net_grid.add_child(_cloud_url_input)

	_lan_ip_label = Label.new()
	_lan_ip_label.text = "LAN Host IP & Port:"
	_lan_ip_label.visible = false
	net_grid.add_child(_lan_ip_label)
	_lan_ip_row = HBoxContainer.new()
	_lan_ip_row.visible = false
	_lan_ip_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lan_ip_row.add_theme_constant_override(&"separation", 6)
	net_grid.add_child(_lan_ip_row)
	_ip_input = LineEdit.new()
	_ip_input.text = "127.0.0.1"
	_ip_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lan_ip_row.add_child(_ip_input)
	_port_input = LineEdit.new()
	_port_input.text = str(DEFAULT_PORT)
	_port_input.custom_minimum_size = Vector2(88, 0)
	_lan_ip_row.add_child(_port_input)

	var l_inv := Label.new()
	l_inv.text = "Friend Invite Code:"
	net_grid.add_child(l_inv)
	_invite_input = LineEdit.new()
	_invite_input.placeholder_text = "e.g. WD04-7K2P-9M (no IP needed in Cloud mode)"
	_invite_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	net_grid.add_child(_invite_input)

	_invite_only_check = CheckBox.new()
	_invite_only_check.text = "Invite-Only Room (Uncheck to list in Public Room Discovery)"
	_invite_only_check.button_pressed = true
	lv.add_child(_invite_only_check)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override(&"separation", 8)
	lv.add_child(btn_row)

	var host_btn := Button.new()
	host_btn.text = "Host Room"
	host_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host_btn.pressed.connect(_on_host_pressed)
	btn_row.add_child(host_btn)

	var join_btn := Button.new()
	join_btn.text = "Join by Invite"
	join_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	join_btn.pressed.connect(_on_join_pressed)
	btn_row.add_child(join_btn)

	_browse_rooms_btn = Button.new()
	_browse_rooms_btn.text = "Browse Public Rooms"
	_browse_rooms_btn.pressed.connect(_on_browse_public_rooms_pressed)
	btn_row.add_child(_browse_rooms_btn)

	_public_rooms_box = VBoxContainer.new()
	_public_rooms_box.add_theme_constant_override(&"separation", 4)
	_public_rooms_box.visible = false
	lv.add_child(_public_rooms_box)

	var back_btn := Button.new()
	back_btn.text = "← Back to Title Screen"
	back_btn.pressed.connect(func() -> void: get_tree().change_scene_to_file(TITLE_SCENE_PATH))
	lv.add_child(back_btn)

	# Mount Live Bottom-Right Corner Mini-Map (shows districts + live remote friends!)
	minimap = CityMiniMapScript.new()
	minimap.name = "CityMiniMap"
	minimap.visible = false
	root.add_child(minimap)

	# Bottom-Center Interactive Proximity Prompt ([E] Vote / Rally / Drive Bus)
	_interact_prompt_panel = PanelContainer.new()
	_interact_prompt_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_interact_prompt_panel.offset_left = -240.0
	_interact_prompt_panel.offset_right = 240.0
	_interact_prompt_panel.offset_top = -62.0
	_interact_prompt_panel.offset_bottom = -20.0
	_interact_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_prompt_panel.add_theme_stylebox_override(&"panel", _make_panel_style(Color(0.08, 0.14, 0.11, 0.92), Color(0.95, 0.84, 0.34, 0.96)))
	_interact_prompt_panel.hide()
	root.add_child(_interact_prompt_panel)

	_interact_prompt_label = Label.new()
	_interact_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_prompt_label.add_theme_font_size_override(&"font_size", 13)
	_interact_prompt_label.add_theme_color_override(&"font_color", Color(0.98, 0.94, 0.66, 1.0))
	_interact_prompt_panel.add_child(_interact_prompt_label)

	# Top-Center Celebratory Civic Rally Banner
	_rally_banner_panel = PanelContainer.new()
	_rally_banner_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_rally_banner_panel.offset_left = -320.0
	_rally_banner_panel.offset_right = 320.0
	_rally_banner_panel.offset_top = 80.0
	_rally_banner_panel.offset_bottom = 128.0
	_rally_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rally_banner_panel.add_theme_stylebox_override(&"panel", _make_panel_style(Color(0.14, 0.18, 0.08, 0.94), Color(0.98, 0.84, 0.30, 1.0)))
	_rally_banner_panel.hide()
	root.add_child(_rally_banner_panel)

	_rally_banner_label = Label.new()
	_rally_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rally_banner_label.add_theme_font_size_override(&"font_size", 14)
	_rally_banner_label.add_theme_color_override(&"font_color", Color(1.0, 0.92, 0.52, 1.0))
	_rally_banner_panel.add_child(_rally_banner_label)

	# Compact In-World Activity Modal (Polling Booth Secret Ballot OR Civic Rally Podium)
	_activity_modal_panel = ColorRect.new()
	_activity_modal_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_activity_modal_panel.color = Color(0.03, 0.06, 0.05, 0.68)
	_activity_modal_panel.hide()
	root.add_child(_activity_modal_panel)

	var am_center := CenterContainer.new()
	am_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_activity_modal_panel.add_child(am_center)

	var am_card := PanelContainer.new()
	am_card.custom_minimum_size = Vector2(520, 0)
	am_card.add_theme_stylebox_override(&"panel", _make_panel_style(Color(0.08, 0.13, 0.11, 0.97), Color(0.32, 0.78, 0.54, 0.96)))
	am_center.add_child(am_card)

	var am_v := VBoxContainer.new()
	am_v.add_theme_constant_override(&"separation", 10)
	am_card.add_child(am_v)

	_activity_modal_title = Label.new()
	_activity_modal_title.add_theme_font_size_override(&"font_size", 18)
	_activity_modal_title.add_theme_color_override(&"font_color", Color(0.98, 0.88, 0.48, 1.0))
	am_v.add_child(_activity_modal_title)

	_activity_modal_body = Label.new()
	_activity_modal_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_activity_modal_body.add_theme_font_size_override(&"font_size", 13)
	am_v.add_child(_activity_modal_body)

	_activity_modal_buttons = VBoxContainer.new()
	_activity_modal_buttons.add_theme_constant_override(&"separation", 6)
	am_v.add_child(_activity_modal_buttons)

	_lobby_status = Label.new()
	_lobby_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lobby_status.add_theme_font_size_override(&"font_size", 12)
	_lobby_status.add_theme_color_override(&"font_color", Color(0.95, 0.88, 0.56, 1.0))
	_lobby_status.text = "Ready."
	lv.add_child(_lobby_status)

	# 3. Election Room Dashboard Overlay (M / Tab)
	_dashboard_panel = ColorRect.new()
	_dashboard_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dashboard_panel.color = Color(0.04, 0.06, 0.05, 0.78)
	root.add_child(_dashboard_panel)

	var dash_margin := MarginContainer.new()
	dash_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dash_margin.add_theme_constant_override(&"margin_left", 36)
	dash_margin.add_theme_constant_override(&"margin_right", 36)
	dash_margin.add_theme_constant_override(&"margin_top", 26)
	dash_margin.add_theme_constant_override(&"margin_bottom", 26)
	_dashboard_panel.add_child(dash_margin)

	var dash_card := PanelContainer.new()
	dash_card.add_theme_stylebox_override(&"panel", _make_panel_style(Color(0.09, 0.13, 0.11, 0.96), Color(0.28, 0.66, 0.46, 0.95)))
	dash_margin.add_child(dash_card)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override(&"separation", 8)
	dash_card.add_child(dv)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override(&"separation", 8)
	dv.add_child(header_row)
	_dash_summary_label = Label.new()
	_dash_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dash_summary_label.add_theme_font_size_override(&"font_size", 18)
	_dash_summary_label.add_theme_color_override(&"font_color", Color(0.96, 0.86, 0.46, 1.0))
	_dash_summary_label.text = "ELECTION ROOM DASHBOARD"
	header_row.add_child(_dash_summary_label)

	var close_dash_btn := Button.new()
	close_dash_btn.text = "Close (M)"
	close_dash_btn.pressed.connect(close_dashboard)
	header_row.add_child(close_dash_btn)

	var leave_btn := Button.new()
	leave_btn.text = "Leave Room"
	leave_btn.pressed.connect(leave_room)
	header_row.add_child(leave_btn)

	# Friend Invites strip inside Dashboard
	var inv_row := HBoxContainer.new()
	inv_row.add_theme_constant_override(&"separation", 8)
	dv.add_child(inv_row)
	_invite_code_label = Label.new()
	_invite_code_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_invite_code_label.add_theme_font_size_override(&"font_size", 13)
	_invite_code_label.add_theme_color_override(&"font_color", Color(0.76, 0.96, 0.82, 1.0))
	_invite_code_label.text = "Friend Invite Code: —"
	inv_row.add_child(_invite_code_label)

	var new_inv_btn := Button.new()
	new_inv_btn.text = "New Invite Code"
	new_inv_btn.pressed.connect(func() -> void: generate_friend_invite(4, ""))
	inv_row.add_child(new_inv_btn)

	var copy_inv_btn := Button.new()
	copy_inv_btn.text = "Copy Invite"
	copy_inv_btn.pressed.connect(copy_invite_code)
	inv_row.add_child(copy_inv_btn)

	_dash_feedback_label = Label.new()
	_dash_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dash_feedback_label.add_theme_font_size_override(&"font_size", 13)
	_dash_feedback_label.add_theme_color_override(&"font_color", Color(0.76, 0.96, 0.82, 1.0))
	dv.add_child(_dash_feedback_label)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override(&"separation", 18)
	dv.add_child(cols)

	# Left Column: Slots, Real Players + Voice Mute, Political Group
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override(&"separation", 7)
	cols.add_child(left_col)

	_slots_label = Label.new()
	_slots_label.add_theme_font_size_override(&"font_size", 15)
	_slots_label.text = "Presidential Candidate Slots: 0 / 10"
	left_col.add_child(_slots_label)

	_claim_slot_btn = Button.new()
	_claim_slot_btn.text = "Claim Atomic Presidential Slot (First 10 Only)"
	_claim_slot_btn.pressed.connect(func() -> void: send_room_command({"cmd": "reserve_slot"}))
	left_col.add_child(_claim_slot_btn)

	var cit_hdr := Label.new()
	cit_hdr.text = "Signed-In Players & Voice Controls"
	cit_hdr.add_theme_color_override(&"font_color", Color(0.95, 0.86, 0.56, 1.0))
	left_col.add_child(cit_hdr)

	_citizens_list = RichTextLabel.new()
	_citizens_list.bbcode_enabled = true
	_citizens_list.custom_minimum_size = Vector2(0, 88)
	_citizens_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(_citizens_list)

	_voice_peers_container = VBoxContainer.new()
	_voice_peers_container.add_theme_constant_override(&"separation", 4)
	left_col.add_child(_voice_peers_container)

	_group_status_label = Label.new()
	_group_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_group_status_label.text = "Political Group (People's Tomorrow): Not founded yet."
	left_col.add_child(_group_status_label)

	var grp_btns := HBoxContainer.new()
	grp_btns.add_theme_constant_override(&"separation", 8)
	left_col.add_child(grp_btns)

	_create_group_btn = Button.new()
	_create_group_btn.text = "Found Group"
	_create_group_btn.pressed.connect(func() -> void: send_room_command({"cmd": "create_group", "group_id": DEFAULT_GROUP_ID}))
	grp_btns.add_child(_create_group_btn)

	_apply_role_btn = Button.new()
	_apply_role_btn.text = "Apply: Campaign Mgr"
	_apply_role_btn.pressed.connect(func() -> void: send_room_command({"cmd": "apply_role", "group_id": DEFAULT_GROUP_ID, "role": "campaign_manager"}))
	grp_btns.add_child(_apply_role_btn)

	_complete_task_btn = Button.new()
	_complete_task_btn.text = "Shared Task (+₦500)"
	_complete_task_btn.pressed.connect(func() -> void:
		var key := "task_%s_%d" % [local_account_id, _task_seq]
		_task_seq += 1
		send_room_command({"cmd": "complete_task", "group_id": DEFAULT_GROUP_ID, "task_id": "town_hall_%d" % _task_seq, "idempotency_key": key})
	)
	grp_btns.add_child(_complete_task_btn)

	_apps_container = VBoxContainer.new()
	_apps_container.add_theme_constant_override(&"separation", 5)
	left_col.add_child(_apps_container)

	# Right Column: Secret Ballot, Secrecy Check, Tally & Audit Log
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override(&"separation", 7)
	cols.add_child(right_col)

	var bal_hdr := Label.new()
	bal_hdr.text = "Secret Ballot Box (Fictional Parties)"
	bal_hdr.add_theme_font_size_override(&"font_size", 15)
	bal_hdr.add_theme_color_override(&"font_color", Color(0.95, 0.86, 0.56, 1.0))
	right_col.add_child(bal_hdr)

	_ballot_status_label = Label.new()
	_ballot_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ballot_status_label.text = "Your ballot is strictly secret — receipts never reveal your candidate choice."
	right_col.add_child(_ballot_status_label)

	var vote_row := HBoxContainer.new()
	vote_row.add_theme_constant_override(&"separation", 8)
	right_col.add_child(vote_row)

	for pair: Array in [["Vote PT", "cand_pt"], ["Vote CGM", "cand_cgm"], ["Vote FTP", "cand_ftp"]]:
		var b := Button.new()
		b.text = String(pair[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cid := String(pair[1])
		b.pressed.connect(func() -> void:
			send_room_command({"cmd": "submit_ballot", "candidate_id": cid, "idempotency_key": _ballot_idem_key})
		)
		vote_row.add_child(b)

	var secrecy_btn := Button.new()
	secrecy_btn.text = "Verify Ballot Secrecy (Attempt to Inspect Another Voter)"
	secrecy_btn.pressed.connect(func() -> void:
		send_room_command({"cmd": "inspect_ballot", "target_account_id": local_account_id})
	)
	right_col.add_child(secrecy_btn)

	_tally_label = Label.new()
	_tally_label.add_theme_font_size_override(&"font_size", 14)
	_tally_label.add_theme_color_override(&"font_color", Color(0.84, 0.96, 0.86, 1.0))
	_tally_label.text = "Deterministic Tally: PT 0  •  CGM 0  •  FTP 0"
	right_col.add_child(_tally_label)

	var national_btn := Button.new()
	national_btn.text = "National 37-State Results Collation Board (N) →"
	national_btn.pressed.connect(open_national_collation)
	right_col.add_child(national_btn)

	var audit_hdr := Label.new()
	audit_hdr.text = "Server Authority Audit Log"
	audit_hdr.add_theme_color_override(&"font_color", Color(0.95, 0.86, 0.56, 1.0))
	right_col.add_child(audit_hdr)

	_audit_list = RichTextLabel.new()
	_audit_list.bbcode_enabled = true
	_audit_list.custom_minimum_size = Vector2(0, 120)
	_audit_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(_audit_list)

	_dashboard_panel.hide()

	collation_board = CollationBoardScene.instantiate() as CollationBoardScript
	collation_board.name = "NationalCollationBoard"
	collation_board.visible = false
	root.add_child(collation_board)
	collation_board.back_requested.connect(close_national_collation)
	collation_board.refresh_requested.connect(refresh_national_collation)
	collation_board.state_multiplayer_requested.connect(func(sid: String) -> void:
		close_national_collation()
		if net_mode == NetMode.DISCONNECTED:
			select_state_arena(sid, true)
		else:
			leave_room()
			select_state_arena(sid, true)
	)


func _toggle_auth_mode() -> void:
	_auth_mode_signup = not _auth_mode_signup
	_email_label.visible = _auth_mode_signup
	_email_input.visible = _auth_mode_signup
	_auth_mode_btn.text = "Auth: Sign Up (Switch)" if _auth_mode_signup else "Auth: Sign In (Switch)"


func _toggle_transport_mode() -> void:
	online_mode_enabled = not online_mode_enabled
	_cloud_url_label.visible = online_mode_enabled
	_cloud_url_input.visible = online_mode_enabled
	_browse_rooms_btn.visible = online_mode_enabled
	_lan_ip_label.visible = not online_mode_enabled
	_lan_ip_row.visible = not online_mode_enabled
	if not online_mode_enabled:
		_public_rooms_box.visible = false
	_transport_mode_btn.text = (
		"Network: Online Cloud (Switch to LAN)"
		if online_mode_enabled
		else "Network: Direct LAN (Switch to Online)"
	)


func _on_local_auth_pressed() -> void:
	if online_mode_enabled:
		if _auth_mode_signup:
			await cloud_sign_up(_cloud_url_input.text, _user_input.text, _email_input.text, _pass_input.text)
		else:
			await cloud_sign_in(_cloud_url_input.text, _user_input.text, _pass_input.text)
		return
	if _auth_mode_signup:
		sign_up_local(_user_input.text, _email_input.text, _pass_input.text)
	else:
		sign_in_local(_user_input.text, _pass_input.text)


func _on_host_pressed() -> void:
	if online_mode_enabled:
		if not local_authenticated or cloud_client.session_token.is_empty():
			var c_auth: Dictionary = {}
			if _auth_mode_signup:
				c_auth = await cloud_sign_up(_cloud_url_input.text, _user_input.text, _email_input.text, _pass_input.text)
			else:
				c_auth = await cloud_sign_in(_cloud_url_input.text, _user_input.text, _pass_input.text)
			if not bool(c_auth.get("ok")):
				_set_lobby_status(String(c_auth.get("message", "Cloud auth failed.")))
				return
		var st_name := state_arena.active_state_name if state_arena != null else "Lagos"
		await cloud_host_room("%s's %s Room" % [local_display_name, st_name], _invite_only_check.button_pressed, selected_state_id)
		return
	if not local_authenticated:
		var auth_res := sign_up_local(_user_input.text, _email_input.text, _pass_input.text) if _auth_mode_signup else sign_in_local(_user_input.text, _pass_input.text)
		if not bool(auth_res.get("ok")):
			_set_lobby_status(String(auth_res.get("message", "Sign up or sign in first.")))
			return
	var host_res := host_authenticated_room(int(_port_input.text), _invite_only_check.button_pressed)
	if not bool(host_res.get("ok")):
		_set_lobby_status(String(host_res.get("message", "Could not host room.")))


func _on_join_pressed() -> void:
	if online_mode_enabled:
		if not local_authenticated or cloud_client.session_token.is_empty():
			var c_auth: Dictionary = {}
			if _auth_mode_signup:
				c_auth = await cloud_sign_up(_cloud_url_input.text, _user_input.text, _email_input.text, _pass_input.text)
			else:
				c_auth = await cloud_sign_in(_cloud_url_input.text, _user_input.text, _pass_input.text)
			if not bool(c_auth.get("ok")):
				_set_lobby_status(String(c_auth.get("message", "Cloud auth failed.")))
				return
		await cloud_join_by_invite(_invite_input.text)
		return
	var action := "auth_signup" if _auth_mode_signup else "auth_login"
	join_authenticated_room(
		_ip_input.text,
		int(_port_input.text),
		_invite_input.text,
		action,
		_user_input.text,
		_email_input.text,
		_pass_input.text
	)


func _on_browse_public_rooms_pressed() -> void:
	cloud_client.base_url = _cloud_url_input.text.strip_edges()
	_set_lobby_status("Fetching public online rooms...")
	var rooms := await cloud_list_public_rooms()
	for child: Node in _public_rooms_box.get_children():
		child.queue_free()
	_public_rooms_box.visible = true
	if rooms.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.add_theme_font_size_override(&"font_size", 12)
		empty_lbl.text = "No public rooms online right now — host one or enter a Friend Invite Code!"
		_public_rooms_box.add_child(empty_lbl)
		_set_lobby_status("Public discovery checked: 0 public rooms.")
		return
	for r: Dictionary in rooms:
		var rbtn := Button.new()
		rbtn.add_theme_font_size_override(&"font_size", 12)
		var r_state := String(r.get("state_id", "lagos")).to_upper().replace("_", " ")
		rbtn.text = "Join [%s]: %s (Host: @%s • %d online)" % [
			r_state,
			String(r.get("room_name", "Unit 001")),
			String(r.get("host_username", "Host")),
			int(r.get("online_players", 0)),
		]
		var rid := String(r.get("room_id", ""))
		var rcode := String(r.get("invite_code", ""))
		rbtn.pressed.connect(func() -> void:
			_invite_input.text = rcode
			await cloud_join_by_invite(rcode, rid)
		)
		_public_rooms_box.add_child(rbtn)
	_set_lobby_status("Found %d public room(s) online." % rooms.size())


func _refresh_ui() -> void:
	if _hud_status_label == null:
		return
	var mode_str := "ONLINE" if net_mode == NetMode.ONLINE_CLOUD else ("HOST" if net_mode == NetMode.HOST else ("CLIENT" if net_mode == NetMode.CLIENT else "OFFLINE"))
	var accounts: Array = room_snapshot.get("accounts", [])
	var slots: Array = room_snapshot.get("presidential_slots", [])
	var max_slots := int(room_snapshot.get("presidential_slots_max", 10))

	var my_cash := 3000
	var my_voted := false
	var my_slot := false
	for acc_var: Variant in accounts:
		if acc_var is Dictionary and String(acc_var.get("account_id", "")) == local_account_id:
			my_cash = int(acc_var.get("cash_naira", 3000))
			my_voted = bool(acc_var.get("has_voted", false))
			my_slot = bool(acc_var.get("has_presidential_slot", false))

	var st_badge := (state_arena.active_state_name if state_arena != null else selected_state_id).to_upper()
	_hud_status_label.text = "MP [%s] (%s)  •  @%s  •  Players: %d  •  Slots: %d/%d  •  ₦%d  •  Invite: %s" % [
		st_badge, mode_str, local_display_name, accounts.size(), slots.size(), max_slots, my_cash, room_invite_code
	]

	_dash_summary_label.text = "ELECTION ROOM DASHBOARD  •  %s (%s)  •  @%s" % [st_badge, mode_str, local_display_name]
	_invite_code_label.text = "Friend Invite Code: %s  (%s)" % [
		room_invite_code,
		"Invite-Only" if bool(room_snapshot.get("invite_only", false)) else "Open LAN",
	]
	_dash_feedback_label.text = last_action_feedback
	_slots_label.text = "Presidential Candidate Slots: %d / %d%s" % [
		slots.size(), max_slots, "  (You hold a slot!)" if my_slot else ""
	]
	_claim_slot_btn.disabled = my_slot or slots.size() >= max_slots

	var cit_lines: PackedStringArray = []
	for child: Node in _voice_peers_container.get_children():
		child.queue_free()

	for acc_var: Variant in accounts:
		if acc_var is Dictionary:
			var aid := String(acc_var.get("account_id", ""))
			var name_str := String(acc_var.get("display_name", "Citizen"))
			var roles_dict: Dictionary = acc_var.get("roles", {})
			var role_str := String(roles_dict.get(DEFAULT_GROUP_ID, "Independent"))
			var slot_tag := " [CANDIDATE]" if bool(acc_var.get("has_presidential_slot", false)) else ""
			var vote_tag := " [VOTED]" if bool(acc_var.get("has_voted", false)) else ""
			var me_tag := " (You)" if aid == local_account_id else ""
			cit_lines.append("• [b]%s[/b]%s — %s  •  ₦%d%s%s" % [
				name_str, me_tag, role_str.capitalize(), int(acc_var.get("cash_naira", 3000)), slot_tag, vote_tag
			])
			if aid != local_account_id:
				var vrow := HBoxContainer.new()
				var vlbl := Label.new()
				vlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				vlbl.add_theme_font_size_override(&"font_size", 12)
				vlbl.text = "Voice: %s" % name_str
				vrow.add_child(vlbl)
				var mbtn := Button.new()
				mbtn.add_theme_font_size_override(&"font_size", 12)
				mbtn.text = "Unmute Voice" if voice_comms.is_peer_muted(aid) else "Mute Voice"
				mbtn.pressed.connect(func() -> void:
					voice_comms.toggle_peer_mute(aid)
					_refresh_ui()
				)
				vrow.add_child(mbtn)
				_voice_peers_container.add_child(vrow)

	_citizens_list.text = "\n".join(cit_lines) if not cit_lines.is_empty() else "Waiting for signed-in players..."

	var grp: Dictionary = room_snapshot.get("group", {})
	var grp_exists := bool(grp.get("exists", false))
	var is_leader := grp_exists and String(grp.get("leader_id", "")) == local_account_id
	var members: Dictionary = grp.get("members", {})
	var is_member := grp_exists and members.has(local_account_id)

	if grp_exists:
		_group_status_label.text = "People's Tomorrow — Leader: %s  •  Members: %d" % [String(grp.get("leader_name", "Leader")), members.size()]
	else:
		_group_status_label.text = "People's Tomorrow — Not founded yet. Anyone can found it or stay independent."

	_create_group_btn.disabled = grp_exists
	_apply_role_btn.disabled = (not grp_exists) or is_member
	_complete_task_btn.disabled = not is_member

	for child: Node in _apps_container.get_children():
		child.queue_free()

	var pending_apps: Array = room_snapshot.get("pending_applications", [])
	for app_var: Variant in pending_apps:
		if app_var is Dictionary:
			var row := HBoxContainer.new()
			row.add_theme_constant_override(&"separation", 6)
			var lbl := Label.new()
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.text = "Pending: %s → %s" % [String(app_var.get("display_name", "")), String(app_var.get("role", ""))]
			row.add_child(lbl)
			var app_id := String(app_var.get("id", ""))
			var btn_ok := Button.new()
			btn_ok.text = "Approve"
			btn_ok.pressed.connect(func() -> void: send_room_command({"cmd": "review_role", "application_id": app_id, "approve": true}))
			row.add_child(btn_ok)
			var btn_no := Button.new()
			btn_no.text = "Decline"
			btn_no.pressed.connect(func() -> void: send_room_command({"cmd": "review_role", "application_id": app_id, "approve": false}))
			row.add_child(btn_no)
			_apps_container.add_child(row)

	if is_leader:
		for member_aid_var: Variant in members.keys():
			var member_aid := String(member_aid_var)
			if member_aid == local_account_id:
				continue
			var r_row := HBoxContainer.new()
			var r_lbl := Label.new()
			r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			r_lbl.text = "Member: %s (%s)" % [member_aid, String(members[member_aid])]
			r_row.add_child(r_lbl)
			var r_btn := Button.new()
			r_btn.text = "Revoke Role"
			r_btn.pressed.connect(func() -> void: send_room_command({"cmd": "revoke_role", "target_account_id": member_aid, "group_id": DEFAULT_GROUP_ID}))
			r_row.add_child(r_btn)
			_apps_container.add_child(r_row)

	_ballot_status_label.text = "Ballot Status: VOTED (generic receipt issued — choice stays secret)." if my_voted else "Ballot Status: Eligible. Cast one secret ballot below."

	var tally: Dictionary = room_snapshot.get("tally", {})
	_tally_label.text = "Deterministic Tally:  PT: %d   •   CGM: %d   •   FTP: %d" % [
		int(tally.get("cand_pt", 0)),
		int(tally.get("cand_cgm", 0)),
		int(tally.get("cand_ftp", 0)),
	]

	var audit_lines: PackedStringArray = []
	var audit_arr: Array = room_snapshot.get("audit_log", [])
	for ev_var: Variant in audit_arr:
		if ev_var is Dictionary:
			audit_lines.append("• [b]%s[/b]: %s (%s)" % [
				String(ev_var.get("action", "")),
				String(ev_var.get("detail", "")),
				String(ev_var.get("actor", "")),
			])
	_audit_list.text = "\n".join(audit_lines) if not audit_lines.is_empty() else "No authority events yet."


func _refresh_voice_ui() -> void:
	if _voice_badge == null or voice_comms == null:
		return
	var mode_lbl := voice_comms.get_voice_mode_label()
	var ch_lbl := voice_comms.get_voice_channel_label()
	if _channel_btn != null:
		_channel_btn.text = ch_lbl
	if voice_comms.is_transmitting():
		_voice_badge.text = "● [V] TRANSMITTING (%s)" % ch_lbl
		_voice_badge.add_theme_color_override(&"font_color", Color(0.45, 0.98, 0.62, 1.0))
	elif voice_comms.voice_mode == VoiceCommsScript.VoiceMode.MUTED:
		_voice_badge.text = "✕ MUTED • Invite: %s" % room_invite_code
		_voice_badge.add_theme_color_override(&"font_color", Color(0.95, 0.60, 0.56, 1.0))
	else:
		_voice_badge.text = "○ %s • %s" % [mode_lbl, room_invite_code]
		_voice_badge.add_theme_color_override(&"font_color", Color(0.78, 0.88, 0.82, 0.94))

	if _speakers_label != null:
		var badges := voice_comms.get_active_speaker_badges()
		if badges.is_empty():
			_speakers_label.visible = false
		else:
			_speakers_label.text = "🔊 Speaking: %s" % ", ".join(badges)
			_speakers_label.visible = true


func _set_lobby_visible(vis: bool) -> void:
	if _lobby_panel != null:
		_lobby_panel.visible = vis
	if _hud_bar != null:
		_hud_bar.visible = not vis
	if _comms_panel != null:
		_comms_panel.visible = not vis
	if minimap != null:
		minimap.visible = (not vis) and (not dashboard_open)
	set_voice_ptt_active(false)


func _set_chat_input_open(open: bool) -> void:
	chat_open = open
	if _comms_input != null:
		_comms_input.visible = open
		if open:
			_comms_input.grab_focus()
		else:
			_comms_input.release_focus()
	_sync_controls()


func _append_comms_line(line: String) -> void:
	chat_history.append(line)
	if chat_history.size() > 14:
		chat_history.remove_at(0)
	if _comms_feed != null:
		_comms_feed.text = "\n".join(chat_history)


func _set_lobby_status(msg: String) -> void:
	if _lobby_status != null:
		_lobby_status.text = msg


func _set_auth_status(msg: String) -> void:
	if _auth_status_label != null:
		_auth_status_label.text = msg


func _sync_controls() -> void:
	var in_room := (net_mode != NetMode.DISCONNECTED) and not dashboard_open and not collation_open and not chat_open and active_activity_modal.is_empty()
	var can_walk := in_room and local_vehicle_role.is_empty()
	var can_look := in_room
	_player.set_gameplay_input_enabled(can_walk, can_look)
	if not OS.has_feature("headless") and DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if in_room else Input.MOUSE_MODE_VISIBLE)


# ------------------------------------------------------------------------------
# v18 Interactive World Activities: Physical Voting, Civic Rally & Shared Driving
# ------------------------------------------------------------------------------

func _update_nearby_activity_prompt() -> void:
	nearby_activity = {}
	if _interact_prompt_panel == null or net_mode == NetMode.DISCONNECTED or dashboard_open or collation_open or not active_activity_modal.is_empty() or _lobby_panel.visible:
		if _interact_prompt_panel != null:
			_interact_prompt_panel.hide()
		return

	if not local_vehicle_role.is_empty():
		var v_label := "LAGOS DANFO" if selected_state_id == "lagos" else ("%s EXPRESS BUS" % state_arena.active_state_name.to_upper())
		if local_vehicle_role == "driver":
			_interact_prompt_label.text = "DRIVING %s  •  WASD: Drive  •  H: Honk Horn  •  E: Park & Exit" % v_label
		else:
			_interact_prompt_label.text = "RIDING %s (Driver: %s)  •  Hold V: Talk  •  E: Hop Off" % [v_label, String(vehicle_state.get("driver_name", "Friend"))]
		_interact_prompt_panel.show()
		return

	if state_arena == null or _player == null:
		_interact_prompt_panel.hide()
		return

	var ppos := _player.global_position
	# Check Shared Drivable Vehicle proximity first
	if state_arena.shared_vehicle != null and is_instance_valid(state_arena.shared_vehicle):
		var vdist := Vector2(ppos.x, ppos.z).distance_to(Vector2(state_arena.shared_vehicle.global_position.x, state_arena.shared_vehicle.global_position.z))
		if vdist <= 6.2:
			var drv := String(vehicle_state.get("driver_name", ""))
			nearby_activity = {"kind": "vehicle", "title": "Shared City Transit"}
			_interact_prompt_label.text = (
				"[E] Drive Shared %s Around %s" % [("Danfo" if selected_state_id == "lagos" else "Express Bus"), state_arena.active_state_name]
				if drv.is_empty()
				else "[E] Board %s's Bus as Passenger (Ride Together!)" % drv
			)
			_interact_prompt_panel.show()
			return

	# Check Polling Booths & Civic Rally Podium
	for zone: Dictionary in state_arena.activity_zones:
		var zpos: Vector3 = zone.get("pos", Vector3.ZERO)
		var rad := float(zone.get("radius", 5.5))
		if Vector2(ppos.x, ppos.z).distance_to(Vector2(zpos.x, zpos.z)) <= rad:
			nearby_activity = zone
			var kind := String(zone.get("kind", ""))
			if kind == "polling_booth":
				_interact_prompt_label.text = "[E] Cast Secret Ballot — %s" % String(zone.get("title", "Polling Unit"))
			else:
				_interact_prompt_label.text = "[E] Step Up to %s" % String(zone.get("title", "Civic Rally Podium"))
			_interact_prompt_panel.show()
			return

	_interact_prompt_panel.hide()


func interact_with_nearby_activity() -> void:
	if nearby_activity.is_empty():
		return
	var kind := String(nearby_activity.get("kind", ""))
	if kind == "vehicle":
		enter_shared_vehicle()
	elif kind == "polling_booth":
		open_polling_booth_modal(String(nearby_activity.get("title", "Polling Unit")))
	elif kind == "rally":
		open_civic_rally_modal()


func open_polling_booth_modal(venue_title: String) -> void:
	active_activity_modal = "polling_booth"
	active_polling_venue_title = venue_title
	_activity_modal_title.text = "IN-WORLD SECRET BALLOT BOOTH  •  %s" % venue_title.to_upper()
	_activity_modal_body.text = "Step behind the cardboard screen at %s. Your choice is tallied authoritatively and NEVER stored against your account name — only an anonymous receipt is issued." % venue_title
	for child: Node in _activity_modal_buttons.get_children():
		child.queue_free()

	for cand: Array in [
		["cand_pt", "Vote: People's Tomorrow (PT) — Strictly Secret"],
		["cand_cgm", "Vote: Citizens Green Movement (CGM) — Strictly Secret"],
		["cand_ftp", "Vote: Forward Together Party (FTP) — Strictly Secret"],
	]:
		var btn := Button.new()
		btn.text = String(cand[1])
		var cid := String(cand[0])
		btn.pressed.connect(func() -> void: cast_in_world_ballot(cid))
		_activity_modal_buttons.add_child(btn)

	var close_btn := Button.new()
	close_btn.text = "Leave Polling Booth (E / Esc)"
	close_btn.pressed.connect(close_activity_modal)
	_activity_modal_buttons.add_child(close_btn)

	_activity_modal_panel.show()
	_sync_controls()


func open_civic_rally_modal() -> void:
	active_activity_modal = "rally"
	var st_name := state_arena.active_state_name if state_arena != null else "Nigeria"
	_activity_modal_title.text = "%s CIVIC SQUARE RALLY PODIUM" % st_name.to_upper()
	_activity_modal_body.text = "Take the microphone at the heart of %s! Rally citizens across the city, claim an atomic Presidential Candidate Slot, or complete a shared Political Group campaign task (+₦500)." % st_name
	for child: Node in _activity_modal_buttons.get_children():
		child.queue_free()

	var rally_btn := Button.new()
	rally_btn.text = "📢 Deliver Live Civic Rally Speech (Broadcast to Entire City!)"
	rally_btn.pressed.connect(func() -> void:
		trigger_civic_rally("Stand together in %s for a peaceful, transparent election!" % st_name)
		close_activity_modal()
	)
	_activity_modal_buttons.add_child(rally_btn)

	var slot_btn := Button.new()
	slot_btn.text = "🏛️ Claim Atomic Presidential Candidate Slot (First 10 Only)"
	slot_btn.pressed.connect(func() -> void:
		send_room_command({"cmd": "reserve_slot"})
		close_activity_modal()
	)
	_activity_modal_buttons.add_child(slot_btn)

	var task_btn := Button.new()
	task_btn.text = "🤝 Complete Live Square Rally Task (+₦500 Group Reward)"
	task_btn.pressed.connect(func() -> void:
		send_room_command({
			"cmd": "complete_task",
			"group_id": DEFAULT_GROUP_ID,
			"task_id": "civic_square_rally_%s" % selected_state_id,
			"idempotency_key": "rally_%s_%s_%d" % [local_account_id, selected_state_id, _task_seq],
		})
		_task_seq += 1
		close_activity_modal()
	)
	_activity_modal_buttons.add_child(task_btn)

	var close_btn := Button.new()
	close_btn.text = "Step Down From Podium (E / Esc)"
	close_btn.pressed.connect(close_activity_modal)
	_activity_modal_buttons.add_child(close_btn)

	_activity_modal_panel.show()
	_sync_controls()


func close_activity_modal() -> void:
	active_activity_modal = ""
	if _activity_modal_panel != null:
		_activity_modal_panel.hide()
	_sync_controls()


func cast_in_world_ballot(candidate_id: String) -> void:
	send_room_command({"cmd": "submit_ballot", "candidate_id": candidate_id, "idempotency_key": _ballot_idem_key})
	if _audio != null:
		_audio.play_ui_chime()
	var vname := active_polling_venue_title if not active_polling_venue_title.is_empty() else "Polling Unit"
	_append_comms_line("[color=#66f2a6][Civic][/color] Cast a strictly secret ballot in-world at [b]%s[/b]!" % vname)
	close_activity_modal()


func trigger_civic_rally(speech: String) -> void:
	var clean_speech := speech.strip_edges()
	if clean_speech.is_empty():
		clean_speech = "Every verified vote counts — let's keep election day peaceful!"
	if net_mode == NetMode.HOST:
		_handle_world_rally_event(local_display_name, clean_speech)
		_broadcast_generic_packet(1, {"type": "world_rally", "sender": local_display_name, "speech": clean_speech, "state_id": selected_state_id})
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
		cloud_client.send_json({"cmd": "world_rally", "speech": clean_speech})
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes({"cmd": "world_rally", "sender": local_display_name, "speech": clean_speech}))


func _handle_world_rally_event(sender: String, speech: String) -> void:
	last_rally_banner_text = "📢 %s RALLIES %s: \"%s\"" % [sender.to_upper(), (state_arena.active_state_name if state_arena != null else "CITY").to_upper(), speech]
	_append_comms_line("[color=#ffe078][Rally][/color] [b]%s:[/b] \"%s\"" % [sender, speech])
	if _rally_banner_label != null and _rally_banner_panel != null:
		_rally_banner_label.text = last_rally_banner_text
		_rally_banner_panel.show()
		_rally_banner_timer = 4.5
	if state_arena != null:
		state_arena.trigger_rally_flare()
	if _audio != null:
		_audio.play_pa_mic_chime()
		_audio.play_crowd_applause()


func enter_shared_vehicle() -> void:
	if net_mode == NetMode.DISCONNECTED:
		return
	if net_mode == NetMode.HOST:
		_server_handle_vehicle_enter(local_account_id, local_display_name)
		_broadcast_vehicle_state()
		_sync_local_vehicle_role_from_state()
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
		cloud_client.send_json({"cmd": "vehicle_enter"})
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes({"cmd": "vehicle_enter", "account_id": local_account_id}))
	_sync_controls()


func exit_shared_vehicle() -> void:
	if local_vehicle_role.is_empty():
		return
	var vpos: Vector3 = vehicle_state.get("pos", Vector3(20.0, 0.0, 14.0))
	local_vehicle_role = ""
	vehicle_speed = 0.0
	if _player != null:
		_player.global_position = Vector3(clampf(vpos.x - 3.2, -72.0, 72.0), 1.0, clampf(vpos.z, -70.0, 72.0))
		_player.velocity = Vector3.ZERO
	if net_mode == NetMode.HOST:
		_server_handle_vehicle_exit(local_account_id)
		_broadcast_vehicle_state()
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
		cloud_client.send_json({"cmd": "vehicle_exit"})
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes({"cmd": "vehicle_exit", "account_id": local_account_id}))
	_sync_controls()


func honk_shared_vehicle() -> void:
	if net_mode == NetMode.HOST:
		_handle_vehicle_horn_event(local_display_name)
		_broadcast_generic_packet(1, {"type": "vehicle_horn", "sender": local_display_name})
	elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
		cloud_client.send_json({"cmd": "vehicle_horn"})
	elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		_peer.set_target_peer(1)
		_peer.put_packet(var_to_bytes({"cmd": "vehicle_horn", "sender": local_display_name}))


func _handle_vehicle_horn_event(sender: String) -> void:
	_append_comms_line("[color=#ffd25a][Transit][/color] 📯 [b]%s[/b] honked the bus horn!" % sender)
	if _audio != null:
		_audio.play_ui_chime()


func _server_handle_vehicle_enter(aid: String, disp: String) -> void:
	var cur_drv := String(vehicle_state.get("driver_id", ""))
	var pax: Array = vehicle_state.get("passengers", [])
	if cur_drv.is_empty() or cur_drv == aid:
		vehicle_state["driver_id"] = aid
		vehicle_state["driver_name"] = disp
		pax.erase(aid)
	else:
		if not pax.has(aid):
			pax.append(aid)
	vehicle_state["passengers"] = pax
	_refresh_shared_vehicle_label()


func _server_handle_vehicle_exit(aid: String) -> void:
	if String(vehicle_state.get("driver_id", "")) == aid:
		vehicle_state["driver_id"] = ""
		vehicle_state["driver_name"] = ""
	var pax: Array = vehicle_state.get("passengers", [])
	pax.erase(aid)
	vehicle_state["passengers"] = pax
	_refresh_shared_vehicle_label()


func _apply_remote_vehicle_state(raw_v: Variant) -> void:
	if not (raw_v is Dictionary):
		return
	var vdict: Dictionary = raw_v as Dictionary
	var p_raw: Variant = vdict.get("pos")
	if p_raw is Array and (p_raw as Array).size() >= 3:
		vehicle_state["pos"] = _array_to_vec3(p_raw)
	elif p_raw is Vector3:
		vehicle_state["pos"] = p_raw
	if vdict.has("yaw"):
		vehicle_state["yaw"] = float(vdict.get("yaw", 0.0))
	vehicle_state["driver_id"] = String(vdict.get("driver_id", ""))
	vehicle_state["driver_name"] = String(vdict.get("driver_name", ""))
	var pax_out: Array = []
	for p_item: Variant in vdict.get("passengers", []):
		pax_out.append(String(p_item))
	vehicle_state["passengers"] = pax_out
	_sync_local_vehicle_role_from_state()
	_refresh_shared_vehicle_label()


func _sync_local_vehicle_role_from_state() -> void:
	var prev_role := local_vehicle_role
	if String(vehicle_state.get("driver_id", "")) == local_account_id and not local_account_id.is_empty():
		local_vehicle_role = "driver"
	elif (vehicle_state.get("passengers", []) as Array).has(local_account_id) and not local_account_id.is_empty():
		local_vehicle_role = "passenger"
	else:
		local_vehicle_role = ""
	if prev_role != local_vehicle_role:
		_sync_controls()


func _refresh_shared_vehicle_label() -> void:
	if state_arena != null:
		state_arena.update_shared_vehicle_label(
			String(vehicle_state.get("driver_name", "")),
			(vehicle_state.get("passengers", []) as Array).size()
		)


func drive_shared_vehicle_step(throttle: float, steer: float, delta: float) -> void:
	if local_vehicle_role != "driver":
		return
	var target_spd := throttle * 16.0
	vehicle_speed = move_toward(vehicle_speed, target_spd, (22.0 if absf(throttle) > 0.05 else 16.0) * delta)
	var cur_yaw := float(vehicle_state.get("yaw", 0.0))
	if absf(vehicle_speed) > 0.4:
		var dir_sign := 1.0 if vehicle_speed >= 0.0 else -1.0
		cur_yaw += steer * 1.9 * dir_sign * delta
	var fwd := Vector3(sin(cur_yaw), 0.0, cos(cur_yaw))
	var cur_pos: Vector3 = vehicle_state.get("pos", Vector3(20.0, 0.0, 14.0))
	cur_pos += fwd * vehicle_speed * delta
	var min_z := maxf(-72.0, state_arena.active_north_bound_z + 2.0) if state_arena != null else -72.0
	cur_pos.x = clampf(cur_pos.x, -72.0, 72.0)
	cur_pos.z = clampf(cur_pos.z, min_z, 72.0)
	cur_pos.y = 0.0
	vehicle_state["pos"] = cur_pos
	vehicle_state["yaw"] = cur_yaw
	if state_arena != null and state_arena.shared_vehicle != null and is_instance_valid(state_arena.shared_vehicle):
		state_arena.shared_vehicle.global_position = cur_pos
		state_arena.shared_vehicle.rotation.y = cur_yaw
	if _player != null:
		_player.global_position = cur_pos + Vector3(0.0, 1.85, 0.0)
		_player.velocity = Vector3.ZERO


func _update_shared_vehicle(delta: float) -> void:
	if state_arena == null or state_arena.shared_vehicle == null or not is_instance_valid(state_arena.shared_vehicle):
		return
	if local_vehicle_role == "driver":
		var throttle := 0.0
		var steer := 0.0
		if not dashboard_open and not chat_open and active_activity_modal.is_empty():
			if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				throttle += 1.0
			if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
				throttle -= 0.7
			if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				steer += 1.0
			if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				steer -= 1.0
		drive_shared_vehicle_step(throttle, steer, delta)
		_vehicle_sync_accum += delta
		if _vehicle_sync_accum >= AVATAR_SYNC_INTERVAL:
			_vehicle_sync_accum = 0.0
			if net_mode == NetMode.HOST:
				_broadcast_vehicle_state(1)
			elif net_mode == NetMode.ONLINE_CLOUD and cloud_client != null and cloud_client.is_relay_connected:
				cloud_client.send_json({"cmd": "vehicle_update", "pos": _vec3_to_array(vehicle_state["pos"]), "yaw": float(vehicle_state["yaw"])})
			elif net_mode == NetMode.CLIENT and _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
				_peer.set_target_peer(1)
				_peer.put_packet(var_to_bytes({"cmd": "vehicle_update", "account_id": local_account_id, "pos": _vec3_to_array(vehicle_state["pos"]), "yaw": float(vehicle_state["yaw"])}))
	else:
		var target_pos: Vector3 = vehicle_state.get("pos", state_arena.vehicle_home_pos)
		var target_yaw := float(vehicle_state.get("yaw", state_arena.vehicle_home_yaw))
		var t := clampf(delta * 12.0, 0.0, 1.0)
		state_arena.shared_vehicle.global_position = state_arena.shared_vehicle.global_position.lerp(target_pos, t)
		state_arena.shared_vehicle.rotation.y = lerp_angle(state_arena.shared_vehicle.rotation.y, target_yaw, t)
		if local_vehicle_role == "passenger" and _player != null:
			_player.global_position = state_arena.shared_vehicle.global_position + Vector3(0.0, 1.85, 0.0)
			_player.velocity = Vector3.ZERO


func _broadcast_vehicle_state(exclude_peer: int = -1) -> void:
	if _peer == null or net_mode != NetMode.HOST:
		return
	var payload := {
		"type": "vehicle_state",
		"vehicle": {
			"pos": _vec3_to_array(vehicle_state.get("pos", Vector3(20.0, 0.0, 14.0))),
			"yaw": float(vehicle_state.get("yaw", 0.0)),
			"driver_id": String(vehicle_state.get("driver_id", "")),
			"driver_name": String(vehicle_state.get("driver_name", "")),
			"passengers": (vehicle_state.get("passengers", []) as Array).duplicate(),
		},
	}
	var packet := var_to_bytes(payload)
	for peer_id_var: Variant in _connected_peers.keys():
		var pid := int(peer_id_var)
		if pid != 1 and pid != exclude_peer:
			_peer.set_target_peer(pid)
			_peer.put_packet(packet)


func _broadcast_generic_packet(exclude_peer: int, data: Dictionary) -> void:
	if _peer == null or net_mode != NetMode.HOST:
		return
	var packet := var_to_bytes(data)
	for peer_id_var: Variant in _connected_peers.keys():
		var pid := int(peer_id_var)
		if pid != 1 and pid != exclude_peer:
			_peer.set_target_peer(pid)
			_peer.put_packet(packet)


func _capture_local_appearance_dict() -> Dictionary:
	if SliceSession.active_state == null:
		return {}
	var s := SliceSession.active_state
	return {
		"skin": String(s.skin_preset),
		"outfit": String(s.outfit_preset),
		"headwear": String(s.headwear_preset),
		"eyewear": String(s.eyewear_preset),
		"build": String(s.build_preset),
	}


func _apply_local_player_appearance() -> void:
	var p_visual := _player.get_node_or_null("CharacterVisual")
	_apply_appearance_to_visual(p_visual, sanitize_appearance(local_appearance))


func _cycle_avatar_field(field: String) -> void:
	var keys: Array = []
	match field:
		"skin":
			keys = GameStateScript.SKIN_PRESETS.keys()
		"outfit":
			keys = GameStateScript.OUTFIT_PRESETS.keys()
		"headwear":
			keys = GameStateScript.HEADWEAR_PRESETS.keys()
		"eyewear":
			keys = GameStateScript.EYEWEAR_PRESETS.keys()
		"build":
			keys = GameStateScript.BUILD_PRESETS.keys()
		_:
			return
	if keys.is_empty():
		return
	var current := StringName(String(local_appearance.get(field, String(keys[0]))))
	var idx := keys.find(current)
	var next_key := String(keys[(idx + 1) % keys.size()])
	var updated := local_appearance.duplicate(true)
	updated[field] = next_key
	set_local_appearance(updated)


func _refresh_avatar_lobby_label() -> void:
	if _avatar_summary_label == null:
		return
	var app := sanitize_appearance(local_appearance)
	var outfit_dict: Dictionary = GameStateScript.OUTFIT_PRESETS.get(StringName(String(app.outfit)), GameStateScript.OUTFIT_PRESETS[&"casual_teal"])
	var hw_label := String(GameStateScript.HEADWEAR_PRESETS.get(StringName(String(app.headwear)), "Natural Hair"))
	_avatar_summary_label.text = "Avatar: %s • %s" % [String(outfit_dict.get("label", "Outfit")), hw_label]


static func sanitize_appearance(raw: Variant) -> Dictionary:
	var src: Dictionary = raw if raw is Dictionary else {}
	var skin := StringName(String(src.get("skin", "rich_mahogany")))
	if not GameStateScript.SKIN_PRESETS.has(skin):
		skin = &"rich_mahogany"
	var outfit := StringName(String(src.get("outfit", "casual_teal")))
	if not GameStateScript.OUTFIT_PRESETS.has(outfit):
		outfit = &"casual_teal"
	var headwear := StringName(String(src.get("headwear", "none")))
	if not GameStateScript.HEADWEAR_PRESETS.has(headwear):
		headwear = &"none"
	var eyewear := StringName(String(src.get("eyewear", "none")))
	if not GameStateScript.EYEWEAR_PRESETS.has(eyewear):
		eyewear = &"none"
	var build := StringName(String(src.get("build", "average")))
	if not GameStateScript.BUILD_PRESETS.has(build):
		build = &"average"
	return {
		"skin": String(skin),
		"outfit": String(outfit),
		"headwear": String(headwear),
		"eyewear": String(eyewear),
		"build": String(build),
	}


static func _configure_npc_export_appearance(npc: SliceNPC, app: Dictionary) -> void:
	var clean := sanitize_appearance(app)
	var skin_dict: Dictionary = GameStateScript.SKIN_PRESETS[StringName(String(clean.skin))]
	var outfit: Dictionary = GameStateScript.OUTFIT_PRESETS[StringName(String(clean.outfit))]
	npc.skin_color = skin_dict.color
	npc.shirt_color = outfit.shirt
	npc.trousers_color = outfit.trousers
	npc.shoe_color = outfit.shoes
	npc.fabric_pattern = outfit.get("pattern", &"solid")
	npc.accent_color = outfit.get("accent", Color(0.88, 0.72, 0.26, 1.0))
	npc.headwear = StringName(String(clean.headwear))
	npc.eyewear = StringName(String(clean.eyewear))
	npc.build_preset = StringName(String(clean.build))


static func _apply_appearance_to_visual(visual: Node, app: Dictionary) -> void:
	if visual == null or not visual.has_method(&"apply_appearance"):
		return
	var clean := sanitize_appearance(app)
	var skin_dict: Dictionary = GameStateScript.SKIN_PRESETS[StringName(String(clean.skin))]
	var outfit: Dictionary = GameStateScript.OUTFIT_PRESETS[StringName(String(clean.outfit))]
	visual.call(
		&"apply_appearance",
		skin_dict.color,
		outfit.shirt,
		outfit.trousers,
		outfit.shoes,
		outfit.get("pattern", &"solid"),
		outfit.get("accent", Color(0.88, 0.72, 0.26, 1.0)),
		StringName(String(clean.headwear)),
		StringName(String(clean.eyewear)),
		&"none",
		StringName(String(clean.build))
	)


func _get_local_visual_yaw() -> float:
	var p_visual := _player.get_node_or_null("CharacterVisual") as Node3D
	return p_visual.rotation.y if p_visual != null else 0.0


static func _make_account_id(display_name: String, suffix: int) -> String:
	var clean := display_name.to_lower().strip_edges().replace(" ", "_")
	if clean.is_empty():
		clean = "citizen"
	return "acct_%s_%d" % [clean, suffix]


static func _vec3_to_array(v: Vector3) -> Array[float]:
	return [v.x, v.y, v.z]


static func _array_to_vec3(arr: Variant) -> Vector3:
	if arr is Array and (arr as Array).size() >= 3:
		var a := arr as Array
		return Vector3(float(a[0]), float(a[1]), float(a[2]))
	return Vector3(0.0, 1.0, 9.0)


static func _make_panel_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(12)
	return sb
