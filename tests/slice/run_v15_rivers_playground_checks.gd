extends SceneTree
## Automated verification suite for v15:
## - NigeriaStatesCatalog: >= 5 live flagship states (#1 Lagos, #2 FCT Abuja, #3 Abia, #4 Imo, #5 Rivers)
## - NigeriaWorldMap UI: Rivers unlocks Drop button and emits res://scenes/states/rivers_playground.tscn
## - Title Screen dynamically displays live state count (>= 5 / 37)
## - State #5 Rivers Playground: Garden City Waterfront Creek & Moored Ferries, Garrison Garden Square,
##   Rivers Welcome Gate, 10 Mile 1 Bole/Fish kiosks, 2 distinct polling venues, 6 pedestrians,
##   CityMiniMap district detection, idempotent Bole (₦550) & Native Soup (₦500) purchases, and 5-state travel.

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const RiversScene := preload("res://scenes/states/rivers_playground.tscn")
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
	_test_catalog_rivers_live()
	await _test_world_map_rivers_drop()
	await _test_rivers_playground()
	await _test_title_screen_live_count()

	print("v15 State #5 Rivers playground checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_rivers_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 5, "At least 5 flagship states are live (#1..#5)")
	var rivers := Catalog.get_state("rivers")
	_check(String(rivers.status) == "live", "Rivers status is marked live")
	_check(String(rivers.scene_path) == "res://scenes/states/rivers_playground.tscn", "Rivers scene_path points to rivers_playground.tscn")
	_check(int(rivers.build_order) == 5, "Rivers build_order is #5")


func _test_world_map_rivers_drop() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var rivers_btn: Button = map_ui._pin_buttons.get("rivers")
	_check(rivers_btn != null and "★" in rivers_btn.text, "Rivers pin displays ★ Live star badge")

	var launched := ["", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.select_state("rivers")
	_check(not map_ui._drop_btn.disabled, "Selecting Rivers enables Drop button")
	_check("Rivers" in map_ui._drop_btn.text, "Drop button labels Rivers Playground")
	map_ui._on_drop_pressed()
	_check(launched[0] == "rivers" and launched[1] == "res://scenes/states/rivers_playground.tscn", "Drop button emits rivers scene path")

	map_ui.queue_free()
	await process_frame


func _test_rivers_playground() -> void:
	SliceSession.clear()
	var rivers := RiversScene.instantiate()
	root.add_child(rivers)
	await process_frame
	await process_frame

	_check(rivers.venues.size() == 6, "Rivers Playground defines 6 major districts/venues")
	_check(rivers.minimap != null and rivers.world_map != null, "Rivers mounts live CityMiniMap and NigeriaWorldMap")
	_check(rivers._pedestrians.size() >= 6, "Rivers spawns 6 bustling walking pedestrians")
	_check(rivers._kiosk_count == 10, "Mile 1 Market Quarter spawns 10 bustling stalls")

	var city := rivers.get_node("RiversCity")
	_check(city.get_node_or_null("GardenCityWaterfront") != null, "Rivers renders Garden City Waterfront Creek & Moored Ferries")
	_check(city.get_node_or_null("GarrisonGardenSquare") != null, "Rivers renders Garrison Garden Square monument")
	_check(city.get_node_or_null("RiversWelcomeGate") != null, "Rivers renders Rivers Welcome Gateway Arch")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Rivers hosts 2 distinct polling venues (GRA Phase 2 & Diobu)")

	# Verify CityMiniMap dynamically detects current Port Harcourt district
	rivers.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("GRA" in rivers.minimap.current_district, "MiniMap detects GRA Energy Skyscrapers district")
	rivers.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Mile 1" in rivers.minimap.current_district, "MiniMap detects Mile 1 Bole Market district")
	rivers.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Garrison" in rivers.minimap.current_district, "MiniMap detects Garrison Garden Square district")
	rivers.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Waterlines" in rivers.minimap.current_district, "MiniMap detects Waterlines Motor Park district")

	# Verify Mile 1 idempotent purchases (PH Bole ₦550 + Native Soup ₦500)
	var start_cash: int = rivers.state.cash_naira
	rivers._on_response_selected(&"rivers_mile1_bole", &"stall", &"buy_ph_bole")
	_check(rivers.state.cash_naira == start_cash - 550, "Aunty Tamuno sells PH Bole & Grilled Fish for ₦550")
	rivers._on_response_selected(&"rivers_mile1_bole", &"stall", &"buy_ph_bole")
	_check(rivers.state.cash_naira == start_cash - 550, "PH Bole purchase is idempotent")
	rivers._on_response_selected(&"rivers_mile1_bole", &"stall", &"buy_native_soup")
	_check(rivers.state.cash_naira == start_cash - 1050, "Rivers Native Soup & Garri deducts ₦500")

	# Verify M-key / Nigeria Map toggle & Waterlines direct travel actions
	rivers.open_world_map()
	_check(rivers.world_map.visible and not rivers.minimap.visible, "Opening Nigeria Map inside Rivers hides corner MiniMap")
	rivers.close_world_map()
	_check(not rivers.world_map.visible and rivers.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	rivers._on_response_selected(&"rivers_waterlines_park", &"hub", &"travel_to_imo")
	_check(rivers._pending_action == &"go_imo", "Waterlines Dispatcher queues direct Imo shuttle travel")
	rivers._on_response_selected(&"rivers_waterlines_park", &"hub", &"travel_to_abia")
	_check(rivers._pending_action == &"go_abia", "Waterlines Dispatcher queues direct Abia coach travel")
	rivers._on_response_selected(&"rivers_waterlines_park", &"hub", &"travel_to_abuja")
	_check(rivers._pending_action == &"go_abuja", "Waterlines Dispatcher queues direct FCT Abuja coach travel")
	rivers._on_response_selected(&"rivers_waterlines_park", &"hub", &"travel_to_lagos")
	_check(rivers._pending_action == &"go_lagos", "Waterlines Dispatcher queues direct Lagos coach travel")

	rivers.queue_free()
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
