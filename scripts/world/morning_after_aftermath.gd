extends Node3D
## Chapter 5: "The Morning After" — Post-Election Monday Morning on Unity Row.
##
## Everyday Lagos life resumes after election weekend:
## 1) Baba Musa's Newspaper & Street Radio Stand ('The Lagos Pulse' + radio jingle)
## 2) Bisi's Reopened Tailoring Shop (Community Drainage Action vs. Steady Livelihood)
## 3) Chidi back calling passengers on Mr. Sanni's Danfo (₦600 idempotent hustle / gift)
## 4) Doorstep Phone Call with Dara -> Full 5-Chapter Citizen Epilogue

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const MAIN_SLICE_PATH := "res://scenes/world/election_day_slice.tscn"
const MULTIPLAYER_SCENE_PATH := "res://scenes/world/multiplayer_election_room.tscn"

var state: ElectionGameState
var _pending_epilogue: bool = false
var _footstep_accum: float = 0.0

@onready var _player: PlayerControls = $Player
@onready var _player_camera: Camera3D = $Player/CameraPivot/SpringArm3D/Camera3D
@onready var _news_target: InteractionTarget = $Cast/BabaMusa/InteractionTarget
@onready var _bisi_target: InteractionTarget = $Cast/BisiShop/InteractionTarget
@onready var _chidi_target: InteractionTarget = $Cast/ChidiDanfo/InteractionTarget
@onready var _dara_call_target: InteractionTarget = $DoorstepCall/DaraCallTarget
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var handed := SliceSession.consume_handoff()
	state = handed if handed != null else ElectionGameState.new()
	_apply_monday_street_art()
	_apply_player_appearance()
	_player.respawn_position = Vector3(-1.4, 1.0, 7.2)
	_player.camera_pivot.rotation.y = 0.0

	state.set_objective("Walk Monday-morning Unity Row: check Baba Musa's news stand, visit Bisi & Chidi, or call Dara at your doorstep for your Epilogue.")
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(id: StringName) -> void:
		if id == &"ch5_news_stand":
			_audio.play_radio_jingle()
		elif id == &"ch5_chidi_back_to_work":
			_audio.play_danfo_horn()
		else:
			_audio.play_ui_chime()
	)
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override("CHAPTER 5  •  THE MORNING AFTER (MONDAY)")
	_slice_ui.set_mode(SliceUI.Mode.GAMEPLAY)
	_slice_ui.resume_requested.connect(_sync_controls)
	_slice_ui.save_requested.connect(func() -> void: _slice_ui.show_save_feedback(state.save_to_file()))
	_slice_ui.restart_requested.connect(func() -> void:
		SliceSession.clear()
		get_tree().change_scene_to_file(MAIN_SLICE_PATH)
	)
	_slice_ui.multiplayer_room_requested.connect(func() -> void:
		SliceSession.active_state = state
		get_tree().change_scene_to_file(MULTIPLAYER_SCENE_PATH)
	)
	_slice_ui.quit_requested.connect(func() -> void: get_tree().quit())
	_slice_ui.overlay_state_changed.connect(func(_open: bool) -> void: _sync_controls())
	_slice_ui.settings_changed.connect(_on_settings_changed)

	_sync_controls()
	_slice_ui.show_toast("Chapter 5 — Monday Morning on Unity Row: shops reopen, danfos honk, and everyday life carries on.")


