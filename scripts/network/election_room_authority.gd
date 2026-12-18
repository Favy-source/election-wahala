class_name ElectionRoomAuthority
extends RefCounted
## Authoritative server-side Election Room model (Milestone M4 technical proof).
##
## Enforces server ownership of:
## - Atomic first-10 presidential candidate slot reservations (R08 / R09)
## - Scoped political group roles, applications, revocations, and audit logs
## - Idempotent shared-task rewards and reconnect state restoration
## - Secret ballots (strictly separated from voter receipts; unreadable by leaders)

const MAX_PRESIDENTIAL_SLOTS: int = 10

var room_id: String = "room_001"
var accounts: Dictionary = {} # account_id -> { display_name, peer_id, connected, cash_naira, completed_tasks }
var presidential_slots: Array[String] = [] # Ordered list of account_ids (max 10)
var groups: Dictionary = {} # group_id -> { leader_id, members: Dictionary[account_id -> role] }
var applications: Dictionary = {} # app_id -> { id, account_id, group_id, role, status }
var audit_log: Array[Dictionary] = []

# Secret ballot separation: _voted_accounts tracks eligibility consumption only,
# while _ballot_tallies stores strictly anonymized candidate counts.
var _voted_accounts: Dictionary = {} # account_id -> true
var _ballot_idempotency: Dictionary = {} # idempotency_key -> generic ack Dictionary
var _ballot_tallies: Dictionary = {} # candidate_id -> int
var _task_idempotency: Dictionary = {} # idempotency_key -> true
var _next_app_seq: int = 1


func register_or_reconnect(account_id: String, display_name: String, peer_id: int) -> Dictionary:
	if account_id.strip_edges().is_empty():
		return {"ok": false, "reason": "invalid_account"}
	var reconnected := accounts.has(account_id)
	if not reconnected:
		accounts[account_id] = {
			"account_id": account_id,
			"display_name": display_name,
			"peer_id": peer_id,
			"connected": true,
			"cash_naira": 3000,
			"completed_tasks": [],
		}
	else:
		accounts[account_id]["peer_id"] = peer_id
		accounts[account_id]["connected"] = true
	return {
		"ok": true,
		"reconnected": reconnected,
		"snapshot": get_account_snapshot(account_id),
	}


func mark_disconnected(account_id: String) -> void:
	if accounts.has(account_id):
		accounts[account_id]["connected"] = false
		accounts[account_id]["peer_id"] = -1


func get_account_snapshot(account_id: String) -> Dictionary:
	if not accounts.has(account_id):
		return {}
	var acc: Dictionary = accounts[account_id]
	return {
		"account_id": account_id,
		"display_name": acc.display_name,
		"cash_naira": acc.cash_naira,
		"has_presidential_slot": account_id in presidential_slots,
		"presidential_slots_claimed": presidential_slots.size(),
		"presidential_slots_max": MAX_PRESIDENTIAL_SLOTS,
		"has_voted": _voted_accounts.has(account_id),
		"roles": _roles_for_account(account_id),
	}


func reserve_presidential_slot(account_id: String) -> Dictionary:
	if not accounts.has(account_id):
		return {"ok": false, "reason": "unknown_account"}
	if account_id in presidential_slots:
		return {"ok": false, "reason": "already_reserved", "slot_number": presidential_slots.find(account_id) + 1}
	if presidential_slots.size() >= MAX_PRESIDENTIAL_SLOTS:
		return {"ok": false, "reason": "slots_full", "claimed": presidential_slots.size()}
	presidential_slots.append(account_id)
	var slot_num := presidential_slots.size()
	_audit(account_id, account_id, "reserve_presidential_slot", "slot_%d" % slot_num)
	return {"ok": true, "slot_number": slot_num, "claimed": presidential_slots.size()}


func create_group(group_id: String, leader_account_id: String) -> Dictionary:
	if not accounts.has(leader_account_id):
		return {"ok": false, "reason": "unknown_account"}
	if groups.has(group_id):
		return {"ok": false, "reason": "group_exists"}
	groups[group_id] = {
		"leader_id": leader_account_id,
		"members": {leader_account_id: "leader"},
	}
	_audit(leader_account_id, group_id, "create_group", "leader")
	return {"ok": true, "group_id": group_id}


func apply_for_role(account_id: String, group_id: String, role_name: String) -> Dictionary:
	if not accounts.has(account_id) or not groups.has(group_id):
		return {"ok": false, "reason": "invalid_target"}
	var app_id := "app_%d" % _next_app_seq
	_next_app_seq += 1
	applications[app_id] = {
		"id": app_id,
		"account_id": account_id,
		"group_id": group_id,
		"role": role_name,
		"status": "submitted",
	}
	return {"ok": true, "application_id": app_id}


