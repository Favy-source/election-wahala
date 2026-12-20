extends SceneTree
## Automated verification suite for v19 (State #7: Oyo State — Ibadan):
## - NigeriaStatesCatalog: >= 7 live flagship states (#1..#7) with Oyo live
## - NigeriaWorldMap UI: Oyo unlocks both Solo Drop & Play Live Multiplayer buttons
## - Title Screen dynamically displays live state count (>= 7 / 37)
## - State #7 Oyo Playground: Cocoa House Tower 1965, Mapo Hall Square, Oyo Welcome Gate,
##   10 Bodija kiosks, 2 distinct polling venues, 6 pedestrians, CityMiniMap district detection,
##   idempotent Amala (₦450) & Aso-Oke Cap (₦600) purchases, and interstate travel actions.
## - MultiplayerStateArena: dynamically loads Oyo with Cocoa House, Mapo Hall, 3 activity zones,
##   and shared drivable Ibadan Pace Setter Express Bus!

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OyoScene := preload("res://scenes/states/oyo_playground.tscn")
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
	_test_catalog_oyo_live()
	await _test_world_map_oyo_drop_and_mp()
	await _test_oyo_solo_playground()
	await _test_oyo_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v19 State #7 Oyo (Ibadan) playground checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_oyo_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 7, "At least 7 flagship states are live (#1..#7)")
	var oyo := Catalog.get_state("oyo")
	_check(String(oyo.status) == "live", "Oyo status is marked live")
	_check(String(oyo.scene_path) == "res://scenes/states/oyo_playground.tscn", "Oyo scene_path points to oyo_playground.tscn")
	_check(int(oyo.build_order) == 7, "Oyo build_order is #7")


func _test_world_map_oyo_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var oyo_btn: Button = map_ui._pin_buttons.get("oyo")
	_check(oyo_btn != null and "★" in oyo_btn.text, "Oyo pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("oyo")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Oyo enables both Solo Drop and Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "oyo" and launched[1] == "res://scenes/states/oyo_playground.tscn", "Solo Drop emits oyo scene path")
	_check(launched[2] == "oyo" and SliceSession.multiplayer_state_id == "oyo", "Multiplayer Drop hands off oyo state_id")

	map_ui.queue_free()
	await process_frame


func _test_oyo_solo_playground() -> void:
	SliceSession.clear()
	var oyo := OyoScene.instantiate()
	root.add_child(oyo)
	await process_frame
	await process_frame

	_check(oyo.venues.size() == 6, "Oyo Playground defines 6 major Ibadan districts/venues")
	_check(oyo.minimap != null and oyo.world_map != null, "Oyo mounts live CityMiniMap and NigeriaWorldMap")
	_check(oyo._pedestrians.size() >= 6, "Oyo spawns 6 bustling walking Ibadan citizens")
	_check(oyo._kiosk_count == 10, "Bodija Market Quarter spawns 10 bustling stalls")

	var city := oyo.get_node("OyoCity")
	_check(city.get_node_or_null("CocoaHouseTower") != null, "Oyo renders Cocoa House Tower (1965) landmark")
	_check(city.get_node_or_null("MapoHallSquare") != null, "Oyo renders Mapo Hall Square centerpiece")
	_check(city.get_node_or_null("OyoWelcomeGate") != null, "Oyo renders Oyo Welcome Gateway Arch")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Oyo hosts 2 distinct polling venues (Bodija Estate & Dugbe)")

	oyo.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Cocoa House" in oyo.minimap.current_district, "MiniMap detects Cocoa House & Dugbe CBD district")
	oyo.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Bodija" in oyo.minimap.current_district, "MiniMap detects Bodija Kiosk Market district")
	oyo.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Mapo" in oyo.minimap.current_district, "MiniMap detects Mapo Hall Square district")
	oyo.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Iwo Road" in oyo.minimap.current_district, "MiniMap detects Iwo Road Motor Park district")

	var start_cash: int = oyo.state.cash_naira
	oyo._on_response_selected(&"oyo_bodija_amala", &"stall", &"buy_amala_ewedu")
	_check(oyo.state.cash_naira == start_cash - 450, "Iya Alabi serves Amala & Ewedu for ₦450")
	oyo._on_response_selected(&"oyo_bodija_amala", &"stall", &"buy_amala_ewedu")
	_check(oyo.state.cash_naira == start_cash - 450, "Amala purchase is idempotent")
	oyo._on_response_selected(&"oyo_bodija_amala", &"stall", &"buy_asooke_cap")
	_check(oyo.state.cash_naira == start_cash - 1050, "Ibadan Aso-Oke Fila cap deducts ₦600")

	oyo.open_world_map()
	_check(oyo.world_map.visible and not oyo.minimap.visible, "Opening Nigeria Map inside Oyo hides corner MiniMap")
	oyo.close_world_map()
	_check(not oyo.world_map.visible and oyo.minimap.visible, "Closing Nigeria Map restores corner MiniMap")

	oyo._on_response_selected(&"oyo_iworoad_park", &"hub", &"travel_to_lagos")
	_check(oyo._pending_action == &"go_lagos", "Iwo Road Dispatcher queues direct Lagos coach travel")
	oyo._on_response_selected(&"oyo_iworoad_park", &"hub", &"travel_to_abuja")
	_check(oyo._pending_action == &"go_abuja", "Iwo Road Dispatcher queues direct FCT Abuja coach travel")
	oyo._on_response_selected(&"oyo_iworoad_park", &"hub", &"travel_to_kano")
	_check(oyo._pending_action == &"go_kano", "Iwo Road Dispatcher queues direct Kano coach travel")

	oyo.queue_free()
	await process_frame


func _test_oyo_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("oyo")
	await process_frame
	_check(String(info.get("state_id", "")) == "oyo", "MultiplayerStateArena loads Oyo (Ibadan) live")
	_check(arena.get_landmark_node("CocoaHouseTower") != null and arena.get_landmark_node("MapoHallSquare") != null, "Multiplayer Oyo Arena renders Cocoa House & Mapo Hall")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Oyo Arena spawns Voting Booths, Rally Podium & Ibadan Express Bus")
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
