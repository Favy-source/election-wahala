extends Node3D
## State #6 (Flagship Hand-Crafted Playground): KANO STATE — "Centre of Commerce".
##
## Completes the core 6-State National Flagship Spine (Lagos, FCT Abuja, Abia, Imo,
## Rivers, Kano) with an unmistakable North-West Sahel architectural & trade identity:
## 1) Ancient Kofar Terracotta City Gate with Zankwaye Pinnacles (South Entrance)
## 2) Kofar Nassarawa Heritage Pavilion Square (Center)
## 3) Bompai & Zoo Road Commercial Skyscrapers (NW)
## 4) Kurmi & Sabon Gari Bustling Kiosk Market (SW — 10 stalls!)
## 5) Naibawa Interstate Motor Park with Ochre-Indigo Express Coaches & Adaidaita Sahu (East)
## 6) Two Distinct Kano Polling Venues: Nassarawa GRA (NE) & Sabon Gari Square (SE)

const PlayerControls := preload("res://player.gd")
const EnvTex := preload("res://scripts/world/environment_textures.gd")
const CityKit := preload("res://scripts/world/nigerian_city_kit.gd")
const CityMiniMapScript := preload("res://scripts/ui/city_minimap.gd")
const NigeriaMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const SliceNPCScene := preload("res://scenes/characters/slice_npc.tscn")
const KekeScene := preload("res://scenes/props/lagos_keke.tscn")

const LAGOS_PATH := "res://scenes/states/lagos_playground.tscn"
const ABUJA_PATH := "res://scenes/states/fct_abuja_playground.tscn"
const ABIA_PATH := "res://scenes/states/abia_playground.tscn"
const IMO_PATH := "res://scenes/states/imo_playground.tscn"
const RIVERS_PATH := "res://scenes/states/rivers_playground.tscn"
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
@onready var _world_root: Node3D = $KanoCity
@onready var _npcs_root: Node3D = $KanoCitizens
@onready var _dialogue_panel: DialoguePanel = $DialogueLayer/DialoguePanel
@onready var _interaction_controller: Node = $InteractionController
@onready var _slice_ui: SliceUI = $UILayer/SliceUI
@onready var _audio: SliceAudio = $SliceAudio


func _ready() -> void:
	var handed := SliceSession.consume_handoff()
	state = handed if handed != null else ElectionGameState.new()

	_define_venues()
	_build_kano_city()
	_spawn_kano_citizens_and_transit()
	_apply_player_appearance()

	_player.respawn_position = Vector3(0.0, 1.0, 26.0)
	_player.global_position = Vector3(0.0, 1.0, 26.0)
	_player.camera_pivot.rotation.y = 0.0

	state.set_objective("Explore Kano: Kofar Terracotta Gate (S), Bompai Towers (NW), Kurmi Kiosk Market (SW), Naibawa Park (E), & Polling Units. Press M for Nigeria Map.")
	_dialogue_panel.response_selected.connect(_on_response_selected)
	_dialogue_panel.conversation_closed.connect(_on_conversation_closed)
	_dialogue_panel.conversation_opened.connect(func(_id: StringName) -> void: _audio.play_ui_chime())
	_audio.subtitle_cue.connect(_slice_ui.show_subtitle)

	_slice_ui.bind_state(state)
	_slice_ui.set_phase_header_override("KANO STATE PLAYGROUND (6 / 37)  •  CENTRE OF COMMERCE")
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

	# Mount Live Bottom-Right Corner Mini-Map & 36-State Nigeria World Map Overlay
	minimap = CityMiniMapScript.new()
	minimap.name = "CityMiniMap"
	$UILayer.add_child(minimap)
	minimap.configure("Kano", WORLD_HALF_EXTENT, venues)

	world_map = NigeriaMapScene.instantiate() as NigeriaWorldMap
	world_map.visible = false
	$UILayer.add_child(world_map)
	world_map.select_state("kano")
	world_map.back_requested.connect(close_world_map)
	world_map.state_launch_requested.connect(_on_world_map_travel)
	world_map.multiplayer_launch_requested.connect(_on_world_map_multiplayer)

	_sync_controls()
	_slice_ui.show_toast("Welcome to Kano State (Centre of Commerce)! Roam Kofar Terracotta Gate, Kurmi Market, Bompai Towers & Polling Units — press M to travel.")


