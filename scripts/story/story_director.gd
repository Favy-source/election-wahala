class_name StoryDirector
extends Node
## Bridges DialoguePanel signals and world InteractionTargets with ElectionGameState.
##
## DialoguePanel stays completely pure (Contract v1). This director listens to
## response_selected and conversation_closed, applies state mutations, and
## updates each NPC/prop's active conversation_id and availability.

signal incident_triggered
signal all_clear_triggered
signal ballot_booth_requested
signal counting_table_requested
signal epilogue_requested
signal npc_move_requested(npc_id: StringName, waypoint_name: StringName)

const GameStateScript := preload("res://scripts/story/game_state.gd")

var state: ElectionGameState
var _panel: Node
var _targets: Dictionary = {} # StringName -> InteractionTarget
var _pending_incident: bool = false
var _pending_ballot: bool = false
var _pending_counting: bool = false
var _pending_epilogue: bool = false
var _pending_all_clear: bool = false


func setup(game_state: ElectionGameState, dialogue_panel: Node) -> void:
	state = game_state
	_panel = dialogue_panel
	if is_instance_valid(_panel):
		if not _panel.is_connected(&"response_selected", _on_response_selected):
			_panel.connect(&"response_selected", _on_response_selected)
		if not _panel.is_connected(&"conversation_closed", _on_conversation_closed):
			_panel.connect(&"conversation_closed", _on_conversation_closed)
	if not state.state_changed.is_connected(refresh_targets):
		state.state_changed.connect(refresh_targets)
	refresh_targets()


func register_target(target_key: StringName, target: InteractionTarget) -> void:
	_targets[target_key] = target
	refresh_targets()


func refresh_targets() -> void:
	if state == null:
		return

	# Mrs. Akinola (Presiding Officer)
	_set_target(&"mrs_akinola", _akinola_conversation(), "Mrs. Akinola (Presiding Officer)", state.phase != GameStateScript.PHASE_INCIDENT)

	# Chidi (Conductor / Companion)
	var chidi_label := "Chidi (Neighbour)"
	if state.phase == GameStateScript.PHASE_INCIDENT and not state.has_flag("checked_on_chidi"):
		chidi_label = "Chidi — Check if he is okay!"
	_set_target(&"chidi", _chidi_conversation(), chidi_label, true)

	# Bisi (Tailor / Neighbour)
	_set_target(&"bisi", _bisi_conversation(), "Bisi (Tailor & Neighbour)", state.phase != GameStateScript.PHASE_INCIDENT or state.has_flag("took_cover"))

	# Tunde "Chairman" (Shortcut Intermediary)
	var tunde_visible := state.phase in [GameStateScript.PHASE_MORNING, GameStateScript.PHASE_QUEUE, GameStateScript.PHASE_RELIEF]
	_set_target(&"tunde", _tunde_conversation(), "Tunde 'Chairman'", tunde_visible)

	# Efe (Local Party Organiser — optional path)
	var efe_visible := state.phase != GameStateScript.PHASE_INCIDENT
	_set_target(&"efe", _efe_conversation(), "Efe (Ward Organiser)", efe_visible)

	# School Noticeboard (Verify rumours)
	_set_target(&"noticeboard", &"slice_noticeboard", "School Noticeboard", true)

	# Ballot Booth (Available once accredited in recovery phase, before voting)
	var can_vote := (
		state.phase == GameStateScript.PHASE_RECOVERY
		and state.has_flag("accredited")
		and state.vote_status == &"not_voted"
	)
	_set_target(&"ballot_booth", &"slice_ballot_booth", "Secret Ballot Booth", can_vote)

	# Torchlit Counting Table (Available in aftermath until assessed)
	var can_verify_count := (
		state.phase == GameStateScript.PHASE_AFTERMATH
		and not state.has_flag("counting_assessed")
		and not state.has_flag("left_during_incident")
	)
	_set_target(&"counting_table", &"slice_counting_table", "Inspect Torchlit Counting Sheet", can_verify_count)

	# Veranda Shelter (Active during incident)
	var can_shelter := state.phase == GameStateScript.PHASE_INCIDENT and not state.has_flag("took_cover")
	_set_target(&"veranda_cover", &"slice_veranda_cover", "Take Cover Under Veranda", can_shelter)

	# Compound Exit Gate (Leave during incident OR finish day during aftermath)
	var gate_enabled := state.phase == GameStateScript.PHASE_INCIDENT or state.phase == GameStateScript.PHASE_AFTERMATH
	var gate_conv := &"slice_gate_leave_incident" if state.phase == GameStateScript.PHASE_INCIDENT else &"slice_gate_go_home"
	var gate_label := "Exit Compound Safely" if state.phase == GameStateScript.PHASE_INCIDENT else "Head Home (Finish Day)"
	_set_target(&"compound_gate", gate_conv, gate_label, gate_enabled)


