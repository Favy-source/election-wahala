extends SceneTree
## Captures 1280x720 Iris Xe visual audit screenshots for Vertical Slice v4:
## 1) Interactive Dusk Counting & Result-Sheet Verification over torchlit Unit 001
## 2) Playable 3-Stop Lagos Danfo Driving Shift

const SLICE_SCENE := preload("res://scenes/world/election_day_slice.tscn")
const DANFO_SCENE := preload("res://scenes/world/danfo_driving_shift.tscn")
const GameStateScript := preload("res://scripts/story/game_state.gd")
const OUT_DIR := "res://docs/previews/slice_v4"


func _initialize() -> void:
	_run.call_deferred()


func _frames(count: int = 5) -> void:
	for _i in range(count):
		await physics_frame
	await process_frame
	await process_frame


func _snap(filename: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var abs_dir := ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	await RenderingServer.frame_post_draw
	var err := root.get_texture().get_image().save_png(abs_dir.path_join(filename))
	print("Snapshot %s -> %s" % [filename, "OK" if err == OK else "ERR(%d)" % err])


func _run() -> void:
	root.size = Vector2i(1280, 720)

	# 1. Dusk Counting & Result-Sheet Verification over glowing torchlit table
	SliceSession.clear()
	var world := SLICE_SCENE.instantiate()
	world.set(&"use_3d_unity_row_intro", false)
	root.add_child(world)
	await _frames(6)
	world.call(&"start_new_game")
	await _frames(3)
	var state: ElectionGameState = world.get(&"state")
	state.set_flag("accredited", true)
	state.record_secret_ballot(true)
	state.set_phase(GameStateScript.PHASE_AFTERMATH, "Inspect the torchlit counting table.")
	world.get_node("IncidentDirector").sync_to_state(state)
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.global_position = Vector3(-0.6, 2.2, 6.2)
	cam.look_at(Vector3(4.2, 1.2, 0.2))
	cam.current = true
	world.call(&"_open_counting_table")
	await _frames(6)
	await _snap("01_dusk_counting_verification.png")
	world.queue_free()
	await _frames(4)

	# 2. Playable 3-Stop Danfo Driving Shift
	var danfo := DANFO_SCENE.instantiate()
	root.add_child(danfo)
	await _frames(8)
	var bus := danfo.get_node("DanfoVehicle") as CharacterBody3D
	bus.global_position = Vector3(0.0, 0.0, 17.5)
	await _frames(8)
	await _snap("02_danfo_driving_shift.png")

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	danfo.queue_free()
	await _frames(2)
	quit(0)
