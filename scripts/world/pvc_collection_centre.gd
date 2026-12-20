extends Node3D
## Chapter 2: My Name on the Register — Ward PVC Registration & Collection Centre.
##
## Separate civic hall location with:
## 1) Fictional online status lookup kiosk
## 2) Animated ordered queue slots where citizens walk forward as Desk 1 serves
## 3) Tunde's ₦1,500 unofficial shortcut dilemma (legitimate route always works)
## 4) Mrs. Akinola's Desk 1 card issuance -> seamless transition to Unity Row.

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const CHAPTER3_SCENE_PATH := "res://scenes/world/campaign_town_hall.tscn"
const MAIN_SLICE_PATH := "res://scenes/world/election_day_slice.tscn"

var state: ElectionGameState
var _portal_checked: bool = false
var _queue_advanced: bool = false
var _pending_unity: bool = false
var _footstep_accum: float = 0.0

@onready var _player: PlayerControls = $Player
@onready var _player_camera: Camera3D = $Player/CameraPivot/SpringArm3D/Camera3D
@onready var _kiosk_target: InteractionTarget = $CivicHall/KioskTarget
@onready var _queue_target: InteractionTarget = $QueueLine/BolaQueue/InteractionTarget
@onready var _desk_target: InteractionTarget = $Cast/MrsAkinolaDesk/InteractionTarget
@onready var _tunde_target: InteractionTarget = $Cast/TundePVC/InteractionTarget
@onready var _queue_npcs: Array[SliceNPC] = [$QueueLine/QueueSlot0, $QueueLine/QueueSlot1, $QueueLine/BolaQueue]
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var handed := SliceSession.consume_handoff()
	state = handed if handed != null else ElectionGameState.new()
	_apply_procedural_textures()
	_apply_player_appearance()
	_player.respawn_position = Vector3(0.0, 1.0, 10.5)
	_player.camera_pivot.rotation.y = 0.0

	state.set_objective("Check your fictional registration status at the Lookup Kiosk (E).")
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(_id: StringName) -> void: _audio.play_ui_chime())
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override("CHAPTER 2  •  WARD PVC COLLECTION CENTRE")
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

	_refresh_targets()
	_sync_controls()
	_slice_ui.show_toast("Chapter 2 — Ward Civic Centre: check the lookup kiosk and join the Desk 1 PVC queue.")


