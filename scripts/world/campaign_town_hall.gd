extends Node3D
## Chapter 3: "Posters on Every Pole" — Golden-Hour Ward 04 Campaign Town Hall.
##
## Bridges PVC Collection (Chapter 2) and Election Morning on Unity Row with four
## authentic, citizen-first Nigerian civic beats:
## 1) Tunde's "stomach infrastructure" gift stand (refuse, chop & clean mouth, or press issues)
## 2) Ward 04 Town Hall PA microphone Q&A with Mrs. Okafor (audience applause + PA chime)
## 3) Bisi's viral WhatsApp voice-note rumour + Official Ward 04 Noticeboard fact-check
## 4) Efe's optional pre-election civic role / departure to Election Morning (Unity Row)

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const UNITY_SCENE_PATH := "res://scenes/world/unity_row_morning.tscn"
const MAIN_SLICE_PATH := "res://scenes/world/election_day_slice.tscn"

var state: ElectionGameState
var _pending_unity: bool = false
var _footstep_accum: float = 0.0

@onready var _player: PlayerControls = $Player
@onready var _player_camera: Camera3D = $Player/CameraPivot/SpringArm3D/Camera3D
@onready var _podium_target: InteractionTarget = $Cast/MrsOkafor/InteractionTarget
@onready var _tunde_target: InteractionTarget = $Cast/TundeStand/InteractionTarget
@onready var _bisi_target: InteractionTarget = $Cast/BisiPhone/InteractionTarget
@onready var _board_target: InteractionTarget = $WardNoticeboard/NoticeboardTarget
@onready var _efe_target: InteractionTarget = $Cast/EfeExit/InteractionTarget
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var handed := SliceSession.consume_handoff()
	state = handed if handed != null else ElectionGameState.new()
	_apply_town_hall_art()
	_apply_player_appearance()
	_player.respawn_position = Vector3(0.0, 1.0, 9.2)
	_player.camera_pivot.rotation.y = 0.0

	state.set_objective("Explore Ward 04 Town Hall: step up to Mrs. Okafor's PA podium, talk to neighbours, or speak with Efe to rest for Election Morning.")
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(id: StringName) -> void:
		if id == &"ch3_town_hall_mic":
			_audio.play_pa_mic_chime()
		else:
			_audio.play_ui_chime()
	)
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)
	_audio.set_generator_hum_enabled(true)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override("CHAPTER 3  •  WARD 04 CAMPAIGN TOWN HALL")
	_slice_ui.set_mode(SliceUI.Mode.GAMEPLAY)
	_slice_ui.resume_requested.connect(_sync_controls)
	_slice_ui.save_requested.connect(func() -> void: _slice_ui.show_save_feedback(state.save_to_file()))
	_slice_ui.restart_requested.connect(func() -> void:
		SliceSession.clear()
		get_tree().change_scene_to_file(MAIN_SLICE_PATH)
	)
	_slice_ui.quit_requested.connect(func() -> void: get_tree().quit())
	_slice_ui.overlay_state_changed.connect(func(_open: bool) -> void: _sync_controls())
	_slice_ui.settings_changed.connect(_on_settings_changed)

	_sync_controls()
	_slice_ui.show_toast("Chapter 3 — Campaign Eve: generators hum across Ward 04 as neighbours gather for the Town Hall.")


func _exit_tree() -> void:
	if _audio != null:
		_audio.set_generator_hum_enabled(false)