func _set_target(key: StringName, conv_id: StringName, label: String, enabled: bool) -> void:
	var target: InteractionTarget = _targets.get(key)
	if not is_instance_valid(target):
		return
	target.conversation_id = conv_id
	target.display_name = label
	target.enabled = enabled and conv_id != &""


func _akinola_conversation() -> StringName:
	match state.phase:
		GameStateScript.PHASE_MORNING:
			return &"slice_akinola_morning"
		GameStateScript.PHASE_QUEUE:
			if state.has_flag("paid_tunde"):
				return &"slice_akinola_queue_bribe"
			return &"slice_akinola_queue"
		GameStateScript.PHASE_RELIEF:
			return &"slice_akinola_accreditation"
		GameStateScript.PHASE_RECOVERY:
			if state.vote_status != &"not_voted":
				return &"slice_akinola_aftermath"
			return &"slice_akinola_recovery"
		GameStateScript.PHASE_AFTERMATH:
			return &"slice_akinola_aftermath"
		_:
			return &""


func _chidi_conversation() -> StringName:
	match state.phase:
		GameStateScript.PHASE_MORNING:
			return &"slice_chidi_morning"
		GameStateScript.PHASE_QUEUE, GameStateScript.PHASE_RELIEF:
			return &"slice_chidi_queue"
		GameStateScript.PHASE_INCIDENT:
			if state.has_flag("checked_on_chidi"):
				return &"slice_chidi_incident_safe"
			return &"slice_chidi_incident"
		GameStateScript.PHASE_RECOVERY, GameStateScript.PHASE_AFTERMATH:
			return &"slice_chidi_aftermath"
		_:
			return &"slice_chidi_morning"


func _bisi_conversation() -> StringName:
	match state.phase:
		GameStateScript.PHASE_MORNING, GameStateScript.PHASE_QUEUE, GameStateScript.PHASE_RELIEF:
			return &"slice_bisi_morning"
		GameStateScript.PHASE_INCIDENT:
			return &"slice_bisi_incident"
		GameStateScript.PHASE_RECOVERY, GameStateScript.PHASE_AFTERMATH:
			return &"slice_bisi_aftermath"
		_:
			return &"slice_bisi_morning"


func _tunde_conversation() -> StringName:
	if state.has_flag("paid_tunde") or state.has_flag("refused_tunde") or state.has_flag("reported_tunde"):
		return &"slice_tunde_resolved"
	return &"slice_tunde_offer"


func _efe_conversation() -> StringName:
	if state.phase == GameStateScript.PHASE_AFTERMATH or state.phase == GameStateScript.PHASE_RECOVERY:
		return &"slice_efe_aftermath"
	if state.has_flag("joined_party_meeting") or state.has_flag("declined_party"):
		return &"slice_efe_followup"
	return &"slice_efe_offer"