func _apply_procedural_textures() -> void:
	EnvTex.apply_material_texture(($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"soil", Color(0.50, 0.46, 0.38, 1.0), 0.3)
	EnvTex.apply_material_texture(($CivicHall/HallBody/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.70, 0.68, 0.62, 1.0), 0.35)
	EnvTex.apply_material_texture(($CivicHall/VerandaSlab.mesh as PrimitiveMesh).material as StandardMaterial3D, &"tile_floor", Color(0.64, 0.63, 0.59, 1.0), 0.5)
	EnvTex.apply_material_texture(($CivicHall/VerandaRoof.mesh as PrimitiveMesh).material as StandardMaterial3D, &"zinc_roof", Color(0.46, 0.50, 0.52, 1.0), 0.75)
	var hall_sign := get_node_or_null("CivicHall/HallSign") as Label3D
	if hall_sign != null:
		hall_sign.position.y = 4.15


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


func _refresh_targets() -> void:
	_kiosk_target.enabled = not _portal_checked
	_queue_target.enabled = _portal_checked and not _queue_advanced
	_desk_target.enabled = _portal_checked and _queue_advanced


func _advance_queue_visually() -> void:
	_queue_advanced = true
	# Move the 3 citizens ahead of the player cleanly out of the Desk 1 lane.
	if _queue_npcs.size() >= 3:
		_queue_npcs[0].move_to(Vector3(6.5, 0.0, 2.0), false, 1.57)
		_queue_npcs[1].move_to(Vector3(5.8, 0.0, 4.2), false, 1.57)
		_queue_npcs[2].move_to(Vector3(-3.8, 0.0, 2.5), false, -0.8)
	_audio.play_relief_cue()
	_refresh_targets()


func _on_response_selected(conversation_id: StringName, _node_id: StringName, response_id: StringName) -> void:
	match conversation_id:
		&"ch2_portal_kiosk":
			if response_id == &"confirm_lookup":
				_portal_checked = true
				state.set_flag("pvc_portal_checked", true)
				state.add_journal_entry(
					"pvc_portal_verified",
					"fact",
					"Fictional Register Verified",
					"Status kiosk confirmed your voter card is ready for in-person collection at Desk 1.",
					true
				)
				state.set_objective("Join the Desk 1 queue beside Bola (or talk to Tunde near the side pillar).")
				state.post_notification("Collection slip printed! Step into the Desk 1 queue.")
				_refresh_targets()
		&"ch2_queue_wait":
			if response_id in [&"advance_queue_patiently", &"help_elderly_spot"]:
				if response_id == &"help_elderly_spot":
					state.set_flag("helped_pvc_queue_elder", true)
				_advance_queue_visually()
				state.set_objective("Your turn at Desk 1! Speak with Mrs. Akinola to collect your voter card.")
				state.post_notification("The queue moves forward — step up to Mrs. Akinola at Desk 1!")
		&"ch2_tunde_pvc_bribe":
			if response_id == &"pay_pvc_shortcut":
				if state.apply_cash_transaction("ch2_pvc_bribe", -1500):
					state.set_flag("paid_pvc_bribe", true)
					state.add_journal_entry(
						"pvc_bribe_attempted",
						"event",
						"Paid ₦1,500 at PVC Centre",
						"You paid Tunde ₦1,500 to try skipping the PVC line. Desk 1 still requires official verification.",
						true
					)
					state.post_notification("Spent ₦1,500. Wallet: ₦%d." % state.cash_naira)
					if _portal_checked and not _queue_advanced:
						_advance_queue_visually()
						state.set_objective("Step up to Mrs. Akinola at Desk 1 to complete official verification.")
				else:
					state.post_notification("Not enough fictional cash — wait in the free official queue!")
			elif response_id == &"report_pvc_shortcut":
				state.set_flag("reported_pvc_bribe", true)
				state.adjust_relationship("mrs_akinola", 1, "Reported unofficial shortcut solicitation at the PVC centre.")
				_tunde_target.enabled = false
			elif response_id == &"refuse_pvc_shortcut":
				state.set_flag("refused_pvc_bribe", true)
		&"ch2_akinola_collection":
			if response_id == &"collect_pvc_card":
				state.pvc_status = &"card_collected"
				state.set_flag("pvc_collected", true)
				state.add_journal_entry(
					"pvc_collected_fact",
					"fact",
					"PVC Card Collected (Unit 001)",
					"You signed the register and collected your fictional voter card from Mrs. Akinola at Desk 1.",
					true
				)
				state.post_notification("Voter card collected! Ready for Election Day.")
			elif response_id == &"defer_collection":
				state.pvc_status = &"deferred"
				state.add_journal_entry(
					"pvc_deferred_fact",
					"event",
					"PVC Collection Deferred",
					"You chose to defer card collection for now.",
					true
				)
			elif response_id == &"proceed_to_election_day":
				_pending_unity = true


func _on_conversation_closed(_conversation_id: StringName) -> void:
	if _pending_unity:
		_pending_unity = false
		SliceSession.active_state = state
		get_tree().change_scene_to_file(CHAPTER3_SCENE_PATH)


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
	for container_name: String in ["Cast", "QueueLine"]:
		var c := get_node_or_null(container_name)
		if c != null:
			for child: Node in c.get_children():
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
	if not _portal_checked:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _kiosk_target.global_position + Vector3(0.0, 1.5, 0.0), "Status Lookup Kiosk", true)
	elif not _queue_advanced:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _queue_target.global_position + Vector3(0.0, 1.8, 0.0), "Join PVC Queue", true)
	else:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _desk_target.global_position + Vector3(0.0, 1.8, 0.0), "Desk 1 — Mrs. Akinola", true)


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
