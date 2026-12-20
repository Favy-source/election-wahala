extends Node3D
## Chapter 1: Before the Posters — Playable Home Room & Paid Livelihood Errand.
##
## Grounds the citizen-first life loop before politics: check Dara's message on
## your desk phone, save at home, step into your compound to collect ₦1,200 owed
## from Mariam Bello's counter (independent or politically curious), and head to
## Chapter 2 (Ward PVC Collection Centre).

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const PVC_SCENE_PATH := "res://scenes/world/pvc_collection_centre.tscn"
const UNITY_SCENE_PATH := "res://scenes/world/unity_row_morning.tscn"
const MAIN_SLICE_PATH := "res://scenes/world/election_day_slice.tscn"

var state: ElectionGameState
var _pending_scene: String = ""
var _footstep_accum: float = 0.0

@onready var _player: PlayerControls = $Player
@onready var _player_camera: Camera3D = $Player/CameraPivot/SpringArm3D/Camera3D
@onready var _phone_target: InteractionTarget = $HomeInterior/DeskPhoneTarget
@onready var _mariam_target: InteractionTarget = $Cast/Mariam/InteractionTarget
@onready var _gate_target: InteractionTarget = $CompoundGateTarget
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var handed := SliceSession.consume_handoff()
	state = handed if handed != null else ElectionGameState.new()
	_apply_procedural_textures()
	_apply_player_appearance()
	_player.respawn_position = Vector3(-3.2, 1.0, 1.2)
	_player.camera_pivot.rotation.y = -PI * 0.5

	state.set_objective("Read Dara's message on your desk phone, then step outside to collect ₦1,200 owed from Mariam.")
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(_id: StringName) -> void: _audio.play_ui_chime())
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override("CHAPTER 1  •  BEFORE THE POSTERS")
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
	_slice_ui.show_toast("Chapter 1 — Before the Posters: start your morning at home before election season ramps up.")


func _apply_procedural_textures() -> void:
	EnvTex.apply_material_texture(($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"soil", Color(0.50, 0.45, 0.37, 1.0), 0.35)
	EnvTex.apply_material_texture(($HomeInterior/Floor.mesh as PrimitiveMesh).material as StandardMaterial3D, &"tile_floor", Color(0.68, 0.66, 0.60, 1.0), 0.65)
	EnvTex.apply_material_texture(($HomeInterior/NorthWall/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.70, 0.65, 0.56, 1.0), 0.4)
	EnvTex.apply_material_texture(($MariamCounter/CanopyRoof.mesh as PrimitiveMesh).material as StandardMaterial3D, &"zinc_roof", Color(0.50, 0.52, 0.55, 1.0), 0.8)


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
		&"ch1_dara_phone":
			state.dara_message_read = true
			if response_id == &"reply_reassure":
				state.add_journal_entry(
					"dara_morning_check",
					"fact",
					"Message From Dara",
					"Dara checked in on you and reminded you to collect your ₦1,200 job pay from Mariam and check your voter card.",
					true
				)
				state.set_objective("Step outside into the compound to collect ₦1,200 owed from Mariam Bello.")
		&"ch1_bed_save":
			if response_id == &"save_here":
				state.save_to_file()
				state.post_notification("Home checkpoint saved locally.")
		&"ch1_mariam_errand":
			if response_id in [&"collect_stay_independent", &"collect_take_flyer"]:
				if state.apply_cash_transaction("ch1_owed_payment", 1200):
					state.errand_completed = true
					state.set_flag("ch1_errand_done", true)
					if response_id == &"collect_take_flyer":
						state.set_flag("read_ch1_flyer", true)
					state.add_journal_entry(
						"ch1_collected_owed",
						"event",
						"Collected ₦1,200 Owed (Livelihood)",
						"Mariam handed over your full ₦1,200 payment from your completed delivery job. Wallet: ₦%d." % state.cash_naira,
						true
					)
					state.set_objective("Head to the Compound Gate to visit the Ward PVC Collection Centre (Chapter 2).")
					state.post_notification("Received ₦1,200 owed pay! Wallet: ₦%d." % state.cash_naira)
				else:
					state.post_notification("You already collected your ₦1,200 payment from Mariam.")
		&"ch1_gate_to_pvc":
			if response_id == &"go_to_pvc_centre":
				_pending_scene = PVC_SCENE_PATH
			elif response_id == &"skip_to_election_morning":
				_pending_scene = UNITY_SCENE_PATH


func _on_conversation_closed(_conversation_id: StringName) -> void:
	if not _pending_scene.is_empty():
		var target := _pending_scene
		_pending_scene = ""
		SliceSession.active_state = state
		get_tree().change_scene_to_file(target)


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
	_footstep_accum += delta
	if _footstep_accum >= (0.30 if h_speed > 6.5 else 0.48):
		_footstep_accum = 0.0
		_audio.play_footstep(h_speed > 6.5)


func _update_waypoint(live: bool) -> void:
	if not live:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, Vector3.ZERO, "", false)
		return
	if not state.dara_message_read:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _phone_target.global_position + Vector3(0.0, 1.2, 0.0), "Desk Phone (Dara)", true)
	elif not state.errand_completed:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _mariam_target.global_position + Vector3(0.0, 1.8, 0.0), "Mariam's Counter", true)
	else:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _gate_target.global_position + Vector3(0.0, 1.5, 0.0), "Compound Gate (Ch. 2)", true)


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
