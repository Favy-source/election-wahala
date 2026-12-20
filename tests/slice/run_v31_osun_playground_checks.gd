extends SceneTree
## Automated verification suite for v31 (State #19: Osun — Osogbo, OVER HALFWAY 19 / 37 LIVE!).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const OsunScene := preload("res://scenes/states/osun_playground.tscn")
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
	var live := Catalog.get_live_states()
	_check(live.size() >= 19, "HALFWAY PASSED! At least 19 / 37 Nigerian regions are live!")
	var osun := Catalog.get_state("osun")
	_check(String(osun.status) == "live" and int(osun.build_order) == 19, "Osun is live at build_order #19")

	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame
	var btn: Button = map_ui._pin_buttons.get("osun")
	_check(btn != null and "★" in btn.text, "Osun pin shows ★ Live badge")
	map_ui.select_state("osun")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Osun enables Solo & Multiplayer")
	map_ui.queue_free()
	await process_frame

	SliceSession.clear()
	var o := OsunScene.instantiate()
	root.add_child(o)
	await process_frame
	await process_frame
	_check(o.venues.size() == 6 and o._kiosk_count == 10 and o._pedestrians.size() >= 6, "Osun mounts 6 venues, 10 Oja Oba stalls & 6 citizens")
	var city := o.get_node("OsunCity")
	_check(city.get_node_or_null("OsunSacredGroveEdge") != null and city.get_node_or_null("OlaiyaHeritageSquare") != null and city.get_node_or_null("OsunVirtueGate") != null, "Osun renders Sacred Grove Edge, Olaiya Square & Virtue Gate")
	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Osun hosts 2 distinct Osogbo polling venues")
	var start_cash: int = o.state.cash_naira
	o._on_response_selected(&"osun_oja_oba_market", &"stall", &"buy_osogbo_batik")
	_check(o.state.cash_naira == start_cash - 500, "Yeye Nike sells Osogbo Batik Print for ₦500")
	o._on_response_selected(&"osun_oja_oba_market", &"stall", &"buy_osogbo_batik")
	_check(o.state.cash_naira == start_cash - 500, "Osogbo Batik purchase is idempotent")
	o._on_response_selected(&"osun_oja_oba_market", &"stall", &"buy_iyan_egusi")
	_check(o.state.cash_naira == start_cash - 950, "Iyan & Egusi deducts ₦450")
	o._on_response_selected(&"osun_old_garage_park", &"hub", &"travel_to_oyo")
	_check(o._pending_action == &"go_oyo", "Old Garage Park queues direct Oyo shuttle")
	o.queue_free()
	await process_frame

	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("osun")
	await process_frame
	_check(String(info.get("state_id", "")) == "osun" and arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Osun Arena loads with Voting, Rally & Virtue Express Bus")
	arena.queue_free()
	await process_frame

	SliceSession.clear()
	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	var title_btn: Button = slice.get_node("UILayer/SliceUI").get_node("%NigeriaMapButton")
	var expected_live := "%d / 37" % Catalog.get_live_states().size()
	_check(expected_live in title_btn.text, "Title Screen dynamically shows %s Live!" % expected_live)
	slice.queue_free()
	await process_frame

	print("v31 State #19 Osun (Osogbo — Halfway!) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
