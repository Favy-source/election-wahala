extends "res://scripts/states/state_playground_base.gd"
## State #23: BAYELSA STATE ("Glory of All Lands" — Yenagoa) — Completes South-South 6/6 & ALL 17 SOUTHERN STATES!


func _get_state_config() -> Dictionary:
	return {
		"id": "bayelsa", "name": "Bayelsa", "world_node": "BayelsaCity", "npcs_node": "BayelsaCitizens",
		"has_waterfront": true,
		"header": "BAYELSA STATE PLAYGROUND (23 / 37)  •  ALL SOUTHERN ZONES 100% LIVE!",
		"objective": "Explore Bayelsa (Yenagoa): Oxbow Lake Waterfront (N), Melford Okilo Square (Center), Swali Market (SW), Ekeki Park (E), & Polling Units. Press M for Map.",
		"toast": "Ibaa! Bayelsa — Glory of All Lands (23 / 37 Live — South-West, South-East & South-South 100% COMPLETE!)",
		"soil_color": Color(0.42, 0.50, 0.40, 1.0),
		"median_color": Color(0.08, 0.36, 0.66, 1.0),
		"dash_color": Color(0.98, 0.90, 0.52, 1.0),
		"venues": [
			{"id": "okilo_cbd", "name": "Melford Okilo Energy Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.74, 0.98, 1.0)},
			{"id": "swali_market", "name": "Swali Creek Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
			{"id": "okilo_square", "name": "Melford Okilo Square", "short_label": "OXB", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
			{"id": "ekeki_park", "name": "Ekeki Park & Oxbow Jetty", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.14, 0.56, 0.88, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (New Yenagoa)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Swali Creek)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"bayelsa_swali_market", "park_conv": &"bayelsa_ekeki_park", "polling_conv": &"bayelsa_polling_venue_info",
		"market_items": {
			"buy_kekefia_soup": {"tx_id": "bayelsa_kekefia", "cost": 500, "ok_msg": "Enjoyed Bayelsa Kekefia & Fresh Fisherman Soup at Swali Market (₦500).", "repeat_msg": "Tari smiled — Glory of All Lands!"},
			"buy_swali_catfish": {"tx_id": "bayelsa_catfish", "cost": 450, "ok_msg": "Enjoyed Smoked Niger Delta Catfish & Plantain (₦450).", "repeat_msg": "Ibaa! Welcome to Yenagoa!"},
		},
		"park_routes": {
			"travel_to_rivers": "res://scenes/states/rivers_playground.tscn",
			"travel_to_delta": "res://scenes/states/delta_playground.tscn",
			"travel_to_edo": "res://scenes/states/edo_playground.tscn",
			"travel_to_lagos": "res://scenes/states/lagos_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var oxbow := CityKit.spawn_waterfront_promenade(_world_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.06, 0.36, 0.62, 1.0), "OXBOW LAKE WATERFRONT  •  GLORY OF ALL LANDS")
	oxbow.name = "OxbowLakeWaterfront"

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.92, 0.94, 0.94, 1.0), Color(0.08, 0.36, 0.66, 1.0), "WELCOME TO BAYELSA STATE  •  GLORY OF ALL LANDS")
	gate.name = "BayelsaGloryGate"
	var sq := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 11.8, "MELFORD OKILO SQUARE\nYENAGOA • GLORY OF ALL LANDS", Color(0.08, 0.36, 0.66, 1.0), Color(0.98, 0.82, 0.24, 1.0))
	sq.name = "MelfordOkiloSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.08, 0.38, 0.68, 1.0), Color(0.92, 0.94, 0.92, 1.0), "GLORY OF ALL LANDS TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.10, 0.50, 0.48, 1.0), Color(0.92, 0.94, 0.92, 1.0), "OXBOW WATERFRONT RESORT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.86, 0.60, 0.16, 1.0), Color(0.90, 0.90, 0.88, 1.0), "YENAGOA ENERGY PLAZA")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.14, 0.46, 0.36, 1.0), Color(0.92, 0.94, 0.92, 1.0), "IJAW HERITAGE CENTRE")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.90, 0.92, 0.88, 1.0), "MELFORD OKILO ARCADE", Color(0.08, 0.36, 0.66, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.08, 0.42, 0.68, 1.0), "KEKEFIA & FISHERMAN"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.86, 0.50, 0.16, 1.0), "SMOKED DELTA CATFISH"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.10, 0.50, 0.46, 1.0), "SWALI FRESH SEAFOOD"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.18, 1.0), "IJAW GEORGE & BOWLERS"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.74, 1.0), "YENAGOA PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.76, 0.24, 0.28, 1.0), "BOLE & ROASTED YAM"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.20, 0.54, 0.32, 1.0), "FRESH PLANTAIN & OIL"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.54, 0.28, 0.18, 1.0), "DELTA CANOE CRAFTS"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.14, 0.48, 0.58, 1.0), "CHILLED PALM WINE"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.66, 0.24, 0.44, 1.0), "EKEKI SHOES & BAGS"],
	], "SWALI CREEK MARKET PLAZA", Color(0.08, 0.36, 0.66, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.90, 0.92, 0.88, 1.0), "EKEKI PARK & OXBOW JETTY", Color(0.08, 0.36, 0.66, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.08, 0.36, 0.66, 1.0), "BAYELSA STATE (23 / 37)\nSOUTH-SOUTH 6/6 LIVE!")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "NEW YENAGOA GRA", &"bayelsa_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.92, 0.94, 0.90, 1.0), "NEW YENAGOA CIVIC HALL", Color(0.10, 0.50, 0.48, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "SWALI CREEK SQ", &"bayelsa_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.90, 0.90, 0.86, 1.0), "SWALI CREEK ANNEX", Color(0.08, 0.36, 0.66, 1.0))
	_spawn_boulevard_trees(true, true)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.08, 0.36, 0.66, 1.0), Color(0.98, 0.90, 0.52, 1.0), "YENAGOA - PH EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.10, 0.50, 0.48, 1.0), Color(0.96, 0.96, 0.94, 1.0), "YENAGOA - WARRI COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"bayelsa_dispatcher"; d.display_name = "Preye (Ekeki Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"bayelsa_ekeki_park"; d.shirt_color = Color(0.96, 0.96, 0.94, 1.0); d.accent_color = Color(0.08, 0.36, 0.66, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"bayelsa_tari"; t.display_name = "Tari (Swali Market)"; t.role_subtitle = "Kekefia & Smoked Catfish"
	t.default_conversation_id = &"bayelsa_swali_market"; t.shirt_color = Color(0.08, 0.36, 0.66, 1.0); t.accent_color = Color(0.98, 0.84, 0.28, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("bayelsa", "Yenagoa Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.08, 0.36, 0.66, 1.0), &"cap"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.10, 0.50, 0.48, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.88, 0.64, 0.16, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.94, 0.94, 0.90, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.76, 0.22, 0.30, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.14, 0.48, 0.36, 1.0), &"fila"],
	])
