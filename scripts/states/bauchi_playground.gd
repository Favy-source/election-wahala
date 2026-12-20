extends "res://scripts/states/state_playground_base.gd"
## State #34: BAUCHI STATE ("Pearl of Tourism" — Bauchi).


func _get_state_config() -> Dictionary:
	return {
		"id": "bauchi", "name": "Bauchi", "world_node": "BauchiCity", "npcs_node": "BauchiCitizens",
		"header": "BAUCHI STATE PLAYGROUND (34 / 37)  •  PEARL OF TOURISM",
		"objective": "Explore Bauchi: Yankari Savannah Horizon (N), ATB Civic Square (Center), Wunti Gate (S), Wunti Market (SW), Central Park (E), & Polling Units. Press M for Map.",
		"toast": "Barka da zuwa Bauchi — Pearl of Tourism (34 / 37 Live!) Explore Wunti Heritage Gate, ATB Square & Yankari Horizon!",
		"soil_color": Color(0.68, 0.52, 0.34, 1.0),
		"median_color": Color(0.74, 0.42, 0.16, 1.0),
		"dash_color": Color(0.98, 0.94, 0.84, 1.0),
		"venues": [
			{"id": "yankari_cbd", "name": "Yankari Tourism & ATBU CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.90, 0.60, 0.22, 1.0)},
			{"id": "wunti_market", "name": "Wunti & Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
			{"id": "atb_square", "name": "ATB Civic Square", "short_label": "BCH", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.34, 1.0)},
			{"id": "bauchi_park", "name": "Bauchi Central Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.74, 0.42, 0.16, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Bauchi GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Wunti Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"bauchi_wunti_market", "park_conv": &"bauchi_central_park", "polling_conv": &"bauchi_polling_venue_info",
		"market_items": {
			"buy_bauchi_balangu": {"tx_id": "bauchi_balangu", "cost": 450, "ok_msg": "Enjoyed Smoky Bauchi Balangu & Spiced Kilishi at Wunti Market (₦450).", "repeat_msg": "Hafsat smiled — Pearl of Tourism hospitality!"},
			"buy_yankari_honey": {"tx_id": "bauchi_honey", "cost": 400, "ok_msg": "Bought Pure Yankari Savannah Wild Honey & Dates (₦400).", "repeat_msg": "Barka da zuwa Bauchi!"},
		},
		"park_routes": {
			"travel_to_plateau": "res://scenes/states/plateau_playground.tscn",
			"travel_to_gombe": "res://scenes/states/gombe_playground.tscn",
			"travel_to_kano": "res://scenes/states/kano_playground.tscn",
			"travel_to_jigawa": "res://scenes/states/jigawa_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	var yankari := CityKit.spawn_rock_monolith(_world_root, Vector3(0.0, 0.0, -118.0), 108.0, 50.0, 42.0, Color(0.54, 0.44, 0.30, 1.0), "YANKARI SAVANNAH  •  PEARL OF TOURISM")
	yankari.name = "YankariSavannahHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(-70.0, 0.0, -114.0), 68.0, 38.0, 32.0, Color(0.50, 0.44, 0.30, 1.0), "")
	CityKit.spawn_rock_monolith(_world_root, Vector3(72.0, 0.0, -114.0), 70.0, 40.0, 34.0, Color(0.56, 0.46, 0.32, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.88, 0.68, 0.46, 1.0), Color(0.74, 0.42, 0.16, 1.0), "WUNTI HERITAGE GATE  •  PEARL OF TOURISM")
	gate.name = "WuntiHeritageGate"
	var sq := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 12.6, "ABUBAKAR TAFAWA BALEWA SQUARE\nBAUCHI • PEARL OF TOURISM", Color(0.74, 0.42, 0.16, 1.0), Color(0.98, 0.88, 0.44, 1.0))
	sq.name = "ATBCivicSquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.74, 0.42, 0.16, 1.0), Color(0.96, 0.94, 0.86, 1.0), "YANKARI TOURISM HQ")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.32, 1.0), Color(0.96, 0.94, 0.86, 1.0), "BAUCHI STATE SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.20, 0.44, 0.66, 1.0), Color(0.94, 0.92, 0.86, 1.0), "ATBU INNOVATION TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.86, 0.60, 0.18, 1.0), Color(0.94, 0.92, 0.86, 1.0), "WIKKI WARM SPRINGS PLAZA")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.92, 0.86, 0.74, 1.0), "WUNTI CENTRAL ARCADE", Color(0.74, 0.42, 0.16, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.76, 0.30, 0.16, 1.0), "BAUCHI BALANGU & SUYA"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.18, 1.0), "YANKARI WILD HONEY"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.34, 1.0), "TUWON SHINKAFA & KUKA"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.62, 0.34, 0.18, 1.0), "BAUCHI WOVEN MATS"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.20, 0.44, 0.68, 1.0), "WUNTI PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.84, 0.50, 0.16, 1.0), "AZARE DATES & GRAINS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.16, 0.48, 0.56, 1.0), "CHILLED FURA DA NONO"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.66, 0.24, 0.32, 1.0), "EMBROIDERED ROBES"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.32, 1.0), "NINGI SESAME & CORN"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.74, 0.42, 0.16, 1.0), "YANKARI SAFARI CRAFTS"],
	], "WUNTI & BAUCHI CENTRAL MARKET", Color(0.74, 0.42, 0.16, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.92, 0.86, 0.74, 1.0), "BAUCHI CENTRAL PARK", Color(0.74, 0.42, 0.16, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.74, 0.42, 0.16, 1.0), "BAUCHI STATE (34 / 37)\nPEARL OF TOURISM • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "BAUCHI GRA HALL", &"bauchi_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.94, 0.90, 0.80, 1.0), "BAUCHI GRA CIVIC HALL", Color(0.14, 0.48, 0.32, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "WUNTI SQUARE", &"bauchi_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.92, 0.86, 0.74, 1.0), "WUNTI CIVIC ANNEX", Color(0.74, 0.42, 0.16, 1.0))
	_spawn_boulevard_trees(false, false)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.74, 0.42, 0.16, 1.0), Color(0.98, 0.94, 0.84, 1.0), "BAUCHI - JOS EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.14, 0.48, 0.32, 1.0), Color(0.96, 0.96, 0.94, 1.0), "BAUCHI - GOMBE COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"bauchi_dispatcher"; d.display_name = "Yakubu (Bauchi Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"bauchi_central_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.74, 0.42, 0.16, 1.0); d.headwear = &"fila"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"bauchi_hafsat"; t.display_name = "Hafsat (Wunti Market)"; t.role_subtitle = "Balangu & Yankari Honey"
	t.default_conversation_id = &"bauchi_wunti_market"; t.shirt_color = Color(0.74, 0.42, 0.16, 1.0); t.accent_color = Color(0.98, 0.88, 0.44, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("bauchi", "Bauchi Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.96, 0.94, 0.88, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.74, 0.42, 0.16, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.14, 0.48, 0.32, 1.0), &"fila"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.86, 0.60, 0.18, 1.0), &"cap"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.20, 0.44, 0.66, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.62, 0.34, 0.18, 1.0), &"fila"],
	])