func _on_response_selected(conversation_id: StringName, node_id: StringName, response_id: StringName) -> void:
	if state == null:
		return

	match conversation_id:
		&"slice_chidi_morning":
			state.set_flag("met_chidi", true)
			if response_id == &"ask_rumour":
				state.add_journal_entry(
					"rumour_unit_moved",
					"rumour",
					"Rumour: Unit 001 Moved?",
					"Chidi heard someone on WhatsApp claiming Unit 001 moved to the market junction. Check the school noticeboard or ask Mrs. Akinola to verify.",
					false
				)
				state.post_notification("Journal updated: Unverified rumour recorded (press J).")
			elif response_id == &"ready_to_check_in":
				state.adjust_relationship("chidi", 1, "Met up early in the queue at Unit 001.")
				if state.phase == GameStateScript.PHASE_MORNING:
					state.set_objective("Check in with Mrs. Akinola at the canopy table or verify the noticeboard.")

		&"slice_noticeboard":
			state.set_flag("read_noticeboard", true)
			if response_id == &"verify_unit":
				state.set_flag("verified_queue_rumour", true)
				state.add_journal_entry(
					"rumour_unit_moved",
					"fact",
					"Verified: Unit 001 Is Open Here",
					"The posted official school notice confirms Polling Unit 001 is right here in the courtyard — the WhatsApp rumour was false.",
					true
				)
				state.post_notification("Fact verified: Polling Unit 001 has NOT moved.")

		&"slice_bisi_morning":
			state.set_flag("met_bisi", true)
			if response_id == &"encourage_bisi":
				state.adjust_relationship("bisi", 1, "Checked on her shop plans and stood by her in the morning heat.")
			elif response_id == &"buy_water_snacks":
				if state.apply_cash_transaction("bisi_snacks", -300):
					state.set_flag("shared_water_snacks", true)
					state.adjust_relationship("bisi", 1, "Bought chilled pure water and Gala from her cooler.")
					state.adjust_relationship("chidi", 1, "Shared cold pure water and Gala in the morning heat.")
					state.adjust_relationship("mrs_akinola", 1, "Passed a cold sachet of water to the table during setup.")
					state.add_journal_entry(
						"shared_water_snacks",
						"event",
						"Shared Pure Water & Gala (₦300)",
						"You picked up chilled pure water and Gala from Bisi's cooler to share with Chidi and Mrs. Akinola.",
						true
					)
					state.post_notification("Spent ₦300 on chilled water & Gala. Remaining cash: ₦%d." % state.cash_naira)
				else:
					state.post_notification("Already picked up water & Gala (or insufficient cash).")
			elif response_id == &"ask_about_efe":
				state.add_journal_entry(
					"bisi_party_warning",
					"fact",
					"Bisi on Campaign Offers",
					"Bisi warned that Efe's group offered her a big shirt order with strings attached — staying independent is always an option.",
					true
				)

		&"slice_akinola_morning":
			state.set_flag("met_akinola", true)
			if response_id == &"confirm_pvc_wait":
				state.add_journal_entry(
					"pvc_queue_started",
					"fact",
					"Voter Card Checked — Queue Delayed",
					"Mrs. Akinola confirmed your name is on the Unit 001 register, but accreditation materials are taking a few minutes to sort.",
					true
				)
				state.set_phase(
					GameStateScript.PHASE_QUEUE,
					"Wait for accreditation to open — speak with Tunde, Efe, or Bisi, or check back with Mrs. Akinola."
				)
				state.post_notification("Queue open: talk to people around the courtyard while accreditation sets up.")
			elif response_id == &"ask_about_rumour":
				state.set_flag("verified_queue_rumour", true)
				state.add_journal_entry(
					"rumour_unit_moved",
					"fact",
					"Verified: Unit 001 Is Open Here",
					"Mrs. Akinola confirmed Unit 001 is open right here — ignore the market-junction rumour.",
					true
				)

		&"slice_tunde_offer":
			state.set_flag("tunde_offered", true)
			if response_id == &"pay_shortcut":
				if state.apply_cash_transaction("tunde_shortcut", -1500):
					state.set_flag("paid_tunde", true)
					state.adjust_relationship("tunde", 1, "Paid him ₦1,500 to try skipping the queue.")
					state.add_journal_entry(
						"tunde_bribe",
						"event",
						"Paid ₦1,500 for an Unofficial Shortcut",
						"Tunde took ₦1,500 and promised to get you accredited ahead of everyone else. Approach Mrs. Akinola to see if it holds up.",
						true
					)
					state.post_notification("Spent ₦1,500. Remaining cash: ₦%d." % state.cash_naira)
					if state.phase == GameStateScript.PHASE_MORNING:
						state.set_phase(GameStateScript.PHASE_QUEUE, "Return to Mrs. Akinola at the canopy table.")
					else:
						state.set_objective("Return to Mrs. Akinola at the canopy table.")
				else:
					state.post_notification("Not enough fictional cash to pay Tunde.")
			elif response_id == &"refuse_shortcut":
				state.set_flag("refused_tunde", true)
				state.adjust_relationship("tunde", -1, "Refused his unofficial queue shortcut.")
				state.add_journal_entry(
					"tunde_refused",
					"event",
					"Refused the Shortcut",
					"You turned down Tunde's ₦1,500 offer and chose to wait in the legitimate queue.",
					true
				)
				if state.phase == GameStateScript.PHASE_QUEUE:
					state.set_phase(GameStateScript.PHASE_RELIEF, "Accreditation is moving! Return to Mrs. Akinola at the canopy table.")
					state.post_notification("Mrs. Akinola calls out: accreditation is now moving smoothly!")
			elif response_id == &"warn_report_tunde":
				state.set_flag("refused_tunde", true)
				state.set_flag("reported_tunde", true)
				state.adjust_relationship("tunde", -2, "Called out his queue-jumping scheme.")
				state.adjust_relationship("mrs_akinola", 1, "Alerted her to Tunde collecting money at the gate.")
				state.add_journal_entry(
					"tunde_reported",
					"event",
					"Reported Tunde's Queue Scheme",
					"You refused Tunde and decided to let Mrs. Akinola know he is charging voters near the gate.",
					true
				)
				if state.phase == GameStateScript.PHASE_QUEUE:
					state.set_phase(GameStateScript.PHASE_RELIEF, "Report Tunde and complete accreditation with Mrs. Akinola.")
					state.post_notification("Mrs. Akinola calls out: accreditation is ready at the table.")

		&"slice_efe_offer":
			state.set_flag("efe_invited", true)
			if response_id == &"accept_meeting_volunteer":
				state.set_flag("joined_party_meeting", true)
				state.political_stance = &"party_volunteer"
				state.adjust_relationship("efe", 2, "Agreed to attend People's Tomorrow's ward meeting.")
				state.add_journal_entry(
					"efe_political_path",
					"event",
					"Optional Political Path: Ward Meeting",
					"You agreed to visit People's Tomorrow's next ward meeting. Your secret ballot remains strictly yours.",
					true
				)
				state.post_notification("Optional political path recorded in Journal.")
			elif response_id == &"take_stipend_stay_quiet":
				if state.apply_cash_transaction("efe_stipend", 1000):
					state.set_flag("accepted_efe_stipend", true)
					state.political_stance = &"observer_curious"
					state.adjust_relationship("efe", 1, "Accepted ₦1,000 'transport support' without committing your vote.")
					state.add_journal_entry(
						"efe_stipend",
						"event",
						"Accepted ₦1,000 Transport Support",
						"Efe handed you ₦1,000 hoping for loyalty. Promises and inducements never reveal or control a secret ballot.",
						true
					)
					state.post_notification("Received ₦1,000. Cash: ₦%d." % state.cash_naira)
			elif response_id == &"decline_stay_independent":
				state.set_flag("declined_party", true)
				state.political_stance = &"independent"
				state.adjust_relationship("efe", 0, "Politely declined party alignment to remain independent.")
				state.adjust_relationship("bisi", 1, "Respected your decision to stay independent.")
				state.add_journal_entry(
					"stayed_independent",
					"fact",
					"Independent Citizen",
					"You declined Efe's pitch. No party badge is required to participate fully in Unit 001.",
					true
				)

		&"slice_akinola_queue":
			if response_id == &"wait_patiently":
				state.set_phase(GameStateScript.PHASE_RELIEF, "Accreditation is ready — talk to Mrs. Akinola to complete verification.")
				state.post_notification("Brief relief: the register is sorted and the line is moving!")
			elif response_id == &"report_tunde_now":
				state.set_flag("reported_tunde", true)
				state.adjust_relationship("mrs_akinola", 2, "Warned her about Tunde pressuring voters.")
				state.set_phase(GameStateScript.PHASE_RELIEF, "Accreditation is ready — complete verification with Mrs. Akinola.")

		&"slice_akinola_queue_bribe":
			if response_id == &"accept_proper_queue":
				state.adjust_relationship("mrs_akinola", -1, "Tried using Tunde's paid shortcut; she insisted on the proper register.")
				state.add_journal_entry(
					"shortcut_failed",
					"fact",
					"Tunde's Shortcut Failed",
					"Mrs. Akinola refused Tunde's interference and sent you to wait properly. Your ₦1,500 is gone.",
					true
				)
				state.set_phase(GameStateScript.PHASE_RELIEF, "Wait a moment, then speak to Mrs. Akinola to finish legitimate accreditation.")

		&"slice_akinola_accreditation":
			if response_id == &"complete_accreditation":
				state.set_flag("accredited", true)
				state.adjust_relationship("mrs_akinola", 1, "Completed voter accreditation smoothly.")
				state.add_journal_entry(
					"accredited_unit_001",
					"fact",
					"Accredited at Unit 001",
					"Mrs. Akinola verified your card and cleared you to vote — right before shouting erupted down the road.",
					true
				)
				_pending_incident = true

		&"slice_veranda_cover":
			if response_id == &"stay_under_veranda":
				state.set_flag("took_cover", true)
				state.add_journal_entry(
					"incident_veranda_cover",
					"event",
					"Took Cover Under the Veranda",
					"You sheltered low beside the school veranda while shouting passed outside the wall.",
					true
				)
				if state.has_flag("checked_on_chidi"):
					_pending_all_clear = true
				else:
					state.set_objective("Wait under cover, or check on Chidi near the entrance if it looks clear.")
					_pending_all_clear = true
			elif response_id == &"go_check_chidi_instead":
				state.set_objective("Find Chidi near the entrance gate and bring him toward cover.")

		&"slice_chidi_incident":
			if response_id == &"bring_chidi_to_cover":
				state.set_flag("checked_on_chidi", true)
				state.set_flag("helped_chidi_to_veranda", true)
				state.adjust_relationship("chidi", 2, "Came back to check on him when shots echoed outside the gate.")
				state.add_journal_entry(
					"helped_chidi",
					"event",
					"Looked Out for Chidi",
					"You found Chidi crouching near the entrance pillar and guided him back toward the school veranda.",
					true
				)
				npc_move_requested.emit(&"chidi", &"veranda_safe")
				_pending_all_clear = true

		&"slice_gate_leave_incident":
			if response_id == &"leave_compound_now":
				state.set_flag("left_during_incident", true)
				state.vote_status = &"left_voluntarily"
				state.add_journal_entry(
					"left_for_safety",
					"event",
					"Left Unit 001 for Safety",
					"You chose your safety and exited via the clear side of the street when commotion broke out.",
					true
				)
				state.set_phase(GameStateScript.PHASE_AFTERMATH, "Day complete — reviewing your story.")
				_pending_epilogue = true

		&"slice_ballot_booth":
			if response_id == &"enter_booth":
				_pending_ballot = true

		&"slice_counting_table":
			if response_id == &"inspect_records":
				_pending_counting = true

		&"slice_akinola_aftermath", &"slice_chidi_aftermath", &"slice_bisi_aftermath", &"slice_efe_aftermath":
			state.set_flag("aftermath_spoken", true)
			if state.phase == GameStateScript.PHASE_RECOVERY and state.vote_status != &"not_voted":
				state.set_phase(GameStateScript.PHASE_AFTERMATH, "Speak with neighbours or head to the compound gate to finish the day.")

		&"slice_gate_go_home":
			if response_id == &"finish_day":
				_pending_epilogue = true

	# Unused parameter kept for Contract v1 signature clarity.
	var _unused := node_id