func _apply_town_hall_art() -> void:
	EnvTex.apply_material_texture(($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"soil", Color(0.49, 0.43, 0.35, 1.0), 0.30)
	EnvTex.apply_material_texture(($TownHallStage/HallWall/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.71, 0.65, 0.56, 1.0), 0.35)
	EnvTex.apply_material_texture(($TownHallStage/StageFloor.mesh as PrimitiveMesh).material as StandardMaterial3D, &"tile_floor", Color(0.64, 0.62, 0.57, 1.0), 0.55)
	EnvTex.apply_material_texture(($TownHallStage/CanopyRoof.mesh as PrimitiveMesh).material as StandardMaterial3D, &"zinc_roof", Color(0.48, 0.50, 0.53, 1.0), 0.75)

	# Fictional party campaign posters on the Town Hall wall + festive bunting strips overhead
	var decor := Node3D.new()
	decor.name = "TownHallDecor"
	add_child(decor)

	_spawn_poster(decor, Vector3(-4.2, 2.35, -6.22), Color(0.12, 0.44, 0.28, 1.0), "PEOPLE'S TOMORROW (PT)\nFIX ROADS & DRAINAGE")
	_spawn_poster(decor, Vector3(0.0, 2.35, -6.22), Color(0.18, 0.34, 0.58, 1.0), "COMMON GROUND (CGM)\nSTEADY POWER & MARKETS")
	_spawn_poster(decor, Vector3(4.2, 2.35, -6.22), Color(0.74, 0.32, 0.16, 1.0), "FORWARD TOGETHER (FTP)\nPEACEFUL WARD 04")

	# Overhead triangular-style bunting flags strung across canopy front
	var flag_colors: Array[Color] = [
		Color(0.14, 0.54, 0.34, 1.0),
		Color(0.92, 0.76, 0.22, 1.0),
		Color(0.20, 0.42, 0.70, 1.0),
		Color(0.84, 0.36, 0.18, 1.0),
	]
	for i: int in range(11):
		var flag := MeshInstance3D.new()
		var fbox := BoxMesh.new()
		fbox.size = Vector3(0.55, 0.38, 0.04)
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = flag_colors[i % flag_colors.size()]
		fmat.roughness = 0.85
		fbox.material = fmat
		flag.mesh = fbox
		flag.position = Vector3(-5.5 + float(i) * 1.1, 3.35 - absf(float(i) - 5.0) * 0.05, -2.05)
		decor.add_child(flag)


func _spawn_poster(parent: Node3D, pos: Vector3, bg: Color, text: String) -> void:
	var holder := Node3D.new()
	holder.position = pos
	parent.add_child(holder)

	var board := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(2.2, 1.1, 0.05)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = bg
	mat.roughness = 0.88
	box.material = mat
	board.mesh = box
	holder.add_child(board)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 0.0, 0.04)
	lbl.text = text
	lbl.font_size = 24
	lbl.outline_size = 5
	lbl.pixel_size = 0.0046
	lbl.shaded = false
	lbl.modulate = Color(0.98, 0.96, 0.88, 1.0)
	holder.add_child(lbl)


func _apply_player_appearance() -> void:
	var p_visual := _player.get_node_or_null("CharacterVisual")
	if p_visual != null and p_visual.has_method(&"apply_appearance"):
		var outfit := state.get_outfit_colors()
		p_visual.call(
			&"apply_appearance",
			state.get_skin_color(),
			outfit.shirt,
			outfit.trousers,
			outfit.shoes,
			outfit.get("pattern", &"solid"),
			outfit.get("accent", Color(0.88, 0.72, 0.26, 1.0)),
			state.headwear_preset,
			state.eyewear_preset,
			&"none",
			state.build_preset
		)


