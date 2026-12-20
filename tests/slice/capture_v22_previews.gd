extends SceneTree
## Windowed Iris Xe visual capture script for v22 (State #10: Anambra — Light of the Nation, 10 / 37 Live!):
## Captures 5 screenshots (1280x720) to docs/previews/slice_v22/ for visual audit:
## 01_nigeria_map_anambra_ten_states_live.png
## 02_anambra_awka_hub_and_onitsha_towers.png
## 03_anambra_river_niger_bridge_waterfront.png
## 04_anambra_onitsha_main_market_kiosks.png
## 05_anambra_bridgehead_park_and_welcome_gate.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const AnambraScene := preload("res://scenes/states/anambra_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v22"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map showing DOUBLE DIGITS (10 / 37 Live!) & clean Anambra pin spacing!
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("anambra")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_anambra_ten_states_live.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. Anambra Playground: Awka Civic Hub, Onitsha Main Market Towers & River Niger Bridge rising in back!
	SliceSession.clear()
	var anambra := AnambraScene.instantiate()
	root.add_child(anambra)
	await _wait_frames(5)
	var player: Node3D = anambra.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.06, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_anambra_awka_hub_and_onitsha_towers.png")

	# 3. Close-up of the Iconic Cable-Stayed River Niger Bridge & Waterfront Promenade!
	player.global_position = Vector3(0.0, 1.0, -52.0)
	cam_pivot.rotation = Vector3(-0.04, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("03_anambra_river_niger_bridge_waterfront.png")

	# 4. Onitsha Main Market Bustling Kiosk Quarter (10 stalls + Ogechi)
	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("04_anambra_onitsha_main_market_kiosks.png")

	# 5. Anambra Light of the Nation Welcome Gate looking straight down the boulevard toward Niger Bridge
	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.06, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("05_anambra_bridgehead_park_and_welcome_gate.png")

	anambra.queue_free()
	await _wait_frames(2)
	print("Saved v22 Anambra (Onitsha & Awka) preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
