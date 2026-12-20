extends SceneTree
## Automated verification suite for v30 (State #18: Kwara — Ilorin State of Harmony).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const KwaraScene := preload("res://scenes/states/kwara_playground.tscn")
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
	_check(live.size() >= 18, "At least 18 flagship states are live (#1..#18)")
	var kw := Catalog.get_state("kwara")
	_check(String(kw.status) == "live" and int(kw.build_order) == 18, "Kwara is live at build_order #18")

	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame
	var btn: Button = map_ui._pin_buttons.get("kwara")
	_check(btn != null and "★" in btn.text, "Kwara pin shows ★ Live badge")
	map_ui.select_state("kwara")
	_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "Kwara enables Solo & Multiplayer")
	map_ui.queue_free()
	await process_frame

	SliceSession.clear()
	var k := KwaraScene.instantiate()
	root.add_child(k)
	await process_frame
	await process_frame
	_check(k.venues.size() == 6 and k._kiosk_count == 10 and k._pedestrians.size() >= 6, "Kwara mounts 6 venues, 10 Oja Oba stalls & 6 citizens")
	var city := k.get_node("KwaraCity")
	_check(city.get_node_or_null("IlorinHeritageGate") != null and city.get_node_or_null("IlorinHarmonyPlaza") != null, "Kwara renders Heritage Gate & Harmony Plaza")
	var pu_count := 0
	for child: Node in city.get_children():
		if child.get_node_or_null("PollingVenueTarget") != null:
			pu_count += 1
	_check(pu_count == 2, "Kwara hosts 2 distinct Ilorin polling venues")
	var start_cash: int = k.state.cash_naira
	k._on_response_selected(&"kwara_oja_oba_market", &"stall", &"buy_ilorin_aso_ofi")
	_check(k.state.cash_naira == start_cash - 500, "Alhaja Bilikis sells Ilorin Aso-Ofi for ₦500")
	k._on_response_selected(&"kwara_oja_oba_market", &"stall", &"buy_ilorin_aso_ofi")
	_check(k.state.cash_naira == start_cash - 500, "Aso-Ofi purchase is idempotent")
	k._on_response_selected(&"kwara_oja_oba_market", &"stall", &"buy_wara_tuwo")
	_check(k.state.cash_naira == start_cash - 950, "Wara & Tuwo deducts ₦450")
	k._on_response_selected(&"kwara_challenge_park", &"hub", &"travel_to_oyo")
	_check(k._pending_action == &"go_oyo", "Challenge Park queues direct Oyo coach")
	k.queue_free()
	await process_frame

	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame
	var info := arena.load_state_arena("kwara")
	await process_frame
	_check(String(info.get("state_id", "")) == "kwara" and arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Kwara Arena loads with Voting, Rally & Harmony Express Bus")
	arena.queue_free()
	await process_frame

	print("v30 State #18 Kwara (Ilorin) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
