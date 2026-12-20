extends SceneTree
## Automated verification suite for v9 Multiplayer Expansion:
## 1) Deterministic 3D Spatial Proximity Voice attenuation (PROXIMITY 14m vs ROOM_WIDE)
## 2) Server-side appearance sanitization against ElectionGameState presets
## 3) Live 2-Client Authenticated Room:
##    - Custom avatars (skin, Ankara/Adire outfit, headwear, eyewear, build) synced on join
##    - Mid-session live appearance update synced across ENet onto remote 3D SliceNPC
##    - Proximity voice filtering: out-of-earshot (>14m) silently dropped, close (<4m) heard with distance badge
##    - Switching to ROOM_WIDE allows hearing across the entire courtyard (>20m)

const AuthServiceScript := preload("res://scripts/network/auth_service.gd")
const VoiceCommsScript := preload("res://scripts/network/voice_comms.gd")
const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")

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
	_test_proximity_gain_curve()
	await _test_live_2_client_avatar_sync_and_proximity_voice()

	print("v9 avatar sync & proximity voice checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_proximity_gain_curve() -> void:
	var g_close := VoiceCommsScript.compute_proximity_gain(Vector3.ZERO, Vector3(2.0, 0.0, 0.0))
	var g_mid := VoiceCommsScript.compute_proximity_gain(Vector3.ZERO, Vector3(8.0, 0.0, 0.0))
	var g_far := VoiceCommsScript.compute_proximity_gain(Vector3.ZERO, Vector3(16.0, 0.0, 0.0))
	_check(absf(g_close - 1.0) < 0.001, "Proximity voice has full 1.0 gain within 2.5m")
	_check(g_mid > 0.15 and g_mid < 0.65, "Proximity voice smoothly attenuates at 8m")
	_check(absf(g_far) < 0.001, "Proximity voice attenuates to 0.0 beyond 14m")


func _test_live_2_client_avatar_sync_and_proximity_voice() -> void:
	SliceSession.clear()
	var port: int = 49772
	var host_db := "user://test_v9_auth_db.json"
	if FileAccess.file_exists(host_db):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(host_db))

	var host_room := MPScene.instantiate()
	var guest_room := MPScene.instantiate()
	root.add_child(host_room)
	root.add_child(guest_room)
	await process_frame
	await process_frame

	host_room.auth_service = AuthServiceScript.new(host_db, false)

	# 1. Verify sanitization rejects bogus preset names cleanly
	var clean_bad: Dictionary = host_room.sanitize_appearance({"skin": "neon_purple", "headwear": "spacesuit"})
	_check(clean_bad.get("skin") == "rich_mahogany" and clean_bad.get("headwear") == "none", "Appearance sanitizer falls back cleanly on unknown presets")

	# 2. Customize Host & Guest avatars distinctly BEFORE connecting
	host_room.set_local_appearance({
		"skin": "deep_ebony",
		"outfit": "green_heritage",
		"headwear": "gele",
		"eyewear": "sunglasses",
		"build": "tall",
	})
	guest_room.set_local_appearance({
		"skin": "warm_bronze",
		"outfit": "ankara_maroon",
		"headwear": "fila",
		"eyewear": "glasses",
		"build": "broad",
	})

	# 3. Host signs up & launches Invite-Only Room; Guest joins with valid Invite Code
	host_room.sign_up_local("favour_v9", "favour_v9@ward04.org", "SecureV9!")
	var host_res: Dictionary = host_room.host_authenticated_room(port, true)
	var code := String(host_res.get("invite_code", ""))
	_check(bool(host_res.get("ok")) and code.begins_with("WD04-"), "Host creates Invite-Only room with saved custom avatar")

	guest_room.join_authenticated_room("127.0.0.1", port, code, "auth_signup", "chidi_v9", "chidi_v9@ward04.org", "GuestV9!")
	for _i in range(45):
		await process_frame

	_check(host_room._remote_avatars.size() == 1 and guest_room._remote_avatars.size() == 1, "Both players spawn remote 3D avatars")

	# 4. Verify synced custom avatar presets on BOTH sides!
	var guest_on_host: SliceNPC = host_room._remote_avatars.values()[0].node
	var host_on_guest: SliceNPC = guest_room._remote_avatars.values()[0].node
	_check(guest_on_host.headwear == &"fila" and guest_on_host.eyewear == &"glasses" and guest_on_host.build_preset == &"broad" and guest_on_host.fabric_pattern == &"ankara_diamond", "Host sees Guest's exact custom outfit pattern, headwear, eyewear, and build")
	_check(host_on_guest.headwear == &"gele" and host_on_guest.eyewear == &"sunglasses" and host_on_guest.build_preset == &"tall" and host_on_guest.fabric_pattern == &"ankara_diamond", "Guest sees Host's exact custom outfit pattern, headwear, eyewear, and build")

	# 5. Live mid-session appearance update across ENet!
	guest_room.set_local_appearance({
		"skin": "warm_bronze",
		"outfit": "green_heritage",
		"headwear": "cap",
		"eyewear": "sunglasses",
		"build": "average",
	})
	for _i in range(25):
		await process_frame
	_check(guest_on_host.headwear == &"cap" and guest_on_host.eyewear == &"sunglasses", "Mid-session custom avatar change syncs live over ENet")

	# 6. 3D Spatial Proximity Voice Filtering (far > 14m vs near < 4m vs ROOM_WIDE)
	var wave := PackedVector2Array()
	wave.resize(480)
	for i: int in range(480):
		var s := sin(TAU * 420.0 * float(i) / 16000.0) * 0.45
		wave[i] = Vector2(s, s)

	# Place Host at (0,1,0) and Guest 22m away at (22,1,0) in PROXIMITY mode
	host_room._player.global_position = Vector3(0.0, 1.0, 0.0)
	guest_room._player.global_position = Vector3(22.0, 1.0, 0.0)
	host_room.voice_comms.set_listener_position(Vector3(0.0, 1.0, 0.0))
	host_room.voice_comms.received_frames_count = 0
	guest_room.voice_comms.voice_channel = VoiceCommsScript.VoiceChannel.PROXIMITY
	guest_room.set_voice_ptt_active(true)
	guest_room.voice_comms.inject_test_pcm_frame(wave, 16000.0)
	for _i in range(25):
		await process_frame
	_check(host_room.voice_comms.received_frames_count == 0, "Proximity voice drops out-of-range speaker at 22m")

	# Move Guest close (4m away) -> audible with distance badge!
	guest_room._player.global_position = Vector3(4.0, 1.0, 0.0)
	guest_room.voice_comms.inject_test_pcm_frame(wave, 16000.0)
	for _i in range(25):
		await process_frame
	_check(host_room.voice_comms.received_frames_count >= 1, "Proximity voice hears nearby speaker at 4m")
	_check(host_room.voice_comms.last_received_gain > 0.65, "Nearby speaker at 4m receives strong proximity gain")
	var badges := ", ".join(host_room.voice_comms.get_active_speaker_badges())
	_check("chidi_v9 (4m)" in badges, "Active speaker HUD badge includes live proximity distance (4m)")

	# Move Guest back to 22m away and switch Guest to ROOM_WIDE -> audible at full gain!
	guest_room._player.global_position = Vector3(22.0, 1.0, 0.0)
	var before_room: int = host_room.voice_comms.received_frames_count
	guest_room.voice_comms.toggle_voice_channel() # -> ROOM_WIDE
	guest_room.voice_comms.inject_test_pcm_frame(wave, 16000.0)
	for _i in range(25):
		await process_frame
	_check(host_room.voice_comms.received_frames_count > before_room and absf(host_room.voice_comms.last_received_gain - 1.0) < 0.01, "ROOM-WIDE voice channel reaches across courtyard at 22m with full 1.0 gain")
	var room_badges := ", ".join(host_room.voice_comms.get_active_speaker_badges())
	_check("[ROOM]" in room_badges, "Active speaker badge shows [ROOM] tag for room-wide broadcasts")

	guest_room.leave_room()
	host_room.leave_room()
	guest_room.queue_free()
	host_room.queue_free()
	await process_frame
	if FileAccess.file_exists(host_db):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(host_db))
