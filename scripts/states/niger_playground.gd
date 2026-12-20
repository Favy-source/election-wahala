extends "res://scripts/states/state_playground_base.gd"
## State #27: NIGER STATE ("Power State" — Minna) — Completes North-Central 7/7 (4 of 6 Zones 100% Complete!).


func _get_state_config() -> Dictionary:
	return {
		"id": "niger", "name": "Niger", "world_node": "NigerCity", "npcs_node": "NigerCitizens",
		"header": "NIGER STATE PLAYGROUND (27 / 37)  •  NORTH-CENTRAL 7/7 COMPLETE!",
		"objective": "Explore Niger (Minna): Zuma Rock Gateway (N), Minna Power Square (Center), Kure Market (SW), Abdulsalami Park (E), & Polling Units. Press M for Map.",
		"toast": "Barka da zuwa Minna! Niger — The Power State (27 / 37 Live — North-Central 7/7 COMPLETE, 4 of 6 Zones Done!)",
		"soil_color": Color(0.64, 0.48, 0.34, 1.0),
		"median_color": Color(0.12, 0.34, 0.68, 1.0),
		"dash_color": Color(0.98, 0.86, 0.34, 1.0),
		"venues": [
			{"id": "bosso_cbd", "name": "Bosso Power Grid Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.28, 0.64, 0.98, 1.0)},
			{"id": "kure_market", "name": "Kure Ultra-Modern Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.20, 1.0)},
			{"id": "minna_square", "name": "Minna Power Civic Square", "short_label": "PWR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.28, 1.0)},
			{"id": "abdulsalami_park", "name": "Abdulsalami Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.12, 0.38, 0.72, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Minna GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Bosso Road)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"niger_kure_market", "park_conv": &"niger_abdulsalami_park", "polling_conv": &"niger_polling_venue_info",
		"market_items": {
			"buy_minna_kilishi": {"tx_id": "niger_kilishi", "cost": 450, "ok_msg": "Bought Spiced Minna Kilishi & Nupe Kulikuli at Kure Market (₦450).", "repeat_msg": "Zainab smiled — Power State hospitality!"},
			"buy_zuma_fura": {"tx_id": "niger_fura", "cost": 400, "ok_msg": "Enjoyed Chilled Fura da Nono & Minna Shea Butter (₦400).", "repeat_msg": "Barka da zuwa Minna!"},
		},
		"park_routes": {
			"travel_to_abuja": "res://scenes/states/fct_abuja_playground.tscn",
			"travel_to_kwara": "res://scenes/states/kwara_playground.tscn",
			"travel_to_kaduna": "res://scenes/states/kaduna_playground.tscn",
			"travel_to_kogi": "res://scenes/states/kogi_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	# Iconic towering Zuma Rock Monolith Gateway looming over the northern horizon!
	var zuma := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -118.0), 116.0, 74.0, 54.0, Color(0.32, 0.28, 0.26, 1.0), "ZUMA ROCK  •  NIGER POWER STATE")
	zuma.name = "ZumaRockHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-76.0, 0.0, -118.0), 56.0, 34.0, 30.0, Color(0.40, 0.34, 0.28, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(78.0, 0.0, -118.0), 58.0, 36.0, 32.0, Color(0.38, 0.34, 0.28, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.94, 0.88, 1.0), Color(0.12, 0.34, 0.68, 1.0), "WELCOME TO NIGER STATE  •  POWER STATE")
	gate.name = "NigerPowerGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.2, "MINNA POWER SQUARE\nNIGER • ZUMA ROCK GATEWAY", Color(0.12, 0.34, 0.68, 1.0))
	sq.name = "MinnaPowerSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.12, 0.34, 0.68, 1.0), Color(0.94, 0.94, 0.90, 1.0), "KAINJI & SHIRORO GRID HQ")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.88, 0.62, 0.14, 1.0), Color(0.94, 0.92, 0.86, 1.0), "MINNA POWER SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.14, 0.48, 0.36, 1.0), Color(0.94, 0.92, 0.86, 1.0), "FUT MINNA TECH TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.58, 0.30, 0.18, 1.0), Color(0.92, 0.90, 0.84, 1.0), "NUPE & GBAGYI HERITAGE")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.88, 0.78, 1.0), "BOSSO ROAD ARCADE", Color(0.12, 0.34, 0.68, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.76, 0.30, 0.16, 1.0), "MINNA KILISHI & SUYA"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.88, 0.66, 0.18, 1.0), "NUPE KULIKULI & HONEY"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.48, 0.56, 1.0), "CHILLED FURA DA NONO"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.86, 0.58, 0.14, 1.0), "BIDA BRASS & GLASS"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.16, 0.42, 0.72, 1.0), "BOSSO PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.32, 1.0), "MINNA SHEA BUTTER"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.58, 0.24, 0.36, 1.0), "GBAGYI POTTERY & WEAVE"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.12, 0.36, 0.68, 1.0), "SOLAR & POWER GEAR"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.62, 0.38, 0.18, 1.0), "KONTAGORA GRAINS"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.82, 0.48, 0.16, 1.0), "SULEJA TRAVEL SNACKS"],
	], "KURE ULTRA-MODERN MARKET", Color(0.12, 0.34, 0.68, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.88, 0.78, 1.0), "ABDULSALAMI MOTOR PARK", Color(0.12, 0.34, 0.68, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.12, 0.34, 0.68, 1.0), "NIGER STATE (27 / 37)\nNORTH-CENTRAL 7/7 LIVE!")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "MINNA GRA HALL", &"niger_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.92, 0.90, 0.84, 1.0), "MINNA GRA CIVIC HALL", Color(0.12, 0.34, 0.68, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "BOSSO ROAD SQ", &"niger_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.90, 0.88, 0.80, 1.0), "BOSSO CIVIC ANNEX", Color(0.88, 0.62, 0.14, 1.0))
	_spawn_boulevard_trees(true, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.12, 0.34, 0.68, 1.0), Color(0.98, 0.86, 0.34, 1.0), "MINNA - ABUJA EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.88, 0.62, 0.14, 1.0), Color(0.96, 0.96, 0.94, 1.0), "MINNA - KADUNA COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"niger_dispatcher"; d.display_name = "Ibrahim (Abdulsalami Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"niger_abdulsalami_park"; d.shirt_color = Color(0.96, 0.96, 0.94, 1.0); d.accent_color = Color(0.12, 0.34, 0.68, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"niger_zainab"; t.display_name = "Zainab (Kure Market)"; t.role_subtitle = "Kilishi & Fura da Nono"
	t.default_conversation_id = &"niger_kure_market"; t.shirt_color = Color(0.12, 0.34, 0.68, 1.0); t.accent_color = Color(0.98, 0.86, 0.34, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("niger", "Minna Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.12, 0.34, 0.68, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.88, 0.62, 0.14, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.94, 0.92, 0.88, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.14, 0.48, 0.36, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.76, 0.30, 0.16, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.58, 0.30, 0.18, 1.0), &"cap"],
	])
