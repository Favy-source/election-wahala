extends SceneTree
## Automated verification suite for v21 (State #9: Enugu State — "Coal City State"):
## - NigeriaStatesCatalog: >= 9 live playgrounds (3rd South-East state + all 6 zones live!)
## - NigeriaWorldMap UI: Enugu unlocks both Solo Drop & Play Live Multiplayer buttons
## - Title Screen dynamically displays live state count (>= 9 / 37)
## - State #9 Enugu Playground: Coal City Hills Horizon (Udi & Milliken Hills), Okpara Civic Square,
##   Coal City Welcome Gate, 10 Ogbete Main Market kiosks, 2 distinct polling venues, 6 pedestrians,
##   CityMiniMap district detection, idempotent Hot Okpa (₦400) & Abacha/Ugba (₦550) purchases,
##   and Holy Ghost Park interstate coach travel actions.
## - MultiplayerStateArena: dynamically loads Enugu with Coal City Hills Horizon, Okpara Square,
##   Coal City Gate, 3 activity zones, and shared drivable Enugu Coal City Express Bus!

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const EnuguScene := preload("res://scenes/states/enugu_playground.tscn")
const ArenaScript := preload("res://scripts/world/multiplayer_state_arena.gd")
const SliceScene := preload("res://scenes/world/election_day_slice.tscn")

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("FAIL: " + label)


func _run() -> void:
	_test_catalog_nine_live_states()
	await _test_world_map_enugu_drop_and_mp()
	await _test_enugu_solo_playground()
	await _test_enugu_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v21 State #9 Enugu (Coal City) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_nine_live_states() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 9, "At least 9 flagship states are live (#1..#9)")
	var enugu := Catalog.get_state("enugu")
	_check(String(enugu.status) == "live", "Enugu status is marked live")
	_check(int(enugu.build_order) == 9, "Enugu build_order is #9")
	_check(String(enugu.scene_path) == "res://scenes/states/enugu_playground.tscn", "Enugu scene_path points to enugu_playground.tscn")

	var se_live := 0
	var live_zones := {}
	for s: Dictionary in live:
		live_zones[String(s.zone)] = true
		if String(s.zone) == "South-East":
			se_live += 1
	_check(live_zones.size() == 6, "All 6 Geopolitical Zones remain live")
	_check(se_live >= 3, "South-East now has at least 3 live playgrounds (Abia, Imo, Enugu)")


func _test_world_map_enugu_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var enugu_btn: Button = map_ui._pin_buttons.get("enugu")
	_check(enugu_btn != null and "★" in enugu_btn.text, "Enugu pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("enugu")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Enugu enables both Solo Drop and Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "enugu" and launched[1] == "res://scenes/states/enugu_playground.tscn", "Solo Drop emits enugu scene path")
	_check(launched[2] == "enugu" and SliceSession.multiplayer_state_id == "enugu", "Multiplayer Drop hands off enugu state_id")

	map_ui.queue_free()
	await process_frame


func _test_enugu_solo_playground() -> void:
	SliceSession.clear()
	var enugu := EnuguScene.instantiate()
	root.add_child(enugu)
	await process_frame
	await process_frame

	_check(enugu.venues.size() == 6, "Enugu Playground defines 6 major Coal City districts/venues")
	_check(enugu.minimap != null and enugu.world_map != null, "Enugu mounts live CityMiniMap and NigeriaWorldMap")
	_check(enugu._pedestrians.size() >= 6, "Enugu spawns 6 bustling walking Coal City citizens")
	_check(enugu._kiosk_count == 10, "Ogbete Main Market Quarter spawns 10 bustling stalls")

	var city := enugu.get_node("EnuguCity")
	_check(city.get_node_or_null("CoalCityHillsHorizon") != null, "Enugu renders Coal City Hills Horizon (Udi & Milliken Hills)")
	_check(city.get_node_or_null("OkparaCivicSquare") != null, "Enugu renders Okpara Civic Square pavilion")
	_check(city.get_node_or_null("CoalCityWelcomeGate") != null, "Enugu renders Coal City Welcome Gate")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Enugu hosts 2 distinct polling venues (Independence Layout & Ogbete/Ogui Sq)")

	enugu.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Independence" in enugu.minimap.current_district, "MiniMap detects Independence Layout Towers district")
	enugu.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Ogbete" in enugu.minimap.current_district, "MiniMap detects Ogbete Main Market district")
	enugu.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Okpara" in enugu.minimap.current_district, "MiniMap detects Okpara Civic Square district")
	enugu.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Holy Ghost" in enugu.minimap.current_district, "MiniMap detects Holy Ghost Motor Park district")

	var start_cash: int = enugu.state.cash_naira
	enugu._on_response_selected(&"enugu_ogbete_market", &"stall", &"buy_okpa_enugu")
	_check(enugu.state.cash_naira == start_cash - 400, "Adaeze sells Hot Enugu Okpa & Zobo for ₦400")
	enugu._on_response_selected(&"enugu_ogbete_market", &"stall", &"buy_okpa_enugu")
	_check(enugu.state.cash_naira == start_cash - 400, "Okpa purchase is idempotent")
	enugu._on_response_selected(&"enugu_ogbete_market", &"stall", &"buy_abacha_ugba")
	_check(enugu.state.cash_naira == start_cash - 950, "Fresh Abacha & Ugba platter deducts ₦550")

	enugu.open_world_map()
	_check(enugu.world_map.visible and not enugu.minimap.visible, "Opening Nigeria Map inside Enugu hides corner MiniMap")
	enugu.close_world_map()
	_check(not enugu.world_map.visible and enugu.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	enugu._on_response_selected(&"enugu_holy_ghost_park", &"hub", &"travel_to_abia")
	_check(enugu._pending_action == &"go_abia", "Holy Ghost Park queues direct Abia coach travel")
	enugu._on_response_selected(&"enugu_holy_ghost_park", &"hub", &"travel_to_imo")
	_check(enugu._pending_action == &"go_imo", "Holy Ghost Park queues direct Imo coach travel")
	enugu._on_response_selected(&"enugu_holy_ghost_park", &"hub", &"travel_to_abuja")
	_check(enugu._pending_action == &"go_abuja", "Holy Ghost Park queues direct FCT Abuja coach travel")

	enugu.queue_free()
	await process_frame


func _test_enugu_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("enugu")
	await process_frame
	_check(String(info.get("state_id", "")) == "enugu", "MultiplayerStateArena loads Enugu (Coal City) live")
	_check(arena.get_landmark_node("CoalCityHillsHorizon") != null and arena.get_landmark_node("OkparaCivicSquare") != null, "Multiplayer Enugu Arena renders Coal City Hills Horizon & Okpara Civic Square")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Enugu Arena spawns Voting Booths, Rally Podium & Enugu Coal City Bus")
	arena.queue_free()
	await process_frame


func _test_title_screen_live_count() -> void:
	SliceSession.clear()
	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	var btn: Button = slice.get_node("UILayer/SliceUI").get_node("%NigeriaMapButton")
	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in btn.text, "Title Screen NigeriaMapButton dynamically shows %s Live!" % expected_live)
	slice.queue_free()
	await process_frame
