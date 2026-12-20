extends Node3D
## State #1 (Flagship Hand-Crafted Playground): LAGOS STATE — Multi-District 3D City.
##
## A spacious 160m x 160m walkable Lagos playground uniting 5 distinct venues:
## 1) Marina / Victoria Island Skyscraper Avenue (NW)
## 2) Balogun Bustling Market & Kiosk Quarter (SW)
## 3) Eko Freedom Roundabout & Cross-Boulevards (Center)
## 4) Ojuelegba Motor Park & Interstate Hub (East)
## 5) Two Separate Live Polling Venues: Unit 001 (NE) & Unit 002 (SE)
##
## Includes live PUBG-style corner CityMiniMap, animated Lagos pedestrians,
## press M for the 36-State + FCT Nigeria World Map, and direct venue transitions.

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const CityKit := preload("res://scripts/world/nigerian_city_kit.gd")
const CityMiniMapScript := preload("res://scripts/ui/city_minimap.gd")
const NigeriaMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const SliceNPCScene := preload("res://scenes/characters/slice_npc.tscn")
const DanfoScene := preload("res://scenes/props/lagos_danfo.tscn")
const KekeScene := preload("res://scenes/props/lagos_keke.tscn")

const MAIN_SLICE_PATH := "res://scenes/world/election_day_slice.tscn"
const ABUJA_PATH := "res://scenes/states/fct_abuja_playground.tscn"
const DANFO_SHIFT_PATH := "res://scenes/world/danfo_driving_shift.tscn"
const MULTIPLAYER_PATH := "res://scenes/world/multiplayer_election_room.tscn"

const WORLD_HALF_EXTENT: float = 80.0

var state: ElectionGameState
var venues: Array[Dictionary] = []
var minimap: CityMiniMap
var world_map: NigeriaWorldMap
var _pedestrians: Array[Dictionary] = []
var _pending_action: StringName = &""
var _footstep_accum: float = 0.0

@onready var _player: PlayerControls = $Player
@onready var _world_root: Node3D = $LagosCity
@onready var _npcs_root: Node3D = $LagosCitizens
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var handed := SliceSession.consume_handoff()
	state = handed if handed != null else ElectionGameState.new()

	_define_venues()
	_build_lagos_city()
	_spawn_lagos_citizens_and_vehicles()
	_apply_player_appearance()

	_player.respawn_position = Vector3(0.0, 1.0, 22.0)
	_player.global_position = Vector3(0.0, 1.0, 22.0)
	_player.camera_pivot.rotation.y = 0.0

	state.set_objective("Explore Lagos: Marina Skyscrapers (NW), Balogun Kiosk Market (SW), Ojuelegba Motor Park (E), & Polling Units 001/002. Press M for Nigeria Map (36 States + FCT).")
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(_id: StringName) -> void: _audio.play_ui_chime())
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override("LAGOS STATE PLAYGROUND (1 / 37)  •  MULTI-DISTRICT")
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

	# Add Live Corner Mini-Map & 36-State Nigeria World Map Overlay
	minimap = CityMiniMapScript.new()
	minimap.name = "CityMiniMap"
	$UILayer.add_child(minimap)
	minimap.configure("Lagos", WORLD_HALF_EXTENT, venues)

	world_map = NigeriaMapScene.instantiate() as NigeriaWorldMap
	world_map.visible = false
	$UILayer.add_child(world_map)
	world_map.select_state("lagos")
	world_map.back_requested.connect(close_world_map)
	world_map.state_launch_requested.connect(_on_world_map_travel)
	world_map.multiplayer_launch_requested.connect(_on_world_map_multiplayer)

	_sync_controls()
	_slice_ui.show_toast("Welcome to Lagos State Playground! Sprint (Shift) across 5 districts or press M for the 36-State Nigeria Map.")


