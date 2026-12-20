class_name InviteManager
extends RefCounted
## Cryptographic Friend Invite & Room Access Control Manager.
##
## Generates unambiguous invite codes (e.g. WD04-7K2P-9M), enforces invite-only
## admission when enabled, tracks max uses & revocations, and records a clear
## redemption audit trail.

const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" # Omits 0/O/1/I for readability

var invite_only: bool = true
var host_account_id: String = ""
var invites: Dictionary = {} # code -> { code, created_by, target_handle, max_uses, uses, redeemed_by: Array[String], revoked, created_at }
var _crypto := Crypto.new()


func create_invite(creator_account_id: String, max_uses: int = 4, target_handle: String = "") -> Dictionary:
	if creator_account_id.strip_edges().is_empty():
		return {"ok": false, "reason": "invalid_creator"}
	var code := _generate_code()
	var record := {
		"code": code,
		"created_by": creator_account_id,
		"target_handle": target_handle.strip_edges(),
		"max_uses": maxi(1, max_uses),
		"uses": 0,
		"redeemed_by": [],
		"revoked": false,
		"created_at": int(Time.get_unix_time_from_system()),
	}
	invites[code] = record
	return {"ok": true, "invite": record.duplicate(true)}


func validate_and_redeem(raw_code: String, joiner_account_id: String, joiner_username: String = "") -> Dictionary:
	if joiner_account_id == host_account_id:
		return {"ok": true, "reason": "host_exempt"}
	if not invite_only:
		return {"ok": true, "reason": "room_open"}

	var code := raw_code.strip_edges().to_upper()
	if code.is_empty():
		return {"ok": false, "reason": "invite_required", "message": "This room is invite-only. Enter a friend's invite code."}
	if not invites.has(code):
		return {"ok": false, "reason": "invite_invalid", "message": "Invite code not recognized."}

	var inv: Dictionary = invites[code]
	if bool(inv.get("revoked", false)):
		return {"ok": false, "reason": "invite_revoked", "message": "That invite code was revoked by the host."}

	var redeemed_by: Array = inv.get("redeemed_by", [])
	# Reconnecting player who already redeemed this invite is allowed back cleanly.
	if joiner_account_id in redeemed_by:
		return {"ok": true, "reason": "already_admitted", "code": code}

	if int(inv.get("uses", 0)) >= int(inv.get("max_uses", 1)):
		return {"ok": false, "reason": "invite_exhausted", "message": "That invite code has reached its maximum uses."}

	var target := String(inv.get("target_handle", "")).strip_edges().to_lower()
	if not target.is_empty() and joiner_username.strip_edges().to_lower() != target:
		return {"ok": false, "reason": "invite_target_mismatch", "message": "This invite was issued for a different friend."}

	inv["uses"] = int(inv.get("uses", 0)) + 1
	redeemed_by.append(joiner_account_id)
	inv["redeemed_by"] = redeemed_by
	return {"ok": true, "reason": "redeemed", "code": code}


func revoke_invite(requester_account_id: String, raw_code: String) -> Dictionary:
	var code := raw_code.strip_edges().to_upper()
	if not invites.has(code):
		return {"ok": false, "reason": "invite_invalid"}
	var inv: Dictionary = invites[code]
	if requester_account_id != host_account_id and requester_account_id != String(inv.get("created_by", "")):
		return {"ok": false, "reason": "unauthorized"}
	inv["revoked"] = true
	return {"ok": true, "code": code}


func get_active_invites() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for code: String in invites:
		var inv: Dictionary = invites[code]
		if not bool(inv.get("revoked", false)) and int(inv.get("uses", 0)) < int(inv.get("max_uses", 1)):
			out.append(inv.duplicate(true))
	return out


func _generate_code() -> String:
	var raw := _crypto.generate_random_bytes(6)
	var chars := ""
	for i: int in range(6):
		chars += ALPHABET[int(raw[i]) % ALPHABET.length()]
	return "WD04-%s-%s" % [chars.substr(0, 4), chars.substr(4, 2)]
