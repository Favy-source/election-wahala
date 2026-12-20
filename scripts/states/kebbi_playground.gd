extends "res://scripts/states/state_playground_base.gd"
## State #30: KEBBI STATE ("Land of Equity" — Birnin Kebbi).


func _get_state_config() -> Dictionary:
	return {
		"id": "kebbi", "name": "Kebbi", "world_node": "KebbiCity", "npcs_node": "KebbiCitizens",
		"has_waterfront": true,
		"header": "KEBBI STATE PLAYGROUND (30 / 37)  •  BIRNIN KEBBI & ARGUNGU",
		"objective": "Explore Kebbi (Birnin Kebbi): Argungu River Waterfront (N), Equity Square (Center), Central Market (SW), Birnin Kebbi Park (E), & Polling Units. Press M for Map.",
		"toast": "Barka da zuwa Birnin Kebbi! Welcome to Kebbi — Land of Equity & Argungu Fishing Festival (30 / 37 Live!)",
		"soil_color": Color(0.70, 0.54, 0.36, 1.0),
		"median_color": Color(0.10, 0.50, 0.46, 1.0),
		"dash_color": Color(0.98, 0.88, 0.44, 1.0),
		"venues": [
			{"id": "kebbi_cbd", "name": "Kebbi Agro-Equity Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.22, 0.74, 0.68, 1.0)},
			{"id": "birnin_market", "name": "Birnin Kebbi Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
			{"id": "equity_square", "name": "Birnin Kebbi Equity Square", "short_label": "KBI", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.30, 1.0)},
			{"id": "birnin_park", "name": "Birnin Kebbi Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.10, 0.52, 0.48, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Kebbi GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (AB Way Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"kebbi_central_market", "park_conv": &"kebbi_birnin_park", "polling_conv": &"kebbi_polling_venue_info",
		"market_items": {
			"buy_argungu_fish": {"tx_id": "kebbi_fish", "cost": 500, "ok_msg": "Enjoyed Grilled Argungu Festival River Fish (₦500).", "repeat_msg": "Fatima smiled — Land of Equity hospitality!"},
			"buy_kebbi_rice": {"tx_id": "kebbi_rice", "cost": 400, "ok_msg": "Bought Kebbi Lake Rice & Zuru Spice Pack (₦400).", "repeat_msg": "Barka da zuwa Birnin Kebbi!"},
		},
		"park_routes": {
			"travel_to_sokoto": "res://scenes/states/sokoto_playground.tscn",
			"travel_to_zamfara": "res://scenes/states/zamfara_playground.tscn",
			"travel_to_niger": "res://scenes/states/niger_playground.tscn",
			"travel_to_kwara": "res://scenes/states/kwara_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var river := CityKit.spawn_waterfront_promenade(_world_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.10, 0.48, 0.54, 1.0), "ARGUNGU FISHING RIVER  •  KEBBI")
	river.name = "ArgunguRiverWaterfront"
	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.94, 0.88, 0.74, 1.0), Color(0.10, 0.50, 0.46, 1.0), "ARGUNGU HERITAGE ARCH  •  LAND OF EQUITY")
	gate.name = "ArgunguHeritageGate"
	var sq := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 12.2, "BIRNIN KEBBI EQUITY SQUARE\nKEBBI • ARGUNGU HERITAGE", Color(0.10, 0.50, 0.46, 1.0), Color(0.98, 0.84, 0.30, 1.0))
	sq.name = "KebbiEquitySquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.50, 0.46, 1.0), Color(0.96, 0.94, 0.88, 1.0), "KEBBI LAKE RICE MILL HQ")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.86, 0.60, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "LAND OF EQUITY SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.68, 0.36, 0.18, 1.0), Color(0.94, 0.92, 0.86, 1.0), "ARGUNGU FESTIVAL PAVILION")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.18, 0.44, 0.64, 1.0), Color(0.94, 0.92, 0.86, 1.0), "RIMA VALLEY AGRO HUB")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.88, 0.78, 1.0), "AHMADU BELLO ARCADE", Color(0.10, 0.50, 0.46, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.10, 0.50, 0.52, 1.0), "ARGUNGU FESTIVAL FISH"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.18, 1.0), "KEBBI LAKE RICE"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.74, 0.30, 0.18, 1.0), "ZURU ONIONS & SPICES"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.58, 0.34, 0.18, 1.0), "ARGUNGU CALABASH CRAFTS"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "KEBBI PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.32, 1.0), "YAURI MILLET & GRAINS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.84, 0.52, 0.16, 1.0), "ROASTED SUYA & KILISHI"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.14, 0.46, 0.56, 1.0), "CHILLED FURA DA NONO"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.68, 0.24, 0.34, 1.0), "KEBBI WOVEN TEXTILES"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.78, 0.48, 0.18, 1.0), "GWANDU HONEY & DATES"],
	], "BIRNIN KEBBI CENTRAL MARKET", Color(0.10, 0.50, 0.46, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.88, 0.78, 1.0), "BIRNIN KEBBI MOTOR PARK", Color(0.10, 0.50, 0.46, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.10, 0.50, 0.46, 1.0), "KEBBI STATE (30 / 37)\nARGUNGU HERITAGE • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "KEBBI GRA HALL", &"kebbi_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.90, 0.82, 1.0), "KEBBI GRA CIVIC HALL", Color(0.10, 0.50, 0.46, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "AHMADU BELLO SQ", &"kebbi_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.88, 0.78, 1.0), "AHMADU BELLO ANNEX", Color(0.86, 0.60, 0.16, 1.0))
	_spawn_boulevard_trees(false, true)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.10, 0.50, 0.46, 1.0), Color(0.98, 0.88, 0.44, 1.0), "KEBBI - SOKOTO EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.86, 0.60, 0.16, 1.0), Color(0.96, 0.96, 0.94, 1.0), "KEBBI - MINNA COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"kebbi_dispatcher"; d.display_name = "Bello (Birnin Kebbi Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"kebbi_birnin_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.10, 0.50, 0.46, 1.0); d.headwear = &"fila"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"kebbi_fatima"; t.display_name = "Fatima (Kebbi Market)"; t.role_subtitle = "Argungu Fish & Rice"
	t.default_conversation_id = &"kebbi_central_market"; t.shirt_color = Color(0.10, 0.50, 0.46, 1.0); t.accent_color = Color(0.98, 0.86, 0.40, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("kebbi", "Birnin Kebbi Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.10, 0.50, 0.46, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.86, 0.60, 0.16, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.68, 0.36, 0.18, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.18, 0.44, 0.64, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.74, 0.30, 0.18, 1.0), &"fila"],
	])
