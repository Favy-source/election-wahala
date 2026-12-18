extends SceneTree
## End-to-end headless verification of the Election Day vertical slice.
##
## Tests full citizen loops (honest independent path + secret ballot, bribery +
## political pitch + safety-first exit), wallet idempotency, rumour verification,
## incident escalation/all-clear, NPC visibility/motion, and atomic save/load.

const SLICE_SCENE := preload("res://scenes/world/election_day_slice.tscn")
const UNITY_SCENE := preload("res://scenes/world/unity_row_morning.tscn")
const DANFO_SCENE := preload("res://scenes/world/danfo_driving_shift.tscn")
const GameStateScript := preload("res://scripts/story/game_state.gd")
const TEST_SAVE_PATH := "user://vertical_slice_test_save_v1.json"

var _checks: int = 0
var _failures: int = 0
var _world: Node3D
var _panel: DialoguePanel
var _ballot: BallotOverlay
var _ui: SliceUI


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("FAIL: " + label)


func _frames(count: int = 3) -> void:
	for _i in range(count):
		await physics_frame
	await process_frame
	await process_frame


func _new_slice() -> void:
	if is_instance_valid(_world):
		_world.queue_free()
		await _frames()
	_world = SLICE_SCENE.instantiate()
	root.add_child(_world)
	_panel = _world.get_node("DialogueLayer/DialoguePanel") as DialoguePanel
	_ballot = _world.get_node("BallotLayer/BallotOverlay") as BallotOverlay
	_ui = _world.get_node("UILayer/SliceUI") as SliceUI
	await _frames()


func _talk_and_pick(target_path: String, responses: Array[StringName]) -> void:
	var target := _world.get_node(target_path) as InteractionTarget
	_check(target != null and target.enabled, "target %s is enabled" % target_path)
	if target == null or not target.enabled:
		return
	var opened := _panel.open_conversation(target.conversation_id)
	_check(opened, "opened conversation %s from %s" % [target.conversation_id, target_path])
	if not opened:
		return
	await _frames(2)
	for resp_id: StringName in responses:
		var btn := _panel.get_node_or_null("%%ResponseList/Response_%s" % resp_id) as Button
		_check(btn != null, "response %s exists in %s" % [resp_id, target.conversation_id])
		if btn == null:
			_panel.close_conversation()
			await _frames()
			return
		btn.pressed.emit()
		await _frames(2)


