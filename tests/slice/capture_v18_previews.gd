extends SceneTree
## Windowed Iris Xe visual capture script for v18 (Multiplayer Interactive World Activities):
## Captures 4 screenshots (1280x720) to docs/previews/slice_v18/ for visual audit:
## 01_in_world_polling_booth_lagos.png
## 02_civic_square_rally_flare_abuja.png
## 03_driving_shared_lagos_danfo_together.png
## 04_driving_shared_abuja_brt_bus.png

const RoomScene := preload("res://scenes/world/multiplayer_election_room.tscn")
const OUT_DIR := "res://docs/previews/slice_v18"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	SliceSession.clear()
	SliceSession.multiplayer_state_id = "lagos"
	var room := RoomScene.instantiate()
	root.add_child(room)
	await _wait_frames(5)

	var cap_auth := "user://capture_v18_accounts.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(cap_auth))
	room.auth_service = AuthService.new(cap_auth)
	room.sign_up_local("chidi_lagos", "chidi@lagos.ng", "lagosPass1")
	room.host_authenticated_room(49772, true)
	room._update_remote_avatar(
		"usr_bisi",
		"Bisi",
		Vector3(33.5, 0.0, -35.5),
		0.4,
		{"skin": "warm_chestnut", "outfit": "ankara_maroon", "headwear": "gele", "eyewear": "none", "build": "average"}
	)
	var player: Node3D = room.get_node("PollingUnit/Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")

	# 1. In-World Physical Polling Booth Secret Voting inside Lagos PU 001
	player.global_position = Vector3(36.0, 1.0, -33.5)
	cam_pivot.rotation = Vector3(-0.10, 0.0, 0.0)
	room.open_polling_booth_modal("Polling Unit 001 (Ilupeju)")
	await _wait_frames(5)
	await _save_shot("01_in_world_polling_booth_lagos.png")
	room.close_activity_modal()

	# 2. Driving Shared Yellow Lagos Danfo with Passenger & Golden BUS MiniMap marker!
	room._server_handle_vehicle_enter(room.local_account_id, "chidi_lagos")
	room._server_handle_vehicle_enter("usr_bisi", "Bisi")
	room._sync_local_vehicle_role_from_state()
	for _i: int in range(6):
		room.drive_shared_vehicle_step(1.0, 0.2, 0.08)
	room._update_remote_avatar("usr_bisi", "Bisi", room.vehicle_state["pos"] + Vector3(0.6, 1.85, 0.0), float(room.vehicle_state["yaw"]))
	cam_pivot.rotation = Vector3(-0.14, 0.45, 0.0)
	await _wait_frames(5)
	await _save_shot("02_driving_shared_lagos_danfo_together.png")
	room.exit_shared_vehicle()

	# 3. Switch to FCT Abuja: Live Civic Square Rally Banner + Golden Expanding Ring!
	room.select_state_arena("fct_abuja", true)
	player.global_position = Vector3(2.5, 1.0, 23.0)
	cam_pivot.rotation = Vector3(-0.08, 0.12, 0.0)
	room.trigger_civic_rally("Abuja stands together for a peaceful, transparent count!")
	await _wait_frames(6)
	await _save_shot("03_civic_square_rally_flare_abuja.png")

	# 4. Driving Shared Green-White Abuja Express Bus past Eagle Square & Aso Rock!
	room._server_handle_vehicle_enter(room.local_account_id, "chidi_lagos")
	room._sync_local_vehicle_role_from_state()
	for _i: int in range(8):
		room.drive_shared_vehicle_step(1.0, -0.15, 0.08)
	cam_pivot.rotation = Vector3(-0.12, 0.55, 0.0)
	await _wait_frames(5)
	await _save_shot("04_driving_shared_abuja_brt_bus.png")

	room.leave_room()
	room.queue_free()
	await _wait_frames(2)
	print("Saved v18 Multiplayer World Activities previews to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
