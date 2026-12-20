extends "res://scripts/states/state_playground_base.gd"
## State #25: KOGI STATE ("Confluence State" — Lokoja).


func _get_state_config() -> Dictionary:
	return {
		"id": "kogi", "name": "Kogi", "world_node": "KogiCity", "npcs_node": "KogiCitizens",
		"has_waterfront": true,
		"header": "KOGI STATE PLAYGROUND (25 / 37)  •  LOKOJA CONFLUENCE",
		"objective": "Explore Kogi (Lokoja): Niger-Benue Confluence & Mount Patti (N), Unity Square (Center), Lokoja Market (SW), Felele Park (E), & Polling Units. Press M for Map.",
		"toast": "Welcome to Kogi — The Confluence State (25 / 37 Live!) Stand where River Niger meets River Benue beneath Mount Patti!",
		"soil_color": Color(0.58, 0.44, 0.30, 1.0),
		"median_color": Color(0.10, 0.44, 0.56, 1.0),
		"dash_color": Color(0.96, 0.84, 0.44, 1.0),
		"venues": [
			{"id": "confluence_cbd", "name": "Confluence Boulevard Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.20, 0.72, 0.88, 1.0)},
			{"id": "lokoja_market", "name": "Lokoja Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.64, 0.22, 1.0)},
			{"id": "confluence_sq", "name": "Confluence Unity Square", "short_label": "KGI", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.30, 1.0)},
			{"id": "felele_park", "name": "Felele Crossroads Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.14, 0.54, 0.66, 1.0)},
			{"id": "unit_001", "name": "Polling Unit 001 (Lokoja GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
			{"id": "unit_002", "name": "Polling Unit 002 (Ganaja Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		],
		"market_conv": &"kogi_lokoja_market", "park_conv": &"kogi_felele_park", "polling_conv": &"kogi_polling_venue_info",
		"market_items": {
			"buy_confluence_fish": {"tx_id": "kogi_fish", "cost": 500, "ok_msg": "Enjoyed Grilled Niger-Benue Confluence River Fish at Lokoja (₦500).", "repeat_msg": "Hajia Aisha smiled — Confluence hospitality!"},
			"buy_kogi_cashew": {"tx_id": "kogi_cashew", "cost": 400, "ok_msg": "Bought Roasted Kogi Cashews & Local Honey (₦400).", "repeat_msg": "Welcome to Lokoja Crossroads!"},
		},
		"park_routes": {
			"travel_to_abuja": "res://scenes/states/fct_abuja_playground.tscn",
			"travel_to_edo": "res://scenes/states/edo_playground.tscn",
			"travel_to_kwara": "res://scenes/states/kwara_playground.tscn",
			"travel_to_benue": "res://scenes/states/benue_playground.tscn",
		},
	}


func _build_state_landmarks() -> void:
	# Dramatic Niger-Benue Confluence Waterfront + Mount Patti flat-topped mesa silhouette!
	var water := CityKit.spawn_waterfront_promenade(_world_root, Vector3(0.0, 0.0, -70.0), 156.0, 46.0, Color(0.10, 0.44, 0.58, 1.0), "NIGER-BENUE CONFLUENCE  •  LOKOJA")
	water.name = "NigerBenueConfluence"
	# Second contrasting river water tone on east half to evoke Niger & Benue meeting!
	var benue_tone := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(76.0, 0.14, 44.0)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.16, 0.48, 0.44, 1.0)
	bmat.roughness = 0.2
	bm.material = bmat
	benue_tone.mesh = bm
	benue_tone.position = Vector3(38.0, -0.05, -92.0)
	_world_root.add_child(benue_tone)

	var bridge := CityKit.spawn_bridge_span(_world_root, Vector3(0.0, 0.0, -88.0), 0.0, 134.0, 6.8, Color(0.10, 0.44, 0.56, 1.0), Color(0.96, 0.82, 0.30, 1.0), "CONFLUENCE BRIDGE  •  LOKOJA")
	bridge.name = "ConfluenceBridge"
	var patti := CityKit.spawn_rock_monolith(_world_root, Vector3(-56.0, 0.0, -124.0), 108.0, 48.0, 44.0, Color(0.42, 0.40, 0.32, 1.0), "MOUNT PATTI  •  LOKOJA")
	patti.name = "MountPattiHorizon"
	CityKit.spawn_rock_monolith(_world_root, Vector3(68.0, 0.0, -126.0), 76.0, 36.0, 36.0, Color(0.38, 0.42, 0.34, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_world_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.94, 0.92, 0.86, 1.0), Color(0.10, 0.44, 0.56, 1.0), "WELCOME TO KOGI STATE  •  CONFLUENCE STATE")
	gate.name = "KogiConfluenceGate"
	var sq := CityKit.spawn_heritage_tower(_world_root, Vector3.ZERO, 12.0, "CONFLUENCE UNITY SQUARE\nLOKOJA • NIGER MEETS BENUE", Color(0.10, 0.44, 0.56, 1.0), Color(0.96, 0.80, 0.28, 1.0))
	sq.name = "ConfluenceUnitySquare"

	CityKit.spawn_skyscraper(_world_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.44, 0.56, 1.0), Color(0.94, 0.92, 0.86, 1.0), "CONFLUENCE SECRETARIAT")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.54, 0.36, 0.22, 1.0), Color(0.92, 0.90, 0.84, 1.0), "AJAOKUTA STEEL EXCHANGE")
	CityKit.spawn_skyscraper(_world_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.16, 0.50, 0.42, 1.0), Color(0.94, 0.92, 0.86, 1.0), "LOKOJA HERITAGE TOWER")
	CityKit.spawn_skyscraper(_world_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.84, 0.58, 0.16, 1.0), Color(0.92, 0.90, 0.84, 1.0), "MOUNT PATTI TELECOM HUB")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(-21.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.90, 0.86, 0.76, 1.0), "CONFLUENCE MALL ARCADE", Color(0.10, 0.44, 0.56, 1.0))

	_spawn_kiosk_quarter([
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.10, 0.46, 0.60, 1.0), "CONFLUENCE GRILLED FISH"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.84, 0.52, 0.16, 1.0), "ROASTED KOGI CASHEWS"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.66, 0.22, 0.28, 1.0), "EBIRA WOVEN CLOTH"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.16, 0.52, 0.34, 1.0), "IGALA YAM & HONEY"],
		[Vector3(-48.0, 0.0, 19.0), 0.0, Color(0.22, 0.42, 0.70, 1.0), "LOKOJA PHONES & POS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.86, 0.64, 0.18, 1.0), "OKUN COFFEE & COCOA"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.14, 0.50, 0.46, 1.0), "RIVERFRONT FRESH CATCH"],
		[Vector3(-34.0, 0.0, 32.0), PI, Color(0.56, 0.30, 0.18, 1.0), "PATTI LEATHER & CRAFTS"],
		[Vector3(-41.0, 0.0, 32.0), PI, Color(0.76, 0.34, 0.18, 1.0), "GANAJA TRAVEL SNACKS"],
		[Vector3(-48.0, 0.0, 32.0), PI, Color(0.24, 0.54, 0.32, 1.0), "FRESH PALM OIL & GARI"],
	], "LOKOJA CENTRAL MARKET", Color(0.10, 0.44, 0.56, 1.0))

	CityKit.spawn_commercial_plaza(_world_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 17.0, 8.0, 2, Color(0.90, 0.86, 0.76, 1.0), "FELELE CROSSROADS PARK", Color(0.10, 0.44, 0.56, 1.0))
	CityKit.spawn_billboard(_world_root, Vector3(15.0, 0.0, -15.0), -0.5, Color(0.10, 0.44, 0.56, 1.0), "KOGI STATE (25 / 37)\nCONFLUENCE CITY • M")
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "LOKOJA GRA HALL", &"kogi_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(36.0, 0.0, -52.0), 0.0, 18.0, 7.5, 2, Color(0.92, 0.90, 0.82, 1.0), "LOKOJA GRA CIVIC HALL", Color(0.10, 0.44, 0.56, 1.0))
	CityKit.spawn_polling_venue_canopy(_world_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "GANAJA SQUARE", &"kogi_polling_venue_info")
	CityKit.spawn_commercial_plaza(_world_root, Vector3(34.0, 0.0, 52.0), PI, 17.0, 7.5, 2, Color(0.90, 0.86, 0.76, 1.0), "GANAJA CONFLUENCE HALL", Color(0.54, 0.36, 0.22, 1.0))
	_spawn_boulevard_trees(true, true)


