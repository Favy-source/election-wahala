extends SceneTree
## Automated verification suite for v36: National Multi-State Election Finale & 37-State Collation Board.

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const EngineScript := preload("res://scripts/multiplayer/national_collation_engine.gd")
const BoardScript := preload("res://scripts/ui/national_collation_board.gd")
const BoardScene := preload("res://scenes/ui/national_collation_board.tscn")
const RoomScene := preload("res://scenes/world/multiplayer_election_room.tscn")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")

var _checks: int = 0
var _failures: int = 0


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		printerr("[FAIL] %s" % msg)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_section_134_constitutional_math()
	await _test_ui_and_multiplayer_wiring()
	print("v36 National 37-State Results Collation checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_section_134_constitutional_math() -> void:
	# 1. Empty -> awaiting_returns
	var r0 := EngineScript.collate_national({})
	_check(String(r0.verdict_code) == "awaiting_returns", "Empty national tallies report awaiting_returns")
	_check(int(r0.total_regions) == 37 and int(r0.reporting_regions) == 0, "Total regions == 37, reporting == 0")

	# 2. Partial returns -> collation_in_progress + tie state handling
	var partial := {
		"lagos": {"cand_pt": 60, "cand_cgm": 30, "cand_ftp": 10},
		"fct_abuja": {"cand_pt": 50, "cand_cgm": 50, "cand_ftp": 0},
		"kano": {"cand_pt": 10, "cand_cgm": 70, "cand_ftp": 20},
	}
	var r1 := EngineScript.collate_national(partial)
	_check(String(r1.verdict_code) == "collation_in_progress", "Partial returns report collation_in_progress")
	_check(int(r1.reporting_regions) == 3 and int(r1.grand_total_votes) == 300, "3 regions reporting, 300 grand total votes")
	_check(String((r1.states["lagos"] as Dictionary).winner_id) == "cand_pt", "Lagos winner is PT")
	_check(String((r1.states["fct_abuja"] as Dictionary).winner_id) == "tie", "FCT Abuja 50-50 reports tie")
	_check(((r1.states["fct_abuja"] as Dictionary).spread_25_ids as Array).has("cand_pt") and ((r1.states["fct_abuja"] as Dictionary).spread_25_ids as Array).has("cand_cgm"), "Both tied parties earn >=25% credit in FCT Abuja")

	# 3. Constitutional Runoff: PT wins popular vote massively in 15 states, <25% in remaining 21 states -> runoff_required!
	var runoff_tallies: Dictionary = {}
	var idx := 0
	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		if sid == "fct_abuja":
			runoff_tallies[sid] = {"cand_pt": 40, "cand_cgm": 30, "cand_ftp": 30}
		elif idx < 15:
			runoff_tallies[sid] = {"cand_pt": 900, "cand_cgm": 60, "cand_ftp": 40}
		else:
			runoff_tallies[sid] = {"cand_pt": 15, "cand_cgm": 55, "cand_ftp": 30}
		idx += 1
	var r_runoff := EngineScript.collate_national(runoff_tallies)
	_check(String(r_runoff.verdict_code) == "runoff_required", "Popular-vote leader with only 15/24 states >=25% triggers runoff_required")
	var pt_row: Dictionary = r_runoff.leaderboard[0]
	_check(String(pt_row.id) == "cand_pt" and int(pt_row.states_25_count) == 15, "PT leads popular vote with exactly 15 states >=25%")

	# 4. Constitutional FCT Check: PT gets >=25% in 26/36 states & wins popular vote, but only 15% in FCT -> runoff_required!
	var no_fct_tallies: Dictionary = {}
	idx = 0
	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		if sid == "fct_abuja":
			no_fct_tallies[sid] = {"cand_pt": 15, "cand_cgm": 50, "cand_ftp": 35}
		elif idx < 26:
			no_fct_tallies[sid] = {"cand_pt": 60, "cand_cgm": 25, "cand_ftp": 15}
		else:
			no_fct_tallies[sid] = {"cand_pt": 10, "cand_cgm": 50, "cand_ftp": 40}
		idx += 1
	var r_nofct := EngineScript.collate_national(no_fct_tallies)
	_check(String(r_nofct.verdict_code) == "runoff_required", "26/36 states >=25% without FCT >=25% triggers runoff_required under Sec. 134(2)")

	# 5. Constitutional Winner Declared: PT wins popular vote + >=25% in 26/36 states + >=25% in FCT Abuja!
	var win_tallies := no_fct_tallies.duplicate(true)
	win_tallies["fct_abuja"] = {"cand_pt": 42, "cand_cgm": 34, "cand_ftp": 24}
	var r_win := EngineScript.collate_national(win_tallies)
	_check(String(r_win.verdict_code) == "winner_declared", "Popular lead + 26/24 states >=25% + FCT >=25% declares constitutional winner!")
	_check(String(r_win.winner_party_id) == "cand_pt", "Declared constitutional winner is PT")


func _test_ui_and_multiplayer_wiring() -> void:
	SliceSession.clear()
	SliceSession.clear_national_tallies()

	# Board UI standalone check
	var board := BoardScene.instantiate() as BoardScript
	root.add_child(board)
	await process_frame
	var rep := board.apply_tallies({
		"lagos": {"cand_pt": 12, "cand_cgm": 5, "cand_ftp": 3},
		"yobe": {"cand_pt": 2, "cand_cgm": 9, "cand_ftp": 4},
	}, "TEST COLLATION")
	_check(int(rep.reporting_regions) == 2 and int(rep.grand_total_votes) == 35, "NationalCollationBoard computes live 2-state tally cleanly")
	board.select_state("yobe")
	_check(board.selected_state_id == "yobe", "Clicking/selecting Yobe updates state inspector")
	board.queue_free()
	await process_frame

	# World Map -> National Collation Board button wiring
	var wm := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(wm)
	await process_frame
	wm.open_national_collation()
	await process_frame
	_check(wm.collation_board != null and wm.collation_board.visible, "NigeriaWorldMap opens NationalCollationBoard cleanly")
	wm.queue_free()
	await process_frame

	# Multiplayer Election Room live ballot -> SliceSession -> NationalCollationBoard wiring
	SliceSession.clear_national_tallies()
	var mp := RoomScene.instantiate()
	root.add_child(mp)
	await process_frame
	await process_frame
	mp.select_state_arena("kano", true)
	await process_frame
	var auth_path := "user://test_v36_collation_accounts.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(auth_path))
	mp.auth_service = AuthService.new(auth_path)
	mp.sign_up_local("amina_kano", "amina@kano.ng", "kanoPass1")
	mp.host_authenticated_room(49788, true)
	await process_frame
	mp.cast_in_world_ballot("cand_cgm")
	await process_frame
	_check(int((SliceSession.national_state_tallies.get("kano", {}) as Dictionary).get("cand_cgm", 0)) == 1, "Casting secret ballot in Kano records +1 CGM into National Collation")
	mp.open_national_collation()
	await process_frame
	_check(mp.collation_open and mp.collation_board.visible, "MultiplayerElectionRoom opens NationalCollationBoard cleanly")
	_check(int(mp.collation_board.current_report.get("grand_total_votes", 0)) >= 1, "Multiplayer NationalCollationBoard displays live Kano vote")
	mp.close_national_collation()
	_check(not mp.collation_open and not mp.collation_board.visible, "MultiplayerElectionRoom closes NationalCollationBoard cleanly")
	mp.leave_room()
	mp.queue_free()
	await process_frame
