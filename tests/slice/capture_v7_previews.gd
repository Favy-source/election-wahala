extends SceneTree
## Captures real 1280x720 Iris Xe rendered screenshots for v7 visual audit:
## 01_ch5_monday_unity_row.png
## 02_ch5_baba_musa_news_dialogue.png
## 03_mp_compact_comms_hud.png

const OUT_DIR := "res://docs/previews/slice_v7"
const Ch5Scene := preload("res://scenes/world/morning_after_aftermath.tscn")
const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")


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

	# 1. Chapter 5: Monday Morning on Unity Row
	SliceSession.clear()
	var ch5 := Ch5Scene.instantiate()
	root.add_child(ch5)
	await process_frame
	var cam := Camera3D.new()
	ch5.add_child(cam)
	cam.global_position = Vector3(5.0, 3.4, 9.5)
	cam.look_at(Vector3(-1.4, 1.4, -3.5))
	cam.current = true
	await _snap("01_ch5_monday_unity_row.png")

	# 2. Chapter 5: Baba Musa News Stand & Street Radio Dialogue
	var dp: DialoguePanel = ch5.get_node("DialogueLayer/DialoguePanel")
	dp.open_conversation(&"ch5_news_stand")
	await _snap("02_ch5_baba_musa_news_dialogue.png")
	ch5.queue_free()
	await process_frame

	# 3. Multiplayer Election Room — Compact 12px Corner Comms & Voice PTT HUD
	SliceSession.clear()
	var mp := MPScene.instantiate()
	root.add_child(mp)
	await process_frame
	mp.host_room("Favour", 49755)
	mp.send_chat_message("Welcome to Unit 001! Claim a slot or meet at the canopy.")
	mp._append_comms_line("[color=#8fd4ff][b]Chidi:[/b][/color] Copy that — walking over from the gate now!")
	mp.set_voice_ptt_active(true)
	await _snap("03_mp_compact_comms_hud.png")
	mp.leave_room()
	mp.queue_free()
	await process_frame

	quit(0)
