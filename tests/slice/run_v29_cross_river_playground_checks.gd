extends SceneTree
## Automated verification suite for v29 (State #17: Cross River — Calabar).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const CrossRiverScene := preload("res://scenes/states/cross_river_playground.tscn")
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
	_test_catalog_cross_river_live()
	await _test_world_map_cross_river()
	await _test_cross_river_solo()
	await _test_cross_river_mp()
	await _test_title_screen()
	print("v29 State #17 Cross River (Calabar) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_cross_river_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 17, "At least 17 flagship states are live (#1..#17)")
	var cr := Catalog.get_state("cross_river")
	_check(String(cr.status) == "live" and int(cr.build_order) == 17, "Cross River is live at build_order #17")
	_check(String(cr.scene_path) == "res://scenes/states/cross_river_playground.tscn", "Cross River scene_path is set")


func _test_world_map_cross_river() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame
	var btn: Button = map_ui._pin_buttons.get("cross_river")
	_check(btn != null and "★" in btn.text, "Cross River pin shows ★ Live badge")
	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void: launched[2] = sid)
	map_ui.select_state("cross_river")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "cross_river" and launched[1] == "res://scenes/states/cross_river_playground.tscn", "Solo Drop emits cross_river")
	_check(launched[2] == "cross_river" and SliceSession.multiplayer_state_id == "cross_river", "Multiplayer Drop hands off cross_river")
	map_ui.queue_free()
	await process_frame


func _test_cross_river_solo() -> void:
	SliceSession.clear()
	var cr := CrossRiverScene.instantiate()
	root.add_child(cr)
	await process_frame
	await process_frame
	_check(cr.venues.size() == 6 and cr._kiosk_count == 10 and cr._pedestrians.size() >= 6, "Cross River mounts 6 venues, 10 Watt stalls & 6 citizens")
	var city := cr.get_node("CrossRiverCity")
	_check(city.get_node_or_null("CalabarMarinaWaterfront") != null and city.get_node_or_null("CarnivalCalabarSquare") != null and city.get_node_or_null("CalabarCarnivalGate") != null, "Cross River renders Marina Waterfront, Carnival Square & Gate")
	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Cross River hosts 2 distinct Calabar polling venues")
	cr.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Carnival" in cr.minimap.current_district, "MiniMap detects Carnival Calabar Square")
	var start_cash: int = cr.state.cash_naira
	cr._on_response_selected(&"cross_river_watt_market", &"stall", &"buy_calabar_edikang")
	_check(cr.state.cash_naira == start_cash - 450, "Ekaette sells Edikang Ikong for ₦450")
	cr._on_response_selected(&"cross_river_watt_market", &"stall", &"buy_calabar_edikang")
	_check(cr.state.cash_naira == start_cash - 450, "Edikang purchase is idempotent")
	cr._on_response_selected(&"cross_river_watt_market", &"stall", &"buy_carnival_sash")
	_check(cr.state.cash_naira == start_cash - 950, "Carnival Sash deducts ₦500")
	cr._on_response_selected(&"cross_river_calabar_park", &"hub", &"travel_to_akwa_ibom")
	_check(cr._pending_action == &"go_akwa_ibom", "Calabar Park queues direct Akwa Ibom coach")
	cr.queue_free()
	await process_frame


func _test_cross_river_mp() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("cross_river")
	await process_frame
	_check(String(info.get("state_id", "")) == "cross_river", "MultiplayerStateArena loads Cross River live")
	_check(arena.get_landmark_node("CalabarMarinaWaterfront") != null and arena.get_landmark_node("CarnivalCalabarSquare") != null, "Multiplayer Cross River renders Marina & Carnival Square")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Cross River spawns Voting Booths, Rally & Paradise Bus")
	arena.queue_free()
	await process_frame


func _test_title_screen() -> void:
	SliceSession.clear()
	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	var btn: Button = slice.get_node("UILayer/SliceUI").get_node("%NigeriaMapButton")
	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in btn.text, "Title Screen dynamically shows %s Live!" % expected_live)
	slice.queue_free()
	await process_frame
