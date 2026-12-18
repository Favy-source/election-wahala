class_name SliceSession
extends RefCounted
## Lightweight in-memory handoff between scenes (Unity Row -> Polling Unit 001).
##
## Allows ElectionGameState to transition cleanly across scene loads without
## adding an autoload singleton or breaking standalone test scenes.

static var active_state: ElectionGameState = null
static var skip_title_on_polling_entry: bool = false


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
