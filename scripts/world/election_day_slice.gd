extends Node3D
## Root controller for the playable Election Day vertical slice (v2).
##
## Composes the Lagos school polling compound, animated cast + background queue
## voters, Lagos danfo/cooler/booth/dusk-torchlight props, Create Your Citizen,
## Morning Danfo Arrival intro, StoryDirector, IncidentDirector, Secret Ballot,
## HUD Waypoint, footsteps/ambience audio, and Title/Journal/Pause/Epilogue UI.

const GameStateScript := preload("res://scripts/story/game_state.gd")
const PlayerControls := preload("res://player.gd")
const NigeriaMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const CHAPTER1_SCENE_PATH := "res://scenes/world/home_and_errand.tscn"
const CHAPTER2_SCENE_PATH := "res://scenes/world/pvc_collection_centre.tscn"
const CHAPTER3_SCENE_PATH := "res://scenes/world/campaign_town_hall.tscn"
const CHAPTER5_SCENE_PATH := "res://scenes/world/morning_after_aftermath.tscn"
const UNITY_ROW_SCENE_PATH := "res://scenes/world/unity_row_morning.tscn"
const DANFO_SHIFT_SCENE_PATH := "res://scenes/world/danfo_driving_shift.tscn"
const MULTIPLAYER_SCENE_PATH := "res://scenes/world/multiplayer_election_room.tscn"

@export var use_3d_unity_row_intro: bool = true

var state: ElectionGameState
var _footstep_accum: float = 0.0
var _world_map_overlay: NigeriaWorldMap