func _spawn_state_citizens_and_transit() -> void:
	CityKit.spawn_transit_bus(_world_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.10, 0.44, 0.56, 1.0), Color(0.96, 0.84, 0.44, 1.0), "LOKOJA - ABUJA EXPRESS")
	CityKit.spawn_transit_bus(_world_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.54, 0.36, 0.22, 1.0), Color(0.96, 0.96, 0.94, 1.0), "LOKOJA - BENIN COACH")
	var d := SliceNPCScene.instantiate() as SliceNPC
	d.npc_id = &"kogi_dispatcher"; d.display_name = "Suleiman (Felele Park)"; d.role_subtitle = "36 States + FCT Travel"
	d.default_conversation_id = &"kogi_felele_park"; d.shirt_color = Color(0.96, 0.94, 0.88, 1.0); d.accent_color = Color(0.10, 0.44, 0.56, 1.0); d.headwear = &"cap"; d.position = Vector3(36.0, 0.0, 4.0)
	_npcs_root.add_child(d)
	var t := SliceNPCScene.instantiate() as SliceNPC
	t.npc_id = &"kogi_aisha"; t.display_name = "Hajia Aisha (Lokoja Mkt)"; t.role_subtitle = "Confluence Fish & Cashews"
	t.default_conversation_id = &"kogi_lokoja_market"; t.shirt_color = Color(0.10, 0.44, 0.56, 1.0); t.accent_color = Color(0.96, 0.84, 0.34, 1.0); t.fabric_pattern = &"ankara_diamond"; t.headwear = &"headtie"; t.position = Vector3(-24.5, 0.0, 24.5)
	_npcs_root.add_child(t)
	_spawn_standard_kekes_and_pedestrians("kogi", "Lokoja Citizen", [
		[Vector3(-11.5, 0.0, 28.0), Vector3(-11.5, 0.0, -34.0), Color(0.10, 0.44, 0.56, 1.0), &"fila"],
		[Vector3(11.5, 0.0, -30.0), Vector3(11.5, 0.0, 30.0), Color(0.84, 0.56, 0.16, 1.0), &"headtie"],
		[Vector3(-46.0, 0.0, 25.5), Vector3(-15.0, 0.0, 25.5), Color(0.66, 0.22, 0.28, 1.0), &"cap"],
		[Vector3(20.0, 0.0, -11.5), Vector3(50.0, 0.0, -11.5), Color(0.94, 0.92, 0.88, 1.0), &"fila"],
		[Vector3(-48.0, 0.0, -11.5), Vector3(-18.0, 0.0, -11.5), Color(0.16, 0.50, 0.42, 1.0), &"headtie"],
		[Vector3(20.0, 0.0, 11.5), Vector3(44.0, 0.0, 11.5), Color(0.54, 0.36, 0.22, 1.0), &"cap"],
	])
