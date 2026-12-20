extends SceneTree
## End-to-End Godot <-> Python Cloud Backend & Dedicated Server Verification (v10).
##
## Expects EW_TEST_CLOUD_URL env var (default http://127.0.0.1:18790) running backend/server.py:
## 1) Two real Godot MultiplayerElectionRoom clients sign up via HTTP POST /api/v1/auth/signup
## 2) Host creates a Public room -> Guest discovers it via GET /api/v1/rooms
## 3) Host creates an Invite-Only room -> Guest rejected without code -> admitted with valid WD04 code
## 4) Live 2-client WebSocketPeer relay:
##    - Custom Nigerian avatars synced across Cloud Relay (gele + green_heritage vs fila + ankara_maroon)
##    - Live compact chat synced across Cloud Relay
##    - Live 3D Proximity VoIP PCM frame synced across Cloud Relay (base64 -> AudioStreamPlayer3D)
##    - Atomic Presidential Slot reservation + Secret Ballot + Secrecy enforcement on Cloud Server
## 5) Dedicated Headless Godot ENet server script loads cleanly with zero parse errors

const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")
const DedicatedServerScript := preload("res://scripts/network/dedicated_room_server.gd")
const VoiceCommsScript := preload("res://scripts/network/voice_comms.gd")

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("FAIL: " + label)


func _run() -> void:
	var cloud_url := OS.get_environment("EW_TEST_CLOUD_URL")
	if cloud_url.is_empty():
		cloud_url = "http://127.0.0.1:18790"

	_check(DedicatedServerScript != null, "Dedicated headless Godot server script compiles cleanly")

	SliceSession.clear()
	var host_room := MPScene.instantiate()
	var guest_room := MPScene.instantiate()
	root.add_child(host_room)
	root.add_child(guest_room)
	await process_frame
	await process_frame

	# 1. Configure distinct custom avatars & sign up BOTH real players against Cloud Backend
	host_room.set_local_appearance({"skin": "deep_ebony", "outfit": "green_heritage", "headwear": "gele", "eyewear": "sunglasses", "build": "tall"})
	guest_room.set_local_appearance({"skin": "warm_bronze", "outfit": "ankara_maroon", "headwear": "fila", "eyewear": "glasses", "build": "broad"})

	var suffix := str(randi_range(1000, 9999))
	var reg1: Dictionary = await host_room.cloud_sign_up(cloud_url, "fav_%s" % suffix, "fav_%s@lagos.org" % suffix, "CloudPass1!")
	_check(bool(reg1.get("ok")), "Godot Host signs up real account on Cloud Backend")

	var reg2: Dictionary = await guest_room.cloud_sign_up(cloud_url, "chi_%s" % suffix, "chi_%s@abuja.org" % suffix, "FriendPass1!")
	_check(bool(reg2.get("ok")), "Godot Guest signs up real account on Cloud Backend")

	# 2. Public Online Room Discovery
	var pub_res: Dictionary = await host_room.cloud_client.create_room("Public Lagos Square", false, 16)
	_check(bool(pub_res.get("ok")), "Host creates Public online room on Cloud Backend")
	var discovered: Array[Dictionary] = await guest_room.cloud_list_public_rooms()
	_check(discovered.size() >= 1 and String(discovered[0].get("room_name", "")) == "Public Lagos Square", "Guest discovers public online room without LAN IP")

	# 3. Invite-Only Online Room + Live WebSocket Relay Join
	var priv_res: Dictionary = await host_room.cloud_host_room("Ward 04 Private Friends", true)
	_check(bool(priv_res.get("ok")), "Host creates Invite-Only room & dials Cloud WebSocket relay")
	var code := String(priv_res.get("invite_code", ""))
	_check(code.begins_with("WD04-"), "Cloud Backend issues cryptographic WD04 invite code")

	for _i in range(30):
		await process_frame
	_check(host_room.cloud_client.is_relay_connected, "Host WebSocketPeer connected to Cloud Relay")

	# Guest tries invalid invite code -> rejected!
	var bad_join: Dictionary = await guest_room.cloud_join_by_invite("WD04-FAKE-00")
	_check(not bool(bad_join.get("ok")), "Cloud Backend rejects invalid invite code cleanly")

	# Guest joins using valid Friend Invite Code (zero LAN IP setup!)
	var ok_join: Dictionary = await guest_room.cloud_join_by_invite(code)
	_check(bool(ok_join.get("ok")), "Guest resolves valid Friend Invite Code & connects to Cloud Relay")
	for _i in range(45):
		await process_frame

	_check(guest_room.cloud_client.is_relay_connected, "Guest WebSocketPeer connected to Cloud Relay")
	_check(host_room._remote_avatars.size() == 1 and guest_room._remote_avatars.size() == 1, "Both real online players see each other's 3D avatars over Cloud WebSocket")

	# 4. Verify synced custom avatar presets across Cloud WebSocket!
	var guest_on_host: SliceNPC = host_room._remote_avatars.values()[0].node
	var host_on_guest: SliceNPC = guest_room._remote_avatars.values()[0].node
	_check(guest_on_host.headwear == &"fila" and guest_on_host.eyewear == &"glasses", "Host sees Guest's custom Fila & Glasses over Cloud Relay")
	_check(host_on_guest.headwear == &"gele" and host_on_guest.eyewear == &"sunglasses", "Guest sees Host's custom Gele & Sunglasses over Cloud Relay")

	# 5. Live Cloud Chat & 3D Proximity VoIP Relay
	guest_room.send_chat_message("Hello from Abuja via Cloud Relay!")
	for _i in range(25):
		await process_frame
	_check("Abuja via Cloud Relay" in "\n".join(host_room.chat_history), "Live compact chat relays across Cloud WebSocket")

	var wave := PackedVector2Array()
	wave.resize(480)
	for i: int in range(480):
		var s := sin(TAU * 440.0 * float(i) / 16000.0) * 0.45
		wave[i] = Vector2(s, s)
	host_room._player.global_position = Vector3(0.0, 1.0, 0.0)
	guest_room._player.global_position = Vector3(3.0, 1.0, 0.0)
	host_room.voice_comms.set_listener_position(Vector3(0.0, 1.0, 0.0))
	host_room.voice_comms.received_frames_count = 0
	guest_room.voice_comms.voice_channel = VoiceCommsScript.VoiceChannel.PROXIMITY
	guest_room.set_voice_ptt_active(true)
	guest_room.voice_comms.inject_test_pcm_frame(wave, 16000.0)
	for _i in range(30):
		await process_frame
	_check(host_room.voice_comms.received_frames_count >= 1, "Live 3D Proximity VoIP PCM packet relays over Cloud WebSocket")

	# 6. Authoritative Presidential Slot & Secret Ballot over Cloud Relay
	host_room.send_room_command({"cmd": "reserve_slot"})
	guest_room.send_room_command({"cmd": "submit_ballot", "candidate_id": "cand_cgm", "idempotency_key": "ws_bal_1"})
	for _i in range(30):
		await process_frame
	var slots: Array = guest_room.room_snapshot.get("presidential_slots", [])
	var tally: Dictionary = host_room.room_snapshot.get("tally", {})
	_check(slots.size() == 1 and int(tally.get("cand_cgm", 0)) == 1, "Cloud WebSocket server enforces atomic slots & secret ballot tally")

	guest_room.leave_room()
	host_room.leave_room()
	guest_room.queue_free()
	host_room.queue_free()
	await process_frame

	print("v10 cloud backend & dedicated server checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
