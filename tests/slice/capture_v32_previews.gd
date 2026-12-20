extends SceneTree
## Windowed Iris Xe visual capture script for v32 (States #20 Ondo, #21 Ekiti, #22 Ebonyi, #23 Bayelsa — 23 / 37 Live!).

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OUT_DIR := "res://docs/previews/slice_v32"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. Nigeria Map showing ALL 17 SOUTHERN STATES LIVE (SW 6/6, SE 5/5, SS 6/6 = 23 / 37)!
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("bayelsa")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_all_southern_states_live_23_of_37.png")
	map_ui.queue_free()
	await _wait_frames(3)

	var shots: Array[Array] = [
		["res://scenes/states/ondo_playground.tscn", "02_ondo_idanre_hills_and_adesida.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.06, 0.14, 0.0)],
		["res://scenes/states/ekiti_playground.tscn", "03_ekiti_fajuyi_and_ikogosi_hills.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.06, 0.14, 0.0)],
		["res://scenes/states/ebonyi_playground.tscn", "04_ebonyi_salt_city_flyover_gate.png", Vector3(0.0, 1.0, 72.0), Vector3(-0.06, 0.0, 0.0)],
		["res://scenes/states/bayelsa_playground.tscn", "05_bayelsa_oxbow_lake_and_okilo.png", Vector3(0.0, 1.0, -52.0), Vector3(-0.06, 0.0, 0.0)],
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

	print("Saved v32 Southern Nigeria 100%% Complete preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