@onready var _player: PlayerControls = $PollingUnit/Player
@onready var _player_camera: Camera3D = $PollingUnit/Player/CameraPivot/SpringArm3D/Camera3D
@onready var _creator_camera: Camera3D = $CreatorCamera
@onready var _daylight: DirectionalLight3D = $PollingUnit/Daylight
@onready var _world_env: WorldEnvironment = $PollingUnit/WorldEnvironment
@onready var _spawn_marker: Marker3D = $SpawnMarker
@onready var _dusk_torchlights: Node3D = $SliceProps/DuskTorchlights
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _ballot_overlay: BallotOverlay = $BallotLayer/BallotOverlay
@onready var _counting_overlay: CountingOverlay = $CountingLayer/CountingOverlay
@onready var _creator_overlay: CharacterCreatorOverlay = $CreatorLayer/CharacterCreatorOverlay
@onready var _arrival_overlay: ArrivalOverlay = $ArrivalLayer/ArrivalOverlay
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _story_director: StoryDirector = $StoryDirector
@onready var _incident_director: IncidentDirector = $IncidentDirector
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var arrived_from_unity := SliceSession.skip_title_on_polling_entry
	var handed := SliceSession.consume_handoff()
	if handed != null:
		state = handed
	else:
		state = ElectionGameState.new()
	_player.respawn_marker_path = _player.get_path_to(_spawn_marker)
	_player.respawn_position = _spawn_marker.global_position

	var npcs := {
		&"mrs_akinola": $Cast/MrsAkinola,
		&"chidi": $Cast/Chidi,
		&"bisi": $Cast/Bisi,
		&"tunde": $Cast/Tunde,
		&"efe": $Cast/Efe,
	}
	var crowd: Array[SliceNPC] = []
	for child: Node in $QueueCrowd.get_children():
		if child is SliceNPC:
			crowd.append(child as SliceNPC)

	_incident_director.setup(npcs, _daylight, _world_env, _audio, crowd, _dusk_torchlights)
	_story_director.setup(state, _dialogue_panel)

	# Register NPC targets.
	for npc_id: StringName in npcs:
		var npc: SliceNPC = npcs[npc_id]
		_story_director.register_target(npc_id, npc.interaction_target)

	# Register world landmark targets.
	_story_director.register_target(&"noticeboard", $Landmarks/NoticeboardTarget)
	_story_director.register_target(&"ballot_booth", $Landmarks/BallotBoothTarget)
	_story_director.register_target(&"counting_table", $Landmarks/CountingTableTarget)
	_story_director.register_target(&"veranda_cover", $Landmarks/VerandaCoverTarget)
	_story_director.register_target(&"compound_gate", $Landmarks/CompoundGateTarget)

	# Wire director signals.
	_story_director.incident_triggered.connect(_incident_director.trigger_incident)
	_story_director.all_clear_triggered.connect(_incident_director.trigger_all_clear)
	_story_director.npc_move_requested.connect(_incident_director.move_npc_to_named_waypoint)
	_story_director.ballot_booth_requested.connect(_open_ballot_booth)
	_story_director.counting_table_requested.connect(_open_counting_table)
	_story_director.epilogue_requested.connect(_open_epilogue)
	state.phase_changed.connect(_on_phase_changed)

	# Wire audio & subtitle cues.
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)
	_dialogue_panel.conversation_opened.connect(func(_id: StringName) -> void: _audio.play_ui_chime())

	# Wire Character Creator & Morning Arrival.
	_creator_overlay.preview_profile_changed.connect(_on_creator_preview_changed)
	_creator_overlay.turntable_rotate_requested.connect(_on_creator_turntable_rotate)
	_creator_overlay.citizen_profile_confirmed.connect(_on_citizen_confirmed)
	_creator_overlay.creator_cancelled.connect(_on_creator_cancelled)
	_arrival_overlay.transport_selected.connect(_on_transport_selected)
	_arrival_overlay.arrival_finished.connect(_on_arrival_finished)

	# Wire ballot & counting overlays.
	_ballot_overlay.ballot_completed.connect(_on_ballot_completed)
	_ballot_overlay.ballot_cancelled.connect(_on_ballot_cancelled)
	_counting_overlay.counting_completed.connect(_on_counting_completed)
	_counting_overlay.counting_cancelled.connect(_on_counting_cancelled)

	# Wire SliceUI.
	_slice_ui.bind_state(state)
	_slice_ui.set_continue_available(ElectionGameState.save_exists())
	_slice_ui.start_new_game_requested.connect(open_character_creator)
	_slice_ui.continue_game_requested.connect(continue_saved_game)
	_slice_ui.danfo_shift_requested.connect(func() -> void: get_tree().change_scene_to_file(DANFO_SHIFT_SCENE_PATH))
	_slice_ui.multiplayer_room_requested.connect(func() -> void:
		SliceSession.active_state = state
		get_tree().change_scene_to_file(MULTIPLAYER_SCENE_PATH)
	)
	_slice_ui.nigeria_map_requested.connect(_open_nigeria_world_map)
	_slice_ui.chapter_jump_requested.connect(_on_chapter_jump_requested)
	_slice_ui.continue_chapter5_requested.connect(func() -> void:
		SliceSession.active_state = state
		get_tree().change_scene_to_file(CHAPTER5_SCENE_PATH)
	)
	_slice_ui.set_continue_chapter5_visible(true)
	_slice_ui.resume_requested.connect(_sync_gameplay_controls)
	_slice_ui.save_requested.connect(_save_current_game)
	_slice_ui.restart_requested.connect(open_character_creator)
	_slice_ui.quit_requested.connect(func() -> void: get_tree().quit())
	_slice_ui.overlay_state_changed.connect(func(_open: bool) -> void: _sync_gameplay_controls())
	_slice_ui.settings_changed.connect(_on_settings_changed)

	# Apply citizen appearance and enter either Title Screen or Courtyard directly if arriving from Unity Row.
	_apply_player_appearance_from_state()
	_incident_director.sync_to_state(state)
	if arrived_from_unity:
		_enter_courtyard_gameplay()
		_slice_ui.show_toast("Arrived at Ilupeju Community Primary School — Polling Unit 001.")
	else:
		_slice_ui.set_mode(SliceUI.Mode.TITLE)
		_sync_gameplay_controls()


func open_character_creator() -> void:
	if _dialogue_panel.is_conversation_open():
		_dialogue_panel.close_conversation()
	if _ballot_overlay.is_ballot_open():
		_ballot_overlay.close_ballot()
	if _arrival_overlay.is_arrival_open():
		_arrival_overlay.close_arrival()
	state.reset()
	_player.global_position = _spawn_marker.global_position
	_player.velocity = Vector3.ZERO
	_player.camera_pivot.rotation.y = 0.0
	var p_visual := _player.get_node_or_null("CharacterVisual") as Node3D
	if p_visual != null:
		p_visual.rotation.y = PI
	_incident_director.sync_to_state(state)
	_slice_ui.set_mode(SliceUI.Mode.GAMEPLAY)
	_slice_ui.get_node("%HUD").hide()
	_creator_camera.current = true
	_creator_overlay.open_creator(state.citizen_name)
	_sync_gameplay_controls()