func _on_conversation_closed(_conversation_id: StringName) -> void:
	if _pending_incident:
		_pending_incident = false
		state.set_phase(
			GameStateScript.PHASE_INCIDENT,
			"STAY SAFE: Take cover under the school veranda, check on Chidi near the gate, or exit safely."
		)
		incident_triggered.emit()
	elif _pending_all_clear:
		_pending_all_clear = false
		state.set_flag("all_clear_reached", true)
		var next_obj := "All-clear called: proceed to the Secret Ballot Booth to cast your vote, or speak with neighbours."
		if not state.has_flag("accredited"):
			next_obj = "All-clear called: speak with Mrs. Akinola or head home through the gate."
		state.set_phase(GameStateScript.PHASE_RECOVERY, next_obj)
		all_clear_triggered.emit()
	elif _pending_ballot:
		_pending_ballot = false
		ballot_booth_requested.emit()
	elif _pending_counting:
		_pending_counting = false
		counting_table_requested.emit()
	elif _pending_epilogue:
		_pending_epilogue = false
		epilogue_requested.emit()


func complete_ballot_ui(did_vote: bool) -> void:
	if state == null:
		return
	state.record_secret_ballot(did_vote)
	state.set_phase(
		GameStateScript.PHASE_AFTERMATH,
		"Evening falls: inspect the torchlit counting table beside Mrs. Akinola, or head home at the gate."
	)
	state.post_notification("Secret ballot completed. Phone torchlights come on around the counting table!")


func complete_counting_ui(spotted_discrepancy: bool, action: StringName) -> void:
	if state == null:
		return
	state.record_counting_verification(spotted_discrepancy, action)
	state.set_objective("Speak with Chidi or Bisi in the aftermath, or head to the main gate to finish your day.")
	state.post_notification("Counting observation logged in your Journal (press J).")
