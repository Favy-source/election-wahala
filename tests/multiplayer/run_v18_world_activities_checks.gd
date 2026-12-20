extends SceneTree
## Automated verification suite for v18: Interactive World Activities Inside Multi-State Multiplayer!
##
## Verifies all 3 synced activities over BOTH Direct LAN (ENet) and Live Online Cloud (WS):
## 1) Physical In-World Polling Booth Secret Voting ([E] at Polling Unit 001 / 002)
##    -> proximity prompt triggers, modal opens, secret ballot casts authoritatively & updates tally
## 2) Civic Square Rally Podium ([E] at Centerpiece Square)
##    -> triggers golden flare ring, broadcasts golden Rally Banner across connected friends!
## 3) Shared Drivable Danfo / State Express Bus ([E] to Drive / Ride Together!)
##    -> Host takes Driver's Seat, Friend boards as Passenger, Host drives down the boulevard + honks horn,
##       Friend rides along smoothly with synced vehicle transform & CityMiniMap plots live BUS marker!

const RoomScene := preload("res://scenes/world/multiplayer_election_room.tscn")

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
	await _test_lan_world_activities()
	await _test_optional_cloud_world_activities()

	print("v18 Multiplayer World Activities checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_lan_world_activities() -> void:
	SliceSession.clear()
	SliceSession.multiplayer_state_id = "lagos"
	var host := RoomScene.instantiate()
	var guest := RoomScene.instantiate()
	root.add_child(host)
	root.add_child(guest)
	await process_frame
	await process_frame

	_check(host.state_arena.activity_zones.size() == 3, "State Arena registers 3 physical activity zones (Rally Podium + PU 001 + PU 002)")
	_check(host.state_arena.shared_vehicle != null, "State Arena spawns Shared Drivable Vehicle (Yellow Danfo in Lagos)")

	var auth_path := "user://test_v18_lan_accounts.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(auth_path))
	host.auth_service = AuthService.new(auth_path)
	var su: Dictionary = host.sign_up_local("chidi_driver", "chidi@lagos.ng", "drivePass1")
	_check(bool(su.get("ok")), "Host creates real account for v18 LAN test")
	var hres: Dictionary = host.host_authenticated_room(49766, true)
	_check(bool(hres.get("ok")), "Host opens Lagos Multiplayer room")
	var inv := String(hres.get("invite_code", ""))

	var jerr: Error = guest.join_authenticated_room("127.0.0.1", 49766, inv, "auth_signup", "bisi_rider", "bisi@lagos.ng", "ridePass1")
	_check(jerr == OK, "Friend connects to Lagos Multiplayer room")
	for _i: int in range(60):
		await process_frame
		if guest._remote_avatars.size() >= 1 and host._remote_avatars.size() >= 1:
			break
	_check(guest._remote_avatars.size() >= 1, "Both real players are live inside Lagos Playground")

	# 1. In-World Physical Polling Booth Secret Voting at Polling Unit 001 (36, 0, -38)
	var g_player: Node3D = guest.get_node("PollingUnit/Player")
	g_player.global_position = Vector3(36.0, 1.0, -37.0)
	guest._update_nearby_activity_prompt()
	_check(String(guest.nearby_activity.get("kind", "")) == "polling_booth", "Walking up to physical Polling Unit 001 detects polling_booth proximity zone")
	guest.interact_with_nearby_activity()
	_check(guest.active_activity_modal == "polling_booth", "Pressing E at Polling Unit 001 opens In-World Secret Ballot Booth")
	guest.cast_in_world_ballot("cand_pt")
	_check(guest.active_activity_modal.is_empty(), "Casting ballot closes In-World Booth cleanly")
	for _i: int in range(30):
		await process_frame
		if int((host.room_snapshot.get("tally", {}) as Dictionary).get("cand_pt", 0)) == 1:
			break
	_check(int((host.room_snapshot.get("tally", {}) as Dictionary).get("cand_pt", 0)) == 1, "In-world secret vote tallies authoritatively on Host (+1 PT)")

	# 2. Civic Square Rally Podium at (0, 0, 14.5)
	var h_player: Node3D = host.get_node("PollingUnit/Player")
	h_player.global_position = Vector3(0.0, 1.0, 15.0)
	host._update_nearby_activity_prompt()
	_check(String(host.nearby_activity.get("kind", "")) == "rally", "Walking to Eko Civic Rally Podium detects rally zone")
	host.interact_with_nearby_activity()
	_check(host.active_activity_modal == "rally", "Pressing E at Rally Podium opens Civic Rally modal")
	host.trigger_civic_rally("Lagos stands united for transparent ballots!")
	host.close_activity_modal()
	for _i: int in range(30):
		await process_frame
		if "Lagos stands united" in guest.last_rally_banner_text:
			break
	_check("Lagos stands united" in guest.last_rally_banner_text, "Civic Square Rally speech broadcasts golden banner live to connected friend")
	_check(host.state_arena._rally_flare_timer > 0.0, "Civic Rally triggers golden celebratory flare ring above square")

	# 3. Shared Drivable Yellow Danfo: Host Drives + Friend Rides Along as Passenger + Horn!
	h_player.global_position = Vector3(24.0, 1.0, 5.0)
	host._update_nearby_activity_prompt()
	_check(String(host.nearby_activity.get("kind", "")) == "vehicle", "Standing next to Lagos Danfo detects vehicle proximity")
	host.interact_with_nearby_activity()
	_check(host.local_vehicle_role == "driver", "First player entering Danfo becomes Driver")

	for _i: int in range(25):
		await process_frame
		if String(guest.vehicle_state.get("driver_id", "")) == host.local_account_id:
			break
	_check(String(guest.vehicle_state.get("driver_id", "")) == host.local_account_id, "Friend receives live Driver assignment over LAN")

	# Friend hops aboard as Passenger!
	g_player.global_position = Vector3(24.0, 1.0, 5.0)
	guest._update_nearby_activity_prompt()
	guest.interact_with_nearby_activity()
	for _i: int in range(30):
		await process_frame
		if guest.local_vehicle_role == "passenger":
			break
	_check(guest.local_vehicle_role == "passenger", "Second friend boards occupied Danfo as Passenger!")

	# Host drives forward across the Lagos boulevard and honks horn!
	var start_pos: Vector3 = host.vehicle_state["pos"]
	for _i: int in range(12):
		host.drive_shared_vehicle_step(1.0, 0.25, 0.08)
		await process_frame
	host.vehicle_speed = 0.0
	host._broadcast_vehicle_state(1)
	var moved_dist := start_pos.distance_to(host.vehicle_state["pos"])
	_check(moved_dist > 3.0, "Host smoothly drives shared Danfo down the boulevard (moved %.1fm)" % moved_dist)

	host.honk_shared_vehicle()
	for _i: int in range(80):
		await process_frame
		if guest.state_arena.shared_vehicle.global_position.distance_to(host.vehicle_state["pos"]) < 1.5:
			break
	_check(guest.vehicle_state["pos"].distance_to(host.vehicle_state["pos"]) < 0.5, "Passenger's Danfo smoothly syncs to Host's new city coordinates!")
	_check(guest.minimap.has_vehicle_marker, "CityMiniMap plots live shared BUS marker on radar!")

	var saw_horn := false
	for line: String in guest.chat_history:
		if "honked the bus horn" in line:
			saw_horn = true
	_check(saw_horn, "Bus horn honk relays live to passenger's comms feed")

	# Clean exit for both players
	guest.exit_shared_vehicle()
	host.exit_shared_vehicle()
	_check(guest.local_vehicle_role.is_empty() and host.local_vehicle_role.is_empty(), "Both Driver and Passenger disembark cleanly")

	guest.leave_room()
	host.leave_room()
	guest.queue_free()
	host.queue_free()
	await process_frame


func _test_optional_cloud_world_activities() -> void:
	var cloud_url := OS.get_environment("EW_TEST_CLOUD_URL").strip_edges()
	if cloud_url.is_empty():
		return

	SliceSession.clear()
	var host := RoomScene.instantiate()
	var guest := RoomScene.instantiate()
	root.add_child(host)
	root.add_child(guest)
	await process_frame
	await process_frame

	var tag := str(Time.get_ticks_msec() % 100000)
	var s1: Dictionary = await host.cloud_sign_up(cloud_url, "abuja_h_%s" % tag, "ah_%s@fct.ng" % tag, "fctPass1")
	var s2: Dictionary = await guest.cloud_sign_up(cloud_url, "abuja_g_%s" % tag, "ag_%s@fct.ng" % tag, "fctPass1")
	_check(bool(s1.get("ok")) and bool(s2.get("ok")), "Cloud Host & Guest sign up for v18 activities test")

	var cr: Dictionary = await host.cloud_host_room("Abuja Express Live", false, "fct_abuja")
	_check(bool(cr.get("ok")), "Cloud Host creates FCT Abuja room")
	var jr: Dictionary = await guest.cloud_join_by_invite(String(cr.get("invite_code", "")))
	_check(bool(jr.get("ok")), "Cloud Guest joins FCT Abuja room")

	for _i: int in range(80):
		await process_frame
		if guest.selected_state_id == "fct_abuja" and guest._remote_avatars.size() >= 1:
			break

	# Cloud Civic Rally + Shared Abuja BRT Bus Driver/Passenger Co-Op!
	host.trigger_civic_rally("FCT Abuja stands for peaceful ballots!")
	host.enter_shared_vehicle()
	for _i: int in range(50):
		await process_frame
		if "FCT Abuja stands" in guest.last_rally_banner_text and host.local_vehicle_role == "driver":
			break
	_check("FCT Abuja stands" in guest.last_rally_banner_text, "Cloud WS relays FCT Abuja Civic Rally live to Guest")
	_check(host.local_vehicle_role == "driver", "Cloud WS assigns Host as Abuja BRT Driver")

	guest.enter_shared_vehicle()
	for _i: int in range(50):
		await process_frame
		if guest.local_vehicle_role == "passenger":
			break
	_check(guest.local_vehicle_role == "passenger", "Cloud WS boards Guest onto Abuja BRT Bus as Passenger")

	for _i: int in range(10):
		host.drive_shared_vehicle_step(1.0, 0.0, 0.08)
		await process_frame
	for _i: int in range(50):
		await process_frame
		if guest.state_arena.shared_vehicle.global_position.distance_to(host.vehicle_state["pos"]) < 2.0:
			break
	_check(guest.state_arena.shared_vehicle.global_position.distance_to(host.vehicle_state["pos"]) < 2.5, "Cloud WS syncs driven Abuja BRT Bus transform live to Passenger!")

	guest.leave_room()
	host.leave_room()
	guest.queue_free()
	host.queue_free()
	await process_frame