func _define_venues() -> void:
	venues = [
		{"id": "marina", "name": "Marina Skyscrapers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.32, 0.78, 0.96, 1.0)},
		{"id": "balogun", "name": "Balogun Kiosk Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.98, 0.66, 0.24, 1.0)},
		{"id": "roundabout", "name": "Eko Freedom Roundabout", "short_label": "EKO", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.88, 0.44, 1.0)},
		{"id": "motor_park", "name": "Ojuelegba Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.96, 0.82, 0.16, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Ilupeju)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.28, 0.88, 0.52, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Balogun)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.28, 0.88, 0.52, 1.0)},
	]


func _build_lagos_city() -> void:
	# Textured sandy urban ground & cross-boulevard asphalt roads
	var g_mat := ($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D
	EnvTex.apply_material_texture(g_mat, &"soil", Color(0.49, 0.45, 0.38, 1.0), 0.18)

	var road_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(road_mat, &"asphalt", Color(0.22, 0.23, 0.25, 1.0), 0.32)

	for r_spec: Array in [[Vector3(0, 0.03, 0), Vector3(14.0, 0.06, 156.0)], [Vector3(0, 0.03, 0), Vector3(156.0, 0.06, 14.0)]]:
		var road := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = r_spec[1]
		rm.material = road_mat
		road.mesh = rm
		road.position = r_spec[0]
		_world_root.add_child(road)

	# White lane dashes along NS & EW boulevards
	var dash_mat := StandardMaterial3D.new()
	dash_mat.albedo_color = Color(0.92, 0.90, 0.82, 1.0)
	for offset: float in [-64.0, -48.0, -32.0, -18.0, 18.0, 32.0, 48.0, 64.0]:
		var d_ns := MeshInstance3D.new()
		var m_ns := BoxMesh.new()
		m_ns.size = Vector3(0.35, 0.08, 6.0)
		m_ns.material = dash_mat
		d_ns.mesh = m_ns
		d_ns.position = Vector3(0.0, 0.04, offset)
		_world_root.add_child(d_ns)

		var d_ew := MeshInstance3D.new()
		var m_ew := BoxMesh.new()
		m_ew.size = Vector3(6.0, 0.08, 0.35)
		m_ew.material = dash_mat
		d_ew.mesh = m_ew
		d_ew.position = Vector3(offset, 0.04, 0.0)
		_world_root.add_child(d_ew)

	# Center: Eko Freedom Roundabout
	CityKit.spawn_roundabout(_world_root, Vector3.ZERO, 9.5, "EKO FREEDOM ROUNDABOUT\nLAGOS STATE")

	# 1. North-West District: Marina & Victoria Island Skyscrapers + Plazas
	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 15.0, 14.0, 14, Color(0.16, 0.42, 0.56, 1.0), Color(0.74, 0.72, 0.68, 1.0), "MARINA HARBOUR HEIGHTS")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 13.0, 13.0, 11, Color(0.18, 0.34, 0.52, 1.0), Color(0.68, 0.66, 0.62, 1.0), "LAGOS FINTECH PLAZA")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.0, 12.0, 12, Color(0.14, 0.46, 0.48, 1.0), Color(0.72, 0.70, 0.66, 1.0), "ATLANTIC TRADE CENTRE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 12.0, 12.0, 9, Color(0.20, 0.38, 0.54, 1.0), Color(0.76, 0.73, 0.65, 1.0), "ECOWAS COMMERCE TOWER")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-20.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.74, 0.69, 0.60, 1.0), "VICTORIA BANK & PLAZA", Color(0.12, 0.36, 0.54, 1.0))
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-44.0, 0.0, -14.0), 0.0, 12.0, 7.5, 2, Color(0.24, 0.46, 0.44, 1.0), "LAGOS PHONES & TECH HUB", Color(0.78, 0.34, 0.16, 1.0))

	# 2. South-West District: Balogun Bustling Market & Kiosks Quarter
	var kiosk_specs: Array[Array] = [
		[Vector3(-22.0, 0.0, 20.0), 0.0, Color(0.84, 0.24, 0.20, 1.0), "MAMA PUT & COLD ZOBO"],
		[Vector3(-29.0, 0.0, 20.0), 0.0, Color(0.16, 0.48, 0.74, 1.0), "PHONE POS & CHARGERS"],
		[Vector3(-36.0, 0.0, 20.0), 0.0, Color(0.90, 0.68, 0.16, 1.0), "ANKARA & LACE STALL"],
		[Vector3(-43.0, 0.0, 20.0), 0.0, Color(0.16, 0.54, 0.34, 1.0), "FRESH PLANTAIN & RICE"],
		[Vector3(-22.0, 0.0, 32.0), PI, Color(0.72, 0.28, 0.52, 1.0), "BALOGUN SHOES & BAGS"],
		[Vector3(-29.0, 0.0, 32.0), PI, Color(0.18, 0.52, 0.48, 1.0), "BISI TAILORING ANNEX"],
		[Vector3(-36.0, 0.0, 32.0), PI, Color(0.86, 0.42, 0.18, 1.0), "COLD WATER & SNACKS"],
		[Vector3(-43.0, 0.0, 32.0), PI, Color(0.26, 0.38, 0.64, 1.0), "GEN PARTS & ELECTRONICS"],
	]
	for ks: Array in kiosk_specs:
		CityKit.spawn_market_kiosk(_world_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-34.0, 0.0, 48.0), PI, 20.0, 8.0, 3, Color(0.72, 0.60, 0.44, 1.0), "BALOGUN MAIN MARKET PLAZA", Color(0.14, 0.44, 0.30, 1.0))

	# 3. East District: Ojuelegba Motor Park & Interstate Travel Hub
	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 16.0, 8.0, 2, Color(0.76, 0.66, 0.42, 1.0), "OJUELEGBA INTERSTATE MOTOR PARK", Color(0.82, 0.56, 0.12, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(14.0, 0.0, -14.0), -0.5, Color(0.12, 0.42, 0.28, 1.0), "LAGOS STATE PLAYGROUND\nPRESS M: 36 STATES + FCT MAP")
	CityKit.spawn_billboard(_world_root, Vector3(-14.0, 0.0, 14.0), 2.5, Color(0.76, 0.30, 0.16, 1.0), "BALOGUN KIOSK MARKET\n& MARINA SKYSCRAPERS")

	# 4. North-East & South-East: TWO Separate Live Polling Venues!
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "ILUPEJU SCHOOL GATE", &"lagos_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.74, 0.72, 0.66, 1.0), "ILUPEJU COMMUNITY PRIMARY SCHOOL", Color(0.12, 0.44, 0.28, 1.0))

	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "BALOGUN MARKET SQUARE", &"lagos_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 16.0, 7.5, 2, Color(0.68, 0.64, 0.56, 1.0), "LAGOS ISLAND CIVIC ANNEX", Color(0.18, 0.34, 0.58, 1.0))

	# Coastal Lagos Palm Trees & Streetlights along boulevards
	for z_pos: float in [-54.0, -34.0, -18.0, 18.0, 34.0, 54.0]:
		CityKit.spawn_street_lamp(_world_root, Vector3(-9.0, 0.0, z_pos))
		CityKit.spawn_street_lamp(_world_root, Vector3(9.0, 0.0, z_pos))
		CityKit.spawn_tree(_world_root, Vector3(-12.5, 0.0, z_pos + 4.0), true)
		CityKit.spawn_tree(_world_root, Vector3(12.5, 0.0, z_pos - 4.0), true)
	for x_pos: float in [-50.0, -28.0, 28.0, 50.0]:
		CityKit.spawn_street_lamp(_world_root, Vector3(x_pos, 0.0, -9.0))
		CityKit.spawn_street_lamp(_world_root, Vector3(x_pos, 0.0, 9.0))


