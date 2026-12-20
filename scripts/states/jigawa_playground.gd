extends "res://scripts/states/state_playground_base.gd"
## State #29: JIGAWA STATE ("The New World" — Dutse).


func _get_state_config() -> Dictionary:
	return {
		"id": "jigawa", "name": "Jigawa", "world_node": "JigawaCity", "npcs_node": "JigawaCitizens",
		"header": "JIGAWA STATE PLAYGROUND (29 / 37)  •  DUTSE THE NEW WORLD",
		"objective": "Explore Jigawa (Dutse): Dutse Granite Rock Outcrops (N), New World Square (Center), Shuwarin Market (SW), Dutse Park (E), & Polling Units. Press M for Map.",
		"toast": "Sannu da zuwa Dutse! Welcome to Jigawa — The New World (29 / 37 Live!) Explore Dutse Rock Outcrops & Shuwarin Market!",
		"soil_color": Color(0.72, 0.56, 0.38, 1.0),
		"median_color": Color(0.14, 0.54, 0.34, 1.0),
		"dash_color": Color(0.98, 0.88, 0.42, 1.0),
		"venues": [
			{"id": "kiyawa_cbd", "name": "Kiyawa Road Solar Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.78, 0.50, 1.0)},
			{"id": "shuwarin_market", "name": "Shuwarin & Dutse Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
			{"id": "dutse_square", "name": "Dutse New World Square", "short_label": "JGW", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.30, 1.0)},
			{"id": "dutse_park", "name": "Dutse Express Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.14, 0.56, 0.36, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Dutse GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Kiyawa Rd)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"jigawa_shuwarin_market", "park_conv": &"jigawa_dutse_park", "polling_conv": &"jigawa_polling_venue_info",
		"market_items": {
			"buy_jigawa_rice": {"tx_id": "jigawa_rice", "cost": 450, "ok_msg": "Enjoyed Hadejia Rice & Spiced Suya at Shuwarin Market (₦450).", "repeat_msg": "Maryam smiled — welcome to Dutse!"},
			"buy_jigawa_zobo": {"tx_id": "jigawa_zobo", "cost": 350, "ok_msg": "Bought Sweet Jigawa Dates & Chilled Hibiscus Zobo (₦350).", "repeat_msg": "Sannu da zuwa Jigawa!"},
		},
		"park_routes": {
			"travel_to_kano": "res://scenes/states/kano_playground.tscn",
			"travel_to_katsina": "res://scenes/states/katsina_playground.tscn",
			"travel_to_borno": "res://scenes/states/borno_playground.tscn",
			"travel_to_abuja": "res://scenes/states/fct_abuja_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var rocks := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -114.0), 104.0, 56.0, 44.0, Color(0.56, 0.44, 0.32, 1.0), "DUTSE ROCK OUTCROPS  •  JIGAWA")
	rocks.name = "DutseRockOutcropsHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-68.0, 0.0, -110.0), 68.0, 42.0, 34.0, Color(0.52, 0.42, 0.30, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(70.0, 0.0, -112.0), 72.0, 46.0, 36.0, Color(0.58, 0.46, 0.32, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.94, 0.88, 1.0), Color(0.14, 0.54, 0.34, 1.0), "WELCOME TO JIGAWA STATE  •  THE NEW WORLD")
	gate.name = "JigawaNewWorldGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.2, "DUTSE NEW WORLD SQUARE\nJIGAWA • ROCK CITY", Color(0.14, 0.54, 0.34, 1.0))
	sq.name = "DutseNewWorldSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.14, 0.54, 0.34, 1.0), Color(0.96, 0.94, 0.88, 1.0), "JIGAWA NEW WORLD HQ")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.88, 0.62, 0.14, 1.0), Color(0.96, 0.94, 0.88, 1.0), "SAHEL SOLAR GRID TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.20, 0.46, 0.64, 1.0), Color(0.94, 0.92, 0.86, 1.0), "HADEJIA AGRO EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.62, 0.34, 0.18, 1.0), Color(0.94, 0.92, 0.86, 1.0), "DUTSE DIGITAL PLAZA")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.88, 0.78, 1.0), "KIYAWA ROAD ARCADE", Color(0.14, 0.54, 0.34, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.14, 0.54, 0.34, 1.0), "HADEJIA RICE & SUYA"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.76, 0.18, 0.30, 1.0), "JIGAWA HIBISCUS & ZOBO"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.18, 1.0), "GUM ARABIC & SESAME"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.62, 0.34, 0.18, 1.0), "DUTSE DATES & HONEY"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "SHUWARIN PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.84, 0.50, 0.16, 1.0), "WOVEN MATS & LEATHER"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.18, 0.52, 0.42, 1.0), "JIGAWA FRESH MELONS"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.54, 0.28, 0.20, 1.0), "CHILLED FURA DA NONO"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.24, 0.48, 0.64, 1.0), "SOLAR LAMPS & GEAR"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.76, 0.44, 0.18, 1.0), "RINGIM TRAVEL SNACKS"],
	], "SHUWARIN & DUTSE MARKET", Color(0.14, 0.54, 0.34, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.88, 0.78, 1.0), "DUTSE EXPRESS PARK", Color(0.14, 0.54, 0.34, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.14, 0.54, 0.34, 1.0), "JIGAWA STATE (29 / 37)\nTHE NEW WORLD • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "DUTSE GRA HALL", &"jigawa_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.90, 0.82, 1.0), "DUTSE GRA CIVIC HALL", Color(0.14, 0.54, 0.34, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "KIYAWA ROAD SQ", &"jigawa_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.88, 0.78, 1.0), "KIYAWA CIVIC ANNEX", Color(0.88, 0.62, 0.14, 1.0))
	_spawn_boulevard_trees(false, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.14, 0.54, 0.34, 1.0), Color(0.98, 0.88, 0.42, 1.0), "DUTSE - KANO EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.88, 0.62, 0.14, 1.0), Color(0.96, 0.96, 0.94, 1.0), "DUTSE - MAIDUGURI BUS")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"jigawa_dispatcher"; d.display_name = "Garba (Dutse Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"jigawa_dutse_park"; d.shirt_color = Color(0.96, 0.96, 0.92, 1.0); d.accent_color = Color(0.14, 0.54, 0.34, 1.0); d.headwear = &"fila"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"jigawa_maryam"; t.display_name = "Maryam (Shuwarin Mkt)"; t.role_subtitle = "Hadejia Rice & Zobo"
	t.default_conversation_id = &"jigawa_shuwarin_market"; t.shirt_color = Color(0.14, 0.54, 0.34, 1.0); t.accent_color = Color(0.98, 0.88, 0.42, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("jigawa", "Dutse Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.14, 0.54, 0.34, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.88, 0.62, 0.14, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.76, 0.18, 0.30, 1.0), &"headtie"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.20, 0.46, 0.64, 1.0), &"cap"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.62, 0.34, 0.18, 1.0), &"fila"],
	])
