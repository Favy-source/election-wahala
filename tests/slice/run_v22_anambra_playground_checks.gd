extends SceneTree
## Automated verification suite for v22 (State #10: Anambra — "Light of the Nation", Double Digits!):
## - NigeriaStatesCatalog: >= 10 live playgrounds (4 South-East states + all 6 zones live!)
## - NigeriaWorldMap UI: Anambra unlocks both Solo Drop & Play Live Multiplayer buttons
## - Title Screen dynamically displays live state count (>= 10 / 37)
## - State #10 Anambra Playground: River Niger Waterfront & Cable-Stayed River Niger Bridge,
##   Awka Civic Hub, Anambra Welcome Gate, 10 Onitsha Main Market kiosks, 2 distinct polling venues,
##   6 pedestrians, CityMiniMap district detection, idempotent Coral Beads (₦500) & Ofe Onugbu (₦450)
##   purchases, and Bridgehead Park interstate coach travel actions.
## - MultiplayerStateArena: dynamically loads Anambra with River Niger Bridge, Awka Civic Hub,
##   3 activity zones, and shared drivable Anambra Light Express Bus!

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const AnambraScene := preload("res://scenes/states/anambra_playground.tscn")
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
	_test_catalog_ten_live_states()
	await _test_world_map_anambra_drop_and_mp()
	await _test_anambra_solo_playground()
	await _test_anambra_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v22 State #10 Anambra (Onitsha & Awka) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_ten_live_states() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 10, "Double digits! At least 10 flagship states are live (#1..#10)")
	var anambra := Catalog.get_state("anambra")
	_check(String(anambra.status) == "live", "Anambra status is marked live")
	_check(int(anambra.build_order) == 10, "Anambra build_order is #10")
	_check(String(anambra.scene_path) == "res://scenes/states/anambra_playground.tscn", "Anambra scene_path points to anambra_playground.tscn")

	var se_live := 0
	var live_zones := {}
	for s: Dictionary in live:
		live_zones[String(s.zone)] = true
		if String(s.zone) == "South-East":
			se_live += 1
	_check(live_zones.size() == 6, "All 6 Geopolitical Zones remain live")
	_check(se_live >= 4, "South-East now has at least 4 live playgrounds (Abia, Imo, Enugu, Anambra)")


func _test_world_map_anambra_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var anambra_btn: Button = map_ui._pin_buttons.get("anambra")
	_check(anambra_btn != null and "★" in anambra_btn.text, "Anambra pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("anambra")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Anambra enables both Solo Drop and Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "anambra" and launched[1] == "res://scenes/states/anambra_playground.tscn", "Solo Drop emits anambra scene path")
	_check(launched[2] == "anambra" and SliceSession.multiplayer_state_id == "anambra", "Multiplayer Drop hands off anambra state_id")

	map_ui.queue_free()
	await process_frame


func _test_anambra_solo_playground() -> void:
	SliceSession.clear()
	var anambra := AnambraScene.instantiate()
	root.add_child(anambra)
	await process_frame
	await process_frame

	_check(anambra.venues.size() == 6, "Anambra Playground defines 6 major districts/venues")
	_check(anambra.minimap != null and anambra.world_map != null, "Anambra mounts live CityMiniMap and NigeriaWorldMap")
	_check(anambra._pedestrians.size() >= 6, "Anambra spawns 6 bustling walking citizens")
	_check(anambra._kiosk_count == 10, "Onitsha Main Market Quarter spawns 10 bustling stalls")

	var city := anambra.get_node("AnambraCity")
	_check(city.get_node_or_null("RiverNigerWaterfront") != null, "Anambra renders River Niger Waterfront Promenade")
	_check(city.get_node_or_null("RiverNigerBridge") != null, "Anambra renders Cable-Stayed River Niger Bridge")
	_check(city.get_node_or_null("AwkaCivicHub") != null, "Anambra renders Awka Civic Hub monument")
	_check(city.get_node_or_null("AnambraWelcomeGate") != null, "Anambra renders Anambra Light of the Nation Welcome Gate")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Anambra hosts 2 distinct polling venues (Awka Aroma & Onitsha Bridgehead)")

	anambra.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Onitsha Main Market Towers" in anambra.minimap.current_district, "MiniMap detects Onitsha Main Market Towers district")
	anambra.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Onitsha Main Market" in anambra.minimap.current_district, "MiniMap detects Onitsha Main Market district")
	anambra.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Awka Civic Hub" in anambra.minimap.current_district, "MiniMap detects Awka Civic Hub district")
	anambra.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Bridgehead" in anambra.minimap.current_district, "MiniMap detects Bridgehead Motor Park district")

	var start_cash: int = anambra.state.cash_naira
	anambra._on_response_selected(&"anambra_onitsha_market", &"stall", &"buy_coral_beads")
	_check(anambra.state.cash_naira == start_cash - 500, "Ogechi sells Awka Coral & Gold Bead Set for ₦500")
	anambra._on_response_selected(&"anambra_onitsha_market", &"stall", &"buy_coral_beads")
	_check(anambra.state.cash_naira == start_cash - 500, "Coral Beads purchase is idempotent")
	anambra._on_response_selected(&"anambra_onitsha_market", &"stall", &"buy_ofe_onugbu")
	_check(anambra.state.cash_naira == start_cash - 950, "Ofe Onugbu & Palm Wine deducts ₦450")

	anambra.open_world_map()
	_check(anambra.world_map.visible and not anambra.minimap.visible, "Opening Nigeria Map inside Anambra hides corner MiniMap")
	anambra.close_world_map()
	_check(not anambra.world_map.visible and anambra.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	anambra._on_response_selected(&"anambra_bridgehead_park", &"hub", &"travel_to_enugu")
	_check(anambra._pending_action == &"go_enugu", "Bridgehead Park queues direct Enugu coach travel")
	anambra._on_response_selected(&"anambra_bridgehead_park", &"hub", &"travel_to_lagos")
	_check(anambra._pending_action == &"go_lagos", "Bridgehead Park queues direct Lagos coach travel")
	anambra._on_response_selected(&"anambra_bridgehead_park", &"hub", &"travel_to_abuja")
	_check(anambra._pending_action == &"go_abuja", "Bridgehead Park queues direct FCT Abuja coach travel")

	anambra.queue_free()
	await process_frame


func _test_anambra_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("anambra")
	await process_frame
	_check(String(info.get("state_id", "")) == "anambra", "MultiplayerStateArena loads Anambra live")
	_check(arena.get_landmark_node("RiverNigerBridge") != null and arena.get_landmark_node("AwkaCivicHub") != null, "Multiplayer Anambra Arena renders River Niger Bridge & Awka Civic Hub")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Anambra Arena spawns Voting Booths, Rally Podium & Anambra Light Express Bus")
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
