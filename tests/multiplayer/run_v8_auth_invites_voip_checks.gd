extends SceneTree
## Automated verification suite for v8 Multiplayer Foundation:
## 1) Real Account AuthService (zero mock accounts, salted SHA-256, duplicate rejection,
##    wrong password denial, session validation, DB save/load persistence)
## 2) Friend InviteManager (cryptographic WD04-XXXX-XX codes, invite-only admission,
##    max uses, target handle lock, revocation)
## 3) VoiceComms PCM VoIP engine (16 kHz mono encode/decode fidelity, RMS gating,
##    PTT vs Open Mic vs Muted modes, per-peer mute filtering)
## 4) Live 2-Client Authenticated Invite-Only Room + Real ENet VoIP Frame Relay + Active Speaker UI
## 5) Post-Ch. 5 Epilogue -> Multiplayer World continuation button

const AuthServiceScript := preload("res://scripts/network/auth_service.gd")
const InviteManagerScript := preload("res://scripts/network/invite_manager.gd")
const VoiceCommsScript := preload("res://scripts/network/voice_comms.gd")
const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")
const Ch5Scene := preload("res://scenes/world/morning_after_aftermath.tscn")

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
	_test_auth_service()
	_test_invite_manager()
	await _test_voice_comms_codec_and_controls()
	await _test_live_2_client_auth_invite_and_voip()
	await _test_ch5_epilogue_to_multiplayer()

	print("v8 auth, invites & VoIP checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_auth_service() -> void:
	var test_db := "user://test_v8_auth_db.json"
	if FileAccess.file_exists(test_db):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_db))

	var auth := AuthServiceScript.new(test_db, false)
	_check(auth.accounts.is_empty(), "AuthService starts with zero pre-existing mock accounts")

	var bad_user := auth.sign_up("a", "a@b.com", "secret123")
	_check(not bool(bad_user.get("ok")) and bad_user.get("reason") == "invalid_username", "Rejects too-short username")
	var bad_pw := auth.sign_up("favour_n", "favour@example.com", "123")
	_check(not bool(bad_pw.get("ok")) and bad_pw.get("reason") == "weak_password", "Rejects weak password")

	var reg := auth.sign_up("favour_n", "favour@example.com", "Naija2026!", {"outfit": "green_heritage"})
	_check(bool(reg.get("ok")), "Real player signup succeeds")
	var aid := String(reg.get("account_id", ""))
	var token := String(reg.get("session_token", ""))
	_check(aid.begins_with("usr_") and token.begins_with("ses_"), "Issues real account ID and cryptographic session token")

	# Verify plaintext password is never stored in DB record
	var raw_acc: Dictionary = auth.accounts[aid]
	_check(not raw_acc.has("password") and String(raw_acc.get("password_hash", "")).length() == 64, "Password stored strictly as salted SHA-256 hash")
	_check(String(raw_acc.get("password_hash", "")) != "Naija2026!", "Hash does not contain plaintext password")

	# Duplicate username / email rejected
	var dup_u := auth.sign_up("FAVOUR_N", "other@example.com", "Another123")
	_check(not bool(dup_u.get("ok")) and dup_u.get("reason") == "username_taken", "Rejects duplicate username case-insensitively")
	var dup_e := auth.sign_up("other_user", "FAVOUR@example.com", "Another123")
	_check(not bool(dup_e.get("ok")) and dup_e.get("reason") == "email_taken", "Rejects duplicate email case-insensitively")

	# Sign in wrong password vs valid email/username
	var wrong := auth.sign_in("favour_n", "wrongpass")
	_check(not bool(wrong.get("ok")), "Rejects wrong password cleanly")
	var ok_email := auth.sign_in("favour@example.com", "Naija2026!")
	_check(bool(ok_email.get("ok")) and String(ok_email.get("account_id")) == aid, "Sign in by email succeeds")

	# Session validation & DB reload persistence
	var sess := auth.validate_session(String(ok_email.get("session_token", "")))
	_check(bool(sess.get("ok")) and String(sess.get("username")) == "favour_n", "Session token validates cleanly")

	var auth_reloaded := AuthServiceScript.new(test_db, true)
	var relogin := auth_reloaded.sign_in("favour_n", "Naija2026!")
	_check(bool(relogin.get("ok")) and (relogin.get("appearance", {}) as Dictionary).get("outfit") == "green_heritage", "Persisted auth DB survives reload with saved appearance")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_db))


