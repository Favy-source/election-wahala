extends Node3D
## State #10 (Double-Digits Flagship Playground!): ANAMBRA STATE ("Light of the Nation" — Awka & Onitsha).
##
## 4th South-East Flagship Playground alongside Abia, Imo & Enugu (10 / 37 Live!):
## 1) River Niger Waterfront & Iconic Cable-Stayed River Niger Bridge Approach (North Waterfront!)
## 2) Awka Civic Hub — Light of the Nation Royal-Navy & Gold Monument Tower (Centerpiece)
## 3) Anambra Light of the Nation Welcome Gate (South Entrance)
## 4) Onitsha Main Market & Awka Commercial Towers (NW)
## 5) Onitsha Main Market Bustling Kiosk Quarter (SW — 10 stalls!)
## 6) Upper Iweka / Bridgehead Interstate Motor Park with Royal-Navy & Gold Coaches (East)
## 7) Two Distinct Anambra Polling Venues: Awka Aroma Hall (NE) & Onitsha Bridgehead Square (SE)

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const CityKit := preload("res://scripts/world/nigerian_city_kit.gd")
const CityMiniMapScript := preload("res://scripts/ui/city_minimap.gd")
const NigeriaMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const SliceNPCScene := preload("res://scenes/characters/slice_npc.tscn")
const KekeScene := preload("res://scenes/props/lagos_keke.tscn")

const ENUGU_PATH := "res://scenes/states/enugu_playground.tscn"
const IMO_PATH := "res://scenes/states/imo_playground.tscn"
const ABIA_PATH := "res://scenes/states/abia_playground.tscn"
const LAGOS_PATH := "res://scenes/states/lagos_playground.tscn"
const ABUJA_PATH := "res://scenes/states/fct_abuja_playground.tscn"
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

@onready var _player: PlayerControls = $Player
@onready var _world_root: Node3D = $AnambraCity
@onready var _npcs_root: Node3D = $AnambraCitizens
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var handed := SliceSession.consume_handoff()
	state = handed if handed != null else ElectionGameState.new()

	_define_venues()
	_build_anambra_city()
	_spawn_anambra_citizens_and_transit()
	_apply_player_appearance()

	_player.respawn_position = Vector3(0.0, 1.0, 26.0)
	_player.global_position = Vector3(0.0, 1.0, 26.0)
	_player.camera_pivot.rotation.y = 0.0

	state.set_objective("Explore Anambra (Onitsha & Awka): River Niger Bridge (N), Awka Civic Hub (Center), Onitsha Market (SW), Bridgehead Park (E), & Polling Units. Press M for Map.")
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(_id: StringName) -> void: _audio.play_ui_chime())
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override("ANAMBRA STATE PLAYGROUND (10 / 37)  •  LIGHT OF THE NATION")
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
	minimap.configure("Anambra", WORLD_HALF_EXTENT, venues)

	world_map = NigeriaMapScene.instantiate() as NigeriaWorldMap
	world_map.visible = false
	$UILayer.add_child(world_map)
	world_map.select_state("anambra")
	world_map.back_requested.connect(close_world_map)
	world_map.state_launch_requested.connect(_on_world_map_travel)
	world_map.multiplayer_launch_requested.connect(_on_world_map_multiplayer)

	_sync_controls()
	_slice_ui.show_toast("Nnọọ! Welcome to Anambra State — Light of the Nation (10 / 37 Live!) Explore River Niger Bridge, Awka Civic Hub, Onitsha Main Market & Bridgehead Park — press M for Map!")