func review_role_application(reviewer_account_id: String, application_id: String, approve: bool) -> Dictionary:
	if not applications.has(application_id):
		return {"ok": false, "reason": "unknown_application"}
	var app: Dictionary = applications[application_id]
	var group: Dictionary = groups.get(app.group_id, {})
	if group.is_empty() or group.get("leader_id") != reviewer_account_id:
		_audit(reviewer_account_id, String(app.account_id), "unauthorized_role_review_denied", String(app.role))
		return {"ok": false, "reason": "unauthorized"}
	if app.status != "submitted":
		return {"ok": false, "reason": "already_reviewed"}

	if approve:
		app["status"] = "accepted"
		group.members[app.account_id] = app.role
		_audit(reviewer_account_id, String(app.account_id), "role_assigned", "%s:%s" % [app.group_id, app.role])
	else:
		app["status"] = "declined"
		_audit(reviewer_account_id, String(app.account_id), "role_declined", "%s:%s" % [app.group_id, app.role])
	return {"ok": true, "status": app.status}


func revoke_role(reviewer_account_id: String, target_account_id: String, group_id: String) -> Dictionary:
	var group: Dictionary = groups.get(group_id, {})
	if group.is_empty() or group.get("leader_id") != reviewer_account_id:
		return {"ok": false, "reason": "unauthorized"}
	if target_account_id == reviewer_account_id:
		return {"ok": false, "reason": "cannot_revoke_self_leader"}
	var old_role: String = String(group.members.get(target_account_id, ""))
	if old_role.is_empty():
		return {"ok": false, "reason": "not_a_member"}
	group.members.erase(target_account_id)
	_audit(reviewer_account_id, target_account_id, "role_revoked", "%s:%s" % [group_id, old_role])
	return {"ok": true, "revoked_role": old_role}


func complete_shared_task(account_id: String, group_id: String, task_id: String, idempotency_key: String, reward_naira: int = 500) -> Dictionary:
	if not accounts.has(account_id) or not groups.has(group_id):
		return {"ok": false, "reason": "invalid_target"}
	var group: Dictionary = groups[group_id]
	if not group.members.has(account_id):
		return {"ok": false, "reason": "not_a_member"}
	if _task_idempotency.has(idempotency_key):
		return {"ok": true, "duplicate": true, "cash_naira": accounts[account_id].cash_naira}
	_task_idempotency[idempotency_key] = true
	accounts[account_id].cash_naira += maxi(0, reward_naira)
	accounts[account_id].completed_tasks.append(task_id)
	_audit(account_id, group_id, "shared_task_completed", "%s:+%d" % [task_id, reward_naira])
	return {"ok": true, "duplicate": false, "cash_naira": accounts[account_id].cash_naira}


func submit_secret_ballot(account_id: String, candidate_id: String, idempotency_key: String) -> Dictionary:
	if not accounts.has(account_id) or candidate_id.strip_edges().is_empty() or idempotency_key.strip_edges().is_empty():
		return {"ok": false, "reason": "invalid_request"}
	if _ballot_idempotency.has(idempotency_key):
		# Safe retry after lost ACK: return generic receipt without counting twice.
		var prior: Dictionary = _ballot_idempotency[idempotency_key].duplicate()
		prior["replayed_ack"] = true
		return prior
	if _voted_accounts.has(account_id):
		return {"ok": false, "reason": "already_voted"}

	_voted_accounts[account_id] = true
	_ballot_tallies[candidate_id] = int(_ballot_tallies.get(candidate_id, 0)) + 1
	# Generic acknowledgement deliberately omits candidate_id.
	var ack := {
		"ok": true,
		"replayed_ack": false,
		"receipt": "ballot_accepted_unit_001",
	}
	_ballot_idempotency[idempotency_key] = ack
	return ack


## Explicitly proves no leader or campaign manager can inspect another voter's ballot choice.
func inspect_voter_ballot(_requester_account_id: String, _target_account_id: String) -> Dictionary:
	return {"ok": false, "reason": "ballot_secrecy_enforced"}


func get_deterministic_tally() -> Dictionary:
	return _ballot_tallies.duplicate(true)


func _roles_for_account(account_id: String) -> Dictionary:
	var result := {}
	for group_id: String in groups:
		var members: Dictionary = groups[group_id].members
		if members.has(account_id):
			result[group_id] = members[account_id]
	return result


func _audit(actor: String, target: String, action: String, detail: String) -> void:
	audit_log.append({
		"actor": actor,
		"target": target,
		"action": action,
		"detail": detail,
	})
