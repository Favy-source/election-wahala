extends SceneTree
## Captures real 1280x720 Iris Xe rendered screenshots for v8 visual audit:
## 01_mp_auth_and_invite_lobby.png
## 02_mp_live_voip_speakers_and_comms.png
## 03_ch5_epilogue_continue_multiplayer.png

const OUT_DIR := "res://docs/previews/slice_v8"
const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")
const Ch5Scene := preload("res://scenes/world/morning_after_aftermath.tscn")


func _initialize() -> void:
	_run.call_deferred()


func _snap(filename: String) -> void:
	for _i in range(10):
		await process_frame
	var img := root.get_viewport().get_texture().get_image()
	var abs_dir := ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var out_path := abs_dir.path_join(filename)
	img.save_png(out_path)
	print("Saved preview: " + out_path)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))

	# 1. Real Account Sign-Up + Friend Invite Lobby
	SliceSession.clear()
	var mp := MPScene.instantiate()
	root.add_child(mp)
	await process_frame
	await _snap("01_mp_auth_and_invite_lobby.png")

	# 2. Live Room with Invite Code, Active Voice Speakers & Compact 12px Comms HUD
	mp.host_room("Favour", 49768)
	mp.room_invite_code = "WD04-7K2P-9M"
	mp.voice_comms.receive_remote_voice("usr_chidi", "Chidi", mp.voice_comms.encode_pcm_frame(PackedVector2Array([Vector2(0.3, 0.3), Vector2(-0.3, -0.3)]), 16000.0))
	mp.set_voice_ptt_active(true)
	mp.send_chat_message("Sent you invite code WD04-7K2P-9M — hop on voice!")
	mp._append_comms_line("[color=#8fd4ff][b]Chidi:[/b][/color] Joined! Hearing you loud and clear on voice.")
	mp._refresh_ui()
	mp._refresh_voice_ui()
	await _snap("02_mp_live_voip_speakers_and_comms.png")
	mp.leave_room()
	mp.queue_free()
	await process_frame

	# 3. Chapter 5 Epilogue with 'Continue Into Multiplayer World ->'
	SliceSession.clear()
	var ch5 := Ch5Scene.instantiate()
	root.add_child(ch5)
	await process_frame
	ch5._on_response_selected(&"ch5_news_stand", &"headline", &"read_verified_tally")
	ch5._on_response_selected(&"ch5_bisi_morning_after", &"morning", &"organize_drainage_fix")
	ch5._on_response_selected(&"ch5_dara_epilogue_call", &"closing_warm", &"open_full_epilogue")
	ch5._on_conversation_closed(&"ch5_dara_epilogue_call")
	await _snap("03_ch5_epilogue_continue_multiplayer.png")
	ch5.queue_free()
	await process_frame

	quit(0)