func _define_venues() -> void:
	venues = [
		{"id": "bompai_cbd", "name": "Bompai Commercial Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.92, 0.68, 0.26, 1.0)},
		{"id": "kurmi_market", "name": "Kurmi & Sabon Gari Market", "short_label": "KURMI", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.94, 0.50, 0.24, 1.0)},
		{"id": "kofar_square", "name": "Kofar Nassarawa Square", "short_label": "KOFAR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.80, 0.34, 1.0)},
		{"id": "naibawa_park", "name": "Naibawa Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.46, 0.58, 0.94, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Nassarawa)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Sabon Gari)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]


func _build_kano_city() -> void:
	# Warm Sahel sandstone-ochre earth + wide Zoo Road / Murtala Mohammed Way asphalt avenues
	var g_mat := ($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D
	EnvTex.apply_material_texture(g_mat, &"soil", Color(0.72, 0.57, 0.39, 1.0), 0.18)

	var road_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(road_mat, &"asphalt", Color(0.22, 0.22, 0.23, 1.0), 0.30)

	for r_spec: Array in [[Vector3(0, 0.03, 0), Vector3(15.5, 0.06, 156.0)], [Vector3(0, 0.03, 0), Vector3(156.0, 0.06, 15.5)]]:
		var road := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = r_spec[1]
		rm.material = road_mat
		road.mesh = rm
		road.position = r_spec[0]
		_world_root.add_child(road)

	# Sun-baked sandstone boulevard curbs & golden road dashes
	var median_mat := StandardMaterial3D.new()
	median_mat.albedo_color = Color(0.68, 0.44, 0.26, 1.0)
	median_mat.roughness = 0.90
	var dash_mat := StandardMaterial3D.new()
	dash_mat.albedo_color = Color(0.96, 0.88, 0.62, 1.0)

	for m_spec: Array in [
		[Vector3(0.0, 0.09, -46.0), Vector3(1.5, 0.14, 54.0)],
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

	for offset: float in [-64.0, -46.0, -28.0, 28.0, 46.0, 64.0]:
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

	# Iconic South Entrance: Ancient Kofar Terracotta Mud-Plaster City Gate with Zankwaye Pinnacles!
	var kofar_gate := CityKit.spawn_sahel_city_gate(
		_world_root,
		Vector3(0.0, 0.0, 56.0),
		0.0,
		18.0,
		10.8,
		Color(0.76, 0.52, 0.32, 1.0),
		Color(0.16, 0.24, 0.48, 1.0),
		"KOFAR KANO  •  CENTRE OF COMMERCE"
	)
	kofar_gate.name = "KofarTerracottaGate"

	# Centerpiece: Kofar Nassarawa Heritage Pavilion Square
	var square := CityKit.spawn_civic_pavilion(
		_world_root,
		Vector3.ZERO,
		12.0,
		"KOFAR NASSARAWA SQUARE\nKANO • CENTRE OF COMMERCE",
		Color(0.66, 0.34, 0.18, 1.0)
	)
	square.name = "KofarNassarawaSquare"

	# 1. North-West District: Bompai & Zoo Road Commercial Skyscrapers
	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.16, 0.26, 0.50, 1.0), Color(0.84, 0.72, 0.54, 1.0), "KANO TEXTILE EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.74, 0.46, 0.18, 1.0), Color(0.86, 0.76, 0.58, 1.0), "SAHEL GRAIN & GROUNDNUT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.22, 0.36, 0.52, 1.0), Color(0.80, 0.68, 0.50, 1.0), "BOMPAI INDUSTRIAL HEIGHTS")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.68, 0.34, 0.18, 1.0), Color(0.86, 0.74, 0.56, 1.0), "MURTALA TRADE PLAZA")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.82, 0.68, 0.48, 1.0), "ADO BAYERO TRADE ARCADE", Color(0.16, 0.24, 0.48, 1.0))
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-45.0, 0.0, -14.0), 0.0, 12.5, 7.5, 2, Color(0.78, 0.64, 0.44, 1.0), "KANO LEATHER & INDIGO HOUSE", Color(0.68, 0.34, 0.18, 1.0))

	# 2. South-West District: Kurmi & Sabon Gari Bustling Kiosk Market (10 stalls!)
	var kurmi_kiosks: Array[Array] = [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.16, 0.26, 0.54, 1.0), "KOFAR MATA INDIGO DYE"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.78, 0.34, 0.18, 1.0), "KURMI LEATHER & SHOES"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.88, 0.62, 0.16, 1.0), "KILISHI & TSOHUWA SUYA"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.34, 1.0), "FURA DA NONO BAR"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.24, 0.36, 0.68, 1.0), "KANO BABAN RIGA & CAPS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.74, 0.26, 0.24, 1.0), "SABON GARI PHONES & POS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.84, 0.46, 0.16, 1.0), "SPICES, DATES & GINGER"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.18, 0.52, 0.46, 1.0), "GROUNDNUT OIL & GRAINS"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.58, 0.28, 0.50, 1.0), "SOLAR & FARM TOOLS"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.86, 0.68, 0.20, 1.0), "SHADDA & BROCADE TEXTILES"],
	]
	_kiosk_count = kurmi_kiosks.size()
	for ks: Array in kurmi_kiosks:
		CityKit.spawn_market_kiosk(_world_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.78, 0.60, 0.40, 1.0), "KURMI HERITAGE MARKET PLAZA", Color(0.16, 0.24, 0.48, 1.0))

	# 3. East District: Naibawa Interstate Motor Park
	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.82, 0.68, 0.48, 1.0), "NAIBAWA INTERSTATE MOTOR PARK", Color(0.68, 0.34, 0.18, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.16, 0.24, 0.48, 1.0), "KANO STATE PLAYGROUND\nPRESS M: 36 STATES + FCT MAP")
	CityKit.spawn_billboard(_world_root, Vector3(-15.0, 0.0, 15.0), 2.5, Color(0.68, 0.34, 0.18, 1.0), "KURMI & SABON GARI\nCENTRE OF COMMERCE")

	# 4. North-East & South-East: Two Distinct Kano Polling Venues
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "NASSARAWA GRA HALL", &"kano_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.84, 0.72, 0.54, 1.0), "NASSARAWA GRA CIVIC HALL", Color(0.12, 0.44, 0.28, 1.0))

	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "SABON GARI SQUARE", &"kano_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.80, 0.68, 0.50, 1.0), "SABON GARI COMMUNITY CENTRE", Color(0.16, 0.24, 0.48, 1.0))

	# Sahel Neem / Baobab Shade Trees (no coastal palms!) & modern street lamps
	for z_pos: float in [-54.0, -36.0, -18.0, 18.0, 36.0, 50.0]:
		CityKit.spawn_street_lamp(_world_root, Vector3(-10.0, 0.0, z_pos))
		CityKit.spawn_street_lamp(_world_root, Vector3(10.0, 0.0, z_pos))
		CityKit.spawn_tree(_world_root, Vector3(-13.5, 0.0, z_pos + 3.5), false)
		CityKit.spawn_tree(_world_root, Vector3(13.5, 0.0, z_pos - 3.5), false)
	for x_pos: float in [-50.0, -28.0, 28.0, 50.0]:
		CityKit.spawn_street_lamp(_world_root, Vector3(x_pos, 0.0, -10.0))
		CityKit.spawn_street_lamp(_world_root, Vector3(x_pos, 0.0, 10.0))
		CityKit.spawn_tree(_world_root, Vector3(x_pos, 0.0, -13.5), false)


