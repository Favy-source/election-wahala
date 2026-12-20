extends SceneTree
## Automated verification suite for v32 (States #20 Ondo, #21 Ekiti, #22 Ebonyi, #23 Bayelsa):
## Verifies 100% completion of South-West (6/6), South-East (5/5), and South-South (6/6) -> 23 / 37 Live!

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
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
	_check(live.size() >= 23, "At least 23 / 37 Nigerian regions are live (#1..#23)")

	# Verify 100% completion of South-West (6/6), South-East (5/5), and South-South (6/6)!
	var zone_counts := {"South-West": 0, "South-East": 0, "South-South": 0}
	for s: Dictionary in live:
		var z := String(s.zone)
		if zone_counts.has(z):
			zone_counts[z] = int(zone_counts[z]) + 1
	_check(zone_counts["South-West"] == 6, "South-West is 6 / 6 (100% COMPLETE!)")
	_check(zone_counts["South-East"] == 5, "South-East is 5 / 5 (100% COMPLETE!)")
	_check(zone_counts["South-South"] == 6, "South-South is 6 / 6 (100% COMPLETE!)")

	var specs: Array[Array] = [
		["ondo", 20, "res://scenes/states/ondo_playground.tscn", "OndoCity", ["IdanreHillsHorizon", "ObaAdesidaSquare", "OndoSunshineGate"], &"ondo_oja_oba_market", &"buy_ondo_cocoa", 450, &"ondo_benin_ore_park", &"travel_to_edo"],
		["ekiti", 21, "res://scenes/states/ekiti_playground.tscn", "EkitiCity", ["IkogosiHillsHorizon", "FajuyiParkMemorial", "EkitiKnowledgeGate"], &"ekiti_oja_bisi_market", &"buy_ekiti_iyan", 450, &"ekiti_ado_park", &"travel_to_ondo"],
		["ebonyi", 22, "res://scenes/states/ebonyi_playground.tscn", "EbonyiCity", ["EbonyiRiverWaterfront", "SaltCityFlyover", "OchudoCivicSquare", "EbonyiSaltGate"], &"ebonyi_intl_market", &"buy_abakaliki_rice", 500, &"ebonyi_abakaliki_park", &"travel_to_enugu"],
		["bayelsa", 23, "res://scenes/states/bayelsa_playground.tscn", "BayelsaCity", ["OxbowLakeWaterfront", "MelfordOkiloSquare", "BayelsaGloryGate"], &"bayelsa_swali_market", &"buy_kekefia_soup", 500, &"bayelsa_ekeki_park", &"travel_to_rivers"],
	]

	var map_ui := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(map_ui)
	await process_frame
	for sp: Array in specs:
		var sid: String = sp[0]
		var st := Catalog.get_state(sid)
		_check(String(st.status) == "live" and int(st.build_order) == int(sp[1]), "%s is live at build_order #%d" % [sid, int(sp[1])])
		var btn: Button = map_ui._pin_buttons.get(sid)
		_check(btn != null and "★" in btn.text, "%s map pin shows ★ Live badge" % sid)
		map_ui.select_state(sid)
		_check(not map_ui._drop_btn.disabled and not map_ui._mp_drop_btn.disabled, "%s enables Solo & Multiplayer" % sid)
	map_ui.queue_free()
	await process_frame

	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame

	for sp: Array in specs:
		var sid: String = sp[0]
		SliceSession.clear()
		var scn := load(String(sp[2])) as PackedScene
		var inst := scn.instantiate()
		root.add_child(inst)
		await process_frame
		await process_frame

		_check(inst.venues.size() == 6 and inst._kiosk_count == 10 and inst._pedestrians.size() >= 6, "%s mounts 6 venues, 10 stalls & 6 citizens" % sid)
		var city := inst.get_node(String(sp[3]))
		for lm: String in sp[4]:
			_check(city.get_node_or_null(lm) != null, "%s renders landmark %s" % [sid, lm])
		var pu_count := 0
		for child: Node in city.get_children():
			if child.get_node_or_null("PollingVenueTarget") != null:
				pu_count += 1
		_check(pu_count == 2, "%s hosts 2 distinct polling venues" % sid)

		var start_cash: int = inst.state.cash_naira
		inst._on_response_selected(sp[5], &"stall", sp[6])
		_check(inst.state.cash_naira == start_cash - int(sp[7]), "%s market item deducts ₦%d" % [sid, int(sp[7])])
		inst._on_response_selected(sp[5], &"stall", sp[6])
		_check(inst.state.cash_naira == start_cash - int(sp[7]), "%s market purchase is idempotent" % sid)
		inst._on_response_selected(sp[8], &"hub", sp[9])
		_check(String(inst._pending_action).begins_with("route:"), "%s park dispatcher queues interstate route" % sid)

		inst.queue_free()
		await process_frame

		var info := arena.load_state_arena(sid)
		await process_frame
		_check(String(info.get("state_id", "")) == sid and arena.activity_zones.size() == 3 and arena.shared_vehicle != null, "Multiplayer Arena loads %s with Voting, Rally & Express Bus" % sid)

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

	print("v32 Southern Nigeria 100%% Complete (#20 Ondo..#23 Bayelsa) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
