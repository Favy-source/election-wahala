extends SceneTree
## Windowed Iris Xe visual capture script for v33 (States #24 Benue, #25 Kogi, #26 Nasarawa, #27 Niger — North-Central 7/7 Complete = 27 / 37 Live!).

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OUT_DIR := "res://docs/previews/slice_v33"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria Map showing 27 / 37 LIVE (SW 6/6, SE 5/5, SS 6/6, NC 7/7 — 4 of 6 ZONES COMPLETE!)
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("niger")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_north_central_complete_27_of_37.png")
	map_ui.queue_free()
	await _wait_frames(3)

	var shots: Array[Array] = [
		["res://scenes/states/benue_playground.tscn", "02_benue_river_benue_bridge_and_makurdi.png", Vector3(0.0, 1.0, -48.0), Vector3(-0.04, 0.0, 0.0)],
		["res://scenes/states/kogi_playground.tscn", "03_kogi_confluence_and_mount_patti.png", Vector3(6.0, 1.0, -46.0), Vector3(-0.04, 0.22, 0.0)],
		["res://scenes/states/nasarawa_playground.tscn", "04_nasarawa_eggon_hills_and_lafia.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.06, 0.14, 0.0)],
		["res://scenes/states/niger_playground.tscn", "05_niger_zuma_rock_and_minna_power.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.04, 0.12, 0.0)],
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

	print("Saved v33 North-Central 100%% Complete preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
