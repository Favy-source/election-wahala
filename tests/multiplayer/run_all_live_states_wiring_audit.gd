extends SceneTree
## All-Live-States Wiring & Interactive World Activities Integration Audit.
## Dynamically audits EVERY live state in NigeriaStatesCatalog across:
## 1) Catalog metadata + Solo 3D scene instantiation + NigeriaWorldMap signal parity
## 2) NigeriaWorldMap Solo & Multiplayer launch button enablement
## 3) MultiplayerElectionRoom dropdown + MultiplayerStateArena mounting (zero silent fallback)
## 4) All 3 Interactive World Activities in EVERY live state:
##    - Physical Polling Unit 001 & 002 Secret Ballot zones
##    - Civic Square Rally Podium + flare
##    - Shared Drivable Danfo / Custom State Express Bus + waterfront north clamp

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const StateArenaScript := preload("res://scripts/world/multiplayer_state_arena.gd")
const WorldMapScene := preload("res://scenes/ui/nigeria_world_map.tscn")
const MultiplayerRoomScene := preload("res://scenes/world/multiplayer_election_room.tscn")

const WATERFRONT_NORTH_BOUNDS := {
	"rivers": -72.0,
	"anambra": -68.0,
	"kaduna": -68.0,
	"delta": -68.0,
	"cross_river": -68.0,
	"osun": -68.0,
	"ebonyi": -68.0,
	"bayelsa": -68.0,
	"benue": -68.0,
	"kogi": -68.0,
	"kebbi": -68.0,
	"adamawa": -68.0,
	"taraba": -68.0,
}

var passed: int = 0
var failed: int = 0


func _check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		printerr("[FAIL] %s" % label)


func _initialize() -> void:
	call_deferred("_run_audit")