## Direct entry into gameplay (used by tests or quick-start callers).
func start_new_game() -> void:
	if _dialogue_panel.is_conversation_open():
		_dialogue_panel.close_conversation()
	if _ballot_overlay.is_ballot_open():
		_ballot_overlay.close_ballot()
	if _creator_overlay.is_creator_open():
		_creator_overlay.close_creator()
	if _arrival_overlay.is_arrival_open():
		_arrival_overlay.close_arrival()
	state.reset()
	_apply_player_appearance_from_state()
	_enter_courtyard_gameplay()


func continue_saved_game() -> void:
	if not state.load_from_file():
		open_character_creator()
		return
	_apply_player_appearance_from_state()
	_player.global_position = state.player_position
	_player.velocity = Vector3.ZERO
	_player_camera.current = true
	_incident_director.sync_to_state(state)
	_story_director.refresh_targets()
	_slice_ui.set_mode(SliceUI.Mode.GAMEPLAY)
	_sync_gameplay_controls()
	_slice_ui.show_toast("Welcome back, %s — loaded saved progress at Unit 001." % state.citizen_name)


func _on_creator_preview_changed(profile: Dictionary) -> void:
	var skin_color: Color = GameStateScript.SKIN_PRESETS.get(profile.get("skin", &"rich_mahogany"), GameStateScript.SKIN_PRESETS[&"rich_mahogany"]).color
	var outfit: Dictionary = GameStateScript.OUTFIT_PRESETS.get(profile.get("outfit", &"casual_teal"), GameStateScript.OUTFIT_PRESETS[&"casual_teal"])
	_apply_player_appearance_full(
		skin_color,
		outfit.shirt,
		outfit.trousers,
		outfit.shoes,
		outfit.get("pattern", &"solid"),
		outfit.get("accent", Color(0.88, 0.72, 0.26, 1.0)),
		profile.get("headwear", &"none"),
		profile.get("eyewear", &"none"),
		profile.get("build", &"average")
	)


func _on_creator_turntable_rotate(delta_radians: float) -> void:
	var p_visual := _player.get_node_or_null("CharacterVisual") as Node3D
	if p_visual != null:
		p_visual.rotation.y += delta_radians


func _on_citizen_confirmed(profile: Dictionary) -> void:
	state.configure_citizen(
		String(profile.get("name", "Ada")),
		profile.get("origin", &"local_resident"),
		profile.get("skin", &"rich_mahogany"),
		profile.get("outfit", &"casual_teal"),
		profile.get("headwear", &"none"),
		profile.get("eyewear", &"none"),
		profile.get("build", &"average"),
		profile.get("priority", &"livelihood")
	)
	_apply_player_appearance_from_state()
	_audio.play_ui_chime()
	if use_3d_unity_row_intro and is_inside_tree() and get_tree().current_scene == self:
		SliceSession.active_state = state
		get_tree().change_scene_to_file(CHAPTER1_SCENE_PATH)
		return
	_arrival_overlay.open_arrival(state)
	_sync_gameplay_controls()


func _on_creator_cancelled() -> void:
	_player_camera.current = true
	_slice_ui.set_mode(SliceUI.Mode.TITLE)
	_sync_gameplay_controls()


func _open_nigeria_world_map() -> void:
	if _world_map_overlay == null:
		_world_map_overlay = NigeriaMapScene.instantiate() as NigeriaWorldMap
		$UILayer.add_child(_world_map_overlay)
		_world_map_overlay.back_requested.connect(func() -> void: _world_map_overlay.visible = false)
		_world_map_overlay.state_launch_requested.connect(func(_sid: String, scene_path: String) -> void:
			SliceSession.active_state = state
			get_tree().change_scene_to_file(scene_path)
		)
		_world_map_overlay.multiplayer_launch_requested.connect(func(sid: String) -> void:
			SliceSession.active_state = state
			SliceSession.multiplayer_state_id = sid
			get_tree().change_scene_to_file(MULTIPLAYER_SCENE_PATH)
		)
	_world_map_overlay.visible = true


func _on_chapter_jump_requested(chapter_id: StringName) -> void:
	state.reset()
	SliceSession.active_state = state
	match chapter_id:
		&"ch1":
			get_tree().change_scene_to_file(CHAPTER1_SCENE_PATH)
		&"ch2":
			get_tree().change_scene_to_file(CHAPTER2_SCENE_PATH)
		&"ch3":
			get_tree().change_scene_to_file(CHAPTER3_SCENE_PATH)
		&"unity":
			get_tree().change_scene_to_file(UNITY_ROW_SCENE_PATH)
		&"unit001":
			start_new_game()
		&"ch5":
			get_tree().change_scene_to_file(CHAPTER5_SCENE_PATH)