func _spawn_lagos_citizens_and_vehicles() -> void:
	# Motor Park Yellow Danfos & Kekes
	for d_spec: Array in [[Vector3(40.0, 0.0, 2.0), 0.0], [Vector3(46.0, 0.0, 12.0), -0.35], [Vector3(-12.0, 0.0, -34.0), PI * 0.5]]:
		var danfo := DanfoScene.instantiate() as Node3D
		danfo.position = d_spec[0]
		danfo.rotation.y = float(d_spec[1])
		_world_root.add_child(danfo)

	for k_spec: Array in [[Vector3(34.0, 0.0, 14.0), 0.5], [Vector3(-18.0, 0.0, 24.0), -0.4]]:
		var keke := KekeScene.instantiate() as Node3D
		keke.position = k_spec[0]
		keke.rotation.y = float(k_spec[1])
		_world_root.add_child(keke)

	# Key Interactive Lagos NPCs (Motor Park Dispatcher & Balogun Trader)
	var dispatcher := SliceNPCScene.instantiate() as SliceNPC
	dispatcher.npc_id = &"lagos_dispatcher"
	dispatcher.display_name = "Ojuelegba Dispatcher"
	dispatcher.role_subtitle = "36 States + FCT Travel"
	dispatcher.default_conversation_id = &"lagos_interstate_park"
	dispatcher.shirt_color = Color(0.90, 0.70, 0.16, 1.0)
	dispatcher.headwear = &"cap"
	dispatcher.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(dispatcher)

	var trader := SliceNPCScene.instantiate() as SliceNPC
	trader.npc_id = &"balogun_sade"
	trader.display_name = "Aunty Sade (Balogun)"
	trader.role_subtitle = "Kiosk Market Trader"
	trader.default_conversation_id = &"lagos_balogun_trader"
	trader.shirt_color = Color(0.76, 0.28, 0.24, 1.0)
	trader.accent_color = Color(0.96, 0.78, 0.26, 1.0)
	trader.fabric_pattern = &"ankara_diamond"
	trader.headwear = &"gele"
	trader.position = Vector3(-25.5, 0.0, 24.0)
	_npcs_root.add_child(trader)

	# Walking Bustling Lagos Pedestrians across sidewalks!
	var routes: Array[Array] = [
		[Vector3(-10.5, 0.0, 26.0), Vector3(-10.5, 0.0, -32.0), Color(0.16, 0.42, 0.52, 1.0), &"fila"],
		[Vector3(10.5, 0.0, -28.0), Vector3(10.5, 0.0, 28.0), Color(0.56, 0.18, 0.26, 1.0), &"headtie"],
		[Vector3(-42.0, 0.0, 26.0), Vector3(-16.0, 0.0, 26.0), Color(0.78, 0.54, 0.16, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -10.5), Vector3(50.0, 0.0, -10.5), Color(0.16, 0.44, 0.28, 1.0), &"none"],
		[Vector3(-46.0, 0.0, -10.5), Vector3(-16.0, 0.0, -10.5), Color(0.86, 0.86, 0.82, 1.0), &"fila"],
	]
	for i: int in range(routes.size()):
		var r := routes[i]
		var ped := SliceNPCScene.instantiate() as SliceNPC
		ped.npc_id = StringName("lagos_ped_%d" % i)
		ped.display_name = "Lagos Citizen"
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
	if state_id == "lagos":
		_slice_ui.show_toast("You are already exploring Lagos State Playground!")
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
	match conversation_id:
		&"lagos_interstate_park":
			if response_id == &"travel_to_abuja":
				_pending_action = &"go_abuja"
			elif response_id == &"open_nigeria_map":
				_pending_action = &"open_map"
			elif response_id == &"launch_danfo_shift":
				_pending_action = &"danfo_shift"
		&"lagos_balogun_trader":
			if response_id == &"buy_cold_zobo":
				if state.apply_cash_transaction("lagos_balogun_zobo", -300):
					state.post_notification("Bought ice-cold zobo in Balogun (₦300). Wallet: ₦%d." % state.cash_naira)
				else:
					state.post_notification("Aunty Sade smiled — enjoy Balogun Market!")
		&"lagos_polling_venue_info":
			if response_id == &"enter_unit_001_story":
				_pending_action = &"unit_001"
			elif response_id == &"enter_multiplayer_from_lagos":
				_pending_action = &"multiplayer"


func _on_conversation_closed(_conversation_id: StringName) -> void:
	var act := _pending_action
	_pending_action = &""
	match act:
		&"go_abuja":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(ABUJA_PATH)
		&"open_map":
			open_world_map()
		&"danfo_shift":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(DANFO_SHIFT_PATH)
		&"unit_001":
			SliceSession.handoff_to_polling_unit(state)
			get_tree().change_scene_to_file(MAIN_SLICE_PATH)
		&"multiplayer":
			SliceSession.active_state = state
			SliceSession.multiplayer_state_id = "lagos"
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
