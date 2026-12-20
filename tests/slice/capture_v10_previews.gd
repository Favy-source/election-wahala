extends SceneTree
## Captures real 1280x720 Iris Xe rendered screenshot for v10 visual audit:
## 01_mp_online_cloud_lobby.png

const OUT_DIR := "res://docs/previews/slice_v10"
const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	SliceSession.clear()
	var mp := MPScene.instantiate()
	root.add_child(mp)
	await process_frame
	mp.set_local_appearance({
		"skin": "deep_ebony",
		"outfit": "green_heritage",
		"headwear": "gele",
		"eyewear": "sunglasses",
		"build": "average",
	})
	for _i in range(10):
		await process_frame
	var img := root.get_viewport().get_texture().get_image()
	var abs_dir := ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var out_path := abs_dir.path_join("01_mp_online_cloud_lobby.png")
	img.save_png(out_path)
	print("Saved preview: " + out_path)
	mp.queue_free()
	await process_frame
	quit(0)
