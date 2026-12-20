extends SceneTree
## Windowed Iris Xe visual capture script for v23 (State #11: Ogun — Abeokuta Gateway State):
## Captures 4 screenshots (1280x720) to docs/previews/slice_v23/ for visual audit.

const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OgunScene := preload("res://scenes/states/ogun_playground.tscn")
const OUT_DIR := "res://docs/previews/slice_v23"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await _wait_frames(3)
	map_ui.select_state("ogun")
	await _wait_frames(4)
	await _save_shot("01_nigeria_map_ogun_live.png")
	map_ui.queue_free()
	await _wait_frames(3)

	SliceSession.clear()
	var ogun := OgunScene.instantiate()
	root.add_child(ogun)
	await _wait_frames(5)
	var player: Node3D = ogun.get_node("Player")
	var cam_pivot: Node3D = player.get_node("CameraPivot")
	player.global_position = Vector3(4.0, 1.0, 26.0)
	cam_pivot.rotation = Vector3(-0.06, 0.14, 0.0)
	await _wait_frames(5)
	await _save_shot("02_ogun_abeokuta_plaza_and_olumo_rock.png")

	player.global_position = Vector3(-18.0, 1.0, 25.5)
	cam_pivot.rotation = Vector3(-0.14, 1.18, 0.0)
	await _wait_frames(5)
	await _save_shot("03_ogun_kuto_adire_market.png")

	player.global_position = Vector3(0.0, 1.0, 72.0)
	cam_pivot.rotation = Vector3(-0.06, 0.0, 0.0)
	await _wait_frames(5)
	await _save_shot("04_ogun_gateway_arch_and_olumo_sightline.png")

	ogun.queue_free()
	await _wait_frames(2)
	print("Saved v23 Ogun (Abeokuta) preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
