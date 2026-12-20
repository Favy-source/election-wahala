extends SceneTree
## Automated verification suite for v27 (State #15: Akwa Ibom — "Land of Promise", Uyo).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const AkwaIbomScene := preload("res://scenes/states/akwa_ibom_playground.tscn")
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
	_test_catalog_akwa_ibom_live()
	await _test_world_map_akwa_ibom_drop_and_mp()
	await _test_akwa_ibom_solo_playground()
	await _test_akwa_ibom_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v27 State #15 Akwa Ibom (Uyo) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_akwa_ibom_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 15, "At least 15 flagship states are live (#1..#15)")
	var ak := Catalog.get_state("akwa_ibom")
	_check(String(ak.status) == "live", "Akwa Ibom status is marked live")
	_check(int(ak.build_order) == 15, "Akwa Ibom build_order is #15")
	_check(String(ak.scene_path) == "res://scenes/states/akwa_ibom_playground.tscn", "Akwa Ibom scene_path points to akwa_ibom_playground.tscn")


func _test_world_map_akwa_ibom_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var btn: Button = map_ui._pin_buttons.get("akwa_ibom")
	_check(btn != null and "★" in btn.text, "Akwa Ibom pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("akwa_ibom")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Akwa Ibom enables Solo & Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "akwa_ibom" and launched[1] == "res://scenes/states/akwa_ibom_playground.tscn", "Solo Drop emits akwa_ibom scene path")
	_check(launched[2] == "akwa_ibom" and SliceSession.multiplayer_state_id == "akwa_ibom", "Multiplayer Drop hands off akwa_ibom state_id")

	map_ui.queue_free()
	await process_frame


func _test_akwa_ibom_solo_playground() -> void:
	SliceSession.clear()
	var ak := AkwaIbomScene.instantiate()
	root.add_child(ak)
	await process_frame
	await process_frame

	_check(ak.venues.size() == 6, "Akwa Ibom Playground defines 6 major Uyo districts/venues")
	_check(ak.minimap != null and ak.world_map != null, "Akwa Ibom mounts live CityMiniMap and NigeriaWorldMap")
	_check(ak._pedestrians.size() >= 6, "Akwa Ibom spawns 6 bustling walking citizens")
	_check(ak._kiosk_count == 10, "Itam Market spawns 10 bustling stalls")

	var city := ak.get_node("AkwaIbomCity")
	_check(city.get_node_or_null("IbomPlazaAmphitheatre") != null, "Akwa Ibom renders Ibom Plaza Amphitheatre")
	_check(city.get_node_or_null("AkwaIbomWelcomeGate") != null, "Akwa Ibom renders Land of Promise Welcome Gate")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Akwa Ibom hosts 2 distinct Uyo polling venues")

	ak.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Oron Road" in ak.minimap.current_district, "MiniMap detects Oron Road Commercial Towers")
	ak.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Itam" in ak.minimap.current_district, "MiniMap detects Itam Kiosk Market")
	ak.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Ibom Plaza" in ak.minimap.current_district, "MiniMap detects Ibom Plaza Amphitheatre")
	ak.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("AKTC" in ak.minimap.current_district, "MiniMap detects Uyo AKTC Motor Park")

	var start_cash: int = ak.state.cash_naira
	ak._on_response_selected(&"akwa_ibom_itam_market", &"stall", &"buy_afang_soup")
	_check(ak.state.cash_naira == start_cash - 450, "Inemesit sells Afang Soup & Fufu for ₦450")
	ak._on_response_selected(&"akwa_ibom_itam_market", &"stall", &"buy_afang_soup")
	_check(ak.state.cash_naira == start_cash - 450, "Afang Soup purchase is idempotent")
	ak._on_response_selected(&"akwa_ibom_itam_market", &"stall", &"buy_edikang_ikong")
	_check(ak.state.cash_naira == start_cash - 1000, "Edikang Ikong platter deducts ₦550")

	ak._on_response_selected(&"akwa_ibom_itam_park", &"hub", &"travel_to_rivers")
	_check(ak._pending_action == &"go_rivers", "Uyo AKTC Park queues direct Rivers coach travel")
	ak._on_response_selected(&"akwa_ibom_itam_park", &"hub", &"travel_to_abia")
	_check(ak._pending_action == &"go_abia", "Uyo AKTC Park queues direct Abia shuttle travel")

	ak.queue_free()
	await process_frame


func _test_akwa_ibom_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("akwa_ibom")
	await process_frame
	_check(String(info.get("state_id", "")) == "akwa_ibom", "MultiplayerStateArena loads Akwa Ibom live")
	_check(arena.get_landmark_node("IbomPlazaAmphitheatre") != null and arena.get_landmark_node("AkwaIbomWelcomeGate") != null, "Multiplayer Akwa Ibom Arena renders Ibom Plaza & Welcome Gate")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Akwa Ibom Arena spawns Voting Booths, Rally Podium & AKTC Bus")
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
