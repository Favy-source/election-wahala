extends Node3D
## Playable 3D Unity Row Morning Street scene.
##
## Players grab their fictional voter card from their doorstep table, explore
## Unity Row (Bisi's shop & Keke, empty-road street football, drainage crossing,
## Mr. Sanni's yellow danfo with Chidi calling stops), and travel to Unit 001.

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const POLLING_SCENE_PATH := "res://scenes/world/election_day_slice.tscn"

var state: ElectionGameState
var _has_voter_card: bool = false
var _departing: bool = false
var _pending_transport: StringName = &""
var _footstep_accum: float = 0.0

@onready var _player: PlayerControls = $Player
@onready var _player_camera: Camera3D = $Player/CameraPivot/SpringArm3D/Camera3D
@onready var _ride_camera: Camera3D = $RideCamera
@onready var _danfo: Node3D = $LagosDanfo
@onready var _keke: Node3D = $LagosKeke
@onready var _voter_card_mesh: Node3D = $CompoundDoorstep/VoterCardMesh
@onready var _voter_card_target: InteractionTarget = $CompoundDoorstep/VoterCardTarget
@onready var _danfo_target: InteractionTarget = $Cast/ChidiStop/InteractionTarget
@onready var _bisi_target: InteractionTarget = $Cast/BisiShop/InteractionTarget
@onready var _trek_target: InteractionTarget = $StreetLandmarks/TrekSignTarget
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var handed := SliceSession.consume_handoff()
	if handed != null:
		state = handed
	else:
		state = ElectionGameState.new()

	_apply_street_art_polish()
	_apply_player_appearance()
	_player.respawn_position = Vector3(-1.5, 1.0, 7.2)
	_player.camera_pivot.rotation.y = 0.0

	state.set_objective("Pick up your fictional voter card from your doorstep table (E).")
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(_id: StringName) -> void: _audio.play_ui_chime())
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override("UNITY ROW  •  7:15 AM")
	_slice_ui.set_mode(SliceUI.Mode.GAMEPLAY)
	_slice_ui.resume_requested.connect(_sync_controls)
	_slice_ui.save_requested.connect(func() -> void: _slice_ui.show_save_feedback(state.save_to_file()))
	_slice_ui.restart_requested.connect(func() -> void:
		SliceSession.clear()
		get_tree().change_scene_to_file(POLLING_SCENE_PATH)
	)
	_slice_ui.quit_requested.connect(func() -> void: get_tree().quit())
	_slice_ui.overlay_state_changed.connect(func(_open: bool) -> void: _sync_controls())
	_slice_ui.settings_changed.connect(_on_settings_changed)

	_refresh_targets()
	_sync_controls()
	if state.pvc_status == &"card_collected":
		_slice_ui.show_toast("7:15 AM on Unity Row — your freshly collected PVC is on your doorstep table, ready for Unit 001.")
	else:
		_slice_ui.show_toast("7:15 AM on Unity Row — grab your voter card before heading to Polling Unit 001.")


func _apply_street_art_polish() -> void:
	EnvTex.apply_material_texture(($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"soil", Color(0.50, 0.45, 0.37, 1.0), 0.35)
	EnvTex.apply_material_texture(($AsphaltRoad.mesh as PrimitiveMesh).material as StandardMaterial3D, &"asphalt", Color(0.24, 0.25, 0.26, 1.0), 0.45)
	EnvTex.apply_material_texture(($CompoundDoorstep/HomeBlock/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.72, 0.67, 0.58, 1.0), 0.4)
	EnvTex.apply_material_texture(($CompoundDoorstep/VerandaRoof.mesh as PrimitiveMesh).material as StandardMaterial3D, &"zinc_roof", Color(0.50, 0.52, 0.55, 1.0), 0.75)
	EnvTex.apply_material_texture(($Shops/BisiShop/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.22, 0.46, 0.44, 1.0), 0.45)

	# Fictional neighbourhood & campaign posters on Unity Row facades (non-real parties only)
	var posters := Node3D.new()
	posters.name = "StreetPosters"
	add_child(posters)
	_spawn_wall_poster(posters, Vector3(-3.16, 1.9, 9.2), PI * 0.5, Color(0.12, 0.44, 0.28, 1.0), "CIVIC NOTICE\nVOTE PEACEFULLY\nUNIT 001 OPENS 8 AM")
	_spawn_wall_poster(posters, Vector3(-3.06, 1.85, -3.5), PI * 0.5, Color(0.76, 0.32, 0.16, 1.0), "PEOPLE'S TOMORROW\nFIX UNITY ROW\nDRAINAGE CROSSING")
	_spawn_wall_poster(posters, Vector3(-3.16, 1.85, 4.0), PI * 0.5, Color(0.18, 0.34, 0.58, 1.0), "COMMON GROUND\nCLEAN MARKETS,\nSTEADY POWER")


func _spawn_wall_poster(parent: Node3D, pos: Vector3, rot_y: float, bg_color: Color, text: String) -> void:
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation.y = rot_y
	parent.add_child(holder)

	var board := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.15, 0.85, 0.04)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = bg_color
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


