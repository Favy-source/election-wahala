extends SceneTree
## Windowed Iris Xe visual capture script for v17 (Multi-State Live Multiplayer):
## Captures 4 screenshots (1280x720) to docs/previews/slice_v17/ for visual audit:
## 01_world_map_with_multiplayer_button.png
## 02_multiplayer_lobby_state_arena_selector.png
## 03_live_multiplayer_abuja_with_friend_and_minimap.png
## 04_live_multiplayer_kano_with_friend_and_minimap.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const RoomScene := preload("res://scenes/world/multiplayer_election_room.tscn")
const OUT_DIR := "res://docs/previews/slice_v17"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map showing both Solo Drop & Play Live Multiplayer buttons
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("fct_abuja")
	await _wait_frames(4)
	await _save_shot("01_world_map_with_multiplayer_button.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. Multiplayer Lobby with State Playground Arena Selector over live FCT Abuja skyline
	SliceSession.clear()
	SliceSession.multiplayer_state_id = "fct_abuja"
	var room := RoomScene.instantiate()
	root.add_child(room)
	await _wait_frames(5)
	await _save_shot("02_multiplayer_lobby_state_arena_selector.png")

	# 3. Live Multiplayer Roaming inside FCT Abuja with a synced friend avatar, 12px Comms & CityMiniMap
	var cap_auth := "user://capture_v17_accounts.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(cap_auth))
	room.auth_service = AuthService.new(cap_auth)
	room.sign_up_local("favour_abuja", "favour@abuja.ng", "abujaPass1")
	room.host_authenticated_room(49770, true)
	room._update_remote_avatar(
		"usr_friend_ada",
		"Ada (Abuja)",
		Vector3(-4.5, 0.0, 16.0),
		0.4,
		{"skin": "warm_chestnut", "outfit": "ankara_maroon", "headwear": "gele", "eyewear": "none", "build": "average"}
	)
	room._append_comms_line("[color=#8fd4ff][b]Ada:[/b][/color] Meet me at Eagle Civic Square — Aso Rock looks unreal!")
	var player: Node3D = room.get_node("PollingUnit/Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(2.5, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.08, 0.10, 0.0)
	await _wait_frames(6)
	await _save_shot("03_live_multiplayer_abuja_with_friend_and_minimap.png")

	# 4. Live Multiplayer switched to Kano State (Ancient Kofar Gate + synced friend + MiniMap)
	room.select_state_arena("kano", true)
	room._update_remote_avatar(
		"usr_friend_ada",
		"Sani (Kano)",
		Vector3(3.8, 0.0, 62.0),
		-0.3,
		{"skin": "deep_ebony", "outfit": "crisp_white", "headwear": "fila", "eyewear": "glasses", "build": "average"}
	)
	room._append_comms_line("[color=#8fd4ff][b]Sani:[/b][/color] Welcome to Kofar Kano! Heading to Kurmi Market now.")
	player.global_position = Vector3(0.0, 1.0, 71.0)
	cam_pivot.rotation = Vector3(-0.08, 0.0, 0.0)
	await _wait_frames(6)
	await _save_shot("04_live_multiplayer_kano_with_friend_and_minimap.png")

	room.leave_room()
	room.queue_free()
	await _wait_frames(2)
	print("Saved v17 Multi-State Multiplayer previews to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
