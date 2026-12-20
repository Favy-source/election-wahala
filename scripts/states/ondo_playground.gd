extends "res://scripts/states/state_playground_base.gd"
## State #20: ONDO STATE ("Sunshine State" — Akure).


func _get_state_config() -> Dictionary:
	return {
		"id": "ondo", "name": "Ondo", "world_node": "OndoCity", "npcs_node": "OndoCitizens",
		"header": "ONDO STATE PLAYGROUND (20 / 37)  •  AKURE SUNSHINE STATE",
		"objective": "Explore Ondo (Akure): Idanre Hills Horizon (N), Oba Adesida Square (Center), Oja Oba Market (SW), Benin-Ore Park (E), & Polling Units. Press M for Map.",
		"toast": "Ẹ káàbọ̀ sí Àkúrẹ́! Welcome to Ondo — The Sunshine State (20 / 37 Live!) Explore Idanre Hills, Oba Adesida Square & Oja Oba!",
		"soil_color": Color(0.56, 0.44, 0.30, 1.0),
		"median_color": Color(0.90, 0.58, 0.10, 1.0),
		"dash_color": Color(0.98, 0.96, 0.88, 1.0),
		"venues": [
			{"id": "alagbaka_cbd", "name": "Alagbaka & Adesida Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.96, 0.72, 0.18, 1.0)},
			{"id": "oja_oba", "name": "Oja Oba Akure Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.62, 0.20, 1.0)},
			{"id": "adesida_square", "name": "Oba Adesida Civic Square", "short_label": "SUN", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.24, 1.0)},
			{"id": "benin_ore_park", "name": "Benin-Ore Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.88, 0.54, 0.12, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Alagbaka)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Adesida)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"ondo_oja_oba_market", "park_conv": &"ondo_benin_ore_park", "polling_conv": &"ondo_polling_venue_info",
		"market_items": {
			"buy_ondo_cocoa": {"tx_id": "ondo_cocoa", "cost": 450, "ok_msg": "Bought Sunshine Roasted Cocoa & Wild Honey at Oja Oba (₦450).", "repeat_msg": "Iya Sade smiled — Sunshine hospitality!"},
			"buy_akure_iyan": {"tx_id": "ondo_iyan", "cost": 500, "ok_msg": "Enjoyed Akure Pounded Yam & Efo Riro (₦500).", "repeat_msg": "Ẹ káàbọ̀ sí Àkúrẹ́!"},
		},
		"park_routes": {
			"travel_to_edo": "res://scenes/states/edo_playground.tscn",
			"travel_to_osun": "res://scenes/states/osun_playground.tscn",
			"travel_to_ekiti": "res://scenes/states/ekiti_playground.tscn",
			"travel_to_lagos": "res://scenes/states/lagos_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var idanre := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -114.0), 104.0, 60.0, 46.0, Color(0.34, 0.40, 0.34, 1.0), "IDANRE HILLS  •  ONDO SUNSHINE STATE")
	idanre.name = "IdanreHillsHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-66.0, 0.0, -110.0), 74.0, 44.0, 34.0, Color(0.30, 0.42, 0.32, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(68.0, 0.0, -112.0), 76.0, 48.0, 36.0, Color(0.38, 0.40, 0.34, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.94, 0.90, 0.80, 1.0), Color(0.86, 0.52, 0.08, 1.0), "WELCOME TO ONDO STATE  •  SUNSHINE STATE")
	gate.name = "OndoSunshineGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.2, "OBA ADESIDA SQUARE\nAKURE • SUNSHINE STATE", Color(0.86, 0.52, 0.08, 1.0))
	sq.name = "ObaAdesidaSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.86, 0.54, 0.10, 1.0), Color(0.92, 0.88, 0.78, 1.0), "ALAGBAKA SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.32, 1.0), Color(0.90, 0.86, 0.76, 1.0), "SUNSHINE COCOA EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.20, 0.42, 0.64, 1.0), Color(0.90, 0.86, 0.78, 1.0), "AKURE FUTA TECH PLAZA")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.56, 0.30, 0.16, 1.0), Color(0.90, 0.86, 0.78, 1.0), "IDANRE TOURISM HEIGHTS")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.88, 0.82, 0.70, 1.0), "OBA ADESIDA ARCADE", Color(0.86, 0.52, 0.08, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.58, 0.30, 0.16, 1.0), "ONDO ROASTED COCOA"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.34, 1.0), "AKURE IYAN & EFO RIRO"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.90, 0.66, 0.16, 1.0), "WILD FOREST HONEY"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.18, 0.40, 0.68, 1.0), "ADESIDA PHONES & POS"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.80, 0.34, 0.18, 1.0), "ONDO PALM OIL BAR"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.70, 0.22, 0.36, 1.0), "ASO-OKE & LACE"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.20, 0.54, 0.32, 1.0), "FRESH PLANTAIN & YAM"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.54, 0.28, 0.18, 1.0), "IDANRE WOOD CRAFTS"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.16, 0.48, 0.54, 1.0), "CHILLED PALM WINE"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.86, 0.52, 0.12, 1.0), "ORE TRAVEL SNACKS"],
	], "OJA OBA AKURE PLAZA", Color(0.86, 0.52, 0.08, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.88, 0.82, 0.70, 1.0), "BENIN-ORE MOTOR PARK", Color(0.86, 0.52, 0.08, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.86, 0.52, 0.08, 1.0), "ONDO STATE (20 / 37)\nSUNSHINE STATE • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "ALAGBAKA GRA", &"ondo_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.88, 0.84, 0.74, 1.0), "ALAGBAKA CIVIC HALL", Color(0.14, 0.48, 0.32, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "OBA ADESIDA SQ", &"ondo_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.86, 0.80, 0.68, 1.0), "OBA ADESIDA ANNEX", Color(0.86, 0.52, 0.08, 1.0))
	_spawn_boulevard_trees(true, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.88, 0.54, 0.10, 1.0), Color(0.96, 0.96, 0.92, 1.0), "AKURE - LAGOS SUNSHINE")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.14, 0.48, 0.32, 1.0), Color(0.96, 0.96, 0.92, 1.0), "AKURE - BENIN EXPRESS")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"ondo_dispatcher"; d.display_name = "Bola (Benin-Ore Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"ondo_benin_ore_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.88, 0.54, 0.10, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"ondo_sade"; t.display_name = "Iya Sade (Oja Oba)"; t.role_subtitle = "Cocoa & Akure Iyan"
	t.default_conversation_id = &"ondo_oja_oba_market"; t.shirt_color = Color(0.88, 0.54, 0.10, 1.0); t.accent_color = Color(0.14, 0.48, 0.32, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("ondo", "Akure Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.88, 0.54, 0.10, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.14, 0.48, 0.32, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.94, 0.92, 0.88, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.20, 0.42, 0.68, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.72, 0.22, 0.34, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.58, 0.30, 0.16, 1.0), &"cap"],
	])
