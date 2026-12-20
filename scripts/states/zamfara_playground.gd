extends "res://scripts/states/state_playground_base.gd"
## State #32: ZAMFARA STATE ("Farming is Our Pride" — Gusau) — Completes North-West 7/7 (5 of 6 Zones 100% Complete!).


func _get_state_config() -> Dictionary:
	return {
		"id": "zamfara", "name": "Zamfara", "world_node": "ZamfaraCity", "npcs_node": "ZamfaraCitizens",
		"header": "ZAMFARA STATE PLAYGROUND (32 / 37)  •  NORTH-WEST 7/7 COMPLETE!",
		"objective": "Explore Zamfara (Gusau): Kwatarkwashi Rock Ridge (N), Farming Pride Square (Center), Tudun Wada Market (SW), Gusau Park (E), & Polling Units. Press M for Map.",
		"toast": "Sannu da zuwa Gusau! Zamfara — Farming is Our Pride (32 / 37 Live — North-West 7/7 COMPLETE, 5 of 6 Zones Done!)",
		"soil_color": Color(0.70, 0.54, 0.36, 1.0),
		"median_color": Color(0.82, 0.56, 0.12, 1.0),
		"dash_color": Color(0.98, 0.96, 0.88, 1.0),
		"venues": [
			{"id": "gusau_cbd", "name": "Gusau Agro-Gold Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.94, 0.72, 0.20, 1.0)},
			{"id": "tudun_wada_mkt", "name": "Tudun Wada & Gusau Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.20, 1.0)},
			{"id": "gusau_square", "name": "Gusau Farming Pride Square", "short_label": "ZMF", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.28, 1.0)},
			{"id": "gusau_park", "name": "Gusau Express Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.82, 0.56, 0.14, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Gusau GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Tudun Wada)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"zamfara_tudun_wada_market", "park_conv": &"zamfara_gusau_park", "polling_conv": &"zamfara_polling_venue_info",
		"market_items": {
			"buy_gusau_kulikuli": {"tx_id": "zamfara_kulikuli", "cost": 400, "ok_msg": "Bought Gusau Roasted Groundnuts & Kulikuli (₦400).", "repeat_msg": "Binta smiled — Farming is Our Pride!"},
			"buy_zamfara_suya": {"tx_id": "zamfara_suya", "cost": 450, "ok_msg": "Enjoyed Gusau Spiced Suya & Chilled Fura (₦450).", "repeat_msg": "Sannu da zuwa Gusau!"},
		},
		"park_routes": {
			"travel_to_sokoto": "res://scenes/states/sokoto_playground.tscn",
			"travel_to_katsina": "res://scenes/states/katsina_playground.tscn",
			"travel_to_kaduna": "res://scenes/states/kaduna_playground.tscn",
			"travel_to_kebbi": "res://scenes/states/kebbi_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var rock := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -116.0), 106.0, 62.0, 46.0, Color(0.46, 0.38, 0.30, 1.0), "KWATARKWASHI ROCK  •  ZAMFARA")
	rock.name = "KwatarkwashiRockHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-68.0, 0.0, -112.0), 68.0, 40.0, 34.0, Color(0.50, 0.42, 0.32, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(70.0, 0.0, -114.0), 70.0, 44.0, 36.0, Color(0.44, 0.38, 0.30, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.94, 0.86, 1.0), Color(0.82, 0.56, 0.12, 1.0), "WELCOME TO ZAMFARA  •  FARMING IS OUR PRIDE")
	gate.name = "ZamfaraPrideGate"
	var sq := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 12.2, "GUSAU FARMING PRIDE SQUARE\nZAMFARA • NORTH-WEST 7/7", Color(0.14, 0.48, 0.28, 1.0), Color(0.96, 0.80, 0.22, 1.0))
	sq.name = "GusauCivicSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.82, 0.56, 0.12, 1.0), Color(0.96, 0.94, 0.86, 1.0), "ZAMFARA AGRO-GOLD HQ")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.28, 1.0), Color(0.96, 0.94, 0.86, 1.0), "GUSAU STATE SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.64, 0.34, 0.18, 1.0), Color(0.94, 0.92, 0.84, 1.0), "COTTON & GRAIN EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.20, 0.44, 0.62, 1.0), Color(0.94, 0.92, 0.84, 1.0), "GUSAU COMMERCIAL PLAZA")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.88, 0.76, 1.0), "GUSAU CENTRAL ARCADE", Color(0.82, 0.56, 0.12, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.82, 0.56, 0.12, 1.0), "GUSAU GROUNDNUTS & KULI"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.74, 0.28, 0.16, 1.0), "GUSAU SPICED SUYA"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.28, 1.0), "ZAMFARA COTTON & MAIZE"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.58, 0.34, 0.18, 1.0), "POTTERY & WEAVING"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "TUDUN WADA PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.16, 0.48, 0.54, 1.0), "CHILLED FURA DA NONO"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.86, 0.66, 0.18, 1.0), "ZAMFARA MILLET & BEANS"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.66, 0.26, 0.30, 1.0), "KAURA NAMODA TEXTILES"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.34, 1.0), "TALATA MAFARA RICE"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.76, 0.42, 0.16, 1.0), "GUSAU HONEY & DATES"],
	], "TUDUN WADA & GUSAU MARKET", Color(0.82, 0.56, 0.12, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.88, 0.76, 1.0), "GUSAU EXPRESS MOTOR PARK", Color(0.82, 0.56, 0.12, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.82, 0.56, 0.12, 1.0), "ZAMFARA (32 / 37)\nNORTH-WEST 7/7 LIVE!")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GUSAU GRA HALL", &"zamfara_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.90, 0.80, 1.0), "GUSAU GRA CIVIC HALL", Color(0.14, 0.48, 0.28, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "TUDUN WADA SQ", &"zamfara_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.88, 0.76, 1.0), "TUDUN WADA ANNEX", Color(0.82, 0.56, 0.12, 1.0))
	_spawn_boulevard_trees(false, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.82, 0.56, 0.12, 1.0), Color(0.14, 0.48, 0.28, 1.0), "GUSAU - SOKOTO EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.14, 0.48, 0.28, 1.0), Color(0.96, 0.96, 0.94, 1.0), "GUSAU - KADUNA COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"zamfara_dispatcher"; d.display_name = "Kabiru (Gusau Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"zamfara_gusau_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.82, 0.56, 0.12, 1.0); d.headwear = &"fila"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"zamfara_binta"; t.display_name = "Binta (Tudun Wada Mkt)"; t.role_subtitle = "Kulikuli & Spiced Suya"
	t.default_conversation_id = &"zamfara_tudun_wada_market"; t.shirt_color = Color(0.82, 0.56, 0.12, 1.0); t.accent_color = Color(0.14, 0.48, 0.28, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("zamfara", "Gusau Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.82, 0.56, 0.12, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.14, 0.48, 0.28, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.74, 0.28, 0.16, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.20, 0.44, 0.62, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.64, 0.34, 0.18, 1.0), &"fila"],
	])
