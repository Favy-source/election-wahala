class_name AuthService
extends RefCounted
## Real player account authentication & session token service.
##
## Zero pre-existing mock accounts: multiplayer rooms are strictly populated by
## real human players who sign up and sign in. Passwords are stored strictly as
## per-account salted SHA-256 hashes; plaintext passwords are never persisted.

const DEFAULT_DB_PATH := "user://election_wahala_auth_db.json"
const SESSION_TTL_SEC: int = 86400

var db_path: String = DEFAULT_DB_PATH
var accounts: Dictionary = {} # account_id -> { account_id, username, email, salt, password_hash, appearance, created_at }
var sessions: Dictionary = {} # token -> { account_id, username, issued_at, expires_at }
var _crypto := Crypto.new()


func _init(p_db_path: String = DEFAULT_DB_PATH, auto_load: bool = true) -> void:
	db_path = p_db_path
	if auto_load:
		load_db()


func sign_up(username: String, email: String, password: String, appearance: Dictionary = {}) -> Dictionary:
	var clean_user := username.strip_edges()
	var clean_email := email.strip_edges().to_lower()
	if not _is_valid_username(clean_user):
		return {"ok": false, "reason": "invalid_username", "message": "Username must be 3-20 letters, numbers, or underscores."}
	if not _is_valid_email(clean_email):
		return {"ok": false, "reason": "invalid_email", "message": "Please enter a valid email address."}
	if password.length() < 6:
		return {"ok": false, "reason": "weak_password", "message": "Password must be at least 6 characters."}

	for aid: String in accounts:
		var acc: Dictionary = accounts[aid]
		if String(acc.get("username", "")).to_lower() == clean_user.to_lower():
			return {"ok": false, "reason": "username_taken", "message": "That username is already registered."}
		if String(acc.get("email", "")).to_lower() == clean_email:
			return {"ok": false, "reason": "email_taken", "message": "That email is already registered."}

	var salt := _random_hex(16)
	var account_id := "usr_%s" % _random_hex(8)
	var now := int(Time.get_unix_time_from_system())
	var acc_record := {
		"account_id": account_id,
		"username": clean_user,
		"email": clean_email,
		"salt": salt,
		"password_hash": _hash_password(salt, password),
		"appearance": appearance.duplicate(true),
		"created_at": now,
	}
	accounts[account_id] = acc_record
	save_db()

	var token := _issue_session(account_id, clean_user)
	return {
		"ok": true,
		"account_id": account_id,
		"username": clean_user,
		"session_token": token,
		"appearance": acc_record.appearance.duplicate(true),
	}


func sign_in(identifier: String, password: String) -> Dictionary:
	var clean_id := identifier.strip_edges().to_lower()
	if clean_id.is_empty() or password.is_empty():
		return {"ok": false, "reason": "missing_credentials", "message": "Enter both username/email and password."}

	var matched: Dictionary = {}
	for aid: String in accounts:
		var acc: Dictionary = accounts[aid]
		if String(acc.get("username", "")).to_lower() == clean_id or String(acc.get("email", "")).to_lower() == clean_id:
			matched = acc
			break

	if matched.is_empty():
		return {"ok": false, "reason": "invalid_credentials", "message": "Invalid username/email or password."}

	var expected_hash := String(matched.get("password_hash", ""))
	var candidate_hash := _hash_password(String(matched.get("salt", "")), password)
	if not _constant_time_equals(expected_hash, candidate_hash):
		return {"ok": false, "reason": "invalid_credentials", "message": "Invalid username/email or password."}

	var aid := String(matched.account_id)
	var uname := String(matched.username)
	var token := _issue_session(aid, uname)
	return {
		"ok": true,
		"account_id": aid,
		"username": uname,
		"session_token": token,
		"appearance": (matched.get("appearance", {}) as Dictionary).duplicate(true),
	}


func validate_session(token: String) -> Dictionary:
	if token.is_empty() or not sessions.has(token):
		return {"ok": false, "reason": "invalid_session"}
	var sess: Dictionary = sessions[token]
	var now := int(Time.get_unix_time_from_system())
	if now > int(sess.get("expires_at", 0)):
		sessions.erase(token)
		return {"ok": false, "reason": "session_expired"}
	var aid := String(sess.get("account_id", ""))
	if not accounts.has(aid):
		return {"ok": false, "reason": "account_missing"}
	var acc: Dictionary = accounts[aid]
	return {
		"ok": true,
		"account_id": aid,
		"username": String(acc.get("username", "Citizen")),
		"appearance": (acc.get("appearance", {}) as Dictionary).duplicate(true),
	}


func sign_out(token: String) -> void:
	sessions.erase(token)


func update_appearance(token: String, appearance: Dictionary) -> Dictionary:
	var check := validate_session(token)
	if not bool(check.get("ok")):
		return check
	var aid := String(check.account_id)
	accounts[aid]["appearance"] = appearance.duplicate(true)
	save_db()
	return {"ok": true, "appearance": accounts[aid]["appearance"].duplicate(true)}


func save_db() -> bool:
	if db_path.is_empty():
		return false
	var f := FileAccess.open(db_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"version": 1, "accounts": accounts}, "\t"))
	f.close()
	return true


func load_db() -> bool:
	if db_path.is_empty() or not FileAccess.file_exists(db_path):
		return false
	var raw := FileAccess.get_file_as_string(db_path)
	var json := JSON.new()
	if json.parse(raw) != OK or not (json.data is Dictionary):
		return false
	var data: Dictionary = json.data
	var loaded: Variant = data.get("accounts", {})
	if loaded is Dictionary:
		accounts = (loaded as Dictionary).duplicate(true)
		return true
	return false


func _issue_session(account_id: String, username: String) -> String:
	var token := "ses_%s" % _random_hex(24)
	var now := int(Time.get_unix_time_from_system())
	sessions[token] = {
		"account_id": account_id,
		"username": username,
		"issued_at": now,
		"expires_at": now + SESSION_TTL_SEC,
	}
	return token


func _random_hex(byte_count: int) -> String:
	return _crypto.generate_random_bytes(byte_count).hex_encode()


static func _hash_password(salt: String, password: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(("ew_v1:%s:%s" % [salt, password]).to_utf8_buffer())
	return ctx.finish().hex_encode()


static func _constant_time_equals(a: String, b: String) -> bool:
	if a.length() != b.length():
		return false
	var diff: int = 0
	for i: int in range(a.length()):
		diff |= a.unicode_at(i) ^ b.unicode_at(i)
	return diff == 0


static func _is_valid_username(u: String) -> bool:
	if u.length() < 3 or u.length() > 20:
		return false
	for i: int in range(u.length()):
		var ch := u.unicode_at(i)
		var is_letter := (ch >= 65 and ch <= 90) or (ch >= 97 and ch <= 122)
		var is_digit := ch >= 48 and ch <= 57
		var is_under := ch == 95
		if not (is_letter or is_digit or is_under):
			return false
	return true


static func _is_valid_email(e: String) -> bool:
	var at_idx := e.find("@")
	if at_idx <= 0 or at_idx != e.rfind("@"):
		return false
	var domain := e.substr(at_idx + 1)
	var dot_idx := domain.find(".")
	return dot_idx > 0 and dot_idx < domain.length() - 1
