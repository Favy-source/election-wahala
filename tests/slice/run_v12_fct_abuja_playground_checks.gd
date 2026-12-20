extends SceneTree
## Automated verification suite for v12:
## - NigeriaStatesCatalog: 2 live flagship states (#1 Lagos, #2 FCT Abuja) out of 37
## - NigeriaWorldMap UI: FCT Abuja unlocks Drop button and emits res://scenes/states/fct_abuja_playground.tscn
## - Title Screen dynamically displays "2 / 37 Live!" on NigeriaMapButton
## - State #2 FCT Abuja Playground: Aso Rock Monolith, Abuja City Gate Arch, Eagle Civic Square,
##   CBD Federal Skyscrapers, Wuse Kiosk Market, Utako Interstate Park coaches, 2 separate polling venues,
##   6 walking Abuja pedestrians, live CityMiniMap district detection, Wuse ₦400 Kunu/Suya purchase,
##   and M-key Nigeria World Map toggle.

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const AbujaScene := preload("res://scenes/states/fct_abuja_playground.tscn")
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
	_test_catalog_two_live_flagships()
	await _test_world_map_abuja_drop()
	await _test_fct_abuja_playground()
	await _test_title_screen_live_count()

	print("v12 State #2 FCT Abuja playground checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_two_live_flagships() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 2, "At least 2 flagship states are live (#1 Lagos, #2 FCT Abuja)")
	var abuja := Catalog.get_state("fct_abuja")
	_check(String(abuja.status) == "live", "FCT Abuja status is marked live")
	_check(String(abuja.scene_path) == "res://scenes/states/fct_abuja_playground.tscn", "FCT Abuja scene_path points to fct_abuja_playground.tscn")
	_check(int(abuja.build_order) == 2, "FCT Abuja build_order is #2")


func _test_world_map_abuja_drop() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live state count")
	var abuja_btn: Button = map_ui._pin_buttons.get("fct_abuja")
	_check(abuja_btn != null and "★" in abuja_btn.text, "FCT Abuja pin displays ★ Live star badge")

	var launched := ["", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.select_state("fct_abuja")
	_check(not map_ui._drop_btn.disabled, "Selecting FCT Abuja enables Drop button")
	_check("FCT Abuja" in map_ui._drop_btn.text, "Drop button labels FCT Abuja Playground")
	map_ui._on_drop_pressed()
	_check(launched[0] == "fct_abuja" and launched[1] == "res://scenes/states/fct_abuja_playground.tscn", "Drop button emits fct_abuja scene path")

	map_ui.queue_free()
	await process_frame


func _test_fct_abuja_playground() -> void:
	SliceSession.clear()
	var abuja := AbujaScene.instantiate()
	root.add_child(abuja)
	await process_frame
	await process_frame

	_check(abuja.venues.size() == 6, "FCT Abuja Playground defines 6 major districts/venues")
	_check(abuja.minimap != null and abuja.world_map != null, "FCT Abuja mounts live CityMiniMap and NigeriaWorldMap")
	_check(abuja._pedestrians.size() >= 6, "FCT Abuja spawns 6 bustling walking pedestrians")

	var city := abuja.get_node("AbujaCity")
	_check(city.get_node_or_null("AsoRockMonolith") != null, "FCT Abuja renders Aso Rock Granite Monolith landmark")
	_check(city.get_node_or_null("AbujaCityGate") != null, "FCT Abuja renders Abuja City Gate Monument Arch")
	_check(city.get_node_or_null("EagleCivicSquare") != null, "FCT Abuja renders Eagle Civic Square ceremonial pavilion")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "FCT Abuja hosts 2 distinct polling venues (Wuse Zone 3 & Garki Area 11)")

	# Verify CityMiniMap dynamically detects current Abuja district
	abuja.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("CBD" in abuja.minimap.current_district, "MiniMap detects CBD Federal Skyscrapers district")
	abuja.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Wuse" in abuja.minimap.current_district, "MiniMap detects Wuse Kiosk Market district")
	abuja.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Eagle" in abuja.minimap.current_district, "MiniMap detects Eagle Civic Square district")
	abuja.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Utako" in abuja.minimap.current_district, "MiniMap detects Utako Interstate Park district")

	# Verify Wuse Kunu Zaki & Suya purchase is idempotent and deducts ₦400
	var start_cash: int = abuja.state.cash_naira
	abuja._on_response_selected(&"abuja_wuse_trader", &"stall", &"buy_kunu_suya")
	_check(abuja.state.cash_naira == start_cash - 400, "Alhaja Halima sells Kunu Zaki & Suya for ₦400")
	abuja._on_response_selected(&"abuja_wuse_trader", &"stall", &"buy_kunu_suya")
	_check(abuja.state.cash_naira == start_cash - 400, "Wuse purchase transaction is idempotent")

	# Verify M-key / Nigeria Map toggle & Utako direct Lagos travel action
	abuja.open_world_map()
	_check(abuja.world_map.visible and not abuja.minimap.visible, "Opening Nigeria Map inside Abuja hides corner MiniMap")
	abuja.close_world_map()
	_check(not abuja.world_map.visible and abuja.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	abuja._on_response_selected(&"abuja_utako_park", &"hub", &"travel_to_lagos")
	_check(abuja._pending_action == &"go_lagos", "Utako Park Dispatcher queues direct Lagos interstate travel")

	abuja.queue_free()
	await process_frame


func _test_title_screen_live_count() -> void:
	SliceSession.clear()
	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	var btn: Button = slice.get_node("UILayer/SliceUI").get_node("%NigeriaMapButton")
	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in btn.text, "Title Screen NigeriaMapButton dynamically shows live state count")
	slice.queue_free()
	await process_frame
