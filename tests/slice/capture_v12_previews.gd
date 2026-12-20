extends SceneTree
## Windowed Iris Xe visual capture script for v12:
## Captures 4 screenshots (1280x720) to docs/previews/slice_v12/ for visual audit:
## 01_nigeria_map_two_live_states.png
## 02_abuja_eagle_square_cbd_and_aso_rock.png
## 03_abuja_wuse_kiosk_market_and_minimap.png
## 04_abuja_city_gate_utako_coaches_and_polling.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const AbujaScene := preload("res://scenes/states/fct_abuja_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v12"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map with FCT Abuja selected & 2 ★ Live States
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("fct_abuja")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_two_live_states.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. FCT Abuja Playground: Eagle Civic Square, CBD Skyscrapers & Aso Rock Horizon
	SliceSession.clear()
	var abuja := AbujaScene.instantiate()
	root.add_child(abuja)
	await _wait_frames(5)
	var player: Node3D = abuja.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.08, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_abuja_eagle_square_cbd_and_aso_rock.png")

	# 3. Wuse Bustling Kiosk Market & bottom-right CityMiniMap
	player.global_position = Vector3(-20.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.14, 1.15, 0.0)
	await _wait_frames(5)
	await _save_shot("03_abuja_wuse_kiosk_market_and_minimap.png")

	# 4. Utako Interstate Motor Park (Green-White Express Coaches) & City Gate Arch view
	player.global_position = Vector3(26.0, 1.0, 16.0)
	cam_pivot.rotation = Vector3(-0.12, -1.05, 0.0)
	await _wait_frames(5)
	await _save_shot("04_abuja_utako_coaches_and_polling.png")

	# 5. Bonus shot looking straight down the boulevard through Abuja City Gate Arch
	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.08, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("05_abuja_city_gate_entrance.png")

	abuja.queue_free()
	await _wait_frames(2)
	print("Saved v12 FCT Abuja preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
