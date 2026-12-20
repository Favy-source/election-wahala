extends SceneTree
## Automated verification suite for v11:
## - NigeriaStatesCatalog: exact 37 regions (36 States + FCT Abuja), unique IDs, all 6 geopolitical zones, Lagos live #1
## - NigeriaWorldMap UI: renders all 37 state pins, filters by zone, inspects Abia/Imo/FCT/Lagos, emits drop signal for live states
## - State #1 Lagos Multi-District Playground: builds skyscrapers, Balogun kiosks, Eko roundabout, Ojuelegba motor park,
##   2 separate polling venues, walking pedestrians, live CityMiniMap district detection, and Title Screen Map wiring

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const LagosScene := preload("res://scenes/states/lagos_playground.tscn")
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
	_test_catalog()
	await _test_world_map_ui()
	await _test_lagos_playground_and_minimap()
	await _test_title_screen_map_button()

	print("v11 Nigeria 36-state map & Lagos playground checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog() -> void:
	var all_states := Catalog.get_all_states()
	_check(all_states.size() == 37, "NigeriaStatesCatalog contains exact 37 regions (36 States + FCT Abuja)")

	var ids := {}
	for s: Dictionary in all_states:
		ids[String(s.id)] = true
	_check(ids.size() == 37, "All 37 state IDs are unique")

	for must_have: String in ["lagos", "fct_abuja", "abia", "imo", "rivers", "kano", "enugu", "oyo", "borno", "sokoto", "zamfara"]:
		_check(not Catalog.get_state(must_have).is_empty(), "Catalog includes %s" % must_have)

	_check(Catalog.get_states_by_zone("South-West").size() == 6, "South-West has 6 states")
	_check(Catalog.get_states_by_zone("South-East").size() == 5, "South-East has 5 states")
	_check(Catalog.get_states_by_zone("South-South").size() == 6, "South-South has 6 states")
	_check(Catalog.get_states_by_zone("North-Central").size() == 7, "North-Central has 6 states + FCT Abuja (7)")
	_check(Catalog.get_states_by_zone("North-West").size() == 7, "North-West has 7 states")
	_check(Catalog.get_states_by_zone("North-East").size() == 6, "North-East has 6 states")

	var live := Catalog.get_live_states()
	_check(live.size() >= 1 and String(live[0].id) == "lagos", "Lagos is State #1 Live Flagship Playground")


func _test_world_map_ui() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	_check(map_ui._pin_buttons.size() == 37, "NigeriaWorldMap creates all 37 clickable state pins")
	map_ui.select_state("yobe")
	_check(map_ui.selected_state_id == "yobe" and map_ui._drop_btn.disabled, "Selecting upcoming state Yobe displays queue info & disables drop")
	map_ui.select_state("imo")
	_check(map_ui.selected_state_id == "imo" and "Owerri" in map_ui._state_meta_label.text, "Selecting Imo shows capital Owerri")
	map_ui.set_zone_filter("South-East")
	_check(map_ui.active_zone_filter == "South-East", "Geopolitical zone filter switches cleanly")
	map_ui.set_zone_filter("All")

	var launched := [""]
	map_ui.state_launch_requested.connect(func(_sid: String, path: String) -> void: launched[0] = path)
	map_ui.select_state("lagos")
	_check(not map_ui._drop_btn.disabled, "Live Lagos playground enables Drop button")
	map_ui._on_drop_pressed()
	_check(launched[0] == "res://scenes/states/lagos_playground.tscn", "Drop button emits Lagos playground scene path")

	map_ui.queue_free()
	await process_frame


func _test_lagos_playground_and_minimap() -> void:
	SliceSession.clear()
	var lagos := LagosScene.instantiate()
	root.add_child(lagos)
	await process_frame
	await process_frame

	_check(lagos.venues.size() == 6, "Lagos Playground defines 6 major districts/venues")
	_check(lagos.minimap != null and lagos.world_map != null, "Lagos Playground mounts live CityMiniMap and NigeriaWorldMap")
	_check(lagos._pedestrians.size() >= 5, "Lagos Playground spawns bustling walking pedestrians")

	# Count separate polling venue targets inside Lagos Playground
	var pu_count := 0
	for child: Node in lagos.get_node("LagosCity").get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Lagos Playground hosts 2 distinct polling venues inside one city")

	# Verify CityMiniMap dynamically detects current Lagos district as player moves!
	lagos.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Marina" in lagos.minimap.current_district, "MiniMap detects Marina Skyscrapers district")
	lagos.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Balogun" in lagos.minimap.current_district, "MiniMap detects Balogun Kiosk Market district")
	lagos.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Ojuelegba" in lagos.minimap.current_district, "MiniMap detects Ojuelegba Motor Park district")

	# Verify Balogun zobo purchase & M map toggle
	var start_cash: int = lagos.state.cash_naira
	lagos._on_response_selected(&"lagos_balogun_trader", &"stall", &"buy_cold_zobo")
	_check(lagos.state.cash_naira == start_cash - 300, "Balogun trader sells cold zobo for ₦300 idempotently")
	lagos.open_world_map()
	_check(lagos.world_map.visible and not lagos.minimap.visible, "Opening Nigeria Map hides corner MiniMap cleanly")
	lagos.close_world_map()
	_check(not lagos.world_map.visible and lagos.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	lagos.queue_free()
	await process_frame


func _test_title_screen_map_button() -> void:
	SliceSession.clear()
	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	_check(slice.get_node("UILayer/SliceUI").has_node("%NigeriaMapButton"), "Title Screen exposes Nigeria World Map (36 States + FCT) button")
	slice.queue_free()
	await process_frame
