extends SceneTree
## Automated verification suite for v24 (State #12: Edo — "Heartbeat of the Nation", Benin City).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const EdoScene := preload("res://scenes/states/edo_playground.tscn")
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
	_test_catalog_edo_live()
	await _test_world_map_edo_drop_and_mp()
	await _test_edo_solo_playground()
	await _test_edo_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v24 State #12 Edo (Benin City) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_edo_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 12, "At least 12 flagship states are live (#1..#12)")
	var edo := Catalog.get_state("edo")
	_check(String(edo.status) == "live", "Edo status is marked live")
	_check(int(edo.build_order) == 12, "Edo build_order is #12")
	_check(String(edo.scene_path) == "res://scenes/states/edo_playground.tscn", "Edo scene_path points to edo_playground.tscn")


func _test_world_map_edo_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var edo_btn: Button = map_ui._pin_buttons.get("edo")
	_check(edo_btn != null and "★" in edo_btn.text, "Edo pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("edo")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Edo enables both Solo Drop and Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "edo" and launched[1] == "res://scenes/states/edo_playground.tscn", "Solo Drop emits edo scene path")
	_check(launched[2] == "edo" and SliceSession.multiplayer_state_id == "edo", "Multiplayer Drop hands off edo state_id")

	map_ui.queue_free()
	await process_frame


func _test_edo_solo_playground() -> void:
	SliceSession.clear()
	var edo := EdoScene.instantiate()
	root.add_child(edo)
	await process_frame
	await process_frame

	_check(edo.venues.size() == 6, "Edo Playground defines 6 major Benin City districts/venues")
	_check(edo.minimap != null and edo.world_map != null, "Edo mounts live CityMiniMap and NigeriaWorldMap")
	_check(edo._pedestrians.size() >= 6, "Edo spawns 6 bustling walking citizens")
	_check(edo._kiosk_count == 10, "Oba Market & Igun Bronze spawns 10 bustling stalls")

	var city := edo.get_node("EdoCity")
	_check(city.get_node_or_null("KingsSquareRingRoad") != null, "Edo renders King's Square (Ring Road) Monument")
	_check(city.get_node_or_null("BeninRoyalGate") != null, "Edo renders Benin Royal Heritage Gate")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Edo hosts 2 distinct Benin City polling venues")

	edo.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Sapele" in edo.minimap.current_district, "MiniMap detects Sapele Road & Igun Towers")
	edo.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Oba Market" in edo.minimap.current_district, "MiniMap detects Oba Market & Igun Bronze")
	edo.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("King's Square" in edo.minimap.current_district, "MiniMap detects King's Square (Ring Road)")
	edo.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("New Benin" in edo.minimap.current_district, "MiniMap detects New Benin Motor Park")

	var start_cash: int = edo.state.cash_naira
	edo._on_response_selected(&"edo_oba_market", &"stall", &"buy_benin_bronze")
	_check(edo.state.cash_naira == start_cash - 550, "Osas sells Benin Bronze Medallion for ₦550")
	edo._on_response_selected(&"edo_oba_market", &"stall", &"buy_benin_bronze")
	_check(edo.state.cash_naira == start_cash - 550, "Bronze Medallion purchase is idempotent")
	edo._on_response_selected(&"edo_oba_market", &"stall", &"buy_black_soup")
	_check(edo.state.cash_naira == start_cash - 1000, "Edo Black Soup & Pounded Yam deducts ₦450")

	edo._on_response_selected(&"edo_new_benin_park", &"hub", &"travel_to_lagos")
	_check(edo._pending_action == &"go_lagos", "New Benin Park queues direct Lagos express travel")
	edo._on_response_selected(&"edo_new_benin_park", &"hub", &"travel_to_rivers")
	_check(edo._pending_action == &"go_rivers", "New Benin Park queues direct Rivers coach travel")

	edo.queue_free()
	await process_frame


func _test_edo_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("edo")
	await process_frame
	_check(String(info.get("state_id", "")) == "edo", "MultiplayerStateArena loads Edo live")
	_check(arena.get_landmark_node("KingsSquareRingRoad") != null and arena.get_landmark_node("BeninRoyalGate") != null, "Multiplayer Edo Arena renders King's Square & Benin Royal Gate")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Edo Arena spawns Voting Booths, Rally Podium & Edo Line Express Bus")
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
