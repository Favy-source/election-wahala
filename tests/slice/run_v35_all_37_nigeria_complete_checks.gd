extends SceneTree
## Automated verification suite for v35 GRAND FINALE: ALL 36 STATES + FCT ABUJA (37 / 37) 100% LIVE!

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const ArenaScript := preload("res://scripts/world/multiplayer_state_arena.gd")

const BATCH := [
	{
		"id": "adamawa", "name": "Adamawa", "scene": "res://scenes/states/adamawa_playground.tscn",
		"city_node": "AdamawaCity", "landmark": "YolaBenueBridge", "square": "YolaBeautySquare",
		"market_conv": &"adamawa_jimeta_market", "market_resp": &"buy_yola_masa", "cost": 450,
		"bus_tag": "ADAMAWA",
	},
	{
		"id": "bauchi", "name": "Bauchi", "scene": "res://scenes/states/bauchi_playground.tscn",
		"city_node": "BauchiCity", "landmark": "WuntiHeritageGate", "square": "ATBCivicSquare",
		"market_conv": &"bauchi_wunti_market", "market_resp": &"buy_bauchi_balangu", "cost": 450,
		"bus_tag": "BAUCHI",
	},
	{
		"id": "gombe", "name": "Gombe", "scene": "res://scenes/states/gombe_playground.tscn",
		"city_node": "GombeCity", "landmark": "TangalePeakHorizon", "square": "GombeJewelSquare",
		"market_conv": &"gombe_main_market", "market_resp": &"buy_gombe_kunu", "cost": 400,
		"bus_tag": "GOMBE",
	},
	{
		"id": "taraba", "name": "Taraba", "scene": "res://scenes/states/taraba_playground.tscn",
		"city_node": "TarabaCity", "landmark": "MambillaPlateauHorizon", "square": "JalingoNatureSquare",
		"market_conv": &"taraba_jalingo_market", "market_resp": &"buy_mambilla_tea", "cost": 450,
		"bus_tag": "TARABA",
	},
	{
		"id": "yobe", "name": "Yobe", "scene": "res://scenes/states/yobe_playground.tscn",
		"city_node": "YobeCity", "landmark": "SahelGoldenDunesHorizon", "square": "DamaturuSahelSquare",
		"market_conv": &"yobe_potiskum_market", "market_resp": &"buy_yobe_dates", "cost": 400,
		"bus_tag": "YOBE",
	},
]

var _checks: int = 0
var _failures: int = 0


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		printerr("[FAIL] %s" % msg)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var all_states := Catalog.get_all_states()
	var live := Catalog.get_live_states()
	_check(all_states.size() == 37, "Catalog defines all 37 regions (36 States + FCT Abuja)")
	_check(live.size() == 37, "ALL 37 / 37 NIGERIAN STATES + FCT ABUJA ARE LIVE! (got %d)" % live.size())

	# Verify ALL 6 GEOPOLITICAL ZONES ARE 100% COMPLETE!
	var zones := {"South-West": 0, "South-East": 0, "South-South": 0, "North-Central": 0, "North-West": 0, "North-East": 0}
	for s: Dictionary in live:
		var z := String(s.zone)
		if zones.has(z):
			zones[z] = int(zones[z]) + 1
	_check(zones["South-West"] == 6, "South-West 6 / 6 complete (got %d)" % zones["South-West"])
	_check(zones["South-East"] == 5, "South-East 5 / 5 complete (got %d)" % zones["South-East"])
	_check(zones["South-South"] == 6, "South-South 6 / 6 complete (got %d)" % zones["South-South"])
	_check(zones["North-Central"] == 7, "North-Central 7 / 7 complete (got %d)" % zones["North-Central"])
	_check(zones["North-West"] == 7, "North-West 7 / 7 complete (got %d)" % zones["North-West"])
	_check(zones["North-East"] == 6, "North-East 6 / 6 complete (got %d)" % zones["North-East"])

	var arena := ArenaScript.new()
	root.add_child(arena)
	await process_frame

	for b: Dictionary in BATCH:
		var sid := String(b.id)
		var meta := Catalog.get_state(sid)
		_check(String(meta.get("status", "")) == "live", "Catalog marks %s as live" % sid)
		_check(String(meta.get("scene_path", "")) == String(b.scene), "Catalog scene_path matches for %s" % sid)

		var packed := load(String(b.scene)) as PackedScene
		_check(packed != null, "Solo scene loads for %s" % sid)
		if packed != null:
			var inst := packed.instantiate()
			root.add_child(inst)
			await process_frame
			var city := inst.get_node_or_null(String(b.city_node))
			_check(city != null, "%s mounts %s" % [sid, String(b.city_node)])
			if city != null:
				_check(city.get_node_or_null(String(b.landmark)) != null, "%s mounts landmark %s" % [sid, String(b.landmark)])
				_check(city.get_node_or_null(String(b.square)) != null, "%s mounts square %s" % [sid, String(b.square)])
			var before_cash: int = inst.state.cash_naira
			inst._on_response_selected(b.market_conv, &"stall", b.market_resp)
			_check(inst.state.cash_naira == before_cash - int(b.cost), "%s market purchase deducts ₦%d" % [sid, int(b.cost)])
			_check(inst.venues.size() == 6, "%s defines 6 venues" % sid)
			inst.queue_free()
			await process_frame

		var info := arena.load_state_arena(sid)
		_check(String(info.get("state_id", "")) == sid, "Multiplayer arena loads exact state %s" % sid)
		_check(arena.get_landmark_node(String(b.landmark)) != null, "Multiplayer %s mounts landmark %s" % [sid, String(b.landmark)])
		_check(arena.get_landmark_node(String(b.square)) != null, "Multiplayer %s mounts square %s" % [sid, String(b.square)])
		_check(arena.activity_zones.size() == 3, "Multiplayer %s spawns 3 interactive world activity zones" % sid)
		_check(arena.shared_vehicle_label != null and arena.shared_vehicle_label.text.contains(String(b.bus_tag)), "Multiplayer %s spawns custom %s Express Bus" % [sid, String(b.bus_tag)])

	arena.queue_free()
	await process_frame
	print("v35 GRAND FINALE — ALL 37 / 37 NIGERIA COMPLETE (#33 Adamawa..#37 Yobe) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