func _test_invite_manager() -> void:
	var inv := InviteManagerScript.new()
	inv.invite_only = true
	inv.host_account_id = "usr_host"

	var created := inv.create_invite("usr_host", 2, "")
	_check(bool(created.get("ok")), "Host creates cryptographic friend invite code")
	var code := String((created.get("invite", {}) as Dictionary).get("code", ""))
	_check(code.begins_with("WD04-") and code.length() == 12, "Invite code matches WD04-XXXX-XX format")

	# Missing or fake code rejected
	_check(not bool(inv.validate_and_redeem("", "usr_a", "Ada").get("ok")), "Invite-only room rejects empty code")
	_check(not bool(inv.validate_and_redeem("WD04-FAKE-00", "usr_a", "Ada").get("ok")), "Invite-only room rejects unknown code")

	# Valid redemptions up to max_uses = 2
	_check(bool(inv.validate_and_redeem(code, "usr_a", "Ada").get("ok")), "First friend redeems invite cleanly")
	_check(bool(inv.validate_and_redeem(code, "usr_a", "Ada").get("ok")), "Same friend reconnecting is re-admitted cleanly")
	_check(bool(inv.validate_and_redeem(code, "usr_b", "Chidi").get("ok")), "Second friend redeems invite cleanly")
	var third := inv.validate_and_redeem(code, "usr_c", "Bisi")
	_check(not bool(third.get("ok")) and third.get("reason") == "invite_exhausted", "Third friend blocked once max_uses reached")

	# Revocation immediately blocks unused code
	var c2 := inv.create_invite("usr_host", 4, "")
	var code2 := String((c2.get("invite", {}) as Dictionary).get("code", ""))
	_check(bool(inv.revoke_invite("usr_host", code2).get("ok")), "Host revokes friend invite cleanly")
	var rev_try := inv.validate_and_redeem(code2, "usr_d", "Tunde")
	_check(not bool(rev_try.get("ok")) and rev_try.get("reason") == "invite_revoked", "Revoked invite is strictly rejected")


func _test_voice_comms_codec_and_controls() -> void:
	var vc := VoiceCommsScript.new()
	root.add_child(vc)
	await process_frame

	# Build a 480-sample 440Hz sine wave voice test frame
	var test_wave := PackedVector2Array()
	test_wave.resize(480)
	for i: int in range(480):
		var s := sin(TAU * 440.0 * float(i) / 16000.0) * 0.5
		test_wave[i] = Vector2(s, s)

	var encoded := VoiceCommsScript.encode_pcm_frame(test_wave, 16000.0)
	_check(encoded.size() == 960, "Encodes 480 mono 16-bit PCM samples into 960 bytes")
	var decoded := VoiceCommsScript.decode_pcm_frame(encoded)
	_check(decoded.size() == 480 and absf(decoded[10].x - test_wave[10].x) < 0.002, "PCM decode preserves voice waveform fidelity")

	# PTT gating: blocked when PTT off, transmits when PTT on
	var emitted: Array[PackedByteArray] = []
	vc.voice_frame_ready.connect(func(pcm: PackedByteArray, _rms: float) -> void: emitted.append(pcm))
	vc.set_ptt_active(false)
	_check(not vc.inject_test_pcm_frame(test_wave, 16000.0), "Voice PTT blocks mic transmission when V is not held")
	vc.set_ptt_active(true)
	_check(vc.inject_test_pcm_frame(test_wave, 16000.0) and emitted.size() == 1, "Voice PTT transmits encoded PCM frame when V is held")

	# Remote voice playback & per-peer mute filtering
	_check(vc.receive_remote_voice("usr_friend", "Chidi", encoded), "Receives remote friend PCM voice frame")
	_check("Chidi" in vc.get_active_speaker_names(), "Tracks Chidi in live active speakers list")
	_check(vc.toggle_peer_mute("usr_friend"), "Per-peer mute toggles on")
	_check(not vc.receive_remote_voice("usr_friend", "Chidi", encoded), "Muted friend's voice frames are dropped cleanly")
	_check(vc.get_active_speaker_names().is_empty(), "Muted friend immediately cleared from active speakers")

	vc.queue_free()
	await process_frame


