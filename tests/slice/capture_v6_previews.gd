extends SceneTree
## Captures real 1280x720 Iris Xe rendered screenshots for v6 visual audit:
## 01_ch3_town_hall_square.png
## 02_ch3_town_hall_podium_dialogue.png
## 03_title_screen_chapter_select.png

const OUT_DIR := "res://docs/previews/slice_v6"
const Ch3Scene := preload("res://scenes/world/campaign_town_hall.tscn")
const SliceScene := preload("res://scenes/world/election_day_slice.tscn")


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

	# 1. Chapter 3 Golden-Hour Ward 04 Town Hall Square
	SliceSession.clear()
	var ch3 := Ch3Scene.instantiate()
	root.add_child(ch3)
	await process_frame
	var cam := Camera3D.new()
	ch3.add_child(cam)
	cam.global_position = Vector3(-4.8, 3.8, 10.6)
	cam.look_at(Vector3(0.4, 1.4, -2.5))
	cam.current = true
	await _snap("01_ch3_town_hall_square.png")

	# 2. Chapter 3 Town Hall Podium Dialogue Open
	var dp: DialoguePanel = ch3.get_node("DialogueLayer/DialoguePanel")
	dp.open_conversation(&"ch3_town_hall_mic")
	await _snap("02_ch3_town_hall_podium_dialogue.png")
	ch3.queue_free()
	await process_frame

	# 3. Title Screen with Chapter Select Expanded
	SliceSession.clear()
	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	var ui := slice.get_node("UILayer/SliceUI")
	ui.get_node("%ChapterSelectGrid").visible = true
	await _snap("03_title_screen_chapter_select.png")
	slice.queue_free()
	await process_frame

	quit(0)