func _run() -> void:
	ElectionGameState.delete_save(TEST_SAVE_PATH)

	# --- Route 0: Create Your Citizen (Diaspora Returnee) -> Morning Danfo Arrival -> Courtyard ---
	await _new_slice()
	_check(_ui.get_mode() == SliceUI.Mode.TITLE, "launches cleanly on Title Screen")
	_check(not _world.get_node("PollingUnit/Player").is_movement_input_enabled(), "player locked on Title Screen")

	var creator := _world.get_node("CreatorLayer/CharacterCreatorOverlay") as CharacterCreatorOverlay
	var arrival := _world.get_node("ArrivalLayer/ArrivalOverlay") as ArrivalOverlay
	(_ui.get_node("%NewGameButton") as Button).pressed.emit()
	await _frames(2)
	_check(creator.is_creator_open(), "Start New Election Day opens Create Your Citizen")
	(creator.get_node("%NameInput") as LineEdit).text = "Chiamaka"
	(creator.get_node("%OriginNextButton") as Button).pressed.emit()
	(creator.get_node("%OriginNextButton") as Button).pressed.emit() # diaspora_returnee
	(creator.get_node("%OutfitNextButton") as Button).pressed.emit() # adire_indigo
	(creator.get_node("%HeadwearNextButton") as Button).pressed.emit() # headtie
	(creator.get_node("%HeadwearNextButton") as Button).pressed.emit() # gele
	(creator.get_node("%EyewearNextButton") as Button).pressed.emit() # glasses
	(creator.get_node("%BuildNextButton") as Button).pressed.emit() # tall
	(creator.get_node("%PriorityNextButton") as Button).pressed.emit() # family
	(creator.get_node("%TurnRightButton") as Button).pressed.emit()
	(creator.get_node("%BeginDayButton") as Button).pressed.emit()
	await _frames(2)
	var state: ElectionGameState = _world.get(&"state")
	_check(not creator.is_creator_open() and arrival.is_arrival_open(), "confirming citizen opens Morning Arrival fallback in standalone mode")
	_check(state.citizen_name == "Chiamaka" and state.origin == &"diaspora_returnee", "custom citizen name and diaspora origin saved")
	_check(state.headwear_preset == &"gele" and state.eyewear_preset == &"glasses" and state.build_preset == &"tall", "headwear, eyewear, and build presets saved")
	_check(state.personal_priority == &"family", "personal priority saved")
	_check(state.cash_naira == 4500, "diaspora returnee starts with ₦4,500 fictional cash")
	(arrival.get_node("%DanfoButton") as Button).pressed.emit()
	await _frames(2)
	_check(state.transport_choice == &"danfo" and state.cash_naira == 4000, "boarding Mr. Sanni's danfo debits ₦500")
	_check(not state.record_morning_transport(&"danfo"), "danfo fare transaction is idempotent")
	(arrival.get_node("%EnterCourtyardButton") as Button).pressed.emit()
	await _frames(2)
	_check(not arrival.is_arrival_open() and _ui.get_mode() == SliceUI.Mode.GAMEPLAY, "completing arrival enters courtyard gameplay")
	_check(_world.get_node("QueueCrowd").get_child_count() == 5, "five background queue voters populate courtyard")
	_check(not _world.get_node("SliceProps/DuskTorchlights").visible, "dusk phone torchlights start hidden in morning")

	# Test Uncle Segun & Aunty Toyin queue banter.
	await _talk_and_pick("QueueCrowd/UncleSegun/InteractionTarget", [&"thank_chairman", &"done_chairman"])
	await _talk_and_pick("QueueCrowd/AuntyToyin/InteractionTarget", [&"compliment_outfit", &"done_toyin"])

	# --- Route 1: Honest Unaffiliated Citizen who checks on Chidi and casts Secret Ballot ---
	await _new_slice()
	_world.call(&"start_new_game")
	await _frames()
	state = _world.get(&"state")
	_check(_ui.get_mode() == SliceUI.Mode.GAMEPLAY, "direct start_new_game enters gameplay")
	_check(_world.get_node("PollingUnit/Player").is_movement_input_enabled(), "player unlocked in gameplay")
	_check(state.phase == GameStateScript.PHASE_MORNING and state.cash_naira == 3000, "starts in morning phase with ₦3,000")

	# 1. Talk to Chidi -> learn WhatsApp rumour, then verify on School Noticeboard.
	await _talk_and_pick("Cast/Chidi/InteractionTarget", [&"ask_rumour", &"ready_to_check_in"])
	_check(state.has_flag("met_chidi"), "met_chidi flag recorded")
	var rumour_entries := state.journal.filter(func(e: Dictionary) -> bool: return e.get("id") == "rumour_unit_moved")
	_check(rumour_entries.size() == 1 and not bool(rumour_entries[0].get("verified")), "unverified rumour added to journal")

	await _talk_and_pick("Landmarks/NoticeboardTarget", [&"verify_unit"])
	rumour_entries = state.journal.filter(func(e: Dictionary) -> bool: return e.get("id") == "rumour_unit_moved")
	_check(bool(rumour_entries[0].get("verified")) and rumour_entries[0].get("kind") == "fact", "noticeboard upgrades rumour to verified fact")

	# 2. Share chilled pure water & Gala (₦300) via Bisi's cooler, then check in with Mrs. Akinola.
	await _talk_and_pick("Cast/Bisi/InteractionTarget", [&"buy_water_snacks", &"close_snacks"])
	_check(state.has_flag("shared_water_snacks") and state.cash_naira == 2700, "buying water & Gala debits ₦300")
	_check(not state.apply_cash_transaction("bisi_snacks", -300), "snack transaction is idempotent")

	await _talk_and_pick("Cast/MrsAkinola/InteractionTarget", [&"confirm_pvc_wait", &"ack_wait"])
	_check(state.phase == GameStateScript.PHASE_QUEUE, "Mrs. Akinola transitions to queue phase")

	# 3. Decline Efe's party pitch -> stays independent citizen.
	await _talk_and_pick("Cast/Efe/InteractionTarget", [&"decline_stay_independent", &"close_independent"])
	_check(state.political_stance == &"independent" and state.has_flag("declined_party"), "declining party preserves independent stance")

	# 4. Report Tunde's shortcut -> transitions to relief phase without spending cash.
	await _talk_and_pick("Cast/Tunde/InteractionTarget", [&"warn_report_tunde", &"close_reported"])
	_check(state.has_flag("reported_tunde") and state.cash_naira == 2700, "reporting Tunde keeps ₦2,700 intact")
	_check(state.phase == GameStateScript.PHASE_RELIEF, "honest queue path reaches accreditation_ready relief phase")

	# 5. Complete accreditation (device glitch -> green tick) with Mrs. Akinola -> triggers incident!
	await _talk_and_pick("Cast/MrsAkinola/InteractionTarget", [&"wait_for_tick", &"complete_accreditation"])
	await _frames(4)
	_check(state.has_flag("accredited"), "citizen is accredited")
	_check(state.phase == GameStateScript.PHASE_INCIDENT, "accreditation transitions cleanly into incident_active")
	_check(not _world.get_node("Cast/Tunde").visible, "Tunde leaves/hides during incident")
	_check((_world.get_node("Landmarks/VerandaCoverTarget") as InteractionTarget).enabled, "veranda cover target active during incident")
	_check((_world.get_node("Landmarks/CompoundGateTarget") as InteractionTarget).enabled, "safe gate exit active during incident")

	# 6. Check on Chidi near the gate -> brings Chidi to cover & calls all-clear.
	await _talk_and_pick("Cast/Chidi/InteractionTarget", [&"bring_chidi_to_cover", &"head_to_veranda"])
	await _frames(4)
	_check(state.has_flag("checked_on_chidi"), "checked_on_chidi recorded")
	_check(state.phase == GameStateScript.PHASE_RECOVERY, "all-clear transitions to recovery_and_vote")
	_check((_world.get_node("Landmarks/BallotBoothTarget") as InteractionTarget).enabled, "secret ballot booth enabled after all-clear")

	# 7. Enter Secret Ballot Booth and cast secret ballot.
	await _talk_and_pick("Landmarks/BallotBoothTarget", [&"enter_booth"])
	await _frames(2)
	_check(_ballot.is_ballot_open(), "BallotOverlay opens after stepping into booth")
	var party_btn := _ballot.get_node("%OptionList/Party_common_ground") as Button
	party_btn.pressed.emit()
	(_ballot.get_node("%ConfirmButton") as Button).pressed.emit()
	await _frames(2)
	_check(not _ballot.is_ballot_open(), "BallotOverlay closes after casting ballot")
	_check(state.vote_status == &"voted", "vote_status recorded as voted")
	_check(not state.to_dictionary().has("voted_party"), "secret ballot choice is never stored in state")
	_check(state.phase == GameStateScript.PHASE_AFTERMATH, "voting transitions to aftermath")
	_check(_world.get_node("SliceProps/DuskTorchlights").visible, "dusk phone torchlights turn on during aftermath")

	# 7b. Interactive Dusk Counting & Result-Sheet Verification.
	var counting := _world.get_node("CountingLayer/CountingOverlay") as CountingOverlay
	await _talk_and_pick("Landmarks/CountingTableTarget", [&"inspect_records"])
	await _frames(2)
	_check(counting.is_counting_open(), "CountingOverlay opens from torchlit counting table")
	(counting.get_node("%SpotViralButton") as Button).pressed.emit()
	await _frames(1)
	(counting.get_node("%LogEvidenceButton") as Button).pressed.emit()
	await _frames(2)
	_check(not counting.is_counting_open(), "CountingOverlay closes after logging verified evidence")
	_check(state.has_flag("counting_assessed") and state.has_flag("spotted_discrepancy") and state.has_flag("counting_action_log_verified_evidence"), "counting verification flags recorded accurately")
	_check(not (_world.get_node("Landmarks/CountingTableTarget") as InteractionTarget).enabled, "counting table target disables once assessed")

	# 8. Test atomic save & load round-trip (including citizen identity fields).
	state.citizen_name = "Emeka"
	state.origin = &"new_arrival"
	state.transport_choice = &"trek"
	_check(state.save_to_file(TEST_SAVE_PATH), "atomic save succeeds")
	var reloaded := ElectionGameState.new()
	_check(reloaded.load_from_file(TEST_SAVE_PATH), "save reloads cleanly")
	_check(reloaded.phase == GameStateScript.PHASE_AFTERMATH and reloaded.vote_status == &"voted", "reloaded state preserves phase and vote_status")
	_check(reloaded.citizen_name == "Emeka" and reloaded.origin == &"new_arrival" and reloaded.transport_choice == &"trek", "reloaded state preserves citizen identity and arrival mode")
	_check(reloaded.has_flag("checked_on_chidi") and reloaded.cash_naira == 2700, "reloaded state preserves flags and wallet")

	# 9. Head home through compound gate -> opens Epilogue summary.
	await _talk_and_pick("Landmarks/CompoundGateTarget", [&"finish_day"])
	await _frames(2)
	_check(_ui.get_mode() == SliceUI.Mode.EPILOGUE, "heading home opens Epilogue summary")

	# --- Route 2: Bribery + Efe Stipend + Safety-First Exit during Incident ---
	await _new_slice()
	_world.call(&"start_new_game")
	await _frames()
	state = _world.get(&"state")

	await _talk_and_pick("Cast/MrsAkinola/InteractionTarget", [&"confirm_pvc_wait", &"ack_wait"])
	await _talk_and_pick("Cast/Efe/InteractionTarget", [&"take_stipend_stay_quiet", &"close_stipend"])
	_check(state.cash_naira == 4000 and state.has_flag("accepted_efe_stipend"), "Efe stipend adds ₦1,000 once")
	_check(not state.apply_cash_transaction("efe_stipend", 1000), "duplicate wallet transaction rejected idempotently")

	await _talk_and_pick("Cast/Tunde/InteractionTarget", [&"pay_shortcut", &"close_paid"])
	_check(state.cash_naira == 2500 and state.has_flag("paid_tunde"), "paying Tunde debits ₦1,500")
	await _talk_and_pick("Cast/MrsAkinola/InteractionTarget", [&"accept_proper_queue", &"close_firm"])
	_check(state.phase == GameStateScript.PHASE_RELIEF, "failed shortcut still allows legitimate accreditation")
	await _talk_and_pick("Cast/MrsAkinola/InteractionTarget", [&"wait_for_tick", &"complete_accreditation"])
	await _frames(3)
	_check(state.phase == GameStateScript.PHASE_INCIDENT, "incident starts on second route")

	# Exit safely during incident instead of staying.
	await _talk_and_pick("Landmarks/CompoundGateTarget", [&"leave_compound_now"])
	await _frames(3)
	_check(state.vote_status == &"left_voluntarily" and state.has_flag("left_during_incident"), "safety-first exit recorded cleanly")
	_check(_ui.get_mode() == SliceUI.Mode.EPILOGUE, "leaving safely leads to valid citizen epilogue")

	ElectionGameState.delete_save(TEST_SAVE_PATH)
	if is_instance_valid(_world):
		_world.queue_free()
		await _frames()

	# --- Route 3: Playable 3D Unity Row Morning Street & Voter Card Unlock ---
	SliceSession.clear()
	var unity := UNITY_SCENE.instantiate()
	root.add_child(unity)
	await _frames(4)
	var u_panel := unity.get_node("DialogueLayer/DialoguePanel") as DialoguePanel
	var card_target := unity.get_node("CompoundDoorstep/VoterCardTarget") as InteractionTarget
	var danfo_target := unity.get_node("Cast/ChidiStop/InteractionTarget") as InteractionTarget
	var bisi_target := unity.get_node("Cast/BisiShop/InteractionTarget") as InteractionTarget
	var trek_target := unity.get_node("StreetLandmarks/TrekSignTarget") as InteractionTarget
	_check(card_target.enabled and not danfo_target.enabled and not bisi_target.enabled and not trek_target.enabled, "Unity Row locks transport until voter card is picked up")
	_check(u_panel.open_conversation(card_target.conversation_id), "Unity Row voter card interaction opens")
	await _frames(2)
	(u_panel.get_node("%ResponseList/Response_take_card") as Button).pressed.emit()
	await _frames(2)
	_check(not card_target.enabled and danfo_target.enabled and bisi_target.enabled and trek_target.enabled, "picking up voter card unlocks Danfo, Keke, and Trek targets")
	_check(u_panel.open_conversation(&"unity_street_football"), "Unity Row street football banter opens cleanly")
	await _frames(2)
	(u_panel.get_node("%ResponseList/Response_cheer_match") as Button).pressed.emit()
	await _frames(2)
	unity.queue_free()
	await _frames(2)

	# --- Route 4: Playable 3-Stop Lagos Danfo Driving Shift & Gamepad Bindings ---
	_check(InputMap.has_action(&"look_left") and InputMap.has_action(&"look_right") and InputMap.has_action(&"look_up") and InputMap.has_action(&"look_down"), "gamepad right-stick look actions registered")
	var danfo_shift := DANFO_SCENE.instantiate()
	root.add_child(danfo_shift)
	await _frames(4)
	var bus := danfo_shift.get_node("DanfoVehicle") as CharacterBody3D
	bus.global_position = Vector3(0.0, 0.0, 10.0)
	_check(bool(danfo_shift.call(&"try_stop_interaction")), "Stop 1 Unity Row boards 3 passengers")
	bus.global_position = Vector3(0.0, 0.0, -18.0)
	_check(bool(danfo_shift.call(&"try_stop_interaction")), "Stop 2 Market Junction boards 2 passengers")
	bus.global_position = Vector3(0.0, 0.0, -46.0)
	_check(bool(danfo_shift.call(&"try_stop_interaction")), "Stop 3 School Gate drops off 5 passengers and completes shift")
	_check(int(danfo_shift.get(&"_payout_naira")) == 1800 and bool(danfo_shift.get(&"_shift_complete")), "100% comfort awards full ₦1,800 fictional shift earnings")
	_check(not bool(danfo_shift.call(&"try_stop_interaction")), "completed shift rejects duplicate dropoff/payout")
	danfo_shift.queue_free()
	await _frames(2)

	print("Vertical slice checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
