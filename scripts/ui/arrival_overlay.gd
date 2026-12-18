class_name ArrivalOverlay
extends Control
## Interactive morning commute intro connecting everyday Lagos life & danfo
## transport to arriving at Polling Unit 001.

signal transport_selected(mode: StringName)
signal arrival_finished

const GameStateScript := preload("res://scripts/story/game_state.gd")

var _is_open: bool = false
var _selected_mode: StringName = &""

@onready var _header: Label = %HeaderLabel
@onready var _story_label: Label = %StoryLabel
@onready var _choices_box: VBoxContainer = %ChoicesBox
@onready var _danfo_btn: Button = %DanfoButton
@onready var _keke_btn: Button = %KekeButton
@onready var _trek_btn: Button = %TrekButton
@onready var _enter_btn: Button = %EnterCourtyardButton


func _ready() -> void:
	hide()
	_danfo_btn.pressed.connect(func() -> void: _pick(&"danfo"))
	_keke_btn.pressed.connect(func() -> void: _pick(&"keke"))
	_trek_btn.pressed.connect(func() -> void: _pick(&"trek"))
	_enter_btn.pressed.connect(_finish)


func open_arrival(state: ElectionGameState) -> void:
	_is_open = true
	_selected_mode = &""
	_choices_box.show()
	_enter_btn.hide()

	var intro_tail := "You grab your fictional voter card from the table on Unity Row. It's 7:15 AM — Polling Unit 001 at Ilupeju Community Primary School is two kilometres away, and early morning transport is already thinning out before movement restrictions tighten."
	if state.origin == &"diaspora_returnee":
		intro_tail = "Jet-lagged after flying home on four days of annual leave, you check your voter card one last time. Remote voting isn't available, so reaching your registered Polling Unit 001 at Ilupeju Primary School in person is the whole reason you made this trip."
	elif state.origin == &"new_arrival":
		intro_tail = "Still getting used to Lagos mornings, you double-check your address note and voter card before stepping onto Unity Row. Your wallet has ₦%d — every naira counts today." % state.cash_naira

	_header.text = "7:15 AM  •  %s’s Election Morning" % state.citizen_name
	_story_label.text = "%s\n\nWallet: ₦%d fictional cash. How are you getting to Polling Unit 001?" % [intro_tail, state.cash_naira]
	_danfo_btn.disabled = state.cash_naira < 500
	_keke_btn.disabled = state.cash_naira < 400
	show()
	_danfo_btn.grab_focus.call_deferred()


func close_arrival() -> void:
	_is_open = false
	hide()


func is_arrival_open() -> bool:
	return _is_open


func _pick(mode: StringName) -> void:
	if not _is_open or _selected_mode != &"":
		return
	_selected_mode = mode
	transport_selected.emit(mode)
	_choices_box.hide()
	_enter_btn.show()

	match mode:
		&"danfo":
			_header.text = "Aboard Mr. Sanni’s Yellow Danfo"
			_story_label.text = "\"Ilupeju! Primary School! Enter with your change o, no ₦1,000 note this morning!\"\n\nChidi hangs by the sliding door joking with passengers while Mr. Sanni eases past the bumpy drainage crossing. Two passengers argue passionately over whether Unit 001 moved to the market junction. Minutes later, the bus brakes outside the school gate."
		&"keke":
			_header.text = "Sharing a Morning Keke With Bisi"
			_story_label.text = "You squeeze in beside Bisi and her blue cooler packed with chilled pure water and Gala.\n\n\"If this line takes four hours,\" she laughs over the engine hum, \"at least our neighbours won't faint under the sun.\" The keke drops you both right at the school crossing."
		&"trek":
			_header.text = "Walking Unity Row"
			_story_label.text = "You keep your fare safely in your pocket and set off on foot. Shops are half-shuttered, and on the unusually quiet asphalt road, neighbourhood boys have set up rubber slippers as goalposts for an impromptu election-morning football match.\n\nTwenty minutes later, the concrete pillars of Ilupeju Community Primary School come into view."

	_enter_btn.grab_focus.call_deferred()


func _finish() -> void:
	if not _is_open:
		return
	close_arrival()
	arrival_finished.emit()
