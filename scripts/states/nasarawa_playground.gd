extends "res://scripts/states/state_playground_base.gd"
## State #26: NASARAWA STATE ("Home of Solid Minerals" — Lafia).


func _get_state_config() -> Dictionary:
	return {
		"id": "nasarawa", "name": "Nasarawa", "world_node": "NasarawaCity", "npcs_node": "NasarawaCitizens",
		"header": "NASARAWA STATE PLAYGROUND (26 / 37)  •  LAFIA SOLID MINERALS",
		"objective": "Explore Nasarawa (Lafia): Eggon Granite Hills (N), Solid Minerals Square (Center), Lafia & Mararaba Market (SW), Lafia Park (E), & Polling Units. Press M for Map.",
		"toast": "Sannu da zuwa Lafia! Welcome to Nasarawa — Home of Solid Minerals (26 / 37 Live!) Explore Eggon Hills & Lafia!",
		"soil_color": Color(0.62, 0.46, 0.32, 1.0),
		"median_color": Color(0.68, 0.42, 0.14, 1.0),
		"dash_color": Color(0.98, 0.94, 0.84, 1.0),
		"venues": [
			{"id": "minerals_cbd", "name": "Solid Minerals Secretariat CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.88, 0.62, 0.24, 1.0)},
			{"id": "lafia_market", "name": "Lafia & Mararaba Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.64, 0.20, 1.0)},
			{"id": "lafia_square", "name": "Lafia Solid Minerals Square", "short_label": "NSR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.82, 0.30, 1.0)},
			{"id": "lafia_park", "name": "Lafia Interstate Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.68, 0.42, 0.14, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Lafia GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Mararaba Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"nasarawa_lafia_market", "park_conv": &"nasarawa_lafia_park", "polling_conv": &"nasarawa_polling_venue_info",
		"market_items": {
			"buy_lafia_tuwo": {"tx_id": "nasarawa_tuwo", "cost": 450, "ok_msg": "Enjoyed Lafia Tuwo Shinkafa & Miyan Kuka (₦450).", "repeat_msg": "Hauwa smiled — welcome to Lafia!"},
			"buy_nasarawa_sesame": {"tx_id": "nasarawa_sesame", "cost": 350, "ok_msg": "Bought Spiced Nasarawa Sesame & Groundnut Treats (₦350).", "repeat_msg": "Sannu da zuwa Nasarawa!"},
		},
		"park_routes": {
			"travel_to_abuja": "res://scenes/states/fct_abuja_playground.tscn",
			"travel_to_plateau": "res://scenes/states/plateau_playground.tscn",
			"travel_to_benue": "res://scenes/states/benue_playground.tscn",
			"travel_to_kaduna": "res://scenes/states/kaduna_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var eggon := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -114.0), 102.0, 56.0, 44.0, Color(0.50, 0.42, 0.34, 1.0), "EGGON HILLS  •  HOME OF SOLID MINERALS")
	eggon.name = "EggonHillsHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-68.0, 0.0, -110.0), 72.0, 40.0, 34.0, Color(0.46, 0.40, 0.32, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(70.0, 0.0, -112.0), 74.0, 44.0, 36.0, Color(0.52, 0.44, 0.34, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.94, 0.88, 1.0), Color(0.68, 0.42, 0.14, 1.0), "WELCOME TO NASARAWA  •  SOLID MINERALS")
	gate.name = "NasarawaMineralsGate"
	var sq := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 12.2, "LAFIA SOLID MINERALS SQUARE\nNASARAWA • EGGON HILLS", Color(0.68, 0.42, 0.14, 1.0), Color(0.96, 0.82, 0.30, 1.0))
	sq.name = "LafiaCivicSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.68, 0.42, 0.14, 1.0), Color(0.94, 0.92, 0.86, 1.0), "SOLID MINERALS EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.34, 1.0), Color(0.94, 0.92, 0.86, 1.0), "LAFIA STATE SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.22, 0.42, 0.64, 1.0), Color(0.92, 0.90, 0.84, 1.0), "KEFFI-MARARABA TECH HUB")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.54, 0.28, 0.20, 1.0), Color(0.92, 0.90, 0.84, 1.0), "NASARAWA AGRO TOWER")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.90, 0.86, 0.76, 1.0), "JOS ROAD PLAZA ARCADE", Color(0.68, 0.42, 0.14, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.68, 0.42, 0.14, 1.0), "LAFIA TUWO & MIYAN KUKA"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.18, 1.0), "NASARAWA SESAME & NUTS"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.16, 0.50, 0.38, 1.0), "MINERAL CRAFTS & GEMS"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.20, 0.42, 0.68, 1.0), "MARARABA PHONES & POS"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.78, 0.34, 0.18, 1.0), "LAFIA ROASTED SUYA"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.32, 1.0), "LAFIA FRESH YAMS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.66, 0.24, 0.36, 1.0), "KEFFI TEXTILES & CAPS"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.54, 0.32, 0.18, 1.0), "EGGON HONEY & GINGER"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.14, 0.48, 0.56, 1.0), "CHILLED KUNU & ZOBO"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.84, 0.52, 0.16, 1.0), "AKWANGA TRAVEL SNACKS"],
	], "LAFIA & MARARABA MARKET", Color(0.68, 0.42, 0.14, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.90, 0.86, 0.76, 1.0), "LAFIA INTERSTATE PARK", Color(0.68, 0.42, 0.14, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.68, 0.42, 0.14, 1.0), "NASARAWA (26 / 37)\nSOLID MINERALS • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "LAFIA GRA HALL", &"nasarawa_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.92, 0.90, 0.82, 1.0), "LAFIA GRA CIVIC HALL", Color(0.14, 0.48, 0.34, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "MARARABA SQUARE", &"nasarawa_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.90, 0.86, 0.76, 1.0), "MARARABA CIVIC ANNEX", Color(0.68, 0.42, 0.14, 1.0))
	_spawn_boulevard_trees(true, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.68, 0.42, 0.14, 1.0), Color(0.96, 0.96, 0.94, 1.0), "LAFIA - ABUJA EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.14, 0.48, 0.34, 1.0), Color(0.96, 0.96, 0.94, 1.0), "LAFIA - JOS COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"nasarawa_dispatcher"; d.display_name = "Musa (Lafia Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"nasarawa_lafia_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.68, 0.42, 0.14, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"nasarawa_hauwa"; t.display_name = "Hauwa (Lafia Market)"; t.role_subtitle = "Tuwo & Sesame Treats"
	t.default_conversation_id = &"nasarawa_lafia_market"; t.shirt_color = Color(0.68, 0.42, 0.14, 1.0); t.accent_color = Color(0.96, 0.90, 0.52, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("nasarawa", "Lafia Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.68, 0.42, 0.14, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.14, 0.48, 0.34, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.94, 0.92, 0.86, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.22, 0.42, 0.64, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.78, 0.34, 0.18, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.54, 0.28, 0.20, 1.0), &"cap"],
	])
