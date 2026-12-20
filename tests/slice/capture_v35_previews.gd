extends SceneTree
## Windowed Iris Xe visual capture script for v35 GRAND FINALE (ALL 37 / 37 NIGERIA COMPLETE!).

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OUT_DIR := "res://docs/previews/slice_v35"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	# 1. HISTORIC SHOT: ALL 37 / 37 NIGERIAN STATES + FCT ABUJA GLOWING LIVE ON THE MAP!
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("yobe")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_ALL_37_OF_37_LIVE.png")
	map_ui.queue_free()
	await _wait_frames(3)

	var shots: Array[Array] = [
		["res://scenes/states/adamawa_playground.tscn", "02_adamawa_yola_bridge_and_mandara.png", Vector3(0.0, 1.0, -48.0), Vector3(-0.04, 0.0, 0.0)],
		["res://scenes/states/bauchi_playground.tscn", "03_bauchi_wunti_gate_and_yankari.png", Vector3(0.0, 1.0, 72.0), Vector3(-0.05, 0.0, 0.0)],
		["res://scenes/states/gombe_playground.tscn", "04_gombe_tangale_peak_and_jewel.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.04, 0.14, 0.0)],
		["res://scenes/states/taraba_playground.tscn", "05_taraba_mambilla_and_river_taraba.png", Vector3(0.0, 1.0, -52.0), Vector3(-0.02, 0.0, 0.0)],
		["res://scenes/states/yobe_playground.tscn", "06_yobe_sahel_dunes_37_of_37_finale.png", Vector3(4.0, 1.0, 26.0), Vector3(-0.04, 0.14, 0.0)],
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

	print("Saved v35 GRAND FINALE (ALL 37 / 37 NIGERIA LIVE!) preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
