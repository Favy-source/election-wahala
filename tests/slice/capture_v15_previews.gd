extends SceneTree
## Windowed Iris Xe visual capture script for v15 (State #5: Rivers State — Port Harcourt):
## Captures 5 screenshots (1280x720) to docs/previews/slice_v15/ for visual audit:
## 01_nigeria_map_five_live_states.png
## 02_rivers_garrison_square_and_gra_towers.png
## 03_rivers_waterfront_creek_and_boats.png
## 04_rivers_mile1_bole_kiosk_market.png
## 05_rivers_welcome_gate_and_waterlines_coaches.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const RiversScene := preload("res://scenes/states/rivers_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v15"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map with Rivers selected & 5 ★ Live States
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("rivers")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_five_live_states.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. Rivers Playground: Garrison Garden Square & GRA Energy Skyscrapers
	SliceSession.clear()
	var rivers := RiversScene.instantiate()
	root.add_child(rivers)
	await _wait_frames(5)
	var player: Node3D = rivers.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.08, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_rivers_garrison_square_and_gra_towers.png")

	# 3. Garden City Waterfront Promenade & Niger Delta Creek with Moored Ferries
	player.global_position = Vector3(0.0, 1.0, -56.0)
	cam_pivot.rotation = Vector3(-0.10, 0.18, 0.0)
	await _wait_frames(5)
	await _save_shot("03_rivers_waterfront_creek_and_boats.png")

	# 4. Mile 1 Bustling Market & Bole/Fish Corner
	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("04_rivers_mile1_bole_kiosk_market.png")

	# 5. Rivers Welcome Gate Arch vista down Aba Road Boulevard
	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.08, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("05_rivers_welcome_gate_entrance.png")

	rivers.queue_free()
	await _wait_frames(2)
	print("Saved v15 Rivers State preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
