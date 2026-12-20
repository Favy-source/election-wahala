extends SceneTree
## Automated verification suite for v26 (State #14: Delta — "The Big Heart", Asaba & Warri).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const DeltaScene := preload("res://scenes/states/delta_playground.tscn")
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
	_test_catalog_delta_live()
	await _test_world_map_delta_drop_and_mp()
	await _test_delta_solo_playground()
	await _test_delta_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v26 State #14 Delta (Asaba & Warri) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_delta_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 14, "At least 14 flagship states are live (#1..#14)")
	var delta := Catalog.get_state("delta")
	_check(String(delta.status) == "live", "Delta status is marked live")
	_check(int(delta.build_order) == 14, "Delta build_order is #14")
	_check(String(delta.scene_path) == "res://scenes/states/delta_playground.tscn", "Delta scene_path points to delta_playground.tscn")


func _test_world_map_delta_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var btn: Button = map_ui._pin_buttons.get("delta")
	_check(btn != null and "★" in btn.text, "Delta pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("delta")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Delta enables Solo & Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "delta" and launched[1] == "res://scenes/states/delta_playground.tscn", "Solo Drop emits delta scene path")
	_check(launched[2] == "delta" and SliceSession.multiplayer_state_id == "delta", "Multiplayer Drop hands off delta state_id")

	map_ui.queue_free()
	await process_frame


func _test_delta_solo_playground() -> void:
	SliceSession.clear()
	var d := DeltaScene.instantiate()
	root.add_child(d)
	await process_frame
	await process_frame

	_check(d.venues.size() == 6, "Delta Playground defines 6 major districts/venues")
	_check(d.minimap != null and d.world_map != null, "Delta mounts live CityMiniMap and NigeriaWorldMap")
	_check(d._pedestrians.size() >= 6, "Delta spawns 6 bustling walking citizens")
	_check(d._kiosk_count == 10, "Ogbeogonogo Market spawns 10 bustling stalls")

	var city := d.get_node("DeltaCity")
	_check(city.get_node_or_null("DeltaRiverWaterfront") != null, "Delta renders River Niger Corridor Waterfront")
	_check(city.get_node_or_null("AsabaOnitshaBridge") != null, "Delta renders Asaba-Onitsha Bridge Span")
	_check(city.get_node_or_null("AsabaCivicAvenue") != null, "Delta renders Asaba Civic Avenue monument")
	_check(city.get_node_or_null("DeltaWelcomeGate") != null, "Delta renders Delta Welcome Gate")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Delta hosts 2 distinct polling venues")

	d.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Asaba & Warri" in d.minimap.current_district, "MiniMap detects Asaba & Warri Energy Towers")
	d.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Ogbeogonogo" in d.minimap.current_district, "MiniMap detects Ogbeogonogo Market")
	d.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Asaba Civic Avenue" in d.minimap.current_district, "MiniMap detects Asaba Civic Avenue")
	d.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Effurun" in d.minimap.current_district, "MiniMap detects Effurun & Asaba Park")

	var start_cash: int = d.state.cash_naira
	d._on_response_selected(&"delta_ogbeogonogo_market", &"stall", &"buy_banga_starch")
	_check(d.state.cash_naira == start_cash - 450, "Ejiro sells Banga Soup & Starch for ₦450")
	d._on_response_selected(&"delta_ogbeogonogo_market", &"stall", &"buy_banga_starch")
	_check(d.state.cash_naira == start_cash - 450, "Banga purchase is idempotent")
	d._on_response_selected(&"delta_ogbeogonogo_market", &"stall", &"buy_warri_catfish")
	_check(d.state.cash_naira == start_cash - 950, "Warri Catfish & Bole deducts ₦500")

	d._on_response_selected(&"delta_effurun_park", &"hub", &"travel_to_anambra")
	_check(d._pending_action == &"go_anambra", "Effurun Park queues direct Anambra bridge crossing")
	d._on_response_selected(&"delta_effurun_park", &"hub", &"travel_to_edo")
	_check(d._pending_action == &"go_edo", "Effurun Park queues direct Edo coach travel")

	d.queue_free()
	await process_frame


func _test_delta_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("delta")
	await process_frame
	_check(String(info.get("state_id", "")) == "delta", "MultiplayerStateArena loads Delta live")
	_check(arena.get_landmark_node("AsabaOnitshaBridge") != null and arena.get_landmark_node("AsabaCivicAvenue") != null, "Multiplayer Delta Arena renders Asaba-Onitsha Bridge & Asaba Civic Avenue")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Delta Arena spawns Voting Booths, Rally Podium & Delta Line Express Bus")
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
