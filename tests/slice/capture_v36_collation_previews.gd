extends SceneTree
## Windowed Iris Xe visual capture script for v36 National 37-State Results Collation Board.

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const BoardScript := preload("res://scripts/ui/national_collation_board.gd")
const BoardScene := preload("res://scenes/ui/national_collation_board.tscn")
const OUT_DIR := "res://docs/previews/slice_v36"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	get_root().size = Vector2i(1280, 720)
	await _wait_frames(4)

	var board := BoardScene.instantiate() as BoardScript
	root.add_child(board)
	await _wait_frames(4)

	# 1. Live Mid-Collation: 20 States Reporting (PT, CGM, FTP battling across zones!)
	var mid_tallies := {
		"lagos": {"cand_pt": 420, "cand_cgm": 210, "cand_ftp": 180},
		"ogun": {"cand_pt": 180, "cand_cgm": 110, "cand_ftp": 95},
		"oyo": {"cand_pt": 210, "cand_cgm": 240, "cand_ftp": 90},
		"abia": {"cand_pt": 310, "cand_cgm": 45, "cand_ftp": 60},
		"imo": {"cand_pt": 260, "cand_cgm": 70, "cand_ftp": 85},
		"enugu": {"cand_pt": 290, "cand_cgm": 55, "cand_ftp": 75},
		"anambra": {"cand_pt": 340, "cand_cgm": 40, "cand_ftp": 55},
		"rivers": {"cand_pt": 240, "cand_cgm": 120, "cand_ftp": 210},
		"delta": {"cand_pt": 170, "cand_cgm": 95, "cand_ftp": 185},
		"bayelsa": {"cand_pt": 95, "cand_cgm": 60, "cand_ftp": 130},
		"edo": {"cand_pt": 195, "cand_cgm": 115, "cand_ftp": 110},
		"fct_abuja": {"cand_pt": 220, "cand_cgm": 160, "cand_ftp": 120},
		"plateau": {"cand_pt": 190, "cand_cgm": 140, "cand_ftp": 80},
		"kwara": {"cand_pt": 90, "cand_cgm": 165, "cand_ftp": 85},
		"benue": {"cand_pt": 160, "cand_cgm": 160, "cand_ftp": 60},
		"kano": {"cand_pt": 120, "cand_cgm": 460, "cand_ftp": 190},
		"kaduna": {"cand_pt": 190, "cand_cgm": 240, "cand_ftp": 170},
		"sokoto": {"cand_pt": 70, "cand_cgm": 210, "cand_ftp": 150},
		"borno": {"cand_pt": 65, "cand_cgm": 180, "cand_ftp": 230},
		"adamawa": {"cand_pt": 125, "cand_cgm": 115, "cand_ftp": 185},
	}
	board.apply_tallies(mid_tallies, "LIVE CLOUD COLLATION")
	board.select_state("fct_abuja")
	await _wait_frames(4)
	await _save_shot("01_collation_live_in_progress_20_states.png")

	# 2. Constitutional Runoff Scenario (37/37 reported, PT leads popular vote but misses 24-state spread!)
	var runoff_tallies: Dictionary = {}
	var idx := 0
	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		if sid == "fct_abuja":
			runoff_tallies[sid] = {"cand_pt": 240, "cand_cgm": 180, "cand_ftp": 160}
		elif idx < 17:
			runoff_tallies[sid] = {"cand_pt": 520, "cand_cgm": 140, "cand_ftp": 110}
		elif idx < 28:
			runoff_tallies[sid] = {"cand_pt": 65, "cand_cgm": 260, "cand_ftp": 120}
		else:
			runoff_tallies[sid] = {"cand_pt": 55, "cand_cgm": 130, "cand_ftp": 250}
		idx += 1
	board.apply_tallies(runoff_tallies, "FINAL 37-STATE RETURNS")
	board.select_state("kano")
	await _wait_frames(4)
	await _save_shot("02_collation_constitutional_runoff_37_states.png")

	# 3. Constitutional President-Elect Declared (37/37 reported, PT wins popular vote + 27/24 states + FCT >= 25%!)
	var win_tallies: Dictionary = {}
	idx = 0
	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		if sid == "fct_abuja":
			win_tallies[sid] = {"cand_pt": 280, "cand_cgm": 170, "cand_ftp": 130}
		elif idx < 19:
			win_tallies[sid] = {"cand_pt": 340, "cand_cgm": 150, "cand_ftp": 120}
		elif idx < 28:
			win_tallies[sid] = {"cand_pt": 140, "cand_cgm": 210, "cand_ftp": 110}
		else:
			win_tallies[sid] = {"cand_pt": 85, "cand_cgm": 160, "cand_ftp": 240}
		idx += 1
	board.apply_tallies(win_tallies, "FINAL 37-STATE RETURNS")
	board.select_state("lagos")
	await _wait_frames(4)
	await _save_shot("03_collation_president_elect_sec134_met.png")

	board.queue_free()
	await _wait_frames(2)
	print("Saved v36 National Collation Board preview screenshots to %s" % OUT_DIR)
	quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))
