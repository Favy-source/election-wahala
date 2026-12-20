extends "res://scripts/states/state_playground_base.gd"
## State #35: GOMBE STATE ("Jewel in the Savannah" — Gombe).


func _get_state_config() -> Dictionary:
	return {
		"id": "gombe", "name": "Gombe", "world_node": "GombeCity", "npcs_node": "GombeCitizens",
		"header": "GOMBE STATE PLAYGROUND (35 / 37)  •  JEWEL IN THE SAVANNAH",
		"objective": "Explore Gombe: Tangale Peak Horizon (N), Gombe Jewel Square (Center), Gombe Main Market (SW), Gombe Line Park (E), & Polling Units. Press M for Map.",
		"toast": "Sannu da zuwa Gombe — Jewel in the Savannah (35 / 37 Live!) Explore Tangale Peak, Jewel Square & Pantami!",
		"soil_color": Color(0.66, 0.50, 0.34, 1.0),
		"median_color": Color(0.12, 0.54, 0.36, 1.0),
		"dash_color": Color(0.98, 0.88, 0.38, 1.0),
		"venues": [
			{"id": "dadin_kowa_cbd", "name": "Dadin Kowa Energy Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.78, 0.54, 1.0)},
			{"id": "gombe_market", "name": "Gombe Main & Pantami Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
			{"id": "jewel_square", "name": "Gombe Jewel Civic Square", "short_label": "GMB", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.30, 1.0)},
			{"id": "gombe_line_park", "name": "Gombe Line Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.12, 0.56, 0.38, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Gombe GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Pantami Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"gombe_main_market", "park_conv": &"gombe_line_park", "polling_conv": &"gombe_polling_venue_info",
		"market_items": {
			"buy_gombe_kunu": {"tx_id": "gombe_kunu", "cost": 400, "ok_msg": "Enjoyed Chilled Gombe Kunu Aya & Roasted Groundnuts (₦400).", "repeat_msg": "Lami smiled — Jewel in the Savannah!"},
			"buy_tangale_suya": {"tx_id": "gombe_suya", "cost": 450, "ok_msg": "Enjoyed Tangale Spiced Suya & Warm Masa at Gombe Market (₦450).", "repeat_msg": "Sannu da zuwa Gombe!"},
		},
		"park_routes": {
			"travel_to_bauchi": "res://scenes/states/bauchi_playground.tscn",
			"travel_to_adamawa": "res://scenes/states/adamawa_playground.tscn",
			"travel_to_borno": "res://scenes/states/borno_playground.tscn",
			"travel_to_yobe": "res://scenes/states/yobe_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	# Iconic towering volcanic dome of Tangale Peak rising dramatically above the savannah!
	var tangale := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -116.0), 86.0, 72.0, 48.0, Color(0.42, 0.38, 0.34, 1.0), "TANGALE PEAK  •  JEWEL IN THE SAVANNAH")
	tangale.name = "TangalePeakHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-72.0, 0.0, -114.0), 66.0, 38.0, 32.0, Color(0.48, 0.44, 0.34, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(74.0, 0.0, -114.0), 68.0, 40.0, 34.0, Color(0.46, 0.42, 0.34, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.96, 0.94, 0.88, 1.0), Color(0.12, 0.54, 0.36, 1.0), "WELCOME TO GOMBE  •  JEWEL IN THE SAVANNAH")
	gate.name = "GombeJewelGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.2, "GOMBE JEWEL SQUARE\nJEWEL IN THE SAVANNAH", Color(0.12, 0.54, 0.36, 1.0))
	sq.name = "GombeJewelSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.12, 0.54, 0.36, 1.0), Color(0.96, 0.94, 0.88, 1.0), "DADIN KOWA ENERGY HQ")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.88, 0.64, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "JEWEL STATE SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.20, 0.44, 0.66, 1.0), Color(0.94, 0.92, 0.86, 1.0), "PANTAMI INNOVATION PLAZA")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.68, 0.36, 0.18, 1.0), Color(0.94, 0.92, 0.86, 1.0), "GOMBE COTTON & AGRO HUB")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.88, 0.78, 1.0), "PANTAMI BOULEVARD ARCADE", Color(0.12, 0.54, 0.36, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.18, 1.0), "GOMBE KUNU AYA & NUTS"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.76, 0.30, 0.16, 1.0), "TANGALE SUYA & MASA"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.12, 0.54, 0.36, 1.0), "GOMBE COTTON & BEANS"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.58, 0.34, 0.18, 1.0), "TANGALE POTTERY & CLOTH"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "PANTAMI PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.84, 0.52, 0.16, 1.0), "DADIN KOWA TOMATOES"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.16, 0.48, 0.56, 1.0), "CHILLED FURA DA NONO"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.68, 0.24, 0.34, 1.0), "KALTUNGO HONEY & FRUIT"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.32, 1.0), "BAJOGA GRAINS & SESAME"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.76, 0.42, 0.18, 1.0), "GOMBE LINE SNACKS"],
	], "GOMBE MAIN & PANTAMI MARKET", Color(0.12, 0.54, 0.36, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.88, 0.78, 1.0), "GOMBE LINE MOTOR PARK", Color(0.12, 0.54, 0.36, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.12, 0.54, 0.36, 1.0), "GOMBE STATE (35 / 37)\nJEWEL IN SAVANNAH • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GOMBE GRA HALL", &"gombe_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.90, 0.82, 1.0), "GOMBE GRA CIVIC HALL", Color(0.12, 0.54, 0.36, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "PANTAMI SQUARE", &"gombe_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.88, 0.78, 1.0), "PANTAMI CIVIC ANNEX", Color(0.88, 0.64, 0.16, 1.0))
	_spawn_boulevard_trees(false, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.12, 0.54, 0.36, 1.0), Color(0.98, 0.88, 0.38, 1.0), "GOMBE LINE EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.88, 0.64, 0.16, 1.0), Color(0.96, 0.96, 0.94, 1.0), "GOMBE - YOLA COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"gombe_dispatcher"; d.display_name = "Iliya (Gombe Line Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"gombe_line_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.12, 0.54, 0.36, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"gombe_lami"; t.display_name = "Lami (Gombe Market)"; t.role_subtitle = "Kunu Aya & Tangale Suya"
	t.default_conversation_id = &"gombe_main_market"; t.shirt_color = Color(0.12, 0.54, 0.36, 1.0); t.accent_color = Color(0.98, 0.88, 0.38, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("gombe", "Gombe Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.12, 0.54, 0.36, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.88, 0.64, 0.16, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.76, 0.30, 0.16, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.20, 0.44, 0.66, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.68, 0.36, 0.18, 1.0), &"cap"],
	])
