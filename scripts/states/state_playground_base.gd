extends Node3D
## Shared runtime base for hand-crafted Nigerian State Playgrounds (#20–#37).
##
## Subclasses supply unique state identity, landmarks, 10-stall markets, NPCs,
## transit coaches, and 2 distinct polling venues while inheriting identical
## HUD, CityMiniMap, NigeriaWorldMap, Dialogue, Audio, and Travel wiring.

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const CityKit := preload("res://scripts/world/nigerian_city_kit.gd")
const CityMiniMapScript := preload("res://scripts/ui/city_minimap.gd")
const NigeriaMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const SliceNPCScene := preload("res://scenes/characters/slice_npc.tscn")
const KekeScene := preload("res://scenes/props/lagos_keke.tscn")

const MAIN_SLICE_PATH := "res://scenes/world/election_day_slice.tscn"
const MULTIPLAYER_PATH := "res://scenes/world/multiplayer_election_room.tscn"
const WORLD_HALF_EXTENT: float = 80.0

var state: ElectionGameState
var venues: Array[Dictionary] = []
var minimap: CityMiniMap
var world_map: NigeriaWorldMap
var _pedestrians: Array[Dictionary] = []
var _kiosk_count: int = 0
var _pending_action: StringName = &""
var _footstep_accum: float = 0.0
var _cfg: Dictionary = {}

var _player: PlayerControls
var _world_root: Node3D
var _npcs_root: Node3D
var _dialogue_panel: DialoguePanel
var _interaction_controller: Node
var _slice_ui: SliceUI
var _audio: SliceAudio


func _ready() -> void:
	_player = $Player as PlayerControls
	_dialogue_panel = $DialogueLayer/DialoguePanel as DialoguePanel
	_interaction_controller = $InteractionController
	_slice_ui = $UILayer/SliceUI as SliceUI
	_audio = $SliceAudio as SliceAudio

	_cfg = _get_state_config()
	_world_root = get_node(String(_cfg.get("world_node", "StateCity"))) as Node3D
	_npcs_root = get_node(String(_cfg.get("npcs_node", "StateCitizens"))) as Node3D
	venues.clear()
	for v: Variant in _cfg.get("venues", []):
		if v is Dictionary:
			venues.append(v as Dictionary)

	var handed := SliceSession.consume_handoff()
	state = handed if handed != null else ElectionGameState.new()

	_build_base_roads()
	_build_state_landmarks()
	_spawn_state_citizens_and_transit()
	_apply_player_appearance()

	_player.respawn_position = Vector3(0.0, 1.0, 26.0)
	_player.global_position = Vector3(0.0, 1.0, 26.0)
	_player.camera_pivot.rotation.y = 0.0

	state.set_objective(String(_cfg.get("objective", "Explore State Playground. Press M for Map.")))
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(_id: StringName) -> void: _audio.play_ui_chime())
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override(String(_cfg.get("header", "STATE PLAYGROUND")))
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

	minimap = CityMiniMapScript.new()
	minimap.name = "CityMiniMap"
	$UILayer.add_child(minimap)
	minimap.configure(String(_cfg.get("name", "Nigeria")), WORLD_HALF_EXTENT, venues)

	world_map = NigeriaMapScene.instantiate() as NigeriaWorldMap
	world_map.visible = false
	$UILayer.add_child(world_map)
	world_map.select_state(String(_cfg.get("id", "lagos")))
	world_map.back_requested.connect(close_world_map)
	world_map.state_launch_requested.connect(_on_world_map_travel)
	world_map.multiplayer_launch_requested.connect(_on_world_map_multiplayer)

	_sync_controls()
	_slice_ui.show_toast(String(_cfg.get("toast", "Welcome!")))


func _get_state_config() -> Dictionary:
	return {}


func _build_state_landmarks() -> void:
	pass


func _spawn_state_citizens_and_transit() -> void:
	pass


