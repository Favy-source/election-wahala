extends "res://scripts/states/state_playground_base.gd"
## State #31: SOKOTO STATE ("Seat of the Caliphate" — Sokoto).


func _get_state_config() -> Dictionary:
	return {
		"id": "sokoto", "name": "Sokoto", "world_node": "SokotoCity", "npcs_node": "SokotoCitizens",
		"header": "SOKOTO STATE PLAYGROUND (31 / 37)  •  SEAT OF THE CALIPHATE",
		"objective": "Explore Sokoto: Caliphate Terracotta Arches (S), Sultan Abubakar Square (Center), Old Leather Market (SW), Sokoto Park (E), & Polling Units. Press M for Map.",
		"toast": "Barka da zuwa Sokoto — Seat of the Caliphate (31 / 37 Live!) Explore Caliphate Arches & Sokoto Old Market!",
		"soil_color": Color(0.76, 0.58, 0.38, 1.0),
		"median_color": Color(0.12, 0.40, 0.36, 1.0),
		"dash_color": Color(0.98, 0.86, 0.40, 1.0),
		"venues": [
			{"id": "caliphate_cbd", "name": "Caliphate Secretariat CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.72, 0.60, 1.0)},
			{"id": "old_market", "name": "Sokoto Old & Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
			{"id": "caliphate_sq", "name": "Sultan Abubakar Square", "short_label": "SKT", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.30, 1.0)},
			{"id": "sokoto_park", "name": "Sokoto Central Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.12, 0.42, 0.38, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Sokoto GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Sultan Way)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"sokoto_old_market", "park_conv": &"sokoto_central_park", "polling_conv": &"sokoto_polling_venue_info",
		"market_items": {
			"buy_sokoto_leather": {"tx_id": "sokoto_leather", "cost": 550, "ok_msg": "Bought Handcrafted Sokoto Red Goat Leather Satchel (₦550).", "repeat_msg": "Hajiya Halima smiled — Seat of the Caliphate!"},
			"buy_sokoto_masa": {"tx_id": "sokoto_masa", "cost": 400, "ok_msg": "Enjoyed Warm Sokoto Masa & Spiced Kilishi (₦400).", "repeat_msg": "Barka da zuwa Sokoto!"},
		},
		"park_routes": {
			"travel_to_kebbi": "res://scenes/states/kebbi_playground.tscn",
			"travel_to_zamfara": "res://scenes/states/zamfara_playground.tscn",
			"travel_to_katsina": "res://scenes/states/katsina_playground.tscn",
			"travel_to_kano": "res://scenes/states/kano_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -122.0), 114.0, 40.0, 40.0, Color(0.72, 0.54, 0.34, 1.0), "RIMA VALLEY HORIZON  •  SOKOTO")
	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.8, Color(0.92, 0.82, 0.64, 1.0), Color(0.12, 0.40, 0.36, 1.0), "SOKOTO CALIPHATE ARCH  •  SEAT OF THE CALIPHATE")
	gate.name = "SokotoCaliphateGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.6, "SULTAN ABUBAKAR SQUARE\nSOKOTO • SEAT OF THE CALIPHATE", Color(0.12, 0.40, 0.36, 1.0))
	sq.name = "SokotoCaliphateSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.12, 0.40, 0.36, 1.0), Color(0.96, 0.92, 0.84, 1.0), "CALIPHATE SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.72, 0.24, 0.18, 1.0), Color(0.96, 0.92, 0.84, 1.0), "SOKOTO RED LEATHER EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.86, 0.64, 0.18, 1.0), Color(0.96, 0.92, 0.84, 1.0), "USMANU DANFODIYO CENTRE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.56, 0.36, 0.20, 1.0), Color(0.94, 0.90, 0.82, 1.0), "CALIPHATE CEMENT & TRADE")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.86, 0.74, 1.0), "SULTAN ABUBAKAR ARCADE", Color(0.12, 0.40, 0.36, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.72, 0.22, 0.18, 1.0), "SOKOTO RED LEATHER"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.90, 0.66, 0.18, 1.0), "WARM MASA & KILISHI"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.12, 0.44, 0.38, 1.0), "CALIPHATE BABBAN RIGA"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.82, 0.50, 0.16, 1.0), "TSIRE & SPICED SUYA"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "SOKOTO PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.60, 0.32, 0.18, 1.0), "SAHEL DATES & SPICES"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.16, 0.48, 0.56, 1.0), "CHILLED KUNU & FURA"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.84, 0.62, 0.20, 1.0), "ZANNA CAPS & PERFUMES"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.24, 0.52, 0.32, 1.0), "RIMA GARLIC & ONIONS"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.68, 0.34, 0.20, 1.0), "CALIPHATE SANDALS"],
	], "SOKOTO OLD & CENTRAL MARKET", Color(0.12, 0.40, 0.36, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.86, 0.74, 1.0), "SOKOTO CENTRAL PARK", Color(0.12, 0.40, 0.36, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.12, 0.40, 0.36, 1.0), "SOKOTO STATE (31 / 37)\nCALIPHATE CITY • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "SOKOTO GRA HALL", &"sokoto_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.88, 0.78, 1.0), "SOKOTO GRA CIVIC HALL", Color(0.12, 0.40, 0.36, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "SULTAN ABUBAKAR", &"sokoto_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.86, 0.74, 1.0), "SULTAN WAY ANNEX", Color(0.72, 0.24, 0.18, 1.0))
	_spawn_boulevard_trees(false, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.12, 0.40, 0.36, 1.0), Color(0.98, 0.86, 0.40, 1.0), "SOKOTO - KANO EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.72, 0.24, 0.18, 1.0), Color(0.96, 0.96, 0.94, 1.0), "SOKOTO - KEBBI COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"sokoto_dispatcher"; d.display_name = "Shehu (Sokoto Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"sokoto_central_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.12, 0.40, 0.36, 1.0); d.headwear = &"fila"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"sokoto_halima"; t.display_name = "Hajiya Halima (Old Mkt)"; t.role_subtitle = "Red Leather & Masa"
	t.default_conversation_id = &"sokoto_old_market"; t.shirt_color = Color(0.12, 0.40, 0.36, 1.0); t.accent_color = Color(0.98, 0.86, 0.40, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("sokoto", "Sokoto Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.12, 0.40, 0.36, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.72, 0.24, 0.18, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.86, 0.64, 0.18, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.56, 0.36, 0.20, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.20, 0.44, 0.68, 1.0), &"cap"],
	])