func _on_response_selected(conversation_id: StringName, _node_id: StringName, response_id: StringName) -> void:
	match conversation_id:
		&"ch3_stomach_infra":
			if response_id == &"refuse_handout":
				state.stomach_infra_choice = &"refused"
				state.set_flag("ch3_refused_handout", true)
				state.adjust_relationship("bisi", 1, "Refused election-eve 'transport money' at Ward 04 Town Hall.")
				state.add_journal_entry(
					"ch3_handout_decision",
					"event",
					"Refused Campaign Handout",
					"You declined Tunde's branded rice bag and ₦2,000 'transport money' before the Town Hall.",
					true
				)
				state.post_notification("Refused the ₦2,000 handout — your vote stays strictly independent.")
			elif response_id == &"chop_and_clean_mouth":
				state.stomach_infra_choice = &"chop_and_clean_mouth"
				state.set_flag("ch3_took_handout", true)
				if state.apply_cash_transaction("ch3_stomach_infra_2000", 2000):
					state.add_journal_entry(
						"ch3_handout_decision",
						"event",
						"Took ₦2,000 ('Chop & Clean Mouth')",
						"You pocketed Tunde's ₦2,000 'transport money' — knowing your secret ballot inside the booth remains 100%% yours. Wallet: ₦%d." % state.cash_naira,
						true
					)
					state.post_notification("Received ₦2,000 ('chop & clean mouth'). Wallet: ₦%d — your ballot remains secret!" % state.cash_naira)
				else:
					state.post_notification("You already collected the ₦2,000 handout from Tunde's stand.")
			elif response_id == &"press_on_drainage":
				state.stomach_infra_choice = &"pressed_issues"
				state.set_flag("ch3_pressed_drainage", true)
				state.adjust_relationship("chidi", 1, "Challenged campaign agents publicly over Unity Row's broken drainage.")
				state.add_journal_entry(
					"ch3_handout_decision",
					"event",
					"Pressed Campaign on Local Issues",
					"You skipped the rice pack and pressed Tunde publicly about Unity Row's drainage crossing.",
					true
				)
				state.post_notification("Neighbours nodded as you pressed Tunde on Unity Row's drainage!")

		&"ch3_town_hall_mic":
			if response_id in [&"ask_drainage_power", &"ask_market_levies", &"ask_peaceful_polls", &"observe_quietly"]:
				state.town_hall_attended = true
				state.set_flag("ch3_town_hall_done", true)
				if response_id != &"observe_quietly":
					_audio.play_crowd_applause()
				var topic := "listened quietly from the benches"
				if response_id == &"ask_drainage_power":
					topic = "questioned all parties on Unity Row's broken drainage and power"
				elif response_id == &"ask_market_levies":
					topic = "asked how traders like Bisi and Mariam will be protected from double market levies"
					state.adjust_relationship("bisi", 1, "Spoke up for small traders at the Ward 04 Town Hall.")
				elif response_id == &"ask_peaceful_polls":
					topic = "demanded a public pledge for peaceful, intimidation-free voting at Unit 001"
					state.adjust_relationship("mrs_akinola", 1, "Publicly backed peaceful, intimidation-free voting at the Town Hall.")
				state.add_journal_entry(
					"ch3_town_hall_qa",
					"event",
					"Ward 04 Community Town Hall",
					"At Mrs. Okafor's golden-hour Town Hall, you %s." % topic,
					true
				)
				state.set_objective("Check in with Bisi near the Ward 04 Noticeboard, or speak with Efe at the exit to rest for Election Morning.")

		&"ch3_viral_rumour":
			if response_id == &"check_noticeboard_first":
				state.add_journal_entry(
					"ch3_expressway_rumour",
					"rumour",
					"Rumour: Unit 001 Relocated?",
					"A viral WhatsApp voice-note claims Polling Unit 001 moved to the Expressway. Check the official Ward 04 Noticeboard to verify.",
					false
				)
				state.set_objective("Inspect the Official Ward 04 Noticeboard beside Bisi to verify where Unit 001 is located.")
			elif response_id == &"forward_unverified":
				state.set_flag("ch3_forwarded_rumour", true)
				state.add_journal_entry(
					"ch3_expressway_rumour",
					"rumour",
					"Forwarded Unverified Relocation Rumour",
					"You forwarded the frantic voice-note to Unity Row before verifying it at the Ward 04 Noticeboard.",
					false
				)
				state.post_notification("Voice-note forwarded — neighbours are anxious. You can still check the official Noticeboard!")

		&"ch3_ward_noticeboard":
			if response_id == &"debunk_rumour_fact":
				state.rumour_fact_checked = true
				state.set_flag("ch3_debunked_rumour", true)
				state.adjust_relationship("bisi", 1, "Fact-checked the fake Unit 001 relocation rumour using the official noticeboard.")
				state.add_journal_entry(
					"ch3_expressway_rumour",
					"fact",
					"Verified: Unit 001 Remains at Ilupeju Primary School",
					"Official Ward 04 Noticeboard confirmed Polling Unit 001 has NOT moved — gates open at 8:00 AM. You calmed the Unity Row chat.",
					true
				)
				state.post_notification("Rumour debunked with official evidence! Unity Row knows Unit 001 opens at 8:00 AM.")
				state.set_objective("Speak with Efe at the Town Hall Exit when you're ready to head home for Election Morning.")

		&"ch3_eve_departure":
			if response_id == &"stay_independent_eve":
				state.ch3_role_choice = &"independent"
			elif response_id == &"volunteer_observer_eve":
				state.ch3_role_choice = &"civic_observer"
				state.set_flag("ch3_civic_observer", true)
				state.add_journal_entry(
					"ch3_civic_role",
					"fact",
					"Independent Citizen Observer",
					"You volunteered as an independent Ward 04 Citizen Observer for Election Day.",
					true
				)
			elif response_id == &"help_voter_ed_eve":
				state.ch3_role_choice = &"voter_ed_helper"
				if state.apply_cash_transaction("ch3_voter_ed_stipend", 800):
					state.post_notification("Earned ₦800 voter-education stipend! Wallet: ₦%d." % state.cash_naira)
			elif response_id in [&"go_to_unity_morning", &"go_to_unity_morning_obs", &"go_to_unity_morning_paid"]:
				_pending_unity = true