func _apply_monday_street_art() -> void:
	EnvTex.apply_material_texture(($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"soil", Color(0.50, 0.45, 0.37, 1.0), 0.32)
	EnvTex.apply_material_texture(($AsphaltRoad.mesh as PrimitiveMesh).material as StandardMaterial3D, &"asphalt", Color(0.24, 0.25, 0.26, 1.0), 0.42)
	EnvTex.apply_material_texture(($HomeBlock/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.72, 0.67, 0.58, 1.0), 0.40)
	EnvTex.apply_material_texture(($HomeBlock/VerandaRoof.mesh as PrimitiveMesh).material as StandardMaterial3D, &"zinc_roof", Color(0.50, 0.52, 0.55, 1.0), 0.75)
	EnvTex.apply_material_texture(($BisiShop/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.22, 0.46, 0.44, 1.0), 0.45)

	# Post-election Monday community board & news headline banner
	var details := Node3D.new()
	details.name = "MondayStreetDetails"
	add_child(details)
	_spawn_banner(details, Vector3(-3.16, 1.9, 8.6), PI * 0.5, Color(0.14, 0.42, 0.30, 1.0), "UNITY ROW NEIGHBOURS\nELECTIONS PASS —\nCOMMUNITY STAYS")
	_spawn_banner(details, Vector3(-3.06, 1.85, -3.5), PI * 0.5, Color(0.20, 0.32, 0.48, 1.0), "THE LAGOS PULSE\nWARD 04 CERTIFIED\nMONDAY LIFE RESUMES")


func _spawn_banner(parent: Node3D, pos: Vector3, rot_y: float, bg: Color, text: String) -> void:
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation.y = rot_y
	parent.add_child(holder)

	var board := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.25, 0.85, 0.04)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = bg
	mat.roughness = 0.88
	box.material = mat
	board.mesh = box
	holder.add_child(board)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 0.0, 0.03)
	lbl.text = text
	lbl.font_size = 24
	lbl.outline_size = 5
	lbl.pixel_size = 0.0042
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
		&"ch5_news_stand":
			if response_id in [&"read_verified_tally", &"buy_paper_200", &"skim_and_move"]:
				state.ch5_news_read = true
				state.set_flag("ch5_read_news", true)
				if response_id == &"buy_paper_200":
					if state.apply_cash_transaction("ch5_buy_newspaper", -200):
						state.post_notification("Bought 'The Lagos Pulse' (₦200). Wallet: ₦%d." % state.cash_naira)
					else:
						state.post_notification("Baba Musa let you read the front page for free.")
				state.add_journal_entry(
					"ch5_monday_news",
					"fact",
					"Monday Headlines — Ward 04 Results Certified",
					"Baba Musa's news stand and street radio buzzed with certified returns and tribunal talk while Monday commerce resumed.",
					true
				)
				state.set_objective("Check in with Bisi & Chidi on Unity Row, then call Dara at your doorstep to complete your story.")

		&"ch5_bisi_morning_after":
			if response_id == &"organize_drainage_fix":
				state.ch5_community_action = &"drainage_action"
				state.set_flag("ch5_drainage_action", true)
				state.adjust_relationship("bisi", 1, "Joined Saturday Unity Row community drainage action after election weekend.")
				state.add_journal_entry(
					"ch5_bisi_followup",
					"event",
					"Unity Row Community Action",
					"You and Bisi organized a neighbourhood drainage repair and follow-up plan beyond election day.",
					true
				)
				state.post_notification("Signed up for the Unity Row community drainage repair!")
			elif response_id == &"focus_steady_livelihood":
				state.ch5_community_action = &"steady_hustle"
				state.set_flag("ch5_steady_hustle", true)
				state.add_journal_entry(
					"ch5_bisi_followup",
					"event",
					"Steady Livelihood & Peace",
					"You and Bisi toasted to keeping Unity Row peaceful while focusing steadily on work and family.",
					true
				)

		&"ch5_chidi_back_to_work":
			if response_id == &"collect_chidi_600":
				if state.apply_cash_transaction("ch5_chidi_manifest_600", 600):
					state.post_notification("Received ₦600 from Mr. Sanni via Chidi! Wallet: ₦%d." % state.cash_naira)
				else:
					state.post_notification("Already settled up with Chidi this morning.")
			elif response_id == &"tell_chidi_keep_change":
				state.adjust_relationship("chidi", 1, "Told Chidi to keep the ₦600 for Monday fuel and cold water.")
				state.post_notification("Chidi grinned and gave a double-honk of appreciation!")

		&"ch5_dara_epilogue_call":
			if response_id == &"open_full_epilogue":
				state.ch5_story_completed = true
				state.set_flag("ch5_story_completed", true)
				_pending_epilogue = true


func _on_conversation_closed(_conversation_id: StringName) -> void:
	if _pending_epilogue:
		_pending_epilogue = false
		_audio.play_relief_cue()
		_slice_ui.set_continue_chapter5_visible(false)
		_slice_ui.set_continue_multiplayer_visible(true)
		_slice_ui.set_mode(SliceUI.Mode.EPILOGUE)
		_sync_controls()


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
	if not state.ch5_news_read:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _news_target.global_position + Vector3(0.0, 2.0, 0.0), "Baba Musa's News & Radio Stand", true)
	elif state.ch5_community_action == &"none":
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _bisi_target.global_position + Vector3(0.0, 2.0, 0.0), "Bisi's Reopened Shop", true)
	else:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _dara_call_target.global_position + Vector3(0.0, 1.4, 0.0), "Call Dara (Complete Story)", true)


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
