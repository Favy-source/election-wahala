extends SceneTree
## Automated verification suite for v25 (State #13: Kaduna — "Centre of Learning").

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const KadunaScene := preload("res://scenes/states/kaduna_playground.tscn")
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
	_test_catalog_kaduna_live()
	await _test_world_map_kaduna_drop_and_mp()
	await _test_kaduna_solo_playground()
	await _test_kaduna_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v25 State #13 Kaduna (Centre of Learning) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_kaduna_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 13, "At least 13 flagship states are live (#1..#13)")
	var kd := Catalog.get_state("kaduna")
	_check(String(kd.status) == "live", "Kaduna status is marked live")
	_check(int(kd.build_order) == 13, "Kaduna build_order is #13")
	_check(String(kd.scene_path) == "res://scenes/states/kaduna_playground.tscn", "Kaduna scene_path points to kaduna_playground.tscn")


func _test_world_map_kaduna_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var kd_btn: Button = map_ui._pin_buttons.get("kaduna")
	_check(kd_btn != null and "★" in kd_btn.text, "Kaduna pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("kaduna")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Kaduna enables both Solo Drop and Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "kaduna" and launched[1] == "res://scenes/states/kaduna_playground.tscn", "Solo Drop emits kaduna scene path")
	_check(launched[2] == "kaduna" and SliceSession.multiplayer_state_id == "kaduna", "Multiplayer Drop hands off kaduna state_id")

	map_ui.queue_free()
	await process_frame


func _test_kaduna_solo_playground() -> void:
	SliceSession.clear()
	var kd := KadunaScene.instantiate()
	root.add_child(kd)
	await process_frame
	await process_frame

	_check(kd.venues.size() == 6, "Kaduna Playground defines 6 major districts/venues")
	_check(kd.minimap != null and kd.world_map != null, "Kaduna mounts live CityMiniMap and NigeriaWorldMap")
	_check(kd._pedestrians.size() >= 6, "Kaduna spawns 6 bustling walking citizens")
	_check(kd._kiosk_count == 10, "Kaduna Central Market spawns 10 bustling stalls")

	var city := kd.get_node("KadunaCity")
	_check(city.get_node_or_null("RiverKadunaWaterfront") != null, "Kaduna renders River Kaduna Waterfront")
	_check(city.get_node_or_null("KadunaKawoBridge") != null, "Kaduna renders Kaduna / Kawo Bridge Span")
	_check(city.get_node_or_null("MurtalaCivicSquare") != null, "Kaduna renders Murtala Civic Square")
	_check(city.get_node_or_null("KadunaSahelGate") != null, "Kaduna renders Kaduna Sahel Heritage Gate")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Kaduna hosts 2 distinct polling venues")

	kd.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Ahmadu Bello" in kd.minimap.current_district, "MiniMap detects Ahmadu Bello Way CBD")
	kd.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Central Market" in kd.minimap.current_district, "MiniMap detects Kaduna Central Market")
	kd.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Murtala" in kd.minimap.current_district, "MiniMap detects Murtala Civic Square")
	kd.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Kawo" in kd.minimap.current_district, "MiniMap detects Kawo Motor Park")

	var start_cash: int = kd.state.cash_naira
	kd._on_response_selected(&"kaduna_central_market", &"stall", &"buy_kaduna_kilishi")
	_check(kd.state.cash_naira == start_cash - 450, "Hajiya Amina sells Kaduna Kilishi & Masa for ₦450")
	kd._on_response_selected(&"kaduna_central_market", &"stall", &"buy_kaduna_kilishi")
	_check(kd.state.cash_naira == start_cash - 450, "Kilishi purchase is idempotent")
	kd._on_response_selected(&"kaduna_central_market", &"stall", &"buy_zaria_cap")
	_check(kd.state.cash_naira == start_cash - 950, "Zaria Embroidered Cap deducts ₦500")

	kd._on_response_selected(&"kaduna_kawo_park", &"hub", &"travel_to_abuja")
	_check(kd._pending_action == &"go_abuja", "Kawo Park queues direct FCT Abuja coach travel")
	kd._on_response_selected(&"kaduna_kawo_park", &"hub", &"travel_to_kano")
	_check(kd._pending_action == &"go_kano", "Kawo Park queues direct Kano coach travel")

	kd.queue_free()
	await process_frame


func _test_kaduna_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("kaduna")
	await process_frame
	_check(String(info.get("state_id", "")) == "kaduna", "MultiplayerStateArena loads Kaduna live")
	_check(arena.get_landmark_node("KadunaKawoBridge") != null and arena.get_landmark_node("MurtalaCivicSquare") != null, "Multiplayer Kaduna Arena renders Kaduna/Kawo Bridge & Murtala Square")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Kaduna Arena spawns Voting Booths, Rally Podium & Kaduna Learning Express Bus")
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