func _define_venues() -> void:
	venues = [
		{"id": "onitsha_cbd", "name": "Onitsha Main Market Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.32, 0.64, 0.98, 1.0)},
		{"id": "onitsha_market", "name": "Onitsha Main Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "awka_hub", "name": "Awka Civic Hub", "short_label": "AWKA", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
		{"id": "bridgehead_park", "name": "Bridgehead Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.24, 0.48, 0.88, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Awka Aroma)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Bridgehead)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]


func _build_anambra_city() -> void:
	# Warm river-valley laterite soil & crisp royal-navy/gold commercial boulevards
	var g_mat := ($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D
	EnvTex.apply_material_texture(g_mat, &"soil", Color(0.60, 0.44, 0.32, 1.0), 0.18)

	var road_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(road_mat, &"asphalt", Color(0.19, 0.21, 0.24, 1.0), 0.30)

	for r_spec: Array in [[Vector3(0, 0.03, 4.0), Vector3(15.5, 0.06, 148.0)], [Vector3(0, 0.03, 0), Vector3(156.0, 0.06, 15.5)]]:
		var road := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = r_spec[1]
		rm.material = road_mat
		road.mesh = rm
		road.position = r_spec[0]
		_world_root.add_child(road)

	# Royal-navy median along Onitsha-Awka Expressway + bright gold lane dashes
	var median_mat := StandardMaterial3D.new()
	median_mat.albedo_color = Color(0.12, 0.28, 0.56, 1.0)
	median_mat.roughness = 0.85
	var dash_mat := StandardMaterial3D.new()
	dash_mat.albedo_color = Color(0.98, 0.88, 0.46, 1.0)

	for m_spec: Array in [
		[Vector3(0.0, 0.09, -41.0), Vector3(1.5, 0.14, 46.0)],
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

	for offset: float in [-56.0, -40.0, -24.0, 28.0, 46.0, 64.0]:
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

	# Iconic North Waterfront: River Niger Promenade + Soaring Cable-Stayed River Niger Bridge!
	var waterfront := CityKit.spawn_waterfront_promenade(
		_world_root,
		Vector3(0.0, 0.0, -70.0),
		156.0,
		42.0,
		Color(0.10, 0.34, 0.56, 1.0),
		""
	)
	waterfront.name = "RiverNigerWaterfront"

	var bridge := CityKit.spawn_bridge_span(
		_world_root,
		Vector3(0.0, 0.0, -88.0),
		0.0,
		136.0,
		6.8,
		Color(0.92, 0.92, 0.90, 1.0),
		Color(0.12, 0.26, 0.54, 1.0),
		"RIVER NIGER BRIDGE  •  ONITSHA APPROACH"
	)
	bridge.name = "RiverNigerBridge"

	# South Entrance: Anambra Light of the Nation Monument Gate
	var gate := CityKit.spawn_monument_arch(
		_world_root,
		Vector3(0.0, 0.0, 56.0),
		0.0,
		18.0,
		10.4,
		Color(0.92, 0.90, 0.84, 1.0),
		Color(0.12, 0.26, 0.54, 1.0),
		"WELCOME TO ANAMBRA STATE  •  LIGHT OF THE NATION"
	)
	gate.name = "AnambraWelcomeGate"

	# Centerpiece: Awka Civic Hub — Light of the Nation Fluted Monument Tower
	var awka_hub := CityKit.spawn_heritage_tower(
		_world_root,
		Vector3.ZERO,
		11.8,
		"AWKA CIVIC HUB\nANAMBRA • LIGHT OF THE NATION",
		Color(0.12, 0.26, 0.54, 1.0),
		Color(0.98, 0.80, 0.22, 1.0)
	)
	awka_hub.name = "AwkaCivicHub"

	# 1. North-West District: Onitsha Main Market & Awka Commercial Towers
	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -46.0), 16.5, 14.0, 15, Color(0.12, 0.30, 0.58, 1.0), Color(0.90, 0.88, 0.82, 1.0), "ONITSHA MAIN MARKET TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.84, 0.62, 0.16, 1.0), Color(0.88, 0.86, 0.80, 1.0), "LIGHT OF THE NATION PLAZA")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 12, Color(0.14, 0.44, 0.46, 1.0), Color(0.86, 0.84, 0.78, 1.0), "NNEWI INDUSTRIAL EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.20, 0.36, 0.62, 1.0), Color(0.90, 0.88, 0.82, 1.0), "AWKA TECH & COMMERCE")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.88, 0.84, 0.76, 1.0), "ZIK AVENUE ARCADE", Color(0.12, 0.26, 0.54, 1.0))
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-45.0, 0.0, -14.0), 0.0, 12.5, 7.5, 2, Color(0.84, 0.80, 0.72, 1.0), "NNEWI AUTO & SOLAR HUB", Color(0.82, 0.56, 0.14, 1.0))

	# 2. South-West District: Onitsha Main Market Bustling Kiosk Quarter (10 stalls!)
	var onitsha_kiosks: Array[Array] = [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.14, 0.32, 0.64, 1.0), "NNEWI AUTO & SOLAR"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.88, 0.60, 0.16, 1.0), "HOLLANDIS & LACE"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.76, 0.20, 0.26, 1.0), "AWKA CORAL & CRAFTS"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.34, 1.0), "OFE ONUGBU & YAM"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.72, 1.0), "MAIN MARKET PHONES"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.72, 0.22, 0.36, 1.0), "ISIAGU & RED CAPS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.86, 0.48, 0.16, 1.0), "OCHANJA SHOES & BAGS"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.20, 0.54, 0.32, 1.0), "ANAMBRA YAM & OIL"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.54, 0.28, 0.18, 1.0), "PALM WINE & NKWOBI"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.18, 0.46, 0.54, 1.0), "OCHANJA BOOKS & PRINT"],
	]
	_kiosk_count = onitsha_kiosks.size()
	for ks: Array in onitsha_kiosks:
		CityKit.spawn_market_kiosk(_world_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.86, 0.80, 0.70, 1.0), "ONITSHA MAIN MARKET ULTRA-PLAZA", Color(0.12, 0.26, 0.54, 1.0))

	# 3. East District: Upper Iweka / Bridgehead Interstate Motor Park
	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.88, 0.84, 0.76, 1.0), "BRIDGEHEAD INTERSTATE PARK", Color(0.12, 0.26, 0.54, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.12, 0.26, 0.54, 1.0), "ANAMBRA STATE (10 / 37)\nLIGHT OF THE NATION • PRESS M")
	CityKit.spawn_billboard(_world_root, Vector3(-15.0, 0.0, 15.0), 2.5, Color(0.84, 0.58, 0.14, 1.0), "ONITSHA MAIN MARKET\n& RIVER NIGER BRIDGE")

	# 4. North-East & South-East: Two Distinct Anambra Polling Venues
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "AWKA AROMA HALL", &"anambra_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.88, 0.86, 0.78, 1.0), "AWKA AROMA CIVIC HALL", Color(0.12, 0.26, 0.54, 1.0))

	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "ONITSHA BRIDGEHEAD", &"anambra_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.86, 0.82, 0.74, 1.0), "ONITSHA BRIDGEHEAD CIVIC ANNEX", Color(0.82, 0.56, 0.14, 1.0))

	# Tropical Palm & Shade Trees + Streetlights along Onitsha-Awka Boulevards
	for z_pos: float in [-50.0, -34.0, -18.0, 18.0, 36.0, 50.0]:
		CityKit.spawn_street_lamp(_world_root, Vector3(-10.0, 0.0, z_pos))
		CityKit.spawn_street_lamp(_world_root, Vector3(10.0, 0.0, z_pos))
		CityKit.spawn_tree(_world_root, Vector3(-13.5, 0.0, z_pos + 3.5), true)
		CityKit.spawn_tree(_world_root, Vector3(13.5, 0.0, z_pos - 3.5), true)
	for x_pos: float in [-50.0, -28.0, 28.0, 50.0]:
		CityKit.spawn_street_lamp(_world_root, Vector3(x_pos, 0.0, -10.0))
		CityKit.spawn_street_lamp(_world_root, Vector3(x_pos, 0.0, 10.0))
		CityKit.spawn_tree(_world_root, Vector3(x_pos, 0.0, -13.5), false)