func _on_conversation_closed(_conversation_id: StringName) -> void:
	if _pending_unity:
		_pending_unity = false
		_audio.set_generator_hum_enabled(false)
		SliceSession.active_state = state
		get_tree().change_scene_to_file(UNITY_SCENE_PATH)


func _on_settings_changed(sensitivity: float, volume: float, subtitles: bool) -> void:
	_player.mouse_sensitivity = sensitivity
	_audio.set_master_volume(volume)
	_audio.subtitles_enabled = subtitles


func _input(event: InputEvent) -> void:
	if _dialogue_panel.is_conversation_open():
		return
	if event.is_action_pressed(&"toggle_journal") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_slice_ui.toggle_journal()
	elif event.is_action_pressed(&"release_mouse") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_slice_ui.toggle_pause()


func _process(delta: float) -> void:
	var live := _slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY and not _dialogue_panel.is_conversation_open()
	_update_footsteps(delta, live)
	_update_waypoint(live)
	for child: Node in $Cast.get_children():
		if child is SliceNPC:
			(child as SliceNPC).update_label_visibility(_player.global_position, live)


func _update_footsteps(delta: float, live: bool) -> void:
	if not live or not _player.is_on_floor():
		_footstep_accum = 0.0
		return
	var h_speed := Vector2(_player.velocity.x, _player.velocity.z).length()
	if h_speed < 0.5:
		_footstep_accum = 0.0
		return
	var is_running := h_speed > 6.5
	_footstep_accum += delta
	if _footstep_accum >= (0.30 if is_running else 0.48):
		_footstep_accum = 0.0
		_audio.play_footstep(is_running)


func _update_waypoint(live: bool) -> void:
	if not live:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, Vector3.ZERO, "", false)
		return
	if not state.town_hall_attended:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _podium_target.global_position + Vector3(0.0, 2.0, 0.0), "Town Hall Podium (Mrs. Okafor)", true)
	elif not state.rumour_fact_checked:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _board_target.global_position + Vector3(0.0, 1.8, 0.0), "Official Ward 04 Noticeboard", true)
	else:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _efe_target.global_position + Vector3(0.0, 2.0, 0.0), "Efe — Rest for Election Morning", true)


func _sync_controls() -> void:
	if _dialogue_panel.is_conversation_open():
		return
	var blocked := _slice_ui.is_any_overlay_open()
	if is_instance_valid(_interaction_controller):
		_interaction_controller.set_process(not blocked)
		_interaction_controller.set_physics_process(not blocked)
		_interaction_controller.set_process_unhandled_input(not blocked)
		if blocked and _interaction_controller.has_node("HUD/Prompt"):
			_interaction_controller.get_node("HUD/Prompt").hide()
	if blocked:
		_player.set_gameplay_input_enabled(false, false)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		_player.set_gameplay_input_enabled(true, true)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
