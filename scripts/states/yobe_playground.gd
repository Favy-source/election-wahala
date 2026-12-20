extends "res://scripts/states/state_playground_base.gd"
## State #37: YOBE STATE ("Pride of the Sahel" — Damaturu) — GRAND FINALE: ALL 36 STATES + FCT ABUJA (37 / 37) 100% LIVE!


func _get_state_config() -> Dictionary:
	return {
		"id": "yobe", "name": "Yobe", "world_node": "YobeCity", "npcs_node": "YobeCitizens",
		"header": "YOBE STATE PLAYGROUND (37 / 37)  •  ALL 36 STATES + FCT LIVE!",
		"objective": "Explore Yobe (Damaturu): Sahel Golden Dunes (N), Damaturu Sahel Square (Center), Potiskum Market (SW), Damaturu Park (E), & Polling Units. Press M for Complete 37/37 Map!",
		"toast": "Wushe wushe! Yobe — Pride of the Sahel (37 / 37 COMPLETE! ALL 36 STATES + FCT ABUJA ARE NOW LIVE!)",
		"soil_color": Color(0.78, 0.62, 0.40, 1.0),
		"median_color": Color(0.86, 0.62, 0.16, 1.0),
		"dash_color": Color(0.98, 0.96, 0.88, 1.0),
		"venues": [
			{"id": "sahel_cbd", "name": "Sahel Agro-Livestock Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.96, 0.74, 0.24, 1.0)},
			{"id": "potiskum_market", "name": "Damaturu & Potiskum Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.20, 1.0)},
			{"id": "damaturu_square", "name": "Damaturu Sahel Square", "short_label": "YBE", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.88, 0.34, 1.0)},
			{"id": "damaturu_park", "name": "Damaturu Yobe Line Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.10, 0.48, 0.50, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Damaturu GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Potiskum Rd)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"yobe_potiskum_market", "park_conv": &"yobe_damaturu_park", "polling_conv": &"yobe_polling_venue_info",
		"market_items": {
			"buy_yobe_dates": {"tx_id": "yobe_dates", "cost": 400, "ok_msg": "Bought Yobe Sweet Sahel Dates & Gum Arabic Pack (₦400).", "repeat_msg": "Ya Kaltum smiled — Pride of the Sahel!"},
			"buy_potiskum_suya": {"tx_id": "yobe_suya", "cost": 450, "ok_msg": "Enjoyed Potiskum Spiced Suya & Chilled Fura (₦450).", "repeat_msg": "Wushe wushe! All 37 States Live!"},
		},
		"park_routes": {
			"travel_to_borno": "res://scenes/states/borno_playground.tscn",
			"travel_to_gombe": "res://scenes/states/gombe_playground.tscn",
			"travel_to_bauchi": "res://scenes/states/bauchi_playground.tscn",
			"travel_to_jigawa": "res://scenes/states/jigawa_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	# Sweeping Sahel Golden Dunes horizon framing Damaturu!
	var dunes := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -118.0), 124.0, 46.0, 44.0, Color(0.84, 0.66, 0.36, 1.0), "SAHEL GOLDEN DUNES  •  YOBE 37 / 37")
	dunes.name = "SahelGoldenDunesHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-76.0, 0.0, -116.0), 74.0, 34.0, 34.0, Color(0.80, 0.62, 0.34, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(78.0, 0.0, -116.0), 76.0, 36.0, 34.0, Color(0.82, 0.64, 0.36, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.8, Color(0.92, 0.80, 0.56, 1.0), Color(0.10, 0.48, 0.50, 1.0), "PRIDE OF THE SAHEL  •  ALL 37 / 37 NIGERIA LIVE!")
	gate.name = "YobeSahelGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.6, "DAMATURU SAHEL SQUARE\nYOBE • 37 / 37 NIGERIA COMPLETE!", Color(0.10, 0.48, 0.50, 1.0))
	sq.name = "DamaturuSahelSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.86, 0.62, 0.16, 1.0), Color(0.96, 0.94, 0.86, 1.0), "SAHEL AGRO-LIVESTOCK HQ")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.10, 0.48, 0.50, 1.0), Color(0.96, 0.94, 0.86, 1.0), "YOBE STATE SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.68, 0.36, 0.18, 1.0), Color(0.94, 0.92, 0.84, 1.0), "GUM ARABIC & SESAME HUB")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.14, 0.50, 0.34, 1.0), Color(0.94, 0.92, 0.84, 1.0), "YOBE SOLAR OASIS TOWER")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.86, 0.72, 1.0), "DAMATURU CENTRAL ARCADE", Color(0.86, 0.62, 0.16, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.86, 0.62, 0.16, 1.0), "YOBE SAHEL DATES & GUM"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.76, 0.28, 0.16, 1.0), "POTISKUM SPICED SUYA"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.10, 0.48, 0.50, 1.0), "CHILLED FURA DA NONO"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.60, 0.34, 0.18, 1.0), "POTISKUM LEATHERWORK"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "DAMATURU PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.34, 1.0), "NGURU SESAME & MILLET"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.84, 0.52, 0.16, 1.0), "GASHUA DRIED FISH"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.68, 0.24, 0.34, 1.0), "KANURI INCENSE & CAPS"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.16, 0.46, 0.56, 1.0), "DUFUNA CANOE HERITAGE"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.76, 0.44, 0.18, 1.0), "SAHEL TRAVEL SNACKS"],
	], "DAMATURU & POTISKUM MARKET", Color(0.86, 0.62, 0.16, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.86, 0.72, 1.0), "DAMATURU YOBE LINE PARK", Color(0.10, 0.48, 0.50, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.10, 0.48, 0.50, 1.0), "37 / 37 ALL OF NIGERIA\n100% COMPLETE! • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "DAMATURU GRA", &"yobe_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.90, 0.80, 1.0), "DAMATURU GRA CIVIC HALL", Color(0.10, 0.48, 0.50, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "POTISKUM ROAD", &"yobe_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.86, 0.72, 1.0), "POTISKUM ROAD ANNEX", Color(0.86, 0.62, 0.16, 1.0))
	_spawn_boulevard_trees(false, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.86, 0.62, 0.16, 1.0), Color(0.10, 0.48, 0.50, 1.0), "YOBE LINE MAIDUGURI")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.10, 0.48, 0.50, 1.0), Color(0.98, 0.94, 0.84, 1.0), "DAMATURU - GOMBE BUS")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"yobe_dispatcher"; d.display_name = "Bukar (Damaturu Park)"; d.role_subtitle = "All 37 States Travel!"
	d.default_conversation_id = &"yobe_damaturu_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.10, 0.48, 0.50, 1.0); d.headwear = &"fila"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"yobe_kaltum"; t.display_name = "Ya Kaltum (Potiskum Mkt)"; t.role_subtitle = "Sahel Dates & Suya"
	t.default_conversation_id = &"yobe_potiskum_market"; t.shirt_color = Color(0.86, 0.62, 0.16, 1.0); t.accent_color = Color(0.10, 0.48, 0.50, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("yobe", "Damaturu Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.10, 0.48, 0.50, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.86, 0.62, 0.16, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.76, 0.28, 0.16, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.68, 0.24, 0.34, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.14, 0.50, 0.34, 1.0), &"fila"],
	])
