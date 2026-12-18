extends SceneTree
## Milestone M4 automated 2-client authoritative Election Room proof.
##
## Spins up a real Godot ENetMultiplayerPeer localhost server + 2 real connected
## ENetMultiplayerPeer clients inside SceneTree, verifying:
## 1) Real 2-client ENet connection & authoritative packet exchange
## 2) Atomic first-10 presidential slot reservation (R08 / R09)
## 3) Scoped group role application, unauthorized rejection, approval & revocation
## 4) Idempotent shared-task rewards & secret ballot submission (zero double-counts)
## 5) Ballot secrecy enforcement & clean disconnect/reconnect state recovery

const AuthorityScript := preload("res://scripts/network/election_room_authority.gd")
const PORT: int = 49731

var _checks: int = 0
var _failures: int = 0
var _authority: ElectionRoomAuthority
var _server_peer: ENetMultiplayerPeer
var _client1_peer: ENetMultiplayerPeer
var _client2_peer: ENetMultiplayerPeer
var _server_received: Array[Dictionary] = []
var _client1_received: Array[Dictionary] = []
var _client2_received: Array[Dictionary] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("FAIL: " + label)


func _poll_network(steps: int = 20) -> void:
	for _i in range(steps):
		if _server_peer != null:
			_server_peer.poll()
			while _server_peer.get_available_packet_count() > 0:
				var from_id := _server_peer.get_packet_peer()
				var pkt: Variant = bytes_to_var(_server_peer.get_packet())
				if pkt is Dictionary:
					var resp := _handle_server_command(from_id, pkt)
					_server_peer.set_target_peer(from_id)
					_server_peer.put_packet(var_to_bytes(resp))
		if _client1_peer != null:
			_client1_peer.poll()
			while _client1_peer.get_available_packet_count() > 0:
				var p1: Variant = bytes_to_var(_client1_peer.get_packet())
				if p1 is Dictionary:
					_client1_received.append(p1)
		if _client2_peer != null:
			_client2_peer.poll()
			while _client2_peer.get_available_packet_count() > 0:
				var p2: Variant = bytes_to_var(_client2_peer.get_packet())
				if p2 is Dictionary:
					_client2_received.append(p2)
		await process_frame


func _send_cmd(peer: ENetMultiplayerPeer, cmd: Dictionary) -> void:
	peer.set_target_peer(1)
	peer.put_packet(var_to_bytes(cmd))


func _handle_server_command(peer_id: int, cmd: Dictionary) -> Dictionary:
	_server_received.append(cmd)
	match String(cmd.get("cmd", "")):
		"join":
			return _authority.register_or_reconnect(String(cmd.account_id), String(cmd.display_name), peer_id)
		"reserve_slot":
			return _authority.reserve_presidential_slot(String(cmd.account_id))
		"create_group":
			return _authority.create_group(String(cmd.group_id), String(cmd.account_id))
		"apply_role":
			return _authority.apply_for_role(String(cmd.account_id), String(cmd.group_id), String(cmd.role))
		"review_role":
			return _authority.review_role_application(String(cmd.account_id), String(cmd.application_id), bool(cmd.approve))
		"revoke_role":
			return _authority.revoke_role(String(cmd.account_id), String(cmd.target_account_id), String(cmd.group_id))
		"complete_task":
			return _authority.complete_shared_task(String(cmd.account_id), String(cmd.group_id), String(cmd.task_id), String(cmd.idempotency_key))
		"submit_ballot":
			return _authority.submit_secret_ballot(String(cmd.account_id), String(cmd.candidate_id), String(cmd.idempotency_key))
		"inspect_ballot":
			return _authority.inspect_voter_ballot(String(cmd.account_id), String(cmd.target_account_id))
		_:
			return {"ok": false, "reason": "unknown_cmd"}


