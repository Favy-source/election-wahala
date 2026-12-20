extends SceneTree
## Windowed Iris Xe visual capture script for v13 (State #3: Abia State):
## Captures 5 screenshots (1280x720) to docs/previews/slice_v13/ for visual audit:
## 01_nigeria_map_three_live_states.png
## 02_abia_umuahia_tower_and_enyimba_skyscrapers.png
## 03_abia_ariaria_leather_kiosk_market.png
## 04_abia_osisioma_park_luxury_coaches.png
## 05_abia_welcome_gate_entrance.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const AbiaScene := preload("res://scenes/states/abia_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v13"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map with Abia selected & 3 ★ Live States
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("abia")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_three_live_states.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. Abia Playground: Umuahia Golden Tower & Enyimba Skyscrapers
	SliceSession.clear()
	var abia := AbiaScene.instantiate()
	root.add_child(abia)
	await _wait_frames(5)
	var player: Node3D = abia.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.08, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_abia_umuahia_tower_and_enyimba_skyscrapers.png")

	# 3. Ariaria International Leather & Trade Kiosk Market
	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("03_abia_ariaria_leather_kiosk_market.png")

	# 4. Osisioma Interstate Motor Park (Red-White South-East Luxury Coaches)
	player.global_position = Vector3(26.0, 1.0, 16.0)
	cam_pivot.rotation = Vector3(-0.12, -1.05, 0.0)
	await _wait_frames(5)
	await _save_shot("04_abia_osisioma_park_luxury_coaches.png")

	# 5. Abia Welcome Gate Arch vista down Aba–Umuahia Expressway
	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.08, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("05_abia_welcome_gate_entrance.png")

	abia.queue_free()
	await _wait_frames(2)
	print("Saved v13 Abia State preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
