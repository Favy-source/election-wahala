extends SceneTree
## Windowed Iris Xe visual capture script for v34 (States #28 Katsina..#32 Zamfara — North-West 7/7 Complete = 32 / 37 Live!).

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OUT_DIR := "res://docs/previews/slice_v34"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria Map showing 32 / 37 LIVE (5 of 6 Geopolitical Zones 100% Complete — only 5 North-East states left!)
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("zamfara")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_north_west_complete_32_of_37.png")
	map_ui.queue_free()
	await _wait_frames(3)

	var shots: Array[Array] = [
		["res://scenes/states/katsina_playground.tscn", "02_katsina_gobarau_minaret_and_sahel.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.04, 0.14, 0.0)],
		["res://scenes/states/jigawa_playground.tscn", "03_jigawa_dutse_rocks_and_new_world.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.04, 0.14, 0.0)],
		["res://scenes/states/kebbi_playground.tscn", "04_kebbi_argungu_river_and_equity.png", Vector3(0.0, 1.0, -52.0), Vector3(-0.06, 0.0, 0.0)],
		["res://scenes/states/sokoto_playground.tscn", "05_sokoto_caliphate_arch_and_square.png", Vector3(0.0, 1.0, 72.0), Vector3(-0.05, 0.0, 0.0)],
		["res://scenes/states/zamfara_playground.tscn", "06_zamfara_kwatarkwashi_and_gusau.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.04, 0.14, 0.0)],
	]
	for sh: Array in shots:
		SliceSession.clear()
		var inst := (load(String(sh[0])) as PackedScene).instantiate()
		root.add_child(inst)
		await _wait_frames(5)
		var player: Node3D = inst.get_node("Player")
		var cam_pivot: Node3D = player.get_node("CameraPivot")
		player.global_position = sh[2]
		cam_pivot.rotation = sh[3]
		await _wait_frames(5)
		await _save_shot(String(sh[1]))
		inst.queue_free()
		await _wait_frames(3)

	print("Saved v34 North-West 100%% Complete preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
