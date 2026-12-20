extends SceneTree
## Automated verification suite for v20 (State #8: Borno State — Maiduguri, North-East):
## - NigeriaStatesCatalog: >= 8 live playgrounds AND ALL 6 GEOPOLITICAL ZONES REPRESENTED!
## - NigeriaWorldMap UI: Borno unlocks both Solo Drop & Play Live Multiplayer buttons
## - Title Screen dynamically displays live state count (>= 8 / 37)
## - State #8 Borno Playground: Kanem-Bornu City Gate, Post Office Heritage Square, 10 Monday Market kiosks,
##   2 distinct polling venues, 6 pedestrians, CityMiniMap district detection, idempotent Turaren Wuta (₦450)
##   & Lake Chad Fish (₦500) purchases, and interstate travel actions.
## - MultiplayerStateArena: dynamically loads Borno with Kanem-Bornu Gate, Post Office Square, 3 activity zones,
##   and shared drivable Borno Express Bus!

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const BornoScene := preload("res://scenes/states/borno_playground.tscn")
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
	_test_catalog_all_six_zones_live()
	await _test_world_map_borno_drop_and_mp()
	await _test_borno_solo_playground()
	await _test_borno_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v20 State #8 Borno (Maiduguri — North-East) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_all_six_zones_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 8, "At least 8 flagship states are live (#1..#8)")
	var borno := Catalog.get_state("borno")
	_check(String(borno.status) == "live", "Borno status is marked live")
	_check(String(borno.scene_path) == "res://scenes/states/borno_playground.tscn", "Borno scene_path points to borno_playground.tscn")

	# Verify ALL 6 Geopolitical Zones of Nigeria now have at least one live playground!
	var live_zones := {}
	for s: Dictionary in live:
		live_zones[String(s.zone)] = true
	for z: String in ["South-West", "South-East", "South-South", "North-Central", "North-West", "North-East"]:
		_check(live_zones.has(z), "Geopolitical Zone '%s' has a live 3D playground!" % z)


func _test_world_map_borno_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var borno_btn: Button = map_ui._pin_buttons.get("borno")
	_check(borno_btn != null and "★" in borno_btn.text, "Borno pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("borno")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Borno enables both Solo Drop and Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "borno" and launched[1] == "res://scenes/states/borno_playground.tscn", "Solo Drop emits borno scene path")
	_check(launched[2] == "borno" and SliceSession.multiplayer_state_id == "borno", "Multiplayer Drop hands off borno state_id")

	map_ui.queue_free()
	await process_frame


func _test_borno_solo_playground() -> void:
	SliceSession.clear()
	var borno := BornoScene.instantiate()
	root.add_child(borno)
	await process_frame
	await process_frame

	_check(borno.venues.size() == 6, "Borno Playground defines 6 major Maiduguri districts/venues")
	_check(borno.minimap != null and borno.world_map != null, "Borno mounts live CityMiniMap and NigeriaWorldMap")
	_check(borno._pedestrians.size() >= 6, "Borno spawns 6 bustling walking Maiduguri citizens")
	_check(borno._kiosk_count == 10, "Monday Market Quarter spawns 10 bustling stalls")

	var city := borno.get_node("BornoCity")
	_check(city.get_node_or_null("KanemBornuGate") != null, "Borno renders Kanem-Bornu Sandstone City Gate")
	_check(city.get_node_or_null("PostOfficeSquare") != null, "Borno renders Post Office Heritage Square")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Borno hosts 2 distinct polling venues (GRA Shehu Laminu & Monday Market)")

	borno.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Lake Chad" in borno.minimap.current_district, "MiniMap detects Lake Chad Commercial Towers district")
	borno.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Monday" in borno.minimap.current_district, "MiniMap detects Monday Kiosk Market district")
	borno.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Post Office" in borno.minimap.current_district, "MiniMap detects Post Office Square district")
	borno.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Borno Express" in borno.minimap.current_district, "MiniMap detects Borno Express Park district")

	var start_cash: int = borno.state.cash_naira
	borno._on_response_selected(&"borno_monday_market", &"stall", &"buy_turaren_wuta")
	_check(borno.state.cash_naira == start_cash - 450, "Ya Zara sells Kanuri Turaren Wuta & Dates for ₦450")
	borno._on_response_selected(&"borno_monday_market", &"stall", &"buy_turaren_wuta")
	_check(borno.state.cash_naira == start_cash - 450, "Turaren Wuta purchase is idempotent")
	borno._on_response_selected(&"borno_monday_market", &"stall", &"buy_lake_chad_fish")
	_check(borno.state.cash_naira == start_cash - 950, "Lake Chad spiced fish & Fura deducts ₦500")

	borno.open_world_map()
	_check(borno.world_map.visible and not borno.minimap.visible, "Opening Nigeria Map inside Borno hides corner MiniMap")
	borno.close_world_map()
	_check(not borno.world_map.visible and borno.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	borno._on_response_selected(&"borno_express_park", &"hub", &"travel_to_kano")
	_check(borno._pending_action == &"go_kano", "Borno Express Dispatcher queues direct Kano coach travel")
	borno._on_response_selected(&"borno_express_park", &"hub", &"travel_to_abuja")
	_check(borno._pending_action == &"go_abuja", "Borno Express Dispatcher queues direct FCT Abuja coach travel")
	borno._on_response_selected(&"borno_express_park", &"hub", &"travel_to_lagos")
	_check(borno._pending_action == &"go_lagos", "Borno Express Dispatcher queues direct Lagos coach travel")

	borno.queue_free()
	await process_frame


func _test_borno_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("borno")
	await process_frame
	_check(String(info.get("state_id", "")) == "borno", "MultiplayerStateArena loads Borno (Maiduguri) live")
	_check(arena.get_landmark_node("KanemBornuGate") != null and arena.get_landmark_node("PostOfficeSquare") != null, "Multiplayer Borno Arena renders Kanem-Bornu Gate & Post Office Square")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Borno Arena spawns Voting Booths, Rally Podium & Borno Express Bus")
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