func _build_base_roads() -> void:
	var soil_col: Color = _cfg.get("soil_color", Color(0.56, 0.44, 0.34, 1.0))
	var g_mat := ($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D
	EnvTex.apply_material_texture(g_mat, &"soil", soil_col, 0.18)

	var road_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(road_mat, &"asphalt", Color(0.19, 0.21, 0.23, 1.0), 0.30)

	var rw: float = float(_cfg.get("road_width", 15.5))
	var has_wf: bool = bool(_cfg.get("has_waterfront", false))
	var ns_len: float = 148.0 if has_wf else 156.0
	var ns_z: float = 4.0 if has_wf else 0.0
	for r_spec: Array in [[Vector3(0, 0.03, ns_z), Vector3(rw, 0.06, ns_len)], [Vector3(0, 0.03, 0), Vector3(156.0, 0.06, rw)]]:
		var road := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = r_spec[1]
		rm.material = road_mat
		road.mesh = rm
		road.position = r_spec[0]
		_world_root.add_child(road)

	var median_mat := StandardMaterial3D.new()
	median_mat.albedo_color = _cfg.get("median_color", Color(0.14, 0.46, 0.32, 1.0))
	median_mat.roughness = 0.85
	var dash_mat := StandardMaterial3D.new()
	dash_mat.albedo_color = _cfg.get("dash_color", Color(0.96, 0.92, 0.72, 1.0))

	var north_med_z: float = -41.0 if has_wf else -46.0
	var north_med_len: float = 46.0 if has_wf else 54.0
	for m_spec: Array in [
		[Vector3(0.0, 0.09, north_med_z), Vector3(1.5, 0.14, north_med_len)],
		[Vector3(0.0, 0.09, 44.0), Vector3(1.5, 0.14, 48.0)],
		[Vector3(-46.0, 0.09, 0.0), Vector3(54.0, 0.14, 1.5)],
		[Vector3(46.0, 0.09, 0.0), Vector3(54.0, 0.14, 1.5)],
	]:
		var med := MeshInstance3D.new()
		var mm := BoxMesh.new()
		mm.size = m_spec[1]
		mm.material = median_mat
		med.mesh = mm
		med.position = m_spec[0]
		_world_root.add_child(med)

	var offsets: Array = [-56.0, -40.0, -24.0, 28.0, 46.0, 64.0] if has_wf else [-64.0, -46.0, -28.0, 28.0, 46.0, 64.0]
	for offset_v: Variant in offsets:
		var offset := float(offset_v)
		for lane_off: float in [-4.0, 4.0]:
			var d_ns := MeshInstance3D.new()
			var m_ns := BoxMesh.new()
			m_ns.size = Vector3(0.28, 0.08, 5.5)
			m_ns.material = dash_mat
			d_ns.mesh = m_ns
			d_ns.position = Vector3(lane_off, 0.04, offset)
			_world_root.add_child(d_ns)

			var d_ew := MeshInstance3D.new()
			var m_ew := BoxMesh.new()
			m_ew.size = Vector3(5.5, 0.08, 0.28)
			m_ew.material = dash_mat
			d_ew.mesh = m_ew
			d_ew.position = Vector3(offset, 0.04, lane_off)
			_world_root.add_child(d_ew)


func _spawn_kiosk_quarter(kiosks: Array[Array], plaza_title: String, plaza_accent: Color) -> void:
	_kiosk_count = kiosks.size()
	for ks: Array in kiosks:
		CityKit.spawn_market_kiosk(_world_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.86, 0.80, 0.70, 1.0), plaza_title, plaza_accent)


func _spawn_boulevard_trees(palm_left: bool, palm_right: bool) -> void:
	var has_wf: bool = bool(_cfg.get("has_waterfront", false))
	var zs: Array = [-50.0, -34.0, -18.0, 18.0, 36.0, 50.0] if has_wf else [-54.0, -36.0, -18.0, 18.0, 36.0, 50.0]
	for z_v: Variant in zs:
		var z_pos := float(z_v)
		CityKit.spawn_street_lamp(_world_root, Vector3(-10.0, 0.0, z_pos))
		CityKit.spawn_street_lamp(_world_root, Vector3(10.0, 0.0, z_pos))
		CityKit.spawn_tree(_world_root, Vector3(-13.5, 0.0, z_pos + 3.5), palm_left)
		CityKit.spawn_tree(_world_root, Vector3(13.5, 0.0, z_pos - 3.5), palm_right)
	for x_pos: float in [-50.0, -28.0, 28.0, 50.0]:
		CityKit.spawn_street_lamp(_world_root, Vector3(x_pos, 0.0, -10.0))
		CityKit.spawn_street_lamp(_world_root, Vector3(x_pos, 0.0, 10.0))
		CityKit.spawn_tree(_world_root, Vector3(x_pos, 0.0, -13.5), palm_left)


func _spawn_standard_kekes_and_pedestrians(id_prefix: String, citizen_title: String, routes: Array[Array]) -> void:
	for k_spec: Array in [[Vector3(34.0, 0.0, 15.0), 0.5], [Vector3(-16.0, 0.0, 25.0), -0.35]]:
		var keke := KekeScene.instantiate() as Node3D
		keke.position = k_spec[0]
		keke.rotation.y = float(k_spec[1])
		_world_root.add_child(keke)
	for i: int in range(routes.size()):
		var r := routes[i]
		var ped := SliceNPCScene.instantiate() as SliceNPC
		ped.npc_id = StringName("%s_ped_%d" % [id_prefix, i])
		ped.display_name = citizen_title
		ped.show_name_label = false
		ped.interactable = false
		ped.shirt_color = r[2]
		ped.headwear = r[3]
		ped.position = r[0]
		_npcs_root.add_child(ped)
		ped.move_to(r[1], false)
		_pedestrians.append({"node": ped, "a": r[0], "b": r[1], "going_b": true})


func open_world_map() -> void:
	if world_map == null:
		return
	world_map.visible = true
	if minimap != null:
		minimap.visible = false
	_sync_controls()


