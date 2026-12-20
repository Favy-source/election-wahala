extends SceneTree
## Automated verification suite for v23 (State #11: Ogun — "Gateway State", Abeokuta).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OgunScene := preload("res://scenes/states/ogun_playground.tscn")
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
	_test_catalog_ogun_live()
	await _test_world_map_ogun_drop_and_mp()
	await _test_ogun_solo_playground()
	await _test_ogun_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v23 State #11 Ogun (Abeokuta) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_ogun_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 11, "At least 11 flagship states are live (#1..#11)")
	var ogun := Catalog.get_state("ogun")
	_check(String(ogun.status) == "live", "Ogun status is marked live")
	_check(int(ogun.build_order) == 11, "Ogun build_order is #11")
	_check(String(ogun.scene_path) == "res://scenes/states/ogun_playground.tscn", "Ogun scene_path points to ogun_playground.tscn")


func _test_world_map_ogun_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var ogun_btn: Button = map_ui._pin_buttons.get("ogun")
	_check(ogun_btn != null and "★" in ogun_btn.text, "Ogun pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("ogun")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Ogun enables both Solo Drop and Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "ogun" and launched[1] == "res://scenes/states/ogun_playground.tscn", "Solo Drop emits ogun scene path")
	_check(launched[2] == "ogun" and SliceSession.multiplayer_state_id == "ogun", "Multiplayer Drop hands off ogun state_id")

	map_ui.queue_free()
	await process_frame


func _test_ogun_solo_playground() -> void:
	SliceSession.clear()
	var ogun := OgunScene.instantiate()
	root.add_child(ogun)
	await process_frame
	await process_frame

	_check(ogun.venues.size() == 6, "Ogun Playground defines 6 major Abeokuta districts/venues")
	_check(ogun.minimap != null and ogun.world_map != null, "Ogun mounts live CityMiniMap and NigeriaWorldMap")
	_check(ogun._pedestrians.size() >= 6, "Ogun spawns 6 bustling walking citizens")
	_check(ogun._kiosk_count == 10, "Kuto & Itoku Adire Market spawns 10 bustling stalls")

	var city := ogun.get_node("OgunCity")
	_check(city.get_node_or_null("OlumoRockRidge") != null, "Ogun renders Olumo Rock Granite Ridge")
	_check(city.get_node_or_null("AbeokutaCivicPlaza") != null, "Ogun renders Abeokuta Civic Plaza")
	_check(city.get_node_or_null("OgunGatewayArch") != null, "Ogun renders Ogun Gateway Arch")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Ogun hosts 2 distinct Abeokuta polling venues")

	ogun.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Oke-Mosan" in ogun.minimap.current_district, "MiniMap detects Oke-Mosan Gateway Towers")
	ogun.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Kuto" in ogun.minimap.current_district, "MiniMap detects Kuto & Itoku Market")
	ogun.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Abeokuta Civic Plaza" in ogun.minimap.current_district, "MiniMap detects Abeokuta Civic Plaza")
	ogun.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Gateway Motor Park" in ogun.minimap.current_district, "MiniMap detects Gateway Motor Park")

	var start_cash: int = ogun.state.cash_naira
	ogun._on_response_selected(&"ogun_kuto_market", &"stall", &"buy_adire_cloth")
	_check(ogun.state.cash_naira == start_cash - 500, "Iya Funke sells Adire Indigo Scarf for ₦500")
	ogun._on_response_selected(&"ogun_kuto_market", &"stall", &"buy_adire_cloth")
	_check(ogun.state.cash_naira == start_cash - 500, "Adire purchase is idempotent")
	ogun._on_response_selected(&"ogun_kuto_market", &"stall", &"buy_ofada_rice")
	_check(ogun.state.cash_naira == start_cash - 950, "Ofada Rice & Ayamase deducts ₦450")

	ogun._on_response_selected(&"ogun_gateway_park", &"hub", &"travel_to_lagos")
	_check(ogun._pending_action == &"go_lagos", "Gateway Park queues direct Lagos express travel")
	ogun._on_response_selected(&"ogun_gateway_park", &"hub", &"travel_to_oyo")
	_check(ogun._pending_action == &"go_oyo", "Gateway Park queues direct Oyo shuttle travel")

	ogun.queue_free()
	await process_frame


func _test_ogun_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("ogun")
	await process_frame
	_check(String(info.get("state_id", "")) == "ogun", "MultiplayerStateArena loads Ogun live")
	_check(arena.get_landmark_node("OlumoRockRidge") != null and arena.get_landmark_node("AbeokutaCivicPlaza") != null, "Multiplayer Ogun Arena renders Olumo Rock & Abeokuta Civic Plaza")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Ogun Arena spawns Voting Booths, Rally Podium & Ogun Gateway Bus")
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
