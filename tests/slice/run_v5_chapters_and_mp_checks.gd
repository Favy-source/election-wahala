extends SceneTree
## Automated verification suite for v5 Expansion:
## - EnvironmentTextures procedural cache
## - Chapter 1 (Before the Posters): Home Room, Dara phone, Bed save, Mariam ₦1,200 paid errand + idempotency
## - Chapter 2 (My Name on the Register): PVC Status Kiosk, ordered moving queue, Tunde bribe/refuse, Mrs. Akinola PVC issuance
## - Playable 2-Client Multiplayer Election Room: real ENet Host + Client scenes, live 3D remote avatar sync,
##   atomic presidential slot claim, political group role approval/revocation, shared task idempotency,
##   secret ballot submission + secrecy denial + deterministic tally
## - Polished Unity Row & Danfo Driving Shift scenes + Title Screen hub wiring

const EnvTex := preload("res://scripts/world/environment_textures.gd")
const HomeScene := preload("res://scenes/world/home_and_errand.tscn")
const PVCScene := preload("res://scenes/world/pvc_collection_centre.tscn")
const UnityScene := preload("res://scenes/world/unity_row_morning.tscn")
const DanfoScene := preload("res://scenes/world/danfo_driving_shift.tscn")
const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")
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
	await _test_environment_textures()
	await _test_chapter_1_home_and_errand()
	await _test_chapter_2_pvc_centre()
	await _test_polished_street_and_danfo_and_title()
	await _test_playable_2_client_multiplayer_room()

	print("v5 chapters & multiplayer checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_environment_textures() -> void:
	for kind: StringName in [&"plaster", &"asphalt", &"soil", &"zinc_roof", &"wood", &"tile_floor"]:
		var t1 := EnvTex.get_texture(kind, Color(0.5, 0.5, 0.5, 1.0))
		var t2 := EnvTex.get_texture(kind, Color(0.5, 0.5, 0.5, 1.0))
		_check(t1 != null and t1 == t2, "EnvironmentTextures caches %s texture cleanly" % kind)
	var mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(mat, &"plaster", Color(0.84, 0.80, 0.72, 1.0), 0.4)
	_check(mat.albedo_texture != null and mat.uv1_triplanar, "EnvironmentTextures configures triplanar StandardMaterial3D")


func _test_chapter_1_home_and_errand() -> void:
	SliceSession.clear()
	var ch1 := HomeScene.instantiate()
	root.add_child(ch1)
	await process_frame
	await process_frame

	_check(ch1.state != null, "Ch1 initializes ElectionGameState")
	var start_cash: int = ch1.state.cash_naira
	_check(start_cash == 3000, "Ch1 starts with ₦3,000 citizen wallet")

	# 1. Read Dara's phone message
	ch1._on_response_selected(&"ch1_dara_phone", &"start", &"reply_reassure")
	_check(ch1.state.dara_message_read, "Ch1 marks Dara's message read")

	# 2. Collect ₦1,200 owed from Mariam Bello
	ch1._on_response_selected(&"ch1_mariam_errand", &"start", &"collect_stay_independent")
	_check(ch1.state.errand_completed, "Ch1 marks Mariam errand completed")
	_check(ch1.state.cash_naira == start_cash + 1200, "Ch1 grants exact ₦1,200 owed pay")

	# 3. Retry payment -> idempotent (zero double payout)
	ch1._on_response_selected(&"ch1_mariam_errand", &"start", &"collect_take_flyer")
	_check(ch1.state.cash_naira == start_cash + 1200, "Ch1 payment is idempotent (no duplicate ₦1,200)")

	# 4. Gate sets pending scene to Chapter 2 PVC Centre
	ch1._on_response_selected(&"ch1_gate_to_pvc", &"start", &"go_to_pvc_centre")
	_check(ch1._pending_scene == "res://scenes/world/pvc_collection_centre.tscn", "Ch1 gate routes cleanly to Chapter 2 PVC Centre")
	ch1._pending_scene = ""

	# 5. GameState save/load round-trip preserves v5 fields
	var saved: bool = ch1.state.save_to_file()
	_check(saved, "GameState saves v5 fields cleanly")
	var loaded := ElectionGameState.new()
	_check(loaded.load_from_file(), "GameState loads saved file cleanly")
	_check(loaded.dara_message_read and loaded.errand_completed and loaded.cash_naira == start_cash + 1200, "v5 Ch1 state survives save/load round-trip")

	ch1.queue_free()
	await process_frame


func _test_chapter_2_pvc_centre() -> void:
	SliceSession.clear()
	var s := ElectionGameState.new()
	s.cash_naira = 4200
	SliceSession.active_state = s

	var ch2 := PVCScene.instantiate()
	root.add_child(ch2)
	await process_frame
	await process_frame

	_check(ch2._kiosk_target.enabled, "Ch2 starts with Status Kiosk enabled")
	_check(not ch2._queue_target.enabled and not ch2._desk_target.enabled, "Ch2 gates queue & Desk 1 until kiosk lookup")

	# 1. Fictional status kiosk lookup unlocks queue
	ch2._on_response_selected(&"ch2_portal_kiosk", &"start", &"confirm_lookup")
	_check(ch2._portal_checked and ch2._queue_target.enabled, "Ch2 status lookup unlocks Desk 1 queue")

	# 2. Report Tunde's ₦1,500 shortcut cleanly
	ch2._on_response_selected(&"ch2_tunde_pvc_bribe", &"start", &"report_pvc_shortcut")
	_check(ch2.state.has_flag("reported_pvc_bribe"), "Ch2 records reporting Tunde's shortcut solicitation")
	_check(not ch2._tunde_target.enabled, "Reporting Tunde disables his solicitation prompt")

	# 3. Queue interaction moves NPCs and unlocks Mrs. Akinola's Desk 1
	ch2._on_response_selected(&"ch2_queue_wait", &"start", &"advance_queue_patiently")
	_check(ch2._queue_advanced and ch2._desk_target.enabled, "Ch2 queue wait unlocks Mrs. Akinola at Desk 1")

	# 4. Collect PVC from Mrs. Akinola
	ch2._on_response_selected(&"ch2_akinola_collection", &"start", &"collect_pvc_card")
	_check(ch2.state.pvc_status == &"card_collected", "Ch2 marks PVC card collected")
	var ep: Dictionary = ch2.state.build_epilogue_summary()
	var joined := "\n".join(ep.get("bullets", []))
	_check("Ward Civic Centre" in joined, "Epilogue summary reflects Chapter 2 PVC collection")

	ch2.queue_free()
	await process_frame


func _test_polished_street_and_danfo_and_title() -> void:
	SliceSession.clear()
	var unity := UnityScene.instantiate()
	root.add_child(unity)
	await process_frame
	_check(unity.get_node_or_null("StreetPosters") != null, "Unity Row spawns fictional street/campaign posters")
	var road_mat := (unity.get_node("AsphaltRoad").mesh as PrimitiveMesh).material as StandardMaterial3D
	_check(road_mat.albedo_texture != null, "Unity Row road uses procedural asphalt texture")
	unity.queue_free()
	await process_frame

	var danfo := DanfoScene.instantiate()
	root.add_child(danfo)
	await process_frame
	_check(danfo.get_node_or_null("StreetScenery/CorridorFacadeDetails") != null, "Danfo Driving Shift spawns textured shop awnings & posters")
	danfo.queue_free()
	await process_frame

	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	_check(slice.get_node("UILayer/SliceUI").has_node("%MultiplayerRoomButton"), "Title Screen exposes Multiplayer Election Room button")
	slice.queue_free()
	await process_frame


func _test_playable_2_client_multiplayer_room() -> void:
	SliceSession.clear()
	var port: int = 49745

	var host_room := MPScene.instantiate()
	var client_room := MPScene.instantiate()
	root.add_child(host_room)
	root.add_child(client_room)
	await process_frame
	await process_frame

	# 1. Host & Client connect over real local ENet
	var host_err: Error = host_room.host_room("AdaHost", port)
	_check(host_err == OK, "Multiplayer Election Room hosts cleanly on port %d" % port)
	var join_err: Error = client_room.join_room("ChidiClient", "127.0.0.1", port)
	_check(join_err == OK, "Second Multiplayer Election Room initiates ENet join")

	for _i in range(45):
		await process_frame

	_check(client_room._join_sent, "Client room completes ENet handshake and joins")
	_check(host_room.room_snapshot.get("accounts", []).size() == 2, "Host room tracks 2 live citizens")
	_check(client_room.room_snapshot.get("accounts", []).size() == 2, "Client room receives synced 2-citizen snapshot")
	_check(host_room._remote_avatars.size() == 1, "Host spawns 3D remote avatar for Client")
	_check(client_room._remote_avatars.size() == 1, "Client spawns 3D remote avatar for Host")

	# 2. Live 3D Avatar position sync
	client_room._player.global_position = Vector3(3.5, 1.0, 5.0)
	client_room._send_local_avatar_transform()
	for _i in range(25):
		await process_frame
	var remote_entry: Dictionary = host_room._remote_avatars.values()[0]
	var target_pos: Vector3 = remote_entry.target_pos
	_check(target_pos.distance_to(Vector3(3.5, 1.0, 5.0)) < 0.25, "Host receives Client 3D avatar movement over ENet")

	# 3. Atomic Presidential Candidate Slot Claim
	host_room.send_room_command({"cmd": "reserve_slot"})
	client_room.send_room_command({"cmd": "reserve_slot"})
	for _i in range(25):
		await process_frame
	var slots: Array = client_room.room_snapshot.get("presidential_slots", [])
	_check(slots.size() == 2, "Both citizens hold atomic presidential candidate slots (2/10)")

	# 4. Political Group + Role Application + Unauthorized Rejection + Leader Approval + Shared Task
	host_room.send_room_command({"cmd": "create_group", "group_id": "peoples_tomorrow"})
	for _i in range(15):
		await process_frame
	client_room.send_room_command({"cmd": "apply_role", "group_id": "peoples_tomorrow", "role": "campaign_manager"})
	for _i in range(20):
		await process_frame
	var pending: Array = host_room.room_snapshot.get("pending_applications", [])
	_check(pending.size() == 1, "Pending Campaign Manager application synced to Host dashboard")
	var app_id := String(pending[0].get("id", ""))

	# Client tries to self-approve -> denied!
	client_room.send_room_command({"cmd": "review_role", "application_id": app_id, "approve": true})
	for _i in range(20):
		await process_frame
	_check("unauthorized" in client_room.last_action_feedback.to_lower(), "Client self-approval denied authoritatively")

	# Host approves -> Client becomes Campaign Manager and earns shared task reward!
	host_room.send_room_command({"cmd": "review_role", "application_id": app_id, "approve": true})
	for _i in range(20):
		await process_frame
	client_room.send_room_command({"cmd": "complete_task", "group_id": "peoples_tomorrow", "task_id": "town_hall_1", "idempotency_key": "mp_task_k1"})
	for _i in range(20):
		await process_frame
	_check("3500" in client_room.last_action_feedback, "Approved Campaign Manager earns +₦500 shared task reward")

	# 5. Secret Ballots & Secrecy Check
	host_room.send_room_command({"cmd": "submit_ballot", "candidate_id": "cand_pt", "idempotency_key": "mp_bal_host"})
	client_room.send_room_command({"cmd": "submit_ballot", "candidate_id": "cand_cgm", "idempotency_key": "mp_bal_client"})
	for _i in range(25):
		await process_frame
	var tally: Dictionary = client_room.room_snapshot.get("tally", {})
	_check(int(tally.get("cand_pt", 0)) == 1 and int(tally.get("cand_cgm", 0)) == 1, "Deterministic secret ballot tally synced across both rooms")

	host_room.send_room_command({"cmd": "inspect_ballot", "target_account_id": client_room.local_account_id})
	_check("ballot_secrecy_enforced" in host_room.last_action_feedback, "Leader ballot inspection explicitly denied in playable room")

	client_room.leave_room()
	host_room.leave_room()
	client_room.queue_free()
	host_room.queue_free()
	await process_frame
