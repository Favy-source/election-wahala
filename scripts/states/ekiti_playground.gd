extends "res://scripts/states/state_playground_base.gd"
## State #21: EKITI STATE ("Fountain of Knowledge" — Ado-Ekiti) — Completes South-West 6 / 6!


func _get_state_config() -> Dictionary:
	return {
		"id": "ekiti", "name": "Ekiti", "world_node": "EkitiCity", "npcs_node": "EkitiCitizens",
		"header": "EKITI STATE PLAYGROUND (21 / 37)  •  SOUTH-WEST 6 / 6 LIVE!",
		"objective": "Explore Ekiti (Ado-Ekiti): Ikogosi Hills (N), Fajuyi Park Memorial (Center), Oja Bisi Market (SW), Ado Park (E), & Polling Units. Press M for Map.",
		"toast": "Ẹ káàbọ̀ sí Adó-Èkìtì! Ekiti — Fountain of Knowledge (21 / 37 Live — South-West 6/6 COMPLETE!)",
		"soil_color": Color(0.50, 0.48, 0.36, 1.0),
		"median_color": Color(0.14, 0.32, 0.66, 1.0),
		"dash_color": Color(0.98, 0.94, 0.72, 1.0),
		"venues": [
			{"id": "campus_cbd", "name": "Ado-Ekiti Campus & Civic Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.32, 0.64, 0.98, 1.0)},
			{"id": "oja_bisi", "name": "Oja Bisi Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
			{"id": "fajuyi_park", "name": "Fajuyi Park Memorial", "short_label": "FAJ", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
			{"id": "ado_park", "name": "Ado-Ekiti Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.20, 0.48, 0.84, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (GRA Campus)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Fajuyi Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"ekiti_oja_bisi_market", "park_conv": &"ekiti_ado_park", "polling_conv": &"ekiti_polling_venue_info",
		"market_items": {
			"buy_ekiti_iyan": {"tx_id": "ekiti_iyan", "cost": 450, "ok_msg": "Enjoyed authentic Ekiti Pounded Yam & Egusi at Oja Bisi (₦450).", "repeat_msg": "Mama Kemi smiled — Fountain of Knowledge!"},
			"buy_ekiti_aso_oke": {"tx_id": "ekiti_aso_oke", "cost": 500, "ok_msg": "Bought handwoven Ekiti Scholar Aso-Oke Cap (₦500).", "repeat_msg": "Ẹ káàbọ̀ sí Èkìtì!"},
		},
		"park_routes": {
			"travel_to_ondo": "res://scenes/states/ondo_playground.tscn",
			"travel_to_osun": "res://scenes/states/osun_playground.tscn",
			"travel_to_kwara": "res://scenes/states/kwara_playground.tscn",
			"travel_to_lagos": "res://scenes/states/lagos_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var hills := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -114.0), 102.0, 54.0, 42.0, Color(0.24, 0.44, 0.34, 1.0), "IKOGOSI & EKITI HILLS  •  FOUNTAIN OF KNOWLEDGE")
	hills.name = "IkogosiHillsHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-66.0, 0.0, -110.0), 74.0, 42.0, 34.0, Color(0.26, 0.42, 0.32, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(68.0, 0.0, -112.0), 76.0, 44.0, 36.0, Color(0.22, 0.40, 0.32, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.92, 0.92, 0.88, 1.0), Color(0.14, 0.32, 0.66, 1.0), "WELCOME TO EKITI STATE  •  FOUNTAIN OF KNOWLEDGE")
	gate.name = "EkitiKnowledgeGate"
	var faj := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 11.8, "FAJUYI PARK MEMORIAL\nADO-EKITI • KNOWLEDGE", Color(0.14, 0.32, 0.66, 1.0), Color(0.98, 0.82, 0.24, 1.0))
	faj.name = "FajuyiParkMemorial"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.14, 0.34, 0.68, 1.0), Color(0.92, 0.90, 0.86, 1.0), "FOUNTAIN OF KNOWLEDGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.50, 0.36, 1.0), Color(0.90, 0.90, 0.84, 1.0), "EKITI CIVIC SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.84, 0.60, 0.16, 1.0), Color(0.90, 0.88, 0.82, 1.0), "IKOGOSI INNOVATION HUB")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.20, 0.42, 0.60, 1.0), Color(0.92, 0.90, 0.86, 1.0), "FAJUYI COMMERCE TOWER")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.90, 0.88, 0.82, 1.0), "ADO CAMPUS ARCADE", Color(0.14, 0.32, 0.66, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.86, 0.54, 0.16, 1.0), "EKITI IYAN & EGUSI"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.14, 0.34, 0.68, 1.0), "SCHOLAR ASO-OKE CAPS"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.52, 0.34, 1.0), "IKOGOSI SPRING WATER"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.74, 1.0), "CAMPUS BOOKS & PRESS"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.88, 0.66, 0.18, 1.0), "EKITI YAM BARN"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.72, 0.22, 0.34, 1.0), "ADIRE & TEXTILES"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.20, 0.54, 0.32, 1.0), "COCOA & PALM OIL"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.56, 0.28, 0.18, 1.0), "FAJUYI PHONES & POS"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.16, 0.48, 0.54, 1.0), "CHILLED ZOBO & PALM"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.66, 0.24, 0.44, 1.0), "ADO LEATHER & BAGS"],
	], "OJA BISI MARKET PLAZA", Color(0.14, 0.32, 0.66, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.90, 0.88, 0.82, 1.0), "ADO-EKITI MOTOR PARK", Color(0.14, 0.32, 0.66, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.14, 0.32, 0.66, 1.0), "EKITI STATE (21 / 37)\nSOUTH-WEST 6/6 LIVE!")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GRA CAMPUS HALL", &"ekiti_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.90, 0.88, 0.84, 1.0), "GRA CAMPUS CIVIC HALL", Color(0.14, 0.50, 0.36, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "FAJUYI / OJA BISI", &"ekiti_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.88, 0.86, 0.80, 1.0), "FAJUYI PARK ANNEX", Color(0.14, 0.32, 0.66, 1.0))
	_spawn_boulevard_trees(false, true)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.14, 0.32, 0.66, 1.0), Color(0.98, 0.90, 0.56, 1.0), "ADO - AKURE SHUTTLE")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.14, 0.32, 0.66, 1.0), Color(0.96, 0.96, 0.94, 1.0), "ADO - LAGOS EXPRESS")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"ekiti_dispatcher"; d.display_name = "Dayo (Ado Motor Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"ekiti_ado_park"; d.shirt_color = Color(0.96, 0.96, 0.94, 1.0); d.accent_color = Color(0.14, 0.32, 0.66, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"ekiti_kemi"; t.display_name = "Mama Kemi (Oja Bisi)"; t.role_subtitle = "Ekiti Iyan & Aso-Oke"
	t.default_conversation_id = &"ekiti_oja_bisi_market"; t.shirt_color = Color(0.14, 0.32, 0.66, 1.0); t.accent_color = Color(0.98, 0.84, 0.28, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("ekiti", "Ado-Ekiti Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.14, 0.32, 0.66, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.14, 0.50, 0.36, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.88, 0.64, 0.16, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.94, 0.94, 0.90, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.76, 0.22, 0.30, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.46, 0.22, 0.62, 1.0), &"cap"],
	])
