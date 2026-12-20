extends "res://scripts/states/state_playground_base.gd"
## State #28: KATSINA STATE ("Home of Hospitality" — Katsina).


func _get_state_config() -> Dictionary:
	return {
		"id": "katsina", "name": "Katsina", "world_node": "KatsinaCity", "npcs_node": "KatsinaCitizens",
		"header": "KATSINA STATE PLAYGROUND (28 / 37)  •  HOME OF HOSPITALITY",
		"objective": "Explore Katsina: Gobarau Heritage Minaret (Center), Kofar Sauri Gate (S), Central & Chake Market (SW), Kofar Kaura Park (E), & Polling Units. Press M for Map.",
		"toast": "Barka da zuwa Katsina — Home of Hospitality (28 / 37 Live!) Stand beneath the historic Gobarau Heritage Minaret!",
		"soil_color": Color(0.74, 0.56, 0.38, 1.0),
		"median_color": Color(0.70, 0.34, 0.16, 1.0),
		"dash_color": Color(0.98, 0.90, 0.62, 1.0),
		"venues": [
			{"id": "katsina_cbd", "name": "Katsina Secretariat CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.90, 0.58, 0.24, 1.0)},
			{"id": "central_market", "name": "Katsina Central & Chake Mkt", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
			{"id": "gobarau_sq", "name": "Gobarau Heritage Square", "short_label": "GBR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.32, 1.0)},
			{"id": "kaura_park", "name": "Kofar Kaura KTSTA Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.74, 0.36, 0.18, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Katsina GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Kofar Marusa)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"katsina_central_market", "park_conv": &"katsina_kaura_park", "polling_conv": &"katsina_polling_venue_info",
		"market_items": {
			"buy_katsina_tuwo": {"tx_id": "katsina_tuwo", "cost": 450, "ok_msg": "Enjoyed Katsina Tuwon Masara & Miyan Taushe (₦450).", "repeat_msg": "Hajiya Hadiza smiled — Home of Hospitality!"},
			"buy_katsina_fura": {"tx_id": "katsina_fura", "cost": 400, "ok_msg": "Enjoyed Chilled Katsina Fura da Nono & Spiced Dates (₦400).", "repeat_msg": "Barka da zuwa Katsina!"},
		},
		"park_routes": {
			"travel_to_kano": "res://scenes/states/kano_playground.tscn",
			"travel_to_kaduna": "res://scenes/states/kaduna_playground.tscn",
			"travel_to_zamfara": "res://scenes/states/zamfara_playground.tscn",
			"travel_to_sokoto": "res://scenes/states/sokoto_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	# Sahel sandstone horizon ridge + iconic Gobarau Minaret centerpiece + Kofar Sauri Gate
	CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -122.0), 112.0, 38.0, 38.0, Color(0.68, 0.48, 0.30, 1.0), "SAHEL HORIZON  •  KATSINA")
	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.84, 0.62, 0.40, 1.0), Color(0.66, 0.30, 0.14, 1.0), "KOFAR SAURI GATE  •  KATSINA HOSPITALITY")
	gate.name = "KatsinaHospitalityGate"
	var minaret := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 15.2, "GOBARAU HERITAGE MINARET\nKATSINA • HOME OF HOSPITALITY", Color(0.72, 0.44, 0.24, 1.0), Color(0.96, 0.84, 0.36, 1.0))
	minaret.name = "GobarauHeritageSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.70, 0.36, 0.18, 1.0), Color(0.96, 0.92, 0.82, 1.0), "KATSINA SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.32, 1.0), Color(0.94, 0.90, 0.80, 1.0), "NORTHERN COTTON EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.84, 0.58, 0.18, 1.0), Color(0.94, 0.90, 0.82, 1.0), "GOBARAU HERITAGE HALL")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.22, 0.44, 0.64, 1.0), Color(0.94, 0.90, 0.82, 1.0), "DAURA-KATSINA TRADE HUB")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.90, 0.82, 0.68, 1.0), "IBB WAY PLAZA ARCADE", Color(0.70, 0.34, 0.16, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.74, 0.36, 0.16, 1.0), "TUWON MASARA & TAUSHE"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.90, 0.72, 0.24, 1.0), "KATSINA FURA DA NONO"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.16, 0.48, 0.36, 1.0), "EMBROIDERED BABBAN RIGA"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.62, 0.28, 0.16, 1.0), "KATSINA LEATHERWORK"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "CHAKE PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.84, 0.50, 0.16, 1.0), "SPICED KILISHI & SUYA"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.24, 0.54, 0.30, 1.0), "KATSINA COTTON & MILLET"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.56, 0.30, 0.20, 1.0), "DAURA DATES & HONEY"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.18, 0.42, 0.58, 1.0), "ZANNA CAPS & TURBANS"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.78, 0.42, 0.18, 1.0), "KOFAR KAURA SNACKS"],
	], "KATSINA CENTRAL & CHAKE MARKET", Color(0.70, 0.34, 0.16, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.90, 0.82, 0.68, 1.0), "KOFAR KAURA KTSTA PARK", Color(0.70, 0.34, 0.16, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.70, 0.34, 0.16, 1.0), "KATSINA STATE (28 / 37)\nGOBARAU HERITAGE • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "KATSINA GRA HALL", &"katsina_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.92, 0.86, 0.74, 1.0), "KATSINA GRA CIVIC HALL", Color(0.14, 0.48, 0.32, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "KOFAR MARUSA SQ", &"katsina_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.90, 0.82, 0.68, 1.0), "KOFAR MARUSA ANNEX", Color(0.70, 0.34, 0.16, 1.0))
	_spawn_boulevard_trees(false, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.70, 0.34, 0.16, 1.0), Color(0.98, 0.90, 0.62, 1.0), "KTSTA KATSINA - KANO")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.14, 0.48, 0.32, 1.0), Color(0.96, 0.96, 0.94, 1.0), "KATSINA - KADUNA BUS")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"katsina_dispatcher"; d.display_name = "Sani (Kofar Kaura)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"katsina_kaura_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.70, 0.34, 0.16, 1.0); d.headwear = &"fila"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"katsina_hadiza"; t.display_name = "Hajiya Hadiza (Market)"; t.role_subtitle = "Tuwo & Fura da Nono"
	t.default_conversation_id = &"katsina_central_market"; t.shirt_color = Color(0.70, 0.34, 0.16, 1.0); t.accent_color = Color(0.98, 0.86, 0.42, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("katsina", "Katsina Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.70, 0.34, 0.16, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.14, 0.48, 0.32, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.84, 0.58, 0.18, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.22, 0.44, 0.64, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.62, 0.28, 0.16, 1.0), &"fila"],
	])
