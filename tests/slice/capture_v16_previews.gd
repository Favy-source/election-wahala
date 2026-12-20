extends SceneTree
## Windowed Iris Xe visual capture script for v16 (State #6: Kano State — Centre of Commerce):
## Captures 5 screenshots (1280x720) to docs/previews/slice_v16/ for visual audit:
## 01_nigeria_map_six_flagship_states.png
## 02_kano_kofar_nassarawa_and_bompai_towers.png
## 03_kano_kurmi_indigo_kiosk_market.png
## 04_kano_naibawa_park_coaches_and_adaidaita.png
## 05_kano_ancient_kofar_terracotta_gate.png

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const KanoScene := preload("res://scenes/states/kano_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v16"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria World Map with Kano selected & all 6 ★ Flagship States Live!
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("kano")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_six_flagship_states.png")
	map_ui.queue_free()
	await _wait_frames(3)

	# 2. Kano Playground: Kofar Nassarawa Square & Bompai Commercial Towers
	SliceSession.clear()
	var kano := KanoScene.instantiate()
	root.add_child(kano)
	await _wait_frames(5)
	var player: Node3D = kano.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.08, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_kano_kofar_nassarawa_and_bompai_towers.png")

	# 3. Kurmi & Sabon Gari Bustling Kiosk Market
	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("03_kano_kurmi_indigo_kiosk_market.png")

	# 4. Naibawa Interstate Motor Park (Ochre-Indigo Coaches & Adaidaita Sahu)
	player.global_position = Vector3(26.0, 1.0, 16.0)
	cam_pivot.rotation = Vector3(-0.12, -1.05, 0.0)
	await _wait_frames(5)
	await _save_shot("04_kano_naibawa_park_coaches_and_adaidaita.png")

	# 5. Ancient Kofar Terracotta City Gate with Zankwaye Pinnacles
	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.08, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("05_kano_ancient_kofar_terracotta_gate.png")

	kano.queue_free()
	await _wait_frames(2)
	print("Saved v16 Kano State preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
