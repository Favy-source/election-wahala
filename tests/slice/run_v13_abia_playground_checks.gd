extends SceneTree
## Automated verification suite for v13:
## - NigeriaStatesCatalog: 3 live flagship states (#1 Lagos, #2 FCT Abuja, #3 Abia) out of 37
## - NigeriaWorldMap UI: Abia unlocks Drop button and emits res://scenes/states/abia_playground.tscn
## - Title Screen dynamically displays live state count (>= 3 / 37)
## - State #3 Abia Playground: Umuahia Golden Tower, Abia Welcome Gate, 10 Ariaria kiosks,
##   2 distinct polling venues, 6 walking Abia pedestrians, CityMiniMap district detection,
##   idempotent Ariaria Made-in-Aba sandals (₦500) & Abacha (₦350) purchases, and 3-state travel.

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const AbiaScene := preload("res://scenes/states/abia_playground.tscn")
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
	_test_catalog_abia_live()
	await _test_world_map_abia_drop()
	await _test_abia_playground()
	await _test_title_screen_live_count()

	print("v13 State #3 Abia playground checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_abia_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 3, "At least 3 flagship states are live (#1 Lagos, #2 FCT Abuja, #3 Abia)")
	var abia := Catalog.get_state("abia")
	_check(String(abia.status) == "live", "Abia status is marked live")
	_check(String(abia.scene_path) == "res://scenes/states/abia_playground.tscn", "Abia scene_path points to abia_playground.tscn")
	_check(int(abia.build_order) == 3, "Abia build_order is #3")


func _test_world_map_abia_drop() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live state count (%s)" % expected_live)
	var abia_btn: Button = map_ui._pin_buttons.get("abia")
	_check(abia_btn != null and "★" in abia_btn.text, "Abia pin displays ★ Live star badge")

	var launched := ["", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.select_state("abia")
	_check(not map_ui._drop_btn.disabled, "Selecting Abia enables Drop button")
	_check("Abia" in map_ui._drop_btn.text, "Drop button labels Abia Playground")
	map_ui._on_drop_pressed()
	_check(launched[0] == "abia" and launched[1] == "res://scenes/states/abia_playground.tscn", "Drop button emits abia scene path")

	map_ui.queue_free()
	await process_frame


func _test_abia_playground() -> void:
	SliceSession.clear()
	var abia := AbiaScene.instantiate()
	root.add_child(abia)
	await process_frame
	await process_frame

	_check(abia.venues.size() == 6, "Abia Playground defines 6 major districts/venues")
	_check(abia.minimap != null and abia.world_map != null, "Abia mounts live CityMiniMap and NigeriaWorldMap")
	_check(abia._pedestrians.size() >= 6, "Abia spawns 6 bustling walking pedestrians")
	_check(abia._kiosk_count == 10, "Ariaria Market Quarter spawns 10 bustling leather & trade kiosks")

	var city := abia.get_node("AbiaCity")
	_check(city.get_node_or_null("UmuahiaGoldenTower") != null, "Abia renders Umuahia Golden Tower centerpiece")
	_check(city.get_node_or_null("AbiaWelcomeGate") != null, "Abia renders Abia Welcome Gateway Arch")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Abia hosts 2 distinct polling venues (Aba North & Umuahia)")

	# Verify CityMiniMap dynamically detects current Abia district
	abia.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Enyimba" in abia.minimap.current_district, "MiniMap detects Enyimba Commercial Towers district")
	abia.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Ariaria" in abia.minimap.current_district, "MiniMap detects Ariaria Kiosk Market district")
	abia.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Umuahia" in abia.minimap.current_district, "MiniMap detects Umuahia Golden Tower district")
	abia.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Osisioma" in abia.minimap.current_district, "MiniMap detects Osisioma Motor Park district")

	# Verify Ariaria idempotent transactions (Made-in-Aba sandals ₦500 + Abacha ₦350)
	var start_cash: int = abia.state.cash_naira
	abia._on_response_selected(&"abia_ariaria_artisan", &"stall", &"buy_aba_sandals")
	_check(abia.state.cash_naira == start_cash - 500, "Mazi Chukwudi sells Made-in-Aba sandals for ₦500")
	abia._on_response_selected(&"abia_ariaria_artisan", &"stall", &"buy_aba_sandals")
	_check(abia.state.cash_naira == start_cash - 500, "Sandals purchase is idempotent")
	abia._on_response_selected(&"abia_ariaria_artisan", &"stall", &"buy_abacha_drink")
	_check(abia.state.cash_naira == start_cash - 850, "Ariaria Abacha & drink deducts ₦350")

	# Verify M-key / Nigeria Map toggle & Osisioma direct travel actions
	abia.open_world_map()
	_check(abia.world_map.visible and not abia.minimap.visible, "Opening Nigeria Map inside Abia hides corner MiniMap")
	abia.close_world_map()
	_check(not abia.world_map.visible and abia.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	abia._on_response_selected(&"abia_osisioma_park", &"hub", &"travel_to_lagos")
	_check(abia._pending_action == &"go_lagos", "Osisioma Park Dispatcher queues direct Lagos coach travel")
	abia._on_response_selected(&"abia_osisioma_park", &"hub", &"travel_to_abuja")
	_check(abia._pending_action == &"go_abuja", "Osisioma Park Dispatcher queues direct FCT Abuja coach travel")

	abia.queue_free()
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
