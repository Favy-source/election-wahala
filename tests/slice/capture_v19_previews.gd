extends SceneTree
## Windowed Iris Xe visual capture script for v19 (State #7: Oyo State — Ibadan):
## Captures 5 screenshots (1280x720) to docs/previews/slice_v19/ for visual audit:
## 01_nigeria_map_seven_live_states.png
## 02_oyo_mapo_hall_and_cocoa_house_tower.png
## 03_oyo_bodija_amala_kiosk_market.png
## 04_oyo_iworoad_park_express_coaches.png
## 05_oyo_welcome_gate_entrance.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OyoScene := preload("res://scenes/states/oyo_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v19"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map with Oyo selected & 7 ★ Live States
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("oyo")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_seven_live_states.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. Oyo Playground: Mapo Hall Square & Cocoa House (1965) Tower
	SliceSession.clear()
	var oyo := OyoScene.instantiate()
	root.add_child(oyo)
	await _wait_frames(5)
	var player: Node3D = oyo.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.08, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_oyo_mapo_hall_and_cocoa_house_tower.png")

	# 3. Bodija Bustling Amala & Aso-Oke Kiosk Market
	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("03_oyo_bodija_amala_kiosk_market.png")

	# 4. Iwo Road Interstate Motor Park (Cocoa-Brown Pace Setter Coaches)
	player.global_position = Vector3(26.0, 1.0, 16.0)
	cam_pivot.rotation = Vector3(-0.12, -1.05, 0.0)
	await _wait_frames(5)
	await _save_shot("04_oyo_iworoad_park_express_coaches.png")

	# 5. Oyo Welcome Gate Arch vista down Ibadan Ring Road
	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.08, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("05_oyo_welcome_gate_entrance.png")

	oyo.queue_free()
	await _wait_frames(2)
	print("Saved v19 Oyo (Ibadan) preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
