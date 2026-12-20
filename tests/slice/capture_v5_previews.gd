extends SceneTree
## Captures real 1280x720 Iris Xe rendered screenshots for v5 visual audit:
## 01_ch1_home_and_mariam.png
## 02_ch2_pvc_collection_centre.png
## 03_unity_row_textured_posters.png
## 04_danfo_shift_textured.png
## 05_multiplayer_election_room.png

const OUT_DIR := "res://docs/previews/slice_v5"
const HomeScene := preload("res://scenes/world/home_and_errand.tscn")
const PVCScene := preload("res://scenes/world/pvc_collection_centre.tscn")
const UnityScene := preload("res://scenes/world/unity_row_morning.tscn")
const DanfoScene := preload("res://scenes/world/danfo_driving_shift.tscn")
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

	# 1. Chapter 1: Home Room & Mariam's Errand Compound
	SliceSession.clear()
	var ch1 := HomeScene.instantiate()
	root.add_child(ch1)
	await process_frame
	var cam1 := Camera3D.new()
	ch1.add_child(cam1)
	cam1.global_position = Vector3(-5.2, 4.4, 5.2)
	cam1.look_at(Vector3(1.2, 1.0, -0.4))
	cam1.current = true
	await _snap("01_ch1_home_and_mariam.png")
	ch1.queue_free()
	await process_frame

	# 2. Chapter 2: Ward PVC Registration & Collection Centre
	SliceSession.clear()
	var ch2 := PVCScene.instantiate()
	root.add_child(ch2)
	await process_frame
	var cam2 := Camera3D.new()
	ch2.add_child(cam2)
	cam2.global_position = Vector3(-4.2, 3.6, 8.6)
	cam2.look_at(Vector3(0.2, 1.3, -1.8))
	cam2.current = true
	await _snap("02_ch2_pvc_collection_centre.png")
	ch2.queue_free()
	await process_frame

	# 3. Unity Row Textured Street + Fictional Posters
	SliceSession.clear()
	var unity := UnityScene.instantiate()
	root.add_child(unity)
	await process_frame
	var cam3 := Camera3D.new()
	unity.add_child(cam3)
	cam3.global_position = Vector3(4.2, 3.0, 9.6)
	cam3.look_at(Vector3(-2.6, 1.6, 1.2))
	cam3.current = true
	await _snap("03_unity_row_textured_posters.png")
	unity.queue_free()
	await process_frame

	# 4. Danfo Driving Shift Textured Corridor + Posters
	SliceSession.clear()
	var danfo := DanfoScene.instantiate()
	root.add_child(danfo)
	await process_frame
	for _i in range(8):
		await physics_frame
	await _snap("04_danfo_shift_textured.png")
	danfo.queue_free()
	await process_frame

	# 5. Playable Multiplayer Election Room (Hosted + Dashboard Open with Live Citizen & Ballot State)
	SliceSession.clear()
	var mp := MPScene.instantiate()
	root.add_child(mp)
	await process_frame
	mp.host_room("Ada (Host)", 49748)
	mp.send_room_command({"cmd": "reserve_slot"})
	mp.send_room_command({"cmd": "create_group", "group_id": "peoples_tomorrow"})
	mp.send_room_command({"cmd": "submit_ballot", "candidate_id": "cand_pt", "idempotency_key": "preview_bal_1"})
	mp.open_dashboard()
	await _snap("05_multiplayer_election_room.png")
	mp.leave_room()
	mp.queue_free()
	await process_frame

	quit(0)