func _refresh_targets() -> void:
	_voter_card_target.enabled = not _has_voter_card
	_voter_card_mesh.visible = not _has_voter_card
	_danfo_target.enabled = _has_voter_card and not _departing
	_bisi_target.enabled = _has_voter_card and not _departing
	_trek_target.enabled = _has_voter_card and not _departing


func _on_response_selected(conversation_id: StringName, _node_id: StringName, response_id: StringName) -> void:
	match conversation_id:
		&"unity_voter_card":
			if response_id == &"take_card":
				_has_voter_card = true
				state.set_flag("picked_up_voter_card", true)
				state.set_objective("Head to Unit 001: board Mr. Sanni's Danfo (₦500), share Bisi's Keke (₦400), or trek the footpath (₦0).")
				state.post_notification("Voter card pocketed! Choose how to get to Polling Unit 001.")
				_refresh_targets()
		&"unity_danfo_stop":
			if response_id == &"board_danfo":
				if state.cash_naira >= 500:
					_pending_transport = &"danfo"
				else:
					state.post_notification("You need ₦500 for the danfo — you can trek Unity Row for free!")
		&"unity_bisi_keke":
			if response_id == &"share_keke":
				if state.cash_naira >= 400:
					_pending_transport = &"keke"
				else:
					state.post_notification("You need ₦400 to split the keke — you can trek Unity Row for free!")
		&"unity_trek_path":
			if response_id == &"trek_now":
				_pending_transport = &"trek"


func _on_conversation_closed(_conversation_id: StringName) -> void:
	if _pending_transport != &"":
		var mode := _pending_transport
		_pending_transport = &""
		_begin_departure(mode)


func _begin_departure(mode: StringName) -> void:
	if _departing:
		return
	_departing = true
	state.record_morning_transport(mode)
	_refresh_targets()
	_sync_controls()

	if mode == &"danfo":
		_audio.play_danfo_horn()
		_player.visible = false
		_ride_camera.global_position = Vector3(1.2, 2.3, 4.2)
		_ride_camera.look_at(_danfo.global_position + Vector3(0.0, 1.2, -4.0))
		_ride_camera.current = true
		var tween := create_tween().set_parallel(true)
		tween.tween_property(_danfo, "position:z", _danfo.position.z - 16.0, 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(_ride_camera, "position:z", _ride_camera.position.z - 12.0, 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tween.finished
	elif mode == &"keke":
		_audio.play_ui_chime()
		_slice_ui.show_subtitle("[Keke Napep] Engine sputters to life beside Bisi's cooler as you pull onto Unity Row.", false)
		_player.visible = false
		_ride_camera.global_position = Vector3(1.4, 2.0, 0.2)
		_ride_camera.look_at(_keke.global_position + Vector3(0.0, 1.0, -4.0))
		_ride_camera.current = true
		var tween := create_tween().set_parallel(true)
		tween.tween_property(_keke, "position:z", _keke.position.z - 14.0, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(_ride_camera, "position:z", _ride_camera.position.z - 10.0, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tween.finished
	else:
		_slice_ui.show_subtitle("[Unity Row Footpath] You step over the worn drainage slab and walk toward Ilupeju Primary School.", false)
		await get_tree().create_timer(0.8).timeout

	state.set_objective("Speak with Chidi or Mrs. Akinola near the voting canopy to check in.")
	SliceSession.handoff_to_polling_unit(state)
	get_tree().change_scene_to_file(POLLING_SCENE_PATH)


func _on_settings_changed(sensitivity: float, volume: float, subtitles: bool) -> void:
	_player.mouse_sensitivity = sensitivity
	_audio.set_master_volume(volume)
	_audio.subtitles_enabled = subtitles


func _input(event: InputEvent) -> void:
	if _dialogue_panel.is_conversation_open() or _departing:
		return
	if event.is_action_pressed(&"toggle_journal") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_slice_ui.toggle_journal()
	elif event.is_action_pressed(&"release_mouse") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_slice_ui.toggle_pause()


func _process(delta: float) -> void:
	var live := _slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY and not _dialogue_panel.is_conversation_open() and not _departing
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
	if not _has_voter_card:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _voter_card_target.global_position + Vector3(0.0, 1.2, 0.0), "Voter Card", true)
	else:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, _danfo.global_position + Vector3(0.0, 2.2, 0.0), "Danfo / Keke / Footpath", true)


func _sync_controls() -> void:
	if _dialogue_panel.is_conversation_open():
		return
	var blocked := _slice_ui.is_any_overlay_open() or _departing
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
