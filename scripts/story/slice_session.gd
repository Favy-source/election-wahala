class_name SliceSession
extends RefCounted
## Lightweight in-memory handoff between scenes (Unity Row -> Polling Unit 001).
##
## Allows ElectionGameState to transition cleanly across scene loads without
## adding an autoload singleton or breaking standalone test scenes.

static var active_state: ElectionGameState = null
static var skip_title_on_polling_entry: bool = false
static var multiplayer_state_id: String = "lagos"
static var national_state_tallies: Dictionary = {}


static func record_state_tally(state_id: String, tally: Dictionary) -> void:
	var clean_id := state_id.strip_edges().to_lower()
	if clean_id.is_empty() or tally.is_empty():
		return
	var cur: Dictionary = national_state_tallies.get(clean_id, {"cand_pt": 0, "cand_cgm": 0, "cand_ftp": 0})
	for cid: String in ["cand_pt", "cand_cgm", "cand_ftp"]:
		cur[cid] = maxi(int(cur.get(cid, 0)), int(tally.get(cid, 0)))
	national_state_tallies[clean_id] = cur


static func clear_national_tallies() -> void:
	national_state_tallies.clear()


static func handoff_to_polling_unit(state: ElectionGameState) -> void:
	active_state = state
	skip_title_on_polling_entry = true


static func consume_handoff() -> ElectionGameState:
	var st := active_state
	active_state = null
	skip_title_on_polling_entry = false
	return st


static func clear() -> void:
	active_state = null
	skip_title_on_polling_entry = false
	multiplayer_state_id = "lagos"
