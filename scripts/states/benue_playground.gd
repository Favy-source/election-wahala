extends "res://scripts/states/state_playground_base.gd"
## State #24: BENUE STATE ("Food Basket of the Nation" — Makurdi).


func _get_state_config() -> Dictionary:
	return {
		"id": "benue", "name": "Benue", "world_node": "BenueCity", "npcs_node": "BenueCitizens",
		"has_waterfront": true,
		"header": "BENUE STATE PLAYGROUND (24 / 37)  •  MAKURDI FOOD BASKET",
		"objective": "Explore Benue (Makurdi): River Benue Bridge (N), Food Basket Square (Center), Wurukum Market (SW), North Bank Park (E), & Polling Units. Press M for Map.",
		"toast": "Msugh! Welcome to Benue — Food Basket of the Nation (24 / 37 Live!) Explore River Benue Bridge, Wurukum Market & Makurdi!",
		"soil_color": Color(0.54, 0.44, 0.30, 1.0),
		"median_color": Color(0.14, 0.54, 0.24, 1.0),
		"dash_color": Color(0.98, 0.90, 0.44, 1.0),
		"venues": [
			{"id": "high_level_cbd", "name": "High-Level Agro Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.78, 0.40, 1.0)},
			{"id": "wurukum_market", "name": "Wurukum Market Kiosks", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.20, 1.0)},
			{"id": "food_basket_sq", "name": "Makurdi Food Basket Square", "short_label": "BNU", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.84, 0.24, 1.0)},
			{"id": "north_bank_park", "name": "North Bank Benue Links Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.16, 0.58, 0.28, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (High-Level GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Wurukum Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"benue_wurukum_market", "park_conv": &"benue_north_bank_park", "polling_conv": &"benue_polling_venue_info",
		"market_items": {
			"buy_benue_okoho": {"tx_id": "benue_okoho", "cost": 450, "ok_msg": "Enjoyed Makurdi Pounded Yam & Benue Okoho Soup at Wurukum (₦450).", "repeat_msg": "Dooshima smiled — Food Basket hospitality!"},
			"buy_benue_oranges": {"tx_id": "benue_oranges", "cost": 400, "ok_msg": "Bought Sweet Benue Orchard Oranges & New Yams (₦400).", "repeat_msg": "Msugh! Welcome to Makurdi!"},
		},
		"park_routes": {
			"travel_to_nasarawa": "res://scenes/states/nasarawa_playground.tscn",
			"travel_to_enugu": "res://scenes/states/enugu_playground.tscn",
			"travel_to_plateau": "res://scenes/states/plateau_playground.tscn",
			"travel_to_abuja": "res://scenes/states/fct_abuja_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var river := CityKit.spawn_waterfront_promenade(_world_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.10, 0.42, 0.52, 1.0), "RIVER BENUE WATERFRONT  •  MAKURDI")
	river.name = "RiverBenueWaterfront"
	var bridge := CityKit.spawn_bridge_span(_world_root, Vector3(0.0, 0.0, -88.0), 0.0, 134.0, 6.8, Color(0.14, 0.52, 0.24, 1.0), Color(0.96, 0.84, 0.24, 1.0), "RIVER BENUE BRIDGE  •  FOOD BASKET")
	bridge.name = "RiverBenueBridge"

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.96, 0.94, 1.0), Color(0.14, 0.54, 0.24, 1.0), "WELCOME TO BENUE STATE  •  FOOD BASKET")
	gate.name = "BenueFoodBasketGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.2, "MAKURDI FOOD BASKET SQUARE\nBENUE • RIVER BENUE", Color(0.14, 0.54, 0.24, 1.0))
	sq.name = "MakurdiFoodBasketSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.14, 0.54, 0.24, 1.0), Color(0.94, 0.92, 0.84, 1.0), "FOOD BASKET SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.90, 0.56, 0.12, 1.0), Color(0.94, 0.92, 0.84, 1.0), "BENUE YAM & CITRUS EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.18, 0.22, 0.26, 1.0), Color(0.96, 0.96, 0.94, 1.0), "TIV & IDOMA HERITAGE TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.16, 0.44, 0.62, 1.0), Color(0.92, 0.92, 0.86, 1.0), "MAKURDI RIVERFRONT PLAZA")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.90, 0.86, 0.74, 1.0), "HIGH-LEVEL AGRO ARCADE", Color(0.14, 0.54, 0.24, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.14, 0.54, 0.24, 1.0), "OKOHO & POUNDED YAM"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.92, 0.56, 0.12, 1.0), "SWEET BENUE ORANGES"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.62, 0.36, 0.16, 1.0), "KATSINA-ALA NEW YAMS"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.16, 0.18, 0.22, 1.0), "TIV ANGER CLOTH"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.16, 0.46, 0.64, 1.0), "RIVER BENUE FISH"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.84, 0.24, 0.24, 1.0), "IDOMA RED & BLACK"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.24, 0.58, 0.30, 1.0), "MAKURDI MANGOES"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.86, 0.66, 0.18, 1.0), "SOYBEANS & SESAME"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.22, 0.44, 0.68, 1.0), "WURUKUM PHONES & POS"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.56, 0.30, 0.18, 1.0), "OTUKPO POTTERY"],
	], "WURUKUM MARKET PLAZA", Color(0.14, 0.54, 0.24, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.90, 0.86, 0.74, 1.0), "BENUE LINKS MOTOR PARK", Color(0.14, 0.54, 0.24, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.14, 0.54, 0.24, 1.0), "BENUE STATE (24 / 37)\nFOOD BASKET • M MAP")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "HIGH-LEVEL GRA", &"benue_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.92, 0.90, 0.80, 1.0), "HIGH-LEVEL CIVIC HALL", Color(0.14, 0.54, 0.24, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "WURUKUM SQUARE", &"benue_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.90, 0.86, 0.74, 1.0), "WURUKUM CIVIC ANNEX", Color(0.90, 0.56, 0.12, 1.0))
	_spawn_boulevard_trees(true, true)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.14, 0.54, 0.24, 1.0), Color(0.98, 0.90, 0.44, 1.0), "BENUE LINKS ABUJA")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.90, 0.56, 0.12, 1.0), Color(0.96, 0.96, 0.94, 1.0), "MAKURDI - ENUGU BUS")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"benue_dispatcher"; d.display_name = "Terver (Benue Links)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"benue_north_bank_park"; d.shirt_color = Color(0.96, 0.96, 0.94, 1.0); d.accent_color = Color(0.14, 0.54, 0.24, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"benue_dooshima"; t.display_name = "Dooshima (Wurukum)"; t.role_subtitle = "Okoho Soup & Oranges"
	t.default_conversation_id = &"benue_wurukum_market"; t.shirt_color = Color(0.16, 0.18, 0.22, 1.0); t.accent_color = Color(0.96, 0.96, 0.94, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("benue", "Makurdi Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.14, 0.54, 0.24, 1.0), &"cap"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.90, 0.56, 0.12, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.18, 0.20, 0.24, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.94, 0.94, 0.90, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.84, 0.24, 0.24, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.16, 0.46, 0.64, 1.0), &"cap"],
	])
