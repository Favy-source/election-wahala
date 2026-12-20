extends SceneTree
## Automated verification suite for v34: North-West 100% Complete (#28 Katsina..#32 Zamfara -> 32 / 37 Live!).

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const ArenaScript := preload("res://scripts/world/multiplayer_state_arena.gd")

const BATCH := [
	{
		"id": "katsina", "name": "Katsina", "scene": "res://scenes/states/katsina_playground.tscn",
		"city_node": "KatsinaCity", "landmark": "KatsinaHospitalityGate", "square": "GobarauHeritageSquare",
		"market_conv": &"katsina_central_market", "market_resp": &"buy_katsina_tuwo", "cost": 450,
		"bus_tag": "KATSINA",
	},
	{
		"id": "jigawa", "name": "Jigawa", "scene": "res://scenes/states/jigawa_playground.tscn",
		"city_node": "JigawaCity", "landmark": "DutseRockOutcropsHorizon", "square": "DutseNewWorldSquare",
		"market_conv": &"jigawa_shuwarin_market", "market_resp": &"buy_jigawa_rice", "cost": 450,
		"bus_tag": "JIGAWA",
	},
	{
		"id": "kebbi", "name": "Kebbi", "scene": "res://scenes/states/kebbi_playground.tscn",
		"city_node": "KebbiCity", "landmark": "ArgunguRiverWaterfront", "square": "KebbiEquitySquare",
		"market_conv": &"kebbi_central_market", "market_resp": &"buy_argungu_fish", "cost": 500,
		"bus_tag": "KEBBI",
	},
	{
		"id": "sokoto", "name": "Sokoto", "scene": "res://scenes/states/sokoto_playground.tscn",
		"city_node": "SokotoCity", "landmark": "SokotoCaliphateGate", "square": "SokotoCaliphateSquare",
		"market_conv": &"sokoto_old_market", "market_resp": &"buy_sokoto_leather", "cost": 550,
		"bus_tag": "SOKOTO",
	},
	{
		"id": "zamfara", "name": "Zamfara", "scene": "res://scenes/states/zamfara_playground.tscn",
		"city_node": "ZamfaraCity", "landmark": "KwatarkwashiRockHorizon", "square": "GusauCivicSquare",
		"market_conv": &"zamfara_tudun_wada_market", "market_resp": &"buy_gusau_kulikuli", "cost": 400,
		"bus_tag": "ZAMFARA",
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
	var live := Catalog.get_live_states()
	_check(live.size() == 32, "Catalog now has 32 / 37 live states (got %d)" % live.size())

	# Verify 5 of 6 geopolitical zones are 100% COMPLETE!
	var zones := {"South-West": 0, "South-East": 0, "South-South": 0, "North-Central": 0, "North-West": 0}
	for s: Dictionary in live:
		var z := String(s.zone)
		if zones.has(z):
			zones[z] = int(zones[z]) + 1
	_check(zones["South-West"] == 6, "South-West 6 / 6 complete (got %d)" % zones["South-West"])
	_check(zones["South-East"] == 5, "South-East 5 / 5 complete (got %d)" % zones["South-East"])
	_check(zones["South-South"] == 6, "South-South 6 / 6 complete (got %d)" % zones["South-South"])
	_check(zones["North-Central"] == 7, "North-Central 7 / 7 complete (got %d)" % zones["North-Central"])
	_check(zones["North-West"] == 7, "North-West 7 / 7 complete (got %d)" % zones["North-West"])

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
	print("v34 North-West 100%% Complete (#28 Katsina..#32 Zamfara) checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