func close_world_map() -> void:
	if world_map == null:
		return
	world_map.visible = false
	if minimap != null:
		minimap.visible = true
	_sync_controls()


func _on_world_map_travel(state_id: String, scene_path: String) -> void:
	close_world_map()
	if state_id == String(_cfg.get("id", "")):
		_slice_ui.show_toast("You are already exploring %s Playground!" % String(_cfg.get("name", "")))
		return
	if not scene_path.is_empty():
		SliceSession.active_state = state
		get_tree().change_scene_to_file(scene_path)


func _on_world_map_multiplayer(state_id: String) -> void:
	close_world_map()
	SliceSession.active_state = state
	SliceSession.multiplayer_state_id = state_id
	get_tree().change_scene_to_file(MULTIPLAYER_PATH)


func _on_response_selected(conversation_id: StringName, _node_id: StringName, response_id: StringName) -> void:
	var park_conv: StringName = _cfg.get("park_conv", &"")
	var mkt_conv: StringName = _cfg.get("market_conv", &"")
	var pu_conv: StringName = _cfg.get("polling_conv", &"")
	var park_routes: Dictionary = _cfg.get("park_routes", {})
	var mkt_items: Dictionary = _cfg.get("market_items", {})

	if conversation_id == park_conv:
		if response_id == &"open_nigeria_map":
			_pending_action = &"open_map"
		elif park_routes.has(String(response_id)):
			_pending_action = StringName("route:" + String(park_routes[String(response_id)]))
	elif conversation_id == mkt_conv and mkt_items.has(String(response_id)):
		var item: Dictionary = mkt_items[String(response_id)]
		if state.apply_cash_transaction(String(item.tx_id), -int(item.cost)):
			state.post_notification(String(item.ok_msg) + (" Wallet: ₦%d." % state.cash_naira))
		else:
			state.post_notification(String(item.repeat_msg))
	elif conversation_id == pu_conv:
		if response_id == &"enter_unit_001_story":
			_pending_action = &"unit_001"
		elif String(response_id).begins_with("enter_multiplayer"):
			_pending_action = &"multiplayer"


func _on_conversation_closed(_conversation_id: StringName) -> void:
	var act := _pending_action
	_pending_action = &""
	var act_s := String(act)
	if act_s.begins_with("route:"):
		SliceSession.active_state = state
		get_tree().change_scene_to_file(act_s.substr(6))
	elif act == &"open_map":
		open_world_map()
	elif act == &"unit_001":
		SliceSession.handoff_to_polling_unit(state)
		get_tree().change_scene_to_file(MAIN_SLICE_PATH)
	elif act == &"multiplayer":
		SliceSession.active_state = state
		SliceSession.multiplayer_state_id = String(_cfg.get("id", "lagos"))
		get_tree().change_scene_to_file(MULTIPLAYER_PATH)


func _input(event: InputEvent) -> void:
	if _dialogue_panel.is_conversation_open():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kev := event as InputEventKey
		if kev.keycode == KEY_M:
			get_viewport().set_input_as_handled()
			if world_map.visible:
				close_world_map()
			else:
				open_world_map()
			return
	if event.is_action_pressed(&"toggle_journal") and not event.is_echo() and not world_map.visible:
		get_viewport().set_input_as_handled()
		_slice_ui.toggle_journal()
	elif event.is_action_pressed(&"release_mouse") and not event.is_echo():
		get_viewport().set_input_as_handled()
		if world_map.visible:
			close_world_map()
		else:
			_slice_ui.toggle_pause()


func _process(delta: float) -> void:
	var live := _slice_ui.get_mode() == SliceUI.Mode.GAMEPLAY and not _dialogue_panel.is_conversation_open() and not world_map.visible
	_update_footsteps(delta, live)
	if minimap != null:
		minimap.update_player(_player.global_position, _player.camera_pivot.rotation.y)
	for child: Node in _npcs_root.get_children():
		if child is SliceNPC:
			(child as SliceNPC).update_label_visibility(_player.global_position, live)
	for p_info: Dictionary in _pedestrians:
		var ped: SliceNPC = p_info.node
		if ped == null or not is_instance_valid(ped):
			continue
		var dest: Vector3 = p_info.b if bool(p_info.going_b) else p_info.a
		if ped.global_position.distance_to(dest) < 1.2:
			p_info["going_b"] = not bool(p_info.going_b)
			ped.move_to(p_info.b if bool(p_info.going_b) else p_info.a, false)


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


func _on_settings_changed(sensitivity: float, volume: float, subtitles: bool) -> void:
	_player.mouse_sensitivity = sensitivity
	_audio.set_master_volume(volume)
	_audio.subtitles_enabled = subtitles


func _sync_controls() -> void:
	if _dialogue_panel.is_conversation_open():
		return
	var blocked := _slice_ui.is_any_overlay_open() or (world_map != null and world_map.visible)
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
