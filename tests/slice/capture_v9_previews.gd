extends SceneTree
## Captures real 1280x720 Iris Xe rendered screenshots for v9 visual audit:
## 01_mp_lobby_avatar_customizer.png
## 02_mp_synced_custom_avatars_and_proximity_voice.png

const OUT_DIR := "res://docs/previews/slice_v9"
const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")
const VoiceCommsScript := preload("res://scripts/network/voice_comms.gd")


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

	# 1. Lobby with Quick Avatar Customizer Row
	SliceSession.clear()
	var mp := MPScene.instantiate()
	root.add_child(mp)
	await process_frame
	mp.set_local_appearance({
		"skin": "deep_ebony",
		"outfit": "green_heritage",
		"headwear": "gele",
		"eyewear": "sunglasses",
		"build": "average",
	})
	await _snap("01_mp_lobby_avatar_customizer.png")

	# 2. Live Courtyard with Synced Custom 3D Remote Avatars + Proximity Voice Distance Badge
	mp.host_room("Favour", 49778)
	mp.room_invite_code = "WD04-9R4K-2P"
	mp._player.global_position = Vector3(-1.2, 1.0, 8.2)
	mp.voice_comms.set_listener_position(mp._player.global_position)
	mp._update_remote_avatar("usr_chidi", "Chidi", Vector3(1.8, 0.0, 6.4), -0.6, {
		"skin": "warm_bronze",
		"outfit": "ankara_maroon",
		"headwear": "fila",
		"eyewear": "glasses",
		"build": "broad",
	})
	mp._update_remote_avatar("usr_bisi", "Bisi", Vector3(-3.2, 0.0, 5.8), 0.7, {
		"skin": "rich_mahogany",
		"outfit": "sunny_ochre",
		"headwear": "headtie",
		"eyewear": "none",
		"build": "average",
	})
	var pcm: PackedByteArray = VoiceCommsScript.encode_pcm_frame(PackedVector2Array([Vector2(0.3, 0.3), Vector2(-0.3, -0.3)]), 16000.0)
	mp.voice_comms.receive_remote_voice("usr_chidi", "Chidi", pcm, VoiceCommsScript.VoiceChannel.PROXIMITY, true, Vector3(1.8, 0.0, 6.4))
	mp.set_voice_ptt_active(true)
	mp.send_chat_message("Love the new Ankara & Fila! Testing 3D proximity voice right here.")
	mp._append_comms_line("[color=#8fd4ff][b]Chidi:[/b][/color] Hearing you crystal clear at 4m — stepping closer to the canopy!")
	mp._refresh_ui()
	mp._refresh_voice_ui()
	await _snap("02_mp_synced_custom_avatars_and_proximity_voice.png")

	mp.leave_room()
	mp.queue_free()
	await process_frame
	quit(0)