func _test_live_2_client_auth_invite_and_voip() -> void:
	SliceSession.clear()
	var port: int = 49762
	var host_db := "user://test_v8_host_room_auth.json"
	if FileAccess.file_exists(host_db):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(host_db))

	var host_room := MPScene.instantiate()
	var guest_room := MPScene.instantiate()
	root.add_child(host_room)
	root.add_child(guest_room)
	await process_frame
	await process_frame

	host_room.auth_service = AuthServiceScript.new(host_db, false)

	# 1. Host signs up real account & creates Invite-Only room
	var host_reg: Dictionary = host_room.sign_up_local("favour_host", "favour@ward04.org", "SecurePass1!")
	_check(bool(host_reg.get("ok")), "Host signs up real account")
	var host_res: Dictionary = host_room.host_authenticated_room(port, true)
	_check(bool(host_res.get("ok")) and bool(host_res.get("invite_only")), "Host launches Invite-Only Election Room")
	var valid_code := String(host_res.get("invite_code", ""))
	_check(valid_code.begins_with("WD04-"), "Host receives valid WD04 friend invite code")

	# 2. Guest tries to sign up & join with WRONG invite code -> rejected!
	guest_room.join_authenticated_room("127.0.0.1", port, "WD04-NOPE-99", "auth_signup", "chidi_friend", "chidi@ward04.org", "FriendPass1!")
	for _i in range(45):
		await process_frame
	_check(guest_room.net_mode == guest_room.NetMode.DISCONNECTED and guest_room.last_action_feedback == "invite_invalid", "Guest rejected cleanly with invalid invite code")

	# 3. Guest signs in (account was created during step 2) with VALID Friend Invite Code -> admitted!
	guest_room.join_authenticated_room("127.0.0.1", port, valid_code, "auth_login", "chidi_friend", "", "FriendPass1!")
	for _i in range(45):
		await process_frame
	_check(guest_room.net_mode == guest_room.NetMode.CLIENT and guest_room.local_authenticated, "Guest authenticates over ENet & enters Invite-Only room with valid code")
	_check(host_room.room_snapshot.get("accounts", []).size() == 2, "Room contains exactly the 2 real signed-up human players")

	# 4. Guest transmits live VoIP PCM audio frame over ENet -> Host receives & shows active speaker!
	var wave := PackedVector2Array()
	wave.resize(480)
	for i: int in range(480):
		var s := sin(TAU * 330.0 * float(i) / 16000.0) * 0.45
		wave[i] = Vector2(s, s)
	guest_room.set_voice_ptt_active(true)
	_check(guest_room.voice_comms.inject_test_pcm_frame(wave, 16000.0), "Guest injects live PCM voice frame while holding PTT")
	for _i in range(25):
		await process_frame
	_check(host_room.voice_comms.received_frames_count >= 1, "Host receives live VoIP PCM audio packet over ENet")
	_check("chidi_friend" in host_room.voice_comms.get_active_speaker_names(), "Host displays Guest as live active speaker in compact HUD")

	guest_room.leave_room()
	host_room.leave_room()
	guest_room.queue_free()
	host_room.queue_free()
	await process_frame
	if FileAccess.file_exists(host_db):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(host_db))


func _test_ch5_epilogue_to_multiplayer() -> void:
	SliceSession.clear()
	var ch5 := Ch5Scene.instantiate()
	root.add_child(ch5)
	await process_frame
	ch5._on_response_selected(&"ch5_dara_epilogue_call", &"closing_warm", &"open_full_epilogue")
	ch5._on_conversation_closed(&"ch5_dara_epilogue_call")
	var ui := ch5.get_node("UILayer/SliceUI")
	_check(ui.has_node("%ContinueMultiplayerButton") and ui.get_node("%ContinueMultiplayerButton").visible, "Ch. 5 Epilogue offers seamless continuation into Multiplayer World")
	ch5.queue_free()
	await process_frame