func _on_transport_selected(mode: StringName) -> void:
	state.record_morning_transport(mode)
	_audio.play_ui_chime()


func _on_arrival_finished() -> void:
	_enter_courtyard_gameplay()
	_slice_ui.show_toast("Arrived at Ilupeju Community Primary School — Polling Unit 001.")


func _enter_courtyard_gameplay() -> void:
	_player.global_position = _spawn_marker.global_position
	_player.velocity = Vector3.ZERO
	_player.camera_pivot.rotation.y = 0.0
	var p_visual := _player.get_node_or_null("CharacterVisual") as Node3D
	if p_visual != null:
		p_visual.rotation.y = 0.0
	_player_camera.current = true
	_incident_director.sync_to_state(state)
	_story_director.refresh_targets()
	_slice_ui.set_mode(SliceUI.Mode.GAMEPLAY)
	_sync_gameplay_controls()


func _apply_player_appearance_from_state() -> void:
	var outfit := state.get_outfit_colors()
	_apply_player_appearance_full(
		state.get_skin_color(),
		outfit.shirt,
		outfit.trousers,
		outfit.shoes,
		outfit.get("pattern", &"solid"),
		outfit.get("accent", Color(0.88, 0.72, 0.26, 1.0)),
		state.headwear_preset,
		state.eyewear_preset,
		state.build_preset
	)


func _apply_player_appearance_full(
	skin: Color,
	shirt: Color,
	trousers: Color,
	shoes: Color,
	pattern: StringName,
	accent: Color,
	headwear: StringName,
	eyewear: StringName,
	build: StringName
) -> void:
	var p_visual := _player.get_node_or_null("CharacterVisual")
	if p_visual != null and p_visual.has_method(&"apply_appearance"):
		p_visual.call(&"apply_appearance", skin, shirt, trousers, shoes, pattern, accent, headwear, eyewear, &"none", build)


func _save_current_game() -> void:
	state.player_position = _player.global_position
	var ok := state.save_to_file()
	_slice_ui.show_save_feedback(ok)
	_slice_ui.set_continue_available(ElectionGameState.save_exists())


func _on_phase_changed(new_phase: StringName) -> void:
	if new_phase == GameStateScript.PHASE_RELIEF:
		_audio.play_relief_cue()
	elif new_phase == GameStateScript.PHASE_AFTERMATH:
		_incident_director.trigger_dusk_aftermath()
	if _slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY and not _is_pre_gameplay_modal_open():
		state.player_position = _player.global_position
		state.save_to_file()
		_slice_ui.set_continue_available(true)


func _open_ballot_booth() -> void:
	_slice_ui.get_node("%HUD").hide()
	_ballot_overlay.open_ballot()
	_sync_gameplay_controls()


func _on_ballot_completed(did_vote: bool) -> void:
	_story_director.complete_ballot_ui(did_vote)
	_audio.play_ui_chime()
	if _slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY:
		_slice_ui.get_node("%HUD").show()
	_sync_gameplay_controls()


func _on_ballot_cancelled() -> void:
	if _slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY:
		_slice_ui.get_node("%HUD").show()
	_sync_gameplay_controls()


func _open_counting_table() -> void:
	_slice_ui.get_node("%HUD").hide()
	_counting_overlay.open_counting()
	_sync_gameplay_controls()


func _on_counting_completed(spotted_discrepancy: bool, action: StringName) -> void:
	_story_director.complete_counting_ui(spotted_discrepancy, action)
	_audio.play_ui_chime()
	if _slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY:
		_slice_ui.get_node("%HUD").show()
	_sync_gameplay_controls()


func _on_counting_cancelled() -> void:
	if _slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY:
		_slice_ui.get_node("%HUD").show()
	_sync_gameplay_controls()


func _open_epilogue() -> void:
	_slice_ui.set_mode(SliceUI.Mode.EPILOGUE)
	_sync_gameplay_controls()


func _on_settings_changed(sensitivity: float, volume: float, subtitles: bool) -> void:
	_player.mouse_sensitivity = sensitivity
	_audio.set_master_volume(volume)
	_audio.subtitles_enabled = subtitles


