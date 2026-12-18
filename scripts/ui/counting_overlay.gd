class_name CountingOverlay
extends Control
## Interactive dusk counting & result-sheet verification encounter.
##
## Players compare three fictional Polling Unit 001 records side-by-side:
## witnessed public count, signed polling-unit sheet, and a viral WhatsApp
## forward — then identify the discrepancy and choose how to respond.

signal counting_completed(spotted_discrepancy: bool, action: StringName)
signal counting_cancelled

var _is_open: bool = false
var _spotted_discrepancy: bool = false

@onready var _step1_box: VBoxContainer = %Step1Box
@onready var _step2_box: VBoxContainer = %Step2Box
@onready var _feedback_label: Label = %FeedbackLabel


func _ready() -> void:
	hide()
	%SpotViralButton.pressed.connect(func() -> void: _choose_diagnosis(true, "Sharp eyes: the viral forward adds +40 to PT and pushes total votes to 156 — exceeding the 142 accredited voters! Meanwhile, the signed sheet matches what neighbours witnessed aloud."))
	%BlameSheetButton.pressed.connect(func() -> void: _choose_diagnosis(false, "Look closer: 48 + 57 + 31 + 6 equals 142 exactly, matching accredited voters. It's the viral WhatsApp forward (156 total) that doesn't add up!"))
	%AllMatchButton.pressed.connect(func() -> void: _choose_diagnosis(false, "Not quite: the viral WhatsApp forward lists PT as 88 (total 156 > 142 accredited), contradicting both the public count and the signed sheet."))

	%LogEvidenceButton.pressed.connect(func() -> void: _finish(&"log_verified_evidence"))
	%ShareForwardButton.pressed.connect(func() -> void: _finish(&"share_viral_unchecked"))
	%StayQuietButton.pressed.connect(func() -> void: _finish(&"keep_quiet_safe"))
	%CancelCountingButton.pressed.connect(_cancel)


func open_counting() -> void:
	if _is_open:
		return
	_is_open = true
	_spotted_discrepancy = false
	_step1_box.show()
	_step2_box.hide()
	_feedback_label.text = "Step 1 of 2: Compare all three columns carefully under the phone torchlights. What actually happened?"
	show()
	(%SpotViralButton as Button).grab_focus.call_deferred()


func close_counting() -> void:
	if not _is_open:
		return
	_is_open = false
	hide()


func is_counting_open() -> bool:
	return _is_open


func _input(event: InputEvent) -> void:
	if _is_open and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel()


func _choose_diagnosis(correct: bool, feedback: String) -> void:
	_spotted_discrepancy = correct
	_feedback_label.text = "%s\n\nStep 2 of 2: What will you do with what you just saw?" % feedback
	_step1_box.hide()
	_step2_box.show()
	(%LogEvidenceButton as Button).grab_focus.call_deferred()


func _finish(action: StringName) -> void:
	if not _is_open:
		return
	var spotted := _spotted_discrepancy
	close_counting()
	counting_completed.emit(spotted, action)


func _cancel() -> void:
	if not _is_open:
		return
	close_counting()
	counting_cancelled.emit()