func _run() -> void:
	_authority = AuthorityScript.new()

	# 1. Start authoritative ENet server + 2 real local clients.
	_server_peer = ENetMultiplayerPeer.new()
	var srv_err := _server_peer.create_server(PORT, 8)
	_check(srv_err == OK, "ENet authoritative server binds localhost:%d" % PORT)

	_client1_peer = ENetMultiplayerPeer.new()
	_client2_peer = ENetMultiplayerPeer.new()
	_check(_client1_peer.create_client("127.0.0.1", PORT) == OK, "Client 1 ENet dial initiated")
	_check(_client2_peer.create_client("127.0.0.1", PORT) == OK, "Client 2 ENet dial initiated")
	await _poll_network(35)
	_check(_client1_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED, "Client 1 connected to authoritative server")
	_check(_client2_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED, "Client 2 connected to authoritative server")

	# 2. Both clients join Election Room.
	_send_cmd(_client1_peer, {"cmd": "join", "account_id": "acct_ada", "display_name": "Ada"})
	_send_cmd(_client2_peer, {"cmd": "join", "account_id": "acct_chidi", "display_name": "Chidi"})
	await _poll_network(20)
	_check(not _client1_received.is_empty() and bool(_client1_received.back().get("ok")), "Client 1 joined room cleanly")
	_check(not _client2_received.is_empty() and bool(_client2_received.back().get("ok")), "Client 2 joined room cleanly")

	# 3. Atomic First-10 Presidential Candidate Slot Reservation (R08 / R09).
	_send_cmd(_client1_peer, {"cmd": "reserve_slot", "account_id": "acct_ada"})
	_send_cmd(_client2_peer, {"cmd": "reserve_slot", "account_id": "acct_chidi"})
	await _poll_network(20)
	_check(bool(_client1_received.back().get("ok")) and int(_client1_received.back().get("slot_number")) == 1, "Client 1 claimed presidential slot 1")
	_check(bool(_client2_received.back().get("ok")) and int(_client2_received.back().get("slot_number")) == 2, "Client 2 claimed presidential slot 2")

	# Duplicate reservation from Client 1 rejected idempotently.
	_send_cmd(_client1_peer, {"cmd": "reserve_slot", "account_id": "acct_ada"})
	await _poll_network(15)
	_check(not bool(_client1_received.back().get("ok")) and _client1_received.back().get("reason") == "already_reserved", "duplicate presidential slot request rejected")

	# Fill remaining 8 slots (slots 3..10), then verify 11th & 12th registrants are rejected.
	for i: int in range(3, 13):
		var cid := "acct_voter_%d" % i
		_authority.register_or_reconnect(cid, "Voter %d" % i, 100 + i)
		var res := _authority.reserve_presidential_slot(cid)
		if i <= 10:
			_check(bool(res.get("ok")) and int(res.get("slot_number")) == i, "slot %d granted atomically" % i)
		else:
			_check(not bool(res.get("ok")) and res.get("reason") == "slots_full", "registrant %d rejected when 10 slots are full" % i)
	_check(_authority.presidential_slots.size() == 10, "presidential capacity strictly capped at 10")

	# 4. Scoped Team Roles, Unauthorized Rejection, Approval, Shared Task & Revocation.
	_send_cmd(_client1_peer, {"cmd": "create_group", "account_id": "acct_ada", "group_id": "peoples_tomorrow"})
	await _poll_network(15)
	_check(bool(_client1_received.back().get("ok")), "Client 1 created political group as leader")

	_send_cmd(_client2_peer, {"cmd": "apply_role", "account_id": "acct_chidi", "group_id": "peoples_tomorrow", "role": "campaign_manager"})
	await _poll_network(15)
	var app_id := String(_client2_received.back().get("application_id", ""))
	_check(not app_id.is_empty(), "Client 2 submitted campaign_manager application")

	# Client 2 tries to self-approve -> server MUST reject!
	_send_cmd(_client2_peer, {"cmd": "review_role", "account_id": "acct_chidi", "application_id": app_id, "approve": true})
	await _poll_network(15)
	_check(not bool(_client2_received.back().get("ok")) and _client2_received.back().get("reason") == "unauthorized", "unauthorized self-approval rejected by server")

	# Client 1 (leader) approves -> role granted.
	_send_cmd(_client1_peer, {"cmd": "review_role", "account_id": "acct_ada", "application_id": app_id, "approve": true})
	await _poll_network(15)
	_check(bool(_client1_received.back().get("ok")) and _client1_received.back().get("status") == "accepted", "authorized leader approved campaign_manager role")

	# Client 2 completes shared task twice with same idempotency_key -> rewarded strictly once!
	_send_cmd(_client2_peer, {"cmd": "complete_task", "account_id": "acct_chidi", "group_id": "peoples_tomorrow", "task_id": "town_hall_01", "idempotency_key": "idem_task_1"})
	await _poll_network(15)
	_check(bool(_client2_received.back().get("ok")) and int(_client2_received.back().get("cash_naira")) == 3500, "shared task granted ₦500 reward once")
	_send_cmd(_client2_peer, {"cmd": "complete_task", "account_id": "acct_chidi", "group_id": "peoples_tomorrow", "task_id": "town_hall_01", "idempotency_key": "idem_task_1"})
	await _poll_network(15)
	_check(bool(_client2_received.back().get("duplicate")) and int(_client2_received.back().get("cash_naira")) == 3500, "retried shared task does not duplicate reward")

	# Leader revokes Client 2's role -> immediately loses task permission.
	_send_cmd(_client1_peer, {"cmd": "revoke_role", "account_id": "acct_ada", "target_account_id": "acct_chidi", "group_id": "peoples_tomorrow"})
	await _poll_network(15)
	_check(bool(_client1_received.back().get("ok")), "leader revoked campaign_manager role")
	_send_cmd(_client2_peer, {"cmd": "complete_task", "account_id": "acct_chidi", "group_id": "peoples_tomorrow", "task_id": "town_hall_02", "idempotency_key": "idem_task_2"})
	await _poll_network(15)
	_check(not bool(_client2_received.back().get("ok")) and _client2_received.back().get("reason") == "not_a_member", "revoked member immediately loses group permissions")

	# 5. Secret Ballot Integrity, Retry Idempotency & Secrecy Enforcement.
	_send_cmd(_client1_peer, {"cmd": "submit_ballot", "account_id": "acct_ada", "candidate_id": "cand_cgm", "idempotency_key": "idem_ballot_ada"})
	_send_cmd(_client2_peer, {"cmd": "submit_ballot", "account_id": "acct_chidi", "candidate_id": "cand_pt", "idempotency_key": "idem_ballot_chidi"})
	await _poll_network(20)
	_check(bool(_client1_received.back().get("ok")) and not _client1_received.back().has("candidate_id"), "Client 1 secret ballot accepted with generic receipt")
	_check(bool(_client2_received.back().get("ok")) and not _client2_received.back().has("candidate_id"), "Client 2 secret ballot accepted with generic receipt")

	# Retry same ballot idempotency key (simulated lost ACK) -> returns prior ACK without double count!
	_send_cmd(_client2_peer, {"cmd": "submit_ballot", "account_id": "acct_chidi", "candidate_id": "cand_pt", "idempotency_key": "idem_ballot_chidi"})
	await _poll_network(15)
	_check(bool(_client2_received.back().get("ok")) and bool(_client2_received.back().get("replayed_ack")), "retried ballot returns prior ACK safely")

	# Distinct second ballot from Client 2 -> rejected!
	_send_cmd(_client2_peer, {"cmd": "submit_ballot", "account_id": "acct_chidi", "candidate_id": "cand_cgm", "idempotency_key": "idem_ballot_chidi_2"})
	await _poll_network(15)
	_check(not bool(_client2_received.back().get("ok")) and _client2_received.back().get("reason") == "already_voted", "second ballot from same voter rejected")

	# Leader attempts to inspect Client 2's ballot -> strictly denied!
	_send_cmd(_client1_peer, {"cmd": "inspect_ballot", "account_id": "acct_ada", "target_account_id": "acct_chidi"})
	await _poll_network(15)
	_check(not bool(_client1_received.back().get("ok")) and _client1_received.back().get("reason") == "ballot_secrecy_enforced", "group leader cannot inspect citizen ballot choice")

	var tally := _authority.get_deterministic_tally()
	_check(int(tally.get("cand_cgm", 0)) == 1 and int(tally.get("cand_pt", 0)) == 1, "deterministic ballot tally equals exact accepted ballots (no double count)")

	# 6. Disconnect & Reconnect Recovery over real ENet!
	_client2_peer.close()
	_client2_peer = null
	_authority.mark_disconnected("acct_chidi")
	await _poll_network(10)
	_client2_peer = ENetMultiplayerPeer.new()
	_check(_client2_peer.create_client("127.0.0.1", PORT) == OK, "Client 2 reconnect dial initiated")
	await _poll_network(35)
	_check(_client2_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED, "Client 2 reconnected cleanly")
	_send_cmd(_client2_peer, {"cmd": "join", "account_id": "acct_chidi", "display_name": "Chidi"})
	await _poll_network(20)
	var recon: Dictionary = _client2_received.back()
	var snap: Dictionary = recon.get("snapshot", {})
	_check(bool(recon.get("reconnected")) and bool(snap.get("has_presidential_slot")) and bool(snap.get("has_voted")) and int(snap.get("cash_naira")) == 3500, "reconnected client restores committed slot, vote status, and wallet without duplication")

	_client1_peer.close()
	_client2_peer.close()
	_server_peer.close()
	await process_frame

	print("M4 2-client authority checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
