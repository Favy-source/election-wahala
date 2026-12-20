extends SceneTree
## Captures real 1280x720 Iris Xe rendered screenshots for v11 visual audit:
## 01_nigeria_36_states_world_map.png
## 02_lagos_marina_skyscrapers_and_roundabout.png
## 03_lagos_balogun_kiosks_and_minimap.png
## 04_lagos_motor_park_and_polling_venues.png

const OUT_DIR := "res://docs/previews/slice_v11"
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const LagosScene := preload("res://scenes/states/lagos_playground.tscn")


func _initialize() -> void:
	_run.call_deferred()


func _snap(filename: String) -> void:
	for _i in range(10):
		await process_frame
	var img := root.get_viewport().get_texture().get_image()
	var abs_dir := ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var out_path := abs_dir.path_join(filename)
	img.save_png(out_path)
	print("Saved preview: " + out_path)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))

	# 1. Interactive 36 States + FCT Nigeria World Map
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame
	map_ui.select_state("lagos")
	await _snap("01_nigeria_36_states_world_map.png")
	map_ui.queue_free()
	await process_frame

	# 2. Lagos Marina Skyscrapers & Eko Freedom Roundabout
	SliceSession.clear()
	var lagos := LagosScene.instantiate()
	root.add_child(lagos)
	await process_frame
	var cam := Camera3D.new()
	cam.far = 320.0
	lagos.add_child(cam)
	cam.global_position = Vector3(14.0, 14.0, 22.0)
	cam.look_at(Vector3(-26.0, 11.0, -32.0))
	cam.current = true
	lagos.minimap.update_player(Vector3(-30.0, 1.0, -28.0), 0.4)
	await _snap("02_lagos_marina_skyscrapers_and_roundabout.png")

	# 3. Lagos Balogun Bustling Market Kiosks + Live MiniMap
	cam.global_position = Vector3(-12.0, 7.5, 42.0)
	cam.look_at(Vector3(-34.0, 2.0, 25.0))
	lagos.minimap.update_player(Vector3(-32.0, 1.0, 26.0), -0.8)
	await _snap("03_lagos_balogun_kiosks_and_minimap.png")

	# 4. Lagos Ojuelegba Motor Park (Danfos/Kekes) & Polling Unit 001/002 Skyline
	cam.global_position = Vector3(16.0, 11.0, 26.0)
	cam.look_at(Vector3(42.0, 2.2, -16.0))
	lagos.minimap.update_player(Vector3(38.0, 1.0, 4.0), 1.5)
	await _snap("04_lagos_motor_park_and_polling_venues.png")

	lagos.queue_free()
	await process_frame
	quit(0)