func _spawn_kano_citizens_and_transit() -> void:
	# Naibawa Motor Park Ochre-Gold & Indigo Northern Express Coaches
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.74, 0.44, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "KANO - LAGOS EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.16, 0.24, 0.48, 1.0), Color(0.96, 0.94, 0.88, 1.0), "KANO - ABUJA / KADUNA")
	CityKit.spawn_transit_bus(_world_root, Vector3(-12.5, 0.0, -34.0), PI * 0.5, Color(0.68, 0.34, 0.18, 1.0), Color(0.96, 0.90, 0.68, 1.0), "KANO - PH / ABA LUXURY")

	# Iconic Kano Adaidaita Sahu (Yellow Tricycles)
	for k_spec: Array in [[Vector3(34.0, 0.0, 15.0), 0.5], [Vector3(-16.0, 0.0, 25.0), -0.35], [Vector3(16.0, 0.0, 24.0), 0.25]]:
		var keke := KekeScene.instantiate() as Node3D
		keke.position = k_spec[0]
		keke.rotation.y = float(k_spec[1])
		_world_root.add_child(keke)

	# Key Interactive Kano NPCs (Naibawa Dispatcher & Kurmi Market Merchant)
	var dispatcher := SliceNPCScene.instantiate() as SliceNPC
	dispatcher.npc_id = &"kano_dispatcher"
	dispatcher.display_name = "Alhaji Garba (Naibawa)"
	dispatcher.role_subtitle = "36 States + FCT Travel"
	dispatcher.default_conversation_id = &"kano_naibawa_park"
	dispatcher.shirt_color = Color(0.94, 0.92, 0.86, 1.0)
	dispatcher.accent_color = Color(0.76, 0.46, 0.16, 1.0)
	dispatcher.headwear = &"fila"
	dispatcher.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(dispatcher)

	var trader := SliceNPCScene.instantiate() as SliceNPC
	trader.npc_id = &"kurmi_sani"
	trader.display_name = "Mallam Sani (Kurmi)"
	trader.role_subtitle = "Kilishi, Fura & Indigo"
	trader.default_conversation_id = &"kano_kurmi_trader"
	trader.shirt_color = Color(0.18, 0.28, 0.54, 1.0)
	trader.accent_color = Color(0.96, 0.80, 0.28, 1.0)
	trader.fabric_pattern = &"ankara_diamond"
	trader.headwear = &"fila"
	trader.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(trader)

	# 6 Animated Kano Citizens strolling Zoo Road & Kurmi sidewalks
	var routes: Array[Array] = [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.94, 0.92, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.18, 0.28, 0.54, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.84, 0.58, 0.22, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.14, 0.46, 0.30, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.72, 0.32, 0.20, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.90, 0.86, 0.74, 1.0), &"cap"],
	]
	for i: int in range(routes.size()):
		var r := routes[i]
		var ped := SliceNPCScene.instantiate() as SliceNPC
		ped.npc_id = StringName("kano_ped_%d" % i)
		ped.display_name = "Kano Citizen"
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
	if state_id == "kano":
		_slice_ui.show_toast("You are already exploring Kano State Playground!")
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
		&"kano_naibawa_park":
			if response_id == &"travel_to_abuja":
				_pending_action = &"go_abuja"
			elif response_id == &"travel_to_lagos":
				_pending_action = &"go_lagos"
			elif response_id == &"travel_to_rivers":
				_pending_action = &"go_rivers"
			elif response_id == &"travel_to_abia":
				_pending_action = &"go_abia"
			elif response_id == &"travel_to_imo":
				_pending_action = &"go_imo"
			elif response_id == &"open_nigeria_map":
				_pending_action = &"open_map"
		&"kano_kurmi_trader":
			if response_id == &"buy_kilishi_fura":
				if state.apply_cash_transaction("kano_kurmi_kilishi_fura", -450):
					state.post_notification("Enjoyed spiced Kano Kilishi & chilled Fura da Nono in Kurmi (₦450). Wallet: ₦%d." % state.cash_naira)
				else:
					state.post_notification("Mallam Sani smiled — Barka da zuwa Kano, Centre of Commerce!")
			elif response_id == &"buy_indigo_cap":
				if state.apply_cash_transaction("kano_kofar_mata_cap", -550):
					state.post_notification("Bought an authentic Kofar Mata indigo-dyed cap in Kurmi (₦550). Wallet: ₦%d." % state.cash_naira)
				else:
					state.post_notification("Nagode! Wear Kofar Mata indigo with pride!")
		&"kano_polling_venue_info":
			if response_id == &"enter_unit_001_story":
				_pending_action = &"unit_001"
			elif response_id == &"enter_multiplayer_from_kano":
				_pending_action = &"multiplayer"


func _on_conversation_closed(_conversation_id: StringName) -> void:
	var act := _pending_action
	_pending_action = &""
	match act:
		&"go_abuja":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(ABUJA_PATH)
		&"go_lagos":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(LAGOS_PATH)
		&"go_rivers":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(RIVERS_PATH)
		&"go_abia":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(ABIA_PATH)
		&"go_imo":
			SliceSession.active_state = state
			get_tree().change_scene_to_file(IMO_PATH)
		&"open_map":
			open_world_map()
		&"unit_001":
			SliceSession.handoff_to_polling_unit(state)
			get_tree().change_scene_to_file(MAIN_SLICE_PATH)
		&"multiplayer":
			SliceSession.active_state = state
			SliceSession.multiplayer_state_id = "kano"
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
