extends "res://scripts/states/state_playground_base.gd"
## State #36: TARABA STATE ("Nature's Gift to the Nation" — Jalingo).


func _get_state_config() -> Dictionary:
	return {
		"id": "taraba", "name": "Taraba", "world_node": "TarabaCity", "npcs_node": "TarabaCitizens",
		"has_waterfront": true,
		"header": "TARABA STATE PLAYGROUND (36 / 37)  •  MAMBILLA & JALINGO",
		"objective": "Explore Taraba (Jalingo): Mambilla Plateau & River Taraba (N), Nature's Gift Square (Center), Jalingo Market (SW), Jalingo Park (E), & Polling Units. Press M for Map.",
		"toast": "Welcome to Taraba — Nature's Gift to the Nation (36 / 37 Live!) Admire the lush green peaks of Mambilla Plateau!",
		"soil_color": Color(0.46, 0.52, 0.36, 1.0),
		"median_color": Color(0.10, 0.52, 0.28, 1.0),
		"dash_color": Color(0.98, 0.88, 0.42, 1.0),
		"venues": [
			{"id": "mambilla_cbd", "name": "Mambilla Highland Tea CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.78, 0.44, 1.0)},
			{"id": "jalingo_market", "name": "Jalingo Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
			{"id": "nature_square", "name": "Jalingo Nature's Gift Square", "short_label": "TRB", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.30, 1.0)},
			{"id": "jalingo_park", "name": "Jalingo Express Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.10, 0.54, 0.30, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Jalingo GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Roadblock Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"taraba_jalingo_market", "park_conv": &"taraba_jalingo_park", "polling_conv": &"taraba_polling_venue_info",
		"market_items": {
			"buy_mambilla_tea": {"tx_id": "taraba_tea", "cost": 450, "ok_msg": "Bought Mambilla Highland Tea & Gembu Wild Honey (₦450).", "repeat_msg": "Naomi smiled — Nature's Gift hospitality!"},
			"buy_taraba_fish": {"tx_id": "taraba_fish", "cost": 500, "ok_msg": "Enjoyed Smoked River Taraba Fish & Roasted Yam (₦500).", "repeat_msg": "Welcome to Jalingo!"},
		},
		"park_routes": {
			"travel_to_adamawa": "res://scenes/states/adamawa_playground.tscn",
			"travel_to_gombe": "res://scenes/states/gombe_playground.tscn",
			"travel_to_benue": "res://scenes/states/benue_playground.tscn",
			"travel_to_plateau": "res://scenes/states/plateau_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var river := CityKit.spawn_waterfront_promenade(_world_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.08, 0.46, 0.52, 1.0), "RIVER TARABA WATERFRONT  •  JALINGO")
	river.name = "RiverTarabaWaterfront"
	# Iconic lush emerald-green peaks of Mambilla Plateau rising high beyond River Taraba!
	var mambilla := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -150.0), 120.0, 74.0, 42.0, Color(0.18, 0.46, 0.28, 1.0), "MAMBILLA PLATEAU  •  NATURE'S GIFT")
	mambilla.name = "MambillaPlateauHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-78.0, 0.0, -148.0), 76.0, 54.0, 34.0, Color(0.16, 0.44, 0.26, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(80.0, 0.0, -148.0), 78.0, 56.0, 34.0, Color(0.20, 0.48, 0.28, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.94, 0.94, 0.88, 1.0), Color(0.10, 0.52, 0.28, 1.0), "WELCOME TO TARABA  •  NATURE'S GIFT")
	gate.name = "TarabaNatureGate"
	var sq := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 12.2, "JALINGO NATURE'S GIFT SQUARE\nTARABA • MAMBILLA PLATEAU", Color(0.10, 0.52, 0.28, 1.0), Color(0.98, 0.86, 0.30, 1.0))
	sq.name = "JalingoNatureSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.52, 0.28, 1.0), Color(0.94, 0.94, 0.88, 1.0), "MAMBILLA TEA & COFFEE HQ")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.12, 0.46, 0.58, 1.0), Color(0.94, 0.94, 0.88, 1.0), "MAMBILLA HYDRO GRID TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.86, 0.62, 0.16, 1.0), Color(0.94, 0.92, 0.86, 1.0), "GASHAKA-GUMTI ECO PLAZA")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.58, 0.34, 0.18, 1.0), Color(0.94, 0.92, 0.86, 1.0), "WUKARI-JALINGO TRADE HUB")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.90, 0.90, 0.82, 1.0), "HAMMARUWA WAY ARCADE", Color(0.10, 0.52, 0.28, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.10, 0.54, 0.30, 1.0), "MAMBILLA HIGHLAND TEA"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.10, 0.46, 0.56, 1.0), "RIVER TARABA FISH"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.18, 1.0), "GEMBU WILD HONEY"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.56, 0.30, 0.18, 1.0), "MAMBILLA ARABICA COFFEE"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "JALINGO PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.66, 0.24, 0.32, 1.0), "JUKUN & MUMUYE WEAVE"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.32, 1.0), "WUKARI NEW YAMS"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.84, 0.52, 0.16, 1.0), "HIGHLAND AVOCADOS"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.74, 0.28, 0.18, 1.0), "MILE SIX SPICED SUYA"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.16, 0.48, 0.52, 1.0), "CHILLED PALM & KUNU"],
	], "JALINGO CENTRAL MARKET", Color(0.10, 0.52, 0.28, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.90, 0.90, 0.82, 1.0), "JALINGO EXPRESS PARK", Color(0.10, 0.52, 0.28, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.10, 0.52, 0.28, 1.0), "TARABA (36 / 37)\nMAMBILLA PLATEAU • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "JALINGO GRA HALL", &"taraba_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.92, 0.92, 0.84, 1.0), "JALINGO GRA CIVIC HALL", Color(0.10, 0.52, 0.28, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "ROADBLOCK SQUARE", &"taraba_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.90, 0.90, 0.82, 1.0), "ROADBLOCK CIVIC ANNEX", Color(0.86, 0.62, 0.16, 1.0))
	_spawn_boulevard_trees(true, true)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.10, 0.52, 0.28, 1.0), Color(0.98, 0.88, 0.42, 1.0), "JALINGO - YOLA EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.86, 0.62, 0.16, 1.0), Color(0.96, 0.96, 0.94, 1.0), "JALINGO - MAKURDI BUS")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"taraba_dispatcher"; d.display_name = "Danbaba (Jalingo Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"taraba_jalingo_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.10, 0.52, 0.28, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"taraba_naomi"; t.display_name = "Naomi (Jalingo Market)"; t.role_subtitle = "Mambilla Tea & Fish"
	t.default_conversation_id = &"taraba_jalingo_market"; t.shirt_color = Color(0.10, 0.52, 0.28, 1.0); t.accent_color = Color(0.98, 0.86, 0.36, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("taraba", "Jalingo Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.10, 0.52, 0.28, 1.0), &"cap"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.86, 0.62, 0.16, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.94, 0.94, 0.88, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.12, 0.46, 0.58, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.66, 0.24, 0.32, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.58, 0.34, 0.18, 1.0), &"cap"],
	])
