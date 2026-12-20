extends "res://scripts/states/state_playground_base.gd"
## State #33: ADAMAWA STATE ("Land of Beauty" — Yola).


func _get_state_config() -> Dictionary:
	return {
		"id": "adamawa", "name": "Adamawa", "world_node": "AdamawaCity", "npcs_node": "AdamawaCitizens",
		"has_waterfront": true,
		"header": "ADAMAWA STATE PLAYGROUND (33 / 37)  •  YOLA LAND OF BEAUTY",
		"objective": "Explore Adamawa (Yola): River Benue Yola Bridge & Mandara Hills (N), Beauty Square (Center), Jimeta Market (SW), Jimeta Park (E), & Polling Units. Press M for Map.",
		"toast": "Jabbama! Welcome to Adamawa — Land of Beauty (33 / 37 Live!) Explore River Benue Bridge, Mandara Hills & Jimeta!",
		"soil_color": Color(0.62, 0.48, 0.34, 1.0),
		"median_color": Color(0.10, 0.46, 0.56, 1.0),
		"dash_color": Color(0.98, 0.88, 0.44, 1.0),
		"venues": [
			{"id": "yola_cbd", "name": "Yola Secretariat & AUN CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.22, 0.72, 0.86, 1.0)},
			{"id": "jimeta_market", "name": "Jimeta Ultra-Modern Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
			{"id": "yola_square", "name": "Yola Land of Beauty Square", "short_label": "ADM", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.30, 1.0)},
			{"id": "jimeta_park", "name": "Jimeta Express Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.10, 0.48, 0.58, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Yola GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Jimeta Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"adamawa_jimeta_market", "park_conv": &"adamawa_jimeta_park", "polling_conv": &"adamawa_polling_venue_info",
		"market_items": {
			"buy_yola_masa": {"tx_id": "adamawa_masa", "cost": 450, "ok_msg": "Enjoyed Warm Yola Masa & Miyan Taushe at Jimeta Market (₦450).", "repeat_msg": "Aishatu smiled — Land of Beauty hospitality!"},
			"buy_mandara_honey": {"tx_id": "adamawa_honey", "cost": 400, "ok_msg": "Bought Creamy Fulani Fura da Nono & Mandara Wild Honey (₦400).", "repeat_msg": "Jabbama! Welcome to Yola!"},
		},
		"park_routes": {
			"travel_to_gombe": "res://scenes/states/gombe_playground.tscn",
			"travel_to_taraba": "res://scenes/states/taraba_playground.tscn",
			"travel_to_borno": "res://scenes/states/borno_playground.tscn",
			"travel_to_bauchi": "res://scenes/states/bauchi_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var river := CityKit.spawn_waterfront_promenade(_world_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.10, 0.44, 0.56, 1.0), "RIVER BENUE YOLA APPROACH  •  ADAMAWA")
	river.name = "YolaBenueWaterfront"
	var bridge := CityKit.spawn_bridge_span(_world_root, Vector3(0.0, 0.0, -88.0), 0.0, 134.0, 6.8, Color(0.10, 0.46, 0.56, 1.0), Color(0.98, 0.86, 0.36, 1.0), "JIMETA-YOLA BRIDGE  •  LAND OF BEAUTY")
	bridge.name = "YolaBenueBridge"
	var mandara := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -150.0), 116.0, 62.0, 42.0, Color(0.46, 0.42, 0.36, 1.0), "MANDARA HILLS  •  ADAMAWA")
	mandara.name = "MandaraHillsHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-76.0, 0.0, -148.0), 72.0, 46.0, 32.0, Color(0.42, 0.42, 0.36, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(78.0, 0.0, -148.0), 74.0, 48.0, 34.0, Color(0.48, 0.44, 0.36, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.96, 0.94, 0.86, 1.0), Color(0.10, 0.46, 0.56, 1.0), "WELCOME TO ADAMAWA  •  LAND OF BEAUTY")
	gate.name = "AdamawaBeautyGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.2, "YOLA LAND OF BEAUTY SQUARE\nADAMAWA • MANDARA HILLS", Color(0.10, 0.46, 0.56, 1.0))
	sq.name = "YolaBeautySquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.46, 0.56, 1.0), Color(0.96, 0.94, 0.88, 1.0), "ADAMAWA SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.88, 0.62, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "YOLA ACADEMIC & AUN HUB")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.16, 0.50, 0.36, 1.0), Color(0.94, 0.92, 0.86, 1.0), "UPPER BENUE AGRO TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.64, 0.34, 0.18, 1.0), Color(0.94, 0.92, 0.86, 1.0), "SUKUR HERITAGE CENTRE")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.88, 0.78, 1.0), "GALADIMA AMINU ARCADE", Color(0.10, 0.46, 0.56, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.88, 0.62, 0.18, 1.0), "YOLA MASA & TAUSHE"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.10, 0.48, 0.58, 1.0), "FULANI FURA DA NONO"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.76, 0.42, 0.16, 1.0), "MANDARA WILD HONEY"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.62, 0.28, 0.18, 1.0), "JIMETA LEATHER & SPICES"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "JIMETA PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.16, 0.52, 0.34, 1.0), "YOLA RIVER BENUE FISH"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.84, 0.50, 0.16, 1.0), "MUBI GROUNDNUTS & RICE"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.56, 0.26, 0.34, 1.0), "BACHAMA & FULANI WEAVE"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.74, 0.28, 0.18, 1.0), "SPICED BALANGU & SUYA"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.24, 0.50, 0.42, 1.0), "NUMAN SUGAR & SNACKS"],
	], "JIMETA ULTRA-MODERN MARKET", Color(0.10, 0.46, 0.56, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.88, 0.78, 1.0), "JIMETA EXPRESS PARK", Color(0.10, 0.46, 0.56, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.10, 0.46, 0.56, 1.0), "ADAMAWA (33 / 37)\nLAND OF BEAUTY • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "YOLA GRA HALL", &"adamawa_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.90, 0.82, 1.0), "YOLA GRA CIVIC HALL", Color(0.10, 0.46, 0.56, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "JIMETA SQUARE", &"adamawa_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.88, 0.78, 1.0), "JIMETA CIVIC ANNEX", Color(0.88, 0.62, 0.16, 1.0))
	_spawn_boulevard_trees(true, true)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.10, 0.46, 0.56, 1.0), Color(0.98, 0.88, 0.44, 1.0), "YOLA - GOMBE EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.88, 0.62, 0.16, 1.0), Color(0.96, 0.96, 0.94, 1.0), "YOLA - JALINGO COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"adamawa_dispatcher"; d.display_name = "Hamidu (Jimeta Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"adamawa_jimeta_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.10, 0.46, 0.56, 1.0); d.headwear = &"fila"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"adamawa_aishatu"; t.display_name = "Aishatu (Jimeta Market)"; t.role_subtitle = "Yola Masa & Honey"
	t.default_conversation_id = &"adamawa_jimeta_market"; t.shirt_color = Color(0.10, 0.46, 0.56, 1.0); t.accent_color = Color(0.98, 0.86, 0.36, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("adamawa", "Yola Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.10, 0.46, 0.56, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.88, 0.62, 0.16, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.16, 0.50, 0.36, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.74, 0.28, 0.18, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.64, 0.34, 0.18, 1.0), &"fila"],
	])
