class_name BallotOverlay
extends Control
## Private secret-ballot UI for Polling Unit 001.
##
## Enforces secret ballot integrity by design: emits only whether the citizen
## cast a ballot or abstained — never exposing which fictional party was picked.

signal ballot_completed(did_vote: bool)
signal ballot_cancelled

const PARTIES: Array[Dictionary] = [
	{
		"id": "peoples_tomorrow",
		"name": "People’s Tomorrow (PT)",
		"tagline": "Fictional platform: local drainage & small-business credit",
	},
	{
		"id": "common_ground",
		"name": "Common Ground Movement (CGM)",
		"tagline": "Fictional platform: public schools & transport reliability",
	},
	{
		"id": "forward_together",
		"name": "Forward Together Party (FTP)",
		"tagline": "Fictional platform: power infrastructure & youth jobs",
	},
]

var _selected_party_id: String = ""
var _is_open: bool = false

@onready var _option_list: VBoxContainer = %OptionList
@onready var _status_label: Label = %StatusLabel
@onready var _confirm_button: Button = %ConfirmButton
@onready var _abstain_button: Button = %AbstainButton
@onready var _cancel_button: Button = %CancelButton


func _ready() -> void:
	hide()
	_confirm_button.pressed.connect(_on_confirm_pressed)
	_abstain_button.pressed.connect(_on_abstain_pressed)
	_cancel_button.pressed.connect(_on_cancel_pressed)
	_build_party_buttons()


func open_ballot() -> void:
	if _is_open:
		return
	_is_open = true
	_selected_party_id = ""
	_confirm_button.disabled = true
	_status_label.text = "Select one fictional party below, or choose Abstain. Your vote is strictly secret."
	show()
	_focus_first.call_deferred()


func close_ballot() -> void:
	if not _is_open:
		return
	_is_open = false
	_selected_party_id = ""
	hide()


func is_ballot_open() -> bool:
	return _is_open


func _input(event: InputEvent) -> void:
	if _is_open and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_cancel_pressed()


func _build_party_buttons() -> void:
	for child: Node in _option_list.get_children():
		child.queue_free()
	for party: Dictionary in PARTIES:
		var btn := Button.new()
		btn.name = "Party_%s" % party.id
		btn.text = "%s\n%s" % [party.name, party.tagline]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size.y = 54.0
		btn.add_theme_font_size_override(&"font_size", 17)
		btn.pressed.connect(_on_party_chosen.bind(String(party.id), String(party.name)))
		_option_list.add_child(btn)


func _focus_first() -> void:
	if _is_open and _option_list.get_child_count() > 0:
		(_option_list.get_child(0) as Button).grab_focus()


func _on_party_chosen(party_id: String, party_name: String) -> void:
	_selected_party_id = party_id
	_confirm_button.disabled = false
	_status_label.text = "Marked: %s. Press 'Cast Secret Ballot' to drop it into the box." % party_name


func _on_confirm_pressed() -> void:
	if not _is_open or _selected_party_id.is_empty():
		return
	# Deliberately discard _selected_party_id without passing it anywhere.
	close_ballot()
	ballot_completed.emit(true)


func _on_abstain_pressed() -> void:
	if not _is_open:
		return
	close_ballot()
	ballot_completed.emit(false)


func _on_cancel_pressed() -> void:
	if not _is_open:
		return
	close_ballot()
	ballot_cancelled.emit()