func _run_audit() -> void:
	var live_states := Catalog.get_live_states()
	print("[AUDIT] Starting All-Live-States Wiring & Activities Audit (%d live states)..." % live_states.size())
	_check(live_states.size() == 37, "Catalog reports ALL 37 / 37 live states (got %d)" % live_states.size())

	# 1. Nigeria World Map: verify EVERY live state has both Solo & Multiplayer enabled
	var wm := WorldMapScene.instantiate() as NigeriaWorldMap
	root.add_child(wm)
	await process_frame
	for st: Dictionary in live_states:
		var sid := String(st.id)
		var scene_path := String(st.get("scene_path", ""))
		_check(ResourceLoader.exists(scene_path), "Catalog scene exists on disk for %s (%s)" % [sid, scene_path])
		wm.select_state(sid)
		_check(not wm._drop_btn.disabled, "WorldMap Solo drop button enabled for %s" % sid)
		_check(not wm._mp_drop_btn.disabled, "WorldMap Multiplayer drop button enabled for %s" % sid)
	wm.queue_free()
	await process_frame

	# 2. Solo Playgrounds: verify EVERY live state instantiates cleanly + connects NigeriaWorldMap multiplayer signal
	for st: Dictionary in live_states:
		var sid := String(st.id)
		var scene_path := String(st.get("scene_path", ""))
		var packed := load(scene_path) as PackedScene
		_check(packed != null, "Solo PackedScene loads for %s" % sid)
		if packed == null:
			continue
		var inst := packed.instantiate()
		root.add_child(inst)
		await process_frame
		var state_wm := inst.get("world_map") as NigeriaWorldMap
		_check(state_wm != null, "Solo scene %s mounts NigeriaWorldMap" % sid)
		if state_wm != null:
			_check(not state_wm.state_launch_requested.get_connections().is_empty(), "Solo scene %s connects state_launch_requested" % sid)
			_check(not state_wm.multiplayer_launch_requested.get_connections().is_empty(), "Solo scene %s connects multiplayer_launch_requested" % sid)
		var state_mm: Variant = inst.get("minimap")
		_check(state_mm != null, "Solo scene %s mounts CityMiniMap" % sid)
		var state_venues: Variant = inst.get("venues")
		_check(state_venues is Array and (state_venues as Array).size() >= 6, "Solo scene %s defines >= 6 venues" % sid)
		inst.queue_free()
		await process_frame

	# 3. Multiplayer Election Room: verify Lobby Dropdown + Arena + Interactive Activities + Bus Clamp across ALL 23 live states!
	var mp := MultiplayerRoomScene.instantiate()
	root.add_child(mp)
	await process_frame
	await process_frame

	var opt_ids: Array = mp._state_option_ids
	_check(opt_ids.size() == live_states.size(), "Multiplayer lobby dropdown lists all %d live states (got %d)" % [live_states.size(), opt_ids.size()])

	for st: Dictionary in live_states:
		var sid := String(st.id)
		_check(opt_ids.has(sid), "Multiplayer lobby dropdown includes %s" % sid)
		mp.select_state_arena(sid, true)
		await process_frame

		var arena: StateArenaScript = mp.state_arena
		_check(arena != null and arena.active_state_id == sid, "MultiplayerStateArena mounted exact state '%s' (got '%s')" % [sid, arena.active_state_id if arena != null else "null"])
		_check(arena.active_venues.size() >= 6, "Multiplayer arena '%s' has >= 6 venues (got %d)" % [sid, arena.active_venues.size()])

		# Verify all 3 interactive world activities exist in this state arena
		var has_rally := false
		var has_pu1 := false
		var has_pu2 := false
		for z: Dictionary in arena.activity_zones:
			var kind := String(z.get("kind", ""))
			var zid := String(z.get("id", ""))
			if kind == "rally" and zid == "civic_rally":
				has_rally = true
			elif kind == "polling_booth" and zid == "unit_001":
				has_pu1 = true
			elif kind == "polling_booth" and zid == "unit_002":
				has_pu2 = true

		_check(has_rally, "Multiplayer arena '%s' mounts Civic Square Rally Podium zone" % sid)
		_check(has_pu1, "Multiplayer arena '%s' mounts Physical Polling Unit 001 zone" % sid)
		_check(has_pu2, "Multiplayer arena '%s' mounts Physical Polling Unit 002 zone" % sid)
		_check(arena.shared_vehicle != null and is_instance_valid(arena.shared_vehicle), "Multiplayer arena '%s' mounts SharedDrivableVehicle" % sid)
		_check(arena.shared_vehicle_label != null and not arena.shared_vehicle_label.text.contains("NIGERIA EXPRESS"), "Multiplayer arena '%s' uses bespoke Danfo / State Express Bus label" % sid)

		# Verify waterfront north clamp protects ALL waterfront states when driving north!
		var expected_north: float = float(WATERFRONT_NORTH_BOUNDS.get(sid, -78.0))
		var expected_bus_min_z: float = maxf(-72.0, expected_north + 2.0)
		_check(is_equal_approx(arena.active_north_bound_z, expected_north), "Multiplayer arena '%s' active_north_bound_z == %.1f (got %.1f)" % [sid, expected_north, arena.active_north_bound_z])

		mp.local_vehicle_role = "driver"
		mp.vehicle_state["pos"] = Vector3(0.0, 0.0, -64.0)
		mp.vehicle_state["yaw"] = PI  # Facing North (-Z)
		mp.vehicle_speed = 16.0
		for _step: int in range(15):
			mp.drive_shared_vehicle_step(1.0, 0.0, 0.1)
		var final_z := (mp.vehicle_state["pos"] as Vector3).z
		_check(is_equal_approx(final_z, expected_bus_min_z), "State '%s' clamps drivable bus north at z == %.1f (got %.2f)" % [sid, expected_bus_min_z, final_z])
		mp.local_vehicle_role = ""

	# 4. Live Interactive World Activities smoke test on newest state (#23 Bayelsa — 2 real peers over LAN!)
	mp.select_state_arena("bayelsa", true)
	await process_frame
	var auth_path := "user://test_all_states_audit_accounts.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(auth_path))
	mp.auth_service = AuthService.new(auth_path)
	var su: Dictionary = mp.sign_up_local("timi_yenagoa", "timi@bayelsa.ng", "creekPass1")
	_check(bool(su.get("ok")), "Bayelsa live multiplayer host account signs up cleanly")
	var hres: Dictionary = mp.host_authenticated_room(49772, true)
	_check(bool(hres.get("ok")), "Bayelsa live multiplayer host starts on port 49772")
	var inv_code := String(hres.get("invite_code", ""))
	var guest := MultiplayerRoomScene.instantiate()
	root.add_child(guest)
	await process_frame
	var jerr: Error = guest.join_authenticated_room("127.0.0.1", 49772, inv_code, "auth_signup", "ebiere_creek", "ebiere@bayelsa.ng", "creekPass2")
	_check(jerr == OK, "Second player joins Bayelsa live multiplayer room")
	for _i: int in range(60):
		await process_frame
		if guest.selected_state_id == "bayelsa" and guest._remote_avatars.size() >= 1:
			break
	_check(guest.selected_state_id == "bayelsa", "Joining friend auto-syncs into Bayelsa 3D arena")

	# Walk physically into Bayelsa Polling Unit 002 & cast secret ballot
	var pu2_pos := Vector3(34.0, 1.0, 38.0)
	for v: Dictionary in guest.state_arena.active_venues:
		if String(v.get("id", "")) == "unit_002":
			var vp: Vector3 = v.get("pos", pu2_pos)
			pu2_pos = Vector3(vp.x, 1.0, vp.z)
	var g_player: Node3D = guest.get_node("PollingUnit/Player")
	g_player.global_position = pu2_pos
	guest._update_nearby_activity_prompt()
	_check(String(guest.nearby_activity.get("kind", "")) == "polling_booth", "Bayelsa friend walking into Polling Unit 002 triggers polling_booth")
	guest.interact_with_nearby_activity()
	guest.cast_in_world_ballot("cand_npp")
	for _i: int in range(30):
		await process_frame
		if int((mp.room_snapshot.get("tally", {}) as Dictionary).get("cand_npp", 0)) == 1:
			break
	_check(int((mp.room_snapshot.get("tally", {}) as Dictionary).get("cand_npp", 0)) == 1, "Bayelsa physical Polling Unit 002 secret ballot tallies authoritatively on host")

	# Rally at Bayelsa Civic Square Podium
	var h_player: Node3D = mp.get_node("PollingUnit/Player")
	h_player.global_position = Vector3(0.0, 1.0, 15.0)
	mp._update_nearby_activity_prompt()
	mp.interact_with_nearby_activity()
	mp.trigger_civic_rally("Yenagoa stands for transparent elections!")
	mp.close_activity_modal()
	for _i: int in range(30):
		await process_frame
		if "Yenagoa stands" in guest.last_rally_banner_text:
			break
	_check("Yenagoa stands" in guest.last_rally_banner_text, "Bayelsa Civic Rally Podium broadcasts golden banner to friend")
	_check(mp.state_arena._rally_flare_timer > 0.0, "Bayelsa Civic Rally triggers golden flare ring")

	# Drive Bayelsa Glory Express together (Host Driver + Guest Passenger)
	h_player.global_position = Vector3(24.0, 1.0, 5.0)
	mp._update_nearby_activity_prompt()
	mp.interact_with_nearby_activity()
	_check(mp.local_vehicle_role == "driver", "Bayelsa host boards Bayelsa Glory Express as driver")
	for _i: int in range(25):
		await process_frame
		if String(guest.vehicle_state.get("driver_id", "")) == mp.local_account_id:
			break
	g_player.global_position = Vector3(24.0, 1.0, 5.0)
	guest._update_nearby_activity_prompt()
	guest.interact_with_nearby_activity()
	for _i: int in range(30):
		await process_frame
		if guest.local_vehicle_role == "passenger":
			break
	_check(guest.local_vehicle_role == "passenger", "Bayelsa friend boards Bayelsa Glory Express as passenger")
	guest.exit_shared_vehicle()
	mp.exit_shared_vehicle()
	_check(guest.local_vehicle_role.is_empty() and mp.local_vehicle_role.is_empty(), "Both players exit Bayelsa Glory Express cleanly")

	guest.leave_room()
	mp.leave_room()
	guest.queue_free()
	mp.queue_free()
	await process_frame

	print("[AUDIT] All-Live-States Wiring & Activities Audit Complete: %d passed, %d failed (across %d live states)" % [passed, failed, live_states.size()])
	quit(0 if failed == 0 else 1)
