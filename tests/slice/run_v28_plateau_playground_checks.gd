extends SceneTree
## Automated verification suite for v28 (State #16: Plateau — "Home of Peace & Tourism", Jos).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const PlateauScene := preload("res://scenes/states/plateau_playground.tscn")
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
	_test_catalog_plateau_live()
	await _test_world_map_plateau_drop_and_mp()
	await _test_plateau_solo_playground()
	await _test_plateau_multiplayer_arena()
	await _test_title_screen_live_count()

	print("v28 State #16 Plateau (Jos Highlands) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_catalog_plateau_live() -> void:
	var live := Catalog.get_live_states()
	_check(live.size() >= 16, "At least 16 flagship states are live (#1..#16)")
	var pl := Catalog.get_state("plateau")
	_check(String(pl.status) == "live", "Plateau status is marked live")
	_check(int(pl.build_order) == 16, "Plateau build_order is #16")
	_check(String(pl.scene_path) == "res://scenes/states/plateau_playground.tscn", "Plateau scene_path points to plateau_playground.tscn")


func _test_world_map_plateau_drop_and_mp() -> void:
	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame

	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in map_ui._progress_label.text, "NigeriaWorldMap progress banner matches live count (%s)" % expected_live)
	var btn: Button = map_ui._pin_buttons.get("plateau")
	_check(btn != null and "★" in btn.text, "Plateau pin displays ★ Live star badge")

	var launched := ["", "", ""]
	map_ui.state_launch_requested.connect(func(sid: String, path: String) -> void:
		launched[0] = sid
		launched[1] = path
	)
	map_ui.multiplayer_launch_requested.connect(func(sid: String) -> void:
		launched[2] = sid
	)
	map_ui.select_state("plateau")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Selecting Plateau enables Solo & Multiplayer buttons")
	map_ui._on_drop_pressed()
	map_ui._on_mp_drop_pressed()
	_check(launched[0] == "plateau" and launched[1] == "res://scenes/states/plateau_playground.tscn", "Solo Drop emits plateau scene path")
	_check(launched[2] == "plateau" and SliceSession.multiplayer_state_id == "plateau", "Multiplayer Drop hands off plateau state_id")

	map_ui.queue_free()
	await process_frame


func _test_plateau_solo_playground() -> void:
	SliceSession.clear()
	var pl := PlateauScene.instantiate()
	root.add_child(pl)
	await process_frame
	await process_frame

	_check(pl.venues.size() == 6, "Plateau Playground defines 6 major Jos districts/venues")
	_check(pl.minimap != null and pl.world_map != null, "Plateau mounts live CityMiniMap and NigeriaWorldMap")
	_check(pl._pedestrians.size() >= 6, "Plateau spawns 6 bustling walking citizens")
	_check(pl._kiosk_count == 10, "Terminus Highland Market spawns 10 bustling stalls")

	var city := pl.get_node("PlateauCity")
	_check(city.get_node_or_null("JosGraniteHighlands") != null, "Plateau renders Jos Granite Highlands / Shere Hills")
	_check(city.get_node_or_null("JosCivicSquare") != null, "Plateau renders Jos Highland Civic Square")
	_check(city.get_node_or_null("PlateauWelcomeGate") != null, "Plateau renders Plateau Welcome Gate")

	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Plateau hosts 2 distinct Jos polling venues")

	pl.minimap.update_player(Vector3(-42.0, 1.0, -38.0), 0.0)
	_check("Terminus Commercial" in pl.minimap.current_district, "MiniMap detects Terminus Commercial Hub")
	pl.minimap.update_player(Vector3(-38.0, 1.0, 34.0), 0.0)
	_check("Terminus Highland Market" in pl.minimap.current_district, "MiniMap detects Terminus Highland Market")
	pl.minimap.update_player(Vector3(0.0, 1.0, 0.0), 0.0)
	_check("Jos Highland Civic Square" in pl.minimap.current_district, "MiniMap detects Jos Highland Civic Square")
	pl.minimap.update_player(Vector3(44.0, 1.0, 4.0), 0.0)
	_check("Bukuru" in pl.minimap.current_district, "MiniMap detects Terminus / Bukuru Park")

	var start_cash: int = pl.state.cash_naira
	pl._on_response_selected(&"plateau_terminus_market", &"stall", &"buy_jos_berries")
	_check(pl.state.cash_naira == start_cash - 450, "Nankyer sells Jos Strawberries & Apples for ₦450")
	pl._on_response_selected(&"plateau_terminus_market", &"stall", &"buy_jos_berries")
	_check(pl.state.cash_naira == start_cash - 450, "Strawberries purchase is idempotent")
	pl._on_response_selected(&"plateau_terminus_market", &"stall", &"buy_jos_potato_suya")
	_check(pl.state.cash_naira == start_cash - 950, "Jos Suya & Irish Potato basket deducts ₦500")

	pl._on_response_selected(&"plateau_terminus_park", &"hub", &"travel_to_abuja")
	_check(pl._pending_action == &"go_abuja", "Terminus Park queues direct FCT Abuja coach travel")
	pl._on_response_selected(&"plateau_terminus_park", &"hub", &"travel_to_kaduna")
	_check(pl._pending_action == &"go_kaduna", "Terminus Park queues direct Kaduna coach travel")

	pl.queue_free()
	await process_frame


func _test_plateau_multiplayer_arena() -> void:
	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("plateau")
	await process_frame
	_check(String(info.get("state_id", "")) == "plateau", "MultiplayerStateArena loads Plateau live")
	_check(arena.get_landmark_node("JosGraniteHighlands") != null and arena.get_landmark_node("JosCivicSquare") != null, "Multiplayer Plateau Arena renders Jos Granite Highlands & Civic Square")
	_check(arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Plateau Arena spawns Voting Booths, Rally Podium & Plateau Riders Bus")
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
