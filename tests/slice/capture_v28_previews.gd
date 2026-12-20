extends SceneTree
## Windowed Iris Xe visual capture script for v28 (State #16: Plateau — Jos Granite Highlands).

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const PlateauScene := preload("res://scenes/states/plateau_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v28"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("plateau")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_plateau_sixteen_live.png")
	map_ui.queue_free()
	await _wait_frames(3)

	SliceSession.clear()
	var pl := PlateauScene.instantiate()
	root.add_child(pl)
	await _wait_frames(5)
	var player: Node3D = pl.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.06, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_plateau_jos_square_and_shere_hills.png")

	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("03_plateau_terminus_market.png")

	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.06, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("04_plateau_welcome_gate_and_highlands.png")

	pl.queue_free()
	await _wait_frames(2)
	print("Saved v28 Plateau (Jos Highlands) preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
