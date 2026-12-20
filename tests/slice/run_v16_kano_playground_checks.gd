extends SceneTree
## Automated verification suite for v16:
## - NigeriaStatesCatalog: >= 6 live flagship states (#1 Lagos, #2 FCT Abuja, #3 Abia, #4 Imo, #5 Rivers, #6 Kano)
## - NigeriaWorldMap UI: Kano unlocks Drop button and emits res://scenes/states/kano_playground.tscn
## - Title Screen dynamically displays live state count (>= 6 / 37)
## - State #6 Kano Playground: Ancient Kofar Terracotta City Gate, Kofar Nassarawa Square,
##   10 Kurmi/Sabon Gari kiosks, 2 distinct polling venues, 6 pedestrians, CityMiniMap district detection,
##   idempotent Kilishi/Fura (₦450) & Kofar Mata Indigo Cap (₦550) purchases, and 6-state interstate travel.

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const KanoScene := preload("res://scenes/states/kano_playground.tscn")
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
	_test_catalog_kano_live()
	await _test_world_map_kano_drop()
	await _test_kano_playground()
	await _test_title_screen_live_count()

	print("v16 State #6 Kano playground checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_kano_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 6, "All 6 flagship spine states are live (#1..#6)")
	var kano := Catalog.get_state("kano")
	_check(String(kano.status) == "live", "Kano status is marked live")
	_check(String(kano.scene_path) == "res://scenes/states/kano_playground.tscn", "Kano scene_path points to kano_playground.tscn")
	_check(int(kano.build_order) == 6, "Kano build_order is #6")


func _test_world_map_kano_drop() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var kano_btn: Button = map_ui._pin_buttons.get("kano")
	_check(kano_btn != null and "★" in kano_btn.text, "Kano pin displays ★ Live star badge")

	var launched := ["", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.select_state("kano")
	_check(not map_ui._drop_btn.disabled, "Selecting Kano enables Drop button")
	_check("Kano" in map_ui._drop_btn.text, "Drop button labels Kano Playground")
	map_ui._on_drop_pressed()
	_check(launched[0] == "kano" and launched[1] == "res://scenes/states/kano_playground.tscn", "Drop button emits kano scene path")

	map_ui.queue_free()
	await process_frame


func _test_kano_playground() -> void:
	SliceSession.clear()
	var kano := KanoScene.instantiate()
	root.add_child(kano)
	await process_frame
	await process_frame

	_check(kano.venues.size() == 6, "Kano Playground defines 6 major districts/venues")
	_check(kano.minimap != null and kano.world_map != null, "Kano mounts live CityMiniMap and NigeriaWorldMap")
	_check(kano._pedestrians.size() >= 6, "Kano spawns 6 bustling walking pedestrians")
	_check(kano._kiosk_count == 10, "Kurmi & Sabon Gari Market Quarter spawns 10 bustling stalls")

	var city := kano.get_node("KanoCity")
	_check(city.get_node_or_null("KofarTerracottaGate") != null, "Kano renders Ancient Kofar Terracotta City Gate")
	_check(city.get_node_or_null("KofarNassarawaSquare") != null, "Kano renders Kofar Nassarawa Heritage Square")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Kano hosts 2 distinct polling venues (Nassarawa GRA & Sabon Gari)")

	# Verify CityMiniMap dynamically detects current Kano district
	kano.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Bompai" in kano.minimap.current_district, "MiniMap detects Bompai Commercial Towers district")
	kano.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Kurmi" in kano.minimap.current_district, "MiniMap detects Kurmi & Sabon Gari Market district")
	kano.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Kofar" in kano.minimap.current_district, "MiniMap detects Kofar Nassarawa Square district")
	kano.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Naibawa" in kano.minimap.current_district, "MiniMap detects Naibawa Motor Park district")

	# Verify Kurmi idempotent purchases (Kilishi/Fura ₦450 + Indigo Cap ₦550)
	var start_cash: int = kano.state.cash_naira
	kano._on_response_selected(&"kano_kurmi_trader", &"stall", &"buy_kilishi_fura")
	_check(kano.state.cash_naira == start_cash - 450, "Mallam Sani sells Kilishi & Fura da Nono for ₦450")
	kano._on_response_selected(&"kano_kurmi_trader", &"stall", &"buy_kilishi_fura")
	_check(kano.state.cash_naira == start_cash - 450, "Kilishi & Fura purchase is idempotent")
	kano._on_response_selected(&"kano_kurmi_trader", &"stall", &"buy_indigo_cap")
	_check(kano.state.cash_naira == start_cash - 1000, "Kofar Mata Indigo Cap deducts ₦550")

	# Verify M-key / Nigeria Map toggle & Naibawa direct travel actions across the 6-state spine
	kano.open_world_map()
	_check(kano.world_map.visible and not kano.minimap.visible, "Opening Nigeria Map inside Kano hides corner MiniMap")
	kano.close_world_map()
	_check(not kano.world_map.visible and kano.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	kano._on_response_selected(&"kano_naibawa_park", &"hub", &"travel_to_abuja")
	_check(kano._pending_action == &"go_abuja", "Naibawa Dispatcher queues direct FCT Abuja coach travel")
	kano._on_response_selected(&"kano_naibawa_park", &"hub", &"travel_to_lagos")
	_check(kano._pending_action == &"go_lagos", "Naibawa Dispatcher queues direct Lagos coach travel")
	kano._on_response_selected(&"kano_naibawa_park", &"hub", &"travel_to_rivers")
	_check(kano._pending_action == &"go_rivers", "Naibawa Dispatcher queues direct Rivers coach travel")
	kano._on_response_selected(&"kano_naibawa_park", &"hub", &"travel_to_abia")
	_check(kano._pending_action == &"go_abia", "Naibawa Dispatcher queues direct Abia coach travel")
	kano._on_response_selected(&"kano_naibawa_park", &"hub", &"travel_to_imo")
	_check(kano._pending_action == &"go_imo", "Naibawa Dispatcher queues direct Imo coach travel")

	kano.queue_free()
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
