extends "res://scripts/states/state_playground_base.gd"
## State #22: EBONYI STATE ("Salt of the Nation" — Abakaliki) — Completes South-East 5 / 5!


func _get_state_config() -> Dictionary:
	return {
		"id": "ebonyi", "name": "Ebonyi", "world_node": "EbonyiCity", "npcs_node": "EbonyiCitizens",
		"has_waterfront": true,
		"header": "EBONYI STATE PLAYGROUND (22 / 37)  •  SOUTH-EAST 5 / 5 LIVE!",
		"objective": "Explore Ebonyi (Abakaliki): Salt City Flyover (N), Ochudo Civic Square (Center), International Market (SW), Abakaliki Park (E), & Polling Units. Press M for Map.",
		"toast": "Nnọọ! Ebonyi — Salt of the Nation (22 / 37 Live — South-East 5/5 COMPLETE!)",
		"soil_color": Color(0.62, 0.46, 0.36, 1.0),
		"median_color": Color(0.14, 0.48, 0.36, 1.0),
		"dash_color": Color(0.98, 0.98, 0.94, 1.0),
		"venues": [
			{"id": "centenary_cbd", "name": "Centenary City Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.92, 0.94, 0.96, 1.0)},
			{"id": "intl_market", "name": "Abakaliki Int'l Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
			{"id": "ochudo_square", "name": "Ochudo Civic Square", "short_label": "SLT", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
			{"id": "abakaliki_park", "name": "Abakaliki Express Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.16, 0.68, 0.46, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Centenary)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Int'l Mkt)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"ebonyi_intl_market", "park_conv": &"ebonyi_abakaliki_park", "polling_conv": &"ebonyi_polling_venue_info",
		"market_items": {
			"buy_abakaliki_rice": {"tx_id": "ebonyi_rice", "cost": 500, "ok_msg": "Bought stone-free Abakaliki Local Rice Bag (₦500).", "repeat_msg": "Nneka smiled — Salt of the Nation!"},
			"buy_ebonyi_ofe_oha": {"tx_id": "ebonyi_ofe_oha", "cost": 450, "ok_msg": "Enjoyed Abakaliki Yam & Ofe Oha Special (₦450).", "repeat_msg": "Nnọọ na Abakaliki!"},
		},
		"park_routes": {
			"travel_to_enugu": "res://scenes/states/enugu_playground.tscn",
			"travel_to_cross_river": "res://scenes/states/cross_river_playground.tscn",
			"travel_to_abia": "res://scenes/states/abia_playground.tscn",
			"travel_to_anambra": "res://scenes/states/anambra_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var wf := CityKit.spawn_waterfront_promenade(_world_root, Vector3(0.0, 0.0, -70.0), 156.0, 42.0, Color(0.12, 0.42, 0.54, 1.0), "")
	wf.name = "EbonyiRiverWaterfront"
	var flyover := CityKit.spawn_bridge_span(_world_root, Vector3(0.0, 0.0, -88.0), 0.0, 136.0, 6.8, Color(0.96, 0.96, 0.94, 1.0), Color(0.74, 0.16, 0.24, 1.0), "SALT CITY FLYOVER  •  ABAKALIKI")
	flyover.name = "SaltCityFlyover"

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.96, 0.94, 1.0), Color(0.14, 0.48, 0.36, 1.0), "WELCOME TO EBONYI STATE  •  SALT OF THE NATION")
	gate.name = "EbonyiSaltGate"
	var sq := CityKit.spawn_civic_pavilion(_world_root, Vector3.ZERO, 12.2, "OCHUDO CIVIC SQUARE\nABAKALIKI • SALT CITY", Color(0.74, 0.16, 0.24, 1.0))
	sq.name = "OchudoCivicSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.74, 0.18, 0.26, 1.0), Color(0.96, 0.96, 0.94, 1.0), "CENTENARY CITY TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.36, 1.0), Color(0.94, 0.94, 0.92, 1.0), "SALT OF THE NATION PLAZA")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.86, 0.60, 0.16, 1.0), Color(0.94, 0.92, 0.88, 1.0), "ABAKALIKI RICE EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.20, 0.40, 0.62, 1.0), Color(0.96, 0.96, 0.94, 1.0), "OCHUDO SECRETARIAT")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.94, 0.92, 0.88, 1.0), "ABAKALIKI MALL ARCADE", Color(0.74, 0.16, 0.24, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.92, 0.86, 0.66, 1.0), "ABAKALIKI LOCAL RICE"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.36, 1.0), "EBONYI YAM & OFE OHA"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.74, 0.18, 0.26, 1.0), "OKPOSI SALT & SPICES"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.18, 0.42, 0.68, 1.0), "SALT CITY PHONES"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.88, 0.62, 0.16, 1.0), "ISIAGU & GEORGE"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.20, 0.54, 0.32, 1.0), "FRESH PALM OIL BAR"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.82, 0.46, 0.16, 1.0), "AFIKPO POTTERY"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.56, 0.28, 0.18, 1.0), "ABACHA & PALM WINE"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.16, 0.48, 0.54, 1.0), "SOLAR & AGRI TOOLS"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.68, 0.22, 0.40, 1.0), "INT'L MARKET SHOES"],
	], "ABAKALIKI INT'L MARKET", Color(0.14, 0.48, 0.36, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.94, 0.92, 0.88, 1.0), "ABAKALIKI EXPRESS PARK", Color(0.14, 0.48, 0.36, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.74, 0.16, 0.24, 1.0), "EBONYI STATE (22 / 37)\nSOUTH-EAST 5/5 LIVE!")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "CENTENARY CITY", &"ebonyi_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.94, 0.90, 1.0), "CENTENARY CIVIC HALL", Color(0.14, 0.48, 0.36, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "INT'L MARKET SQ", &"ebonyi_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.90, 0.86, 1.0), "SALT CITY CIVIC ANNEX", Color(0.74, 0.16, 0.24, 1.0))
	_spawn_boulevard_trees(true, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.14, 0.48, 0.36, 1.0), Color(0.98, 0.98, 0.96, 1.0), "ABAKALIKI - ENUGU")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.74, 0.16, 0.24, 1.0), Color(0.98, 0.98, 0.96, 1.0), "ABAKALIKI - CALABAR")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"ebonyi_dispatcher"; d.display_name = "Obinna (Abakaliki Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"ebonyi_abakaliki_park"; d.shirt_color = Color(0.98, 0.98, 0.96, 1.0); d.accent_color = Color(0.14, 0.48, 0.36, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"ebonyi_nneka"; t.display_name = "Nneka (Int'l Market)"; t.role_subtitle = "Abakaliki Rice & Ofe Oha"
	t.default_conversation_id = &"ebonyi_intl_market"; t.shirt_color = Color(0.74, 0.16, 0.24, 1.0); t.accent_color = Color(0.98, 0.84, 0.28, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("ebonyi", "Abakaliki Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.74, 0.16, 0.24, 1.0), &"cap"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.14, 0.48, 0.36, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.96, 0.96, 0.94, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.88, 0.62, 0.16, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.20, 0.42, 0.68, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.56, 0.28, 0.18, 1.0), &"fila"],
	])