func _spawn_anambra_citizens_and_transit() -> void:
	# Bridgehead Interstate Park Royal-Navy & Gold Coaches
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.12, 0.26, 0.54, 1.0), Color(0.98, 0.88, 0.52, 1.0), "ONITSHA - LAGOS LUXURY")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.12, 0.26, 0.54, 1.0), Color(0.98, 0.88, 0.52, 1.0), "AWKA - ABUJA EXECUTIVE")
	CityKit.spawn_transit_bus(_world_root, Vector3(-12.5, 0.0, -34.0), PI * 0.5, Color(0.84, 0.58, 0.14, 1.0), Color(0.96, 0.96, 0.94, 1.0), "NIGER BRIDGE SHUTTLE")

	for k_spec: Array in [[Vector3(34.0, 0.0, 15.0), 0.5], [Vector3(-16.0, 0.0, 25.0), -0.35]]:
		var keke := KekeScene.instantiate() as Node3D
		keke.position = k_spec[0]
		keke.rotation.y = float(k_spec[1])
		_world_root.add_child(keke)

	# Key Interactive Anambra NPCs (Bridgehead Park Dispatcher & Onitsha Main Market Trader)
	var dispatcher := SliceNPCScene.instantiate() as SliceNPC
	dispatcher.npc_id = &"anambra_dispatcher"
	dispatcher.display_name = "Emeka (Bridgehead Park)"
	dispatcher.role_subtitle = "36 States + FCT Travel"
	dispatcher.default_conversation_id = &"anambra_bridgehead_park"
	dispatcher.shirt_color = Color(0.95, 0.95, 0.92, 1.0)
	dispatcher.accent_color = Color(0.12, 0.26, 0.54, 1.0)
	dispatcher.headwear = &"cap"
	dispatcher.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(dispatcher)

	var trader := SliceNPCScene.instantiate() as SliceNPC
	trader.npc_id = &"onitsha_ogechi"
	trader.display_name = "Ogechi (Onitsha Market)"
	trader.role_subtitle = "Coral Beads & Ofe Onugbu"
	trader.default_conversation_id = &"anambra_onitsha_market"
	trader.shirt_color = Color(0.14, 0.30, 0.60, 1.0)
	trader.accent_color = Color(0.98, 0.80, 0.22, 1.0)
	trader.fabric_pattern = &"ankara_diamond"
	trader.headwear = &"headtie"
	trader.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(trader)

	# 6 Animated Anambra Citizens strolling Zik Avenue & River Niger Waterfront
	var routes: Array[Array] = [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.14, 0.32, 0.62, 1.0), &"cap"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.88, 0.60, 0.16, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.76, 0.20, 0.26, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.94, 0.92, 0.88, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.14, 0.50, 0.34, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.20, 0.44, 0.72, 1.0), &"fila"],
	]
	for i: int in range(routes.size()):
		var r := routes[i]
		var ped := SliceNPCScene.instantiate() as SliceNPC
		ped.npc_id = StringName("anambra_ped_%d" % i)
		ped.display_name = "Anambra Citizen"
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
	if state_id == "anambra":
		_slice_ui.show_toast("You are already exploring Anambra State (Onitsha & Awka) Playground!")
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
		&"anambra_bridgehead_park":
			if response_id == &"travel_to_enugu":
				_pending_action = &"go_enugu"
			elif response_id == &"travel_to_imo":
				_pending_action = &"go_imo"
			elif response_id == &"travel_to_abia":
				_pending_action = &"go_abia"
			elif response_id == &"travel_to_lagos":
				_pending_action = &"go_lagos"
			elif response_id == &"travel_to_abuja":
				_pending_action = &"go_abuja"
			elif response_id == &"open_nigeria_map":
				_pending_action = &"open_map"
		&"anambra_onitsha_market":
			if response_id == &"buy_coral_beads":
				if state.apply_cash_transaction("anambra_coral_beads", -500):
					state.post_notification("Bought handwoven Awka Coral & Gold Bead Set at Onitsha Main Market (₦500). Wallet: ₦%d." % state.cash_naira)
				else:
					state.post_notification("Ogechi smiled — Daalụ! Light of the Nation!")
			elif response_id == &"buy_ofe_onugbu":
				if state.apply_cash_transaction("anambra_ofe_onugbu", -450):
					state.post_notification("Enjoyed hot Ofe Onugbu & chilled Palm Wine in Onitsha (₦450). Wallet: ₦%d." % state.cash_naira)
				else:
					state.post_notification("Nnọọ na Anambra!")
		&"anambra_polling_venue_info":
			if response_id == &"enter_unit_001_story":
				_pending_action = &"unit_001"
			elif response_id == &"enter_multiplayer_from_anambra":
				_pending_action = &"multiplayer"


func _on_conversation_closed(_conversation_id: StringName) -> void:
	var act := _pending_action
	_pending_action = &""
	match act:
		&"go_enugu":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(ENUGU_PATH)
		&"go_imo":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(IMO_PATH)
		&"go_abia":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(ABIA_PATH)
		&"go_lagos":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(LAGOS_PATH)
		&"go_abuja":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(ABUJA_PATH)
		&"open_map":
			open_world_map()
		&"unit_001":
			SliceSession.handoff_to_polling_unit(state)
			get_tree().change_scene_to_file(MAIN_SLICE_PATH)
		&"multiplayer":
			SliceSession.active_state = state
			SliceSession.multiplayer_state_id = "anambra"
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
