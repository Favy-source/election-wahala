extends SceneTree
## Windowed Iris Xe visual capture script for v21 (State #9: Enugu — Coal City State):
## Captures 5 screenshots (1280x720) to docs/previews/slice_v21/ for visual audit:
## 01_nigeria_map_enugu_live_nine_states.png
## 02_enugu_okpara_square_and_udi_hills_horizon.png
## 03_enugu_ogbete_main_market_kiosks.png
## 04_enugu_holy_ghost_motor_park.png
## 05_enugu_coal_city_welcome_gate.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const EnuguScene := preload("res://scenes/states/enugu_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v21"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map showing Enugu LIVE (9 / 37) + crisp South-East pin spacing!
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("enugu")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_enugu_live_nine_states.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. Enugu Playground: Okpara Civic Square, Independence Towers & Udi/Milliken Hills Horizon
	SliceSession.clear()
	var enugu := EnuguScene.instantiate()
	root.add_child(enugu)
	await _wait_frames(5)
	var player: Node3D = enugu.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.06, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_enugu_okpara_square_and_udi_hills_horizon.png")

	# 3. Ogbete Main Market Kiosk Quarter (10 stalls + Adaeze)
	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("03_enugu_ogbete_main_market_kiosks.png")

	# 4. Holy Ghost Interstate Motor Park (Coal City Emerald Coaches)
	player.global_position = Vector3(26.0, 1.0, 16.0)
	cam_pivot.rotation = Vector3(-0.12, -1.05, 0.0)
	await _wait_frames(5)
	await _save_shot("04_enugu_holy_ghost_motor_park.png")

	# 5. Coal City Welcome Monument Gate looking straight toward Okpara Square & Udi Hills
	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.06, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("05_enugu_coal_city_welcome_gate.png")

	enugu.queue_free()
	await _wait_frames(2)
	print("Saved v21 Enugu (Coal City) preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
