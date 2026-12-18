extends SceneTree
## Captures close-up 1280x720 Iris Xe visual audit frames for Vertical Slice v3:
## Creator studio (Ankara + Gele + Glasses), 3D Unity Row street + Danfo + Keke,
## Polling Unit 001 cast diversity close-up, and golden dusk + phone torchlights.

const SLICE_SCENE := preload("res://scenes/world/election_day_slice.tscn")
const UNITY_SCENE := preload("res://scenes/world/unity_row_morning.tscn")
const GameStateScript := preload("res://scripts/story/game_state.gd")
const OUT_DIR := "res://docs/previews/slice_v3"


func _initialize() -> void:
	_run.call_deferred()


func _frames(count: int = 5) -> void:
	for _i in range(count):
		await physics_frame
	await process_frame
	await process_frame


func _snap(filename: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("SKIP snapshot %s (headless)" % filename)
		return
	var abs_dir := ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	await RenderingServer.frame_post_draw
	var full_path := abs_dir.path_join(filename)
	var err := root.get_texture().get_image().save_png(full_path)
	print("Snapshot %s -> %s" % [filename, "OK" if err == OK else "ERR(%d)" % err])


func _run() -> void:
	root.size = Vector2i(1280, 720)

	# --- Part 1: Polling Unit 001 + Create Your Citizen Studio + Cast Diversity + Sunset Dusk ---
	SliceSession.clear()
	var world := SLICE_SCENE.instantiate()
	world.set(&"use_3d_unity_row_intro", false)
	root.add_child(world)
	await _frames(6)

	var ui := world.get_node("UILayer/SliceUI") as SliceUI
	var creator := world.get_node("CreatorLayer/CharacterCreatorOverlay") as CharacterCreatorOverlay
	var state: ElectionGameState = world.get(&"state")

	# 1. Create Your Citizen with Ankara Maroon Diamond + Festive Gele + Reading Glasses!
	(ui.get_node("%NewGameButton") as Button).pressed.emit()
	await _frames(4)
	(creator.get_node("%HeadwearNextButton") as Button).pressed.emit() # headtie
	(creator.get_node("%HeadwearNextButton") as Button).pressed.emit() # gele
	(creator.get_node("%EyewearNextButton") as Button).pressed.emit() # glasses
	await _frames(6)
	await _snap("01_creator_ankara_gele.png")

	# 2. Close-up of diverse Nigerian cast in Polling Unit 001 (Aunty Toyin, Uncle Segun, Bisi, Chidi, Mrs. Akinola)
	world.call(&"start_new_game")
	await _frames(4)
	var review_cam := Camera3D.new()
	review_cam.fov = 46.0
	world.add_child(review_cam)
	review_cam.global_position = Vector3(1.6, 1.55, 7.6)
	review_cam.look_at(Vector3(1.6, 1.15, 1.8))
	review_cam.current = true
	await _frames(6)
	await _snap("02_cast_diversity_closeup.png")

	# 3. Golden-amber Sunset Dusk + Phone Torchlights around Mrs. Akinola's table
	state.set_flag("accredited", true)
	state.record_secret_ballot(true)
	state.set_phase(GameStateScript.PHASE_AFTERMATH, "Speak with neighbours or head to the main gate.")
	world.get_node("IncidentDirector").sync_to_state(state)
	review_cam.global_position = Vector3(-0.6, 2.2, 6.2)
	review_cam.look_at(Vector3(4.2, 1.2, 0.2))
	await _frames(8)
	await _snap("03_dusk_sunset_torchlights.png")

	world.queue_free()
	await _frames(4)

	# --- Part 2: Playable 3D Unity Row Morning Street + Danfo + Keke + Street Football ---
	var unity := UNITY_SCENE.instantiate()
	root.add_child(unity)
	await _frames(8)
	await _snap("04_unity_row_gameplay.png")

	var street_cam := Camera3D.new()
	street_cam.fov = 50.0
	unity.add_child(street_cam)
	street_cam.global_position = Vector3(1.4, 2.8, 9.8)
	street_cam.look_at(Vector3(2.4, 1.1, -3.5))
	street_cam.current = true
	await _frames(6)
	await _snap("05_unity_row_danfo_keke.png")

	street_cam.global_position = Vector3(1.6, 1.8, 5.2)
	street_cam.look_at(Vector3(5.6, 1.2, 2.0))
	await _frames(6)
	await _snap("06_danfo_chidi_closeup.png")

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	unity.queue_free()
	await _frames(2)
	quit(0)
