extends SceneTree
## Automated verification suite for v14:
## - NigeriaStatesCatalog: >= 4 live flagship states (#1 Lagos, #2 FCT Abuja, #3 Abia, #4 Imo) out of 37
## - NigeriaWorldMap UI: Imo unlocks Drop button and emits res://scenes/states/imo_playground.tscn
## - Title Screen dynamically displays live state count (>= 4 / 37)
## - State #4 Imo Playground: Assumpta Square Pavilion, Imo Welcome Gate, 9 Relief Market kiosks,
##   2 distinct polling venues, 6 walking Owerri pedestrians, CityMiniMap district detection,
##   idempotent Ofe Owerri (₦600) & Nkwobi (₦450) purchases, and 4-state interstate travel actions.

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const ImoScene := preload("res://scenes/states/imo_playground.tscn")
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
	_test_catalog_imo_live()
	await _test_world_map_imo_drop()
	await _test_imo_playground()
	await _test_title_screen_live_count()

	print("v14 State #4 Imo playground checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_imo_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 4, "At least 4 flagship states are live (#1 Lagos, #2 FCT Abuja, #3 Abia, #4 Imo)")
	var imo := Catalog.get_state("imo")
	_check(String(imo.status) == "live", "Imo status is marked live")
	_check(String(imo.scene_path) == "res://scenes/states/imo_playground.tscn", "Imo scene_path points to imo_playground.tscn")
	_check(int(imo.build_order) == 4, "Imo build_order is #4")


func _test_world_map_imo_drop() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var imo_btn: Button = map_ui._pin_buttons.get("imo")
	_check(imo_btn != null and "★" in imo_btn.text, "Imo pin displays ★ Live star badge")

	var launched := ["", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.select_state("imo")
	_check(not map_ui._drop_btn.disabled, "Selecting Imo enables Drop button")
	_check("Imo" in map_ui._drop_btn.text, "Drop button labels Imo Playground")
	map_ui._on_drop_pressed()
	_check(launched[0] == "imo" and launched[1] == "res://scenes/states/imo_playground.tscn", "Drop button emits imo scene path")

	map_ui.queue_free()
	await process_frame


func _test_imo_playground() -> void:
	SliceSession.clear()
	var imo := ImoScene.instantiate()
	root.add_child(imo)
	await process_frame
	await process_frame

	_check(imo.venues.size() == 6, "Imo Playground defines 6 major districts/venues")
	_check(imo.minimap != null and imo.world_map != null, "Imo mounts live CityMiniMap and NigeriaWorldMap")
	_check(imo._pedestrians.size() >= 6, "Imo spawns 6 bustling walking pedestrians")
	_check(imo._kiosk_count == 9, "Relief Market Quarter spawns 9 bustling stalls")

	var city := imo.get_node("ImoCity")
	_check(city.get_node_or_null("AssumptaSquare") != null, "Imo renders Assumpta Square ceremonial pavilion")
	_check(city.get_node_or_null("ImoWelcomeGate") != null, "Imo renders Imo Welcome Gateway Arch")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Imo hosts 2 distinct polling venues (Owerri Municipal & Ikenegbu)")

	# Verify CityMiniMap dynamically detects current Owerri district
	imo.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Owerri Hospitality" in imo.minimap.current_district, "MiniMap detects New Owerri Hospitality district")
	imo.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Relief" in imo.minimap.current_district, "MiniMap detects Relief Kiosk Market district")
	imo.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Assumpta" in imo.minimap.current_district, "MiniMap detects Assumpta Square district")
	imo.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Owerri Motor Park" in imo.minimap.current_district, "MiniMap detects Owerri Motor Park district")

	# Verify Relief Market idempotent purchases (Ofe Owerri ₦600 + Nkwobi ₦450)
	var start_cash: int = imo.state.cash_naira
	imo._on_response_selected(&"imo_relief_kitchen", &"stall", &"buy_ofe_owerri")
	_check(imo.state.cash_naira == start_cash - 600, "Lolo Adaeze serves Ofe Owerri & palm wine for ₦600")
	imo._on_response_selected(&"imo_relief_kitchen", &"stall", &"buy_ofe_owerri")
	_check(imo.state.cash_naira == start_cash - 600, "Ofe Owerri purchase is idempotent")
	imo._on_response_selected(&"imo_relief_kitchen", &"stall", &"buy_nkwobi_drink")
	_check(imo.state.cash_naira == start_cash - 1050, "Nkwobi & drink deducts ₦450")

	# Verify M-key / Nigeria Map toggle & Owerri direct travel actions
	imo.open_world_map()
	_check(imo.world_map.visible and not imo.minimap.visible, "Opening Nigeria Map inside Imo hides corner MiniMap")
	imo.close_world_map()
	_check(not imo.world_map.visible and imo.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	imo._on_response_selected(&"imo_owerri_park", &"hub", &"travel_to_abia")
	_check(imo._pending_action == &"go_abia", "Owerri Park Dispatcher queues direct Abia shuttle travel")
	imo._on_response_selected(&"imo_owerri_park", &"hub", &"travel_to_abuja")
	_check(imo._pending_action == &"go_abuja", "Owerri Park Dispatcher queues direct FCT Abuja coach travel")
	imo._on_response_selected(&"imo_owerri_park", &"hub", &"travel_to_lagos")
	_check(imo._pending_action == &"go_lagos", "Owerri Park Dispatcher queues direct Lagos coach travel")

	imo.queue_free()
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
