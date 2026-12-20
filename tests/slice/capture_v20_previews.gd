extends SceneTree
## Windowed Iris Xe visual capture script for v20 (State #8: Borno State — Maiduguri, North-East):
## Captures 5 screenshots (1280x720) to docs/previews/slice_v20/ for visual audit:
## 01_nigeria_map_all_six_zones_live.png
## 02_borno_post_office_square_and_lake_chad_towers.png
## 03_borno_monday_kiosk_market.png
## 04_borno_express_park_coaches.png
## 05_borno_kanem_bornu_sandstone_gate.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const BornoScene := preload("res://scenes/states/borno_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v20"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map showing ALL 6 GEOPOLITICAL ZONES LIVE (8 / 37)!
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("borno")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_all_six_zones_live.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. Borno Playground: Post Office Heritage Square & Lake Chad Towers
	SliceSession.clear()
	var borno := BornoScene.instantiate()
	root.add_child(borno)
	await _wait_frames(5)
	var player: Node3D = borno.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.08, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_borno_post_office_square_and_lake_chad_towers.png")

	# 3. Monday Market Bustling Kanuri Kiosk Quarter
	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("03_borno_monday_kiosk_market.png")

	# 4. Borno Express Interstate Motor Park (Crimson-Rose Coaches)
	player.global_position = Vector3(26.0, 1.0, 16.0)
	cam_pivot.rotation = Vector3(-0.12, -1.05, 0.0)
	await _wait_frames(5)
	await _save_shot("04_borno_express_park_coaches.png")

	# 5. Kanem-Bornu Sandstone City Gate with Zankwaye Pinnacles
	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.08, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("05_borno_kanem_bornu_sandstone_gate.png")

	borno.queue_free()
	await _wait_frames(2)
	print("Saved v20 Borno (Maiduguri) preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