func _is_pre_gameplay_modal_open() -> bool:
	return _creator_overlay.is_creator_open() or _arrival_overlay.is_arrival_open() or _counting_overlay.is_counting_open()


func _input(event: InputEvent) -> void:
	if _dialogue_panel.is_conversation_open() or _ballot_overlay.is_ballot_open() or _is_pre_gameplay_modal_open():
		return
	if _slice_ui.get_mode() in [SliceUI.Mode.TITLE, SliceUI.Mode.EPILOGUE]:
		return

	if event.is_action_pressed(&"toggle_journal") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_slice_ui.toggle_journal()
	elif event.is_action_pressed(&"release_mouse") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_slice_ui.toggle_pause()


func _process(delta: float) -> void:
	var gameplay_live := (
		_slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY
		and not _dialogue_panel.is_conversation_open()
		and not _ballot_overlay.is_ballot_open()
		and not _is_pre_gameplay_modal_open()
	)
	_update_footsteps(delta, gameplay_live)
	_update_waypoint(gameplay_live)
	_update_npc_labels(gameplay_live)


func _update_npc_labels(gameplay_live: bool) -> void:
	var allow := gameplay_live
	for container_name: String in ["Cast", "QueueCrowd"]:
		var container := get_node_or_null(container_name)
		if container == null:
			continue
		for child: Node in container.get_children():
			if child is SliceNPC:
				(child as SliceNPC).update_label_visibility(_player.global_position, allow)


func _update_footsteps(delta: float, gameplay_live: bool) -> void:
	if not gameplay_live or not _player.is_on_floor():
		_footstep_accum = 0.0
		return
	var h_speed := Vector2(_player.velocity.x, _player.velocity.z).length()
	if h_speed < 0.5:
		_footstep_accum = 0.0
		return
	var is_running := h_speed > 6.5
	var step_interval := 0.30 if is_running else 0.48
	_footstep_accum += delta
	if _footstep_accum >= step_interval:
		_footstep_accum = 0.0
		_audio.play_footstep(is_running)


func _update_waypoint(gameplay_live: bool) -> void:
	if not gameplay_live:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, Vector3.ZERO, "", false)
		return
	var target_node: Node3D = null
	var label := ""
	match state.phase:
		GameStateScript.PHASE_MORNING:
			if not state.has_flag("met_chidi"):
				target_node = $Cast/Chidi
				label = "Chidi"
			else:
				target_node = $Cast/MrsAkinola
				label = "Mrs. Akinola"
		GameStateScript.PHASE_QUEUE:
			if not state.has_flag("paid_tunde") and not state.has_flag("refused_tunde"):
				target_node = $Cast/Tunde
				label = "Tunde / Queue"
			else:
				target_node = $Cast/MrsAkinola
				label = "Mrs. Akinola"
		GameStateScript.PHASE_RELIEF:
			target_node = $Cast/MrsAkinola
			label = "Mrs. Akinola (Accreditation)"
		GameStateScript.PHASE_INCIDENT:
			if not state.has_flag("checked_on_chidi"):
				target_node = $Cast/Chidi
				label = "Check on Chidi!"
			else:
				target_node = $Landmarks/VerandaCoverTarget
				label = "Veranda Shelter"
		GameStateScript.PHASE_RECOVERY:
			if state.vote_status == &"not_voted":
				target_node = $Landmarks/BallotBoothTarget
				label = "Secret Ballot Booth"
			else:
				target_node = $Landmarks/CompoundGateTarget
				label = "Main Gate"
		GameStateScript.PHASE_AFTERMATH:
			if not state.has_flag("counting_assessed") and not state.has_flag("left_during_incident"):
				target_node = $Landmarks/CountingTableTarget
				label = "Torchlit Counting Table"
			else:
				target_node = $Landmarks/CompoundGateTarget
				label = "Main Gate (Head Home)"
	if target_node != null:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, target_node.global_position + Vector3(0.0, 2.0, 0.0), label, true)
	else:
		_slice_ui.update_waypoint(_player_camera, _player.global_position, Vector3.ZERO, "", false)


func _sync_gameplay_controls() -> void:
	if _dialogue_panel.is_conversation_open():
		return
	var blocked := _slice_ui.is_any_overlay_open() or _ballot_overlay.is_ballot_open() or _is_pre_gameplay_modal_open()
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
