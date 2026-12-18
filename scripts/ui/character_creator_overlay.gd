class_name CharacterCreatorOverlay
extends Control
## Expressive Create Your Citizen studio with live 3D turntable preview,
## headwear, eyewear, build presets, Ankara/Adire fabrics, origin, and priority.

signal preview_profile_changed(profile: Dictionary)
signal turntable_rotate_requested(delta_radians: float)
signal citizen_profile_confirmed(profile: Dictionary)
signal creator_cancelled

const GameStateScript := preload("res://scripts/story/game_state.gd")

const QUICK_NAMES: Array[String] = ["Ada", "Chiamaka", "Tunde", "Ibrahim", "Yemi", "Ngozi"]
const SKIN_ORDER: Array[StringName] = [&"deep_espresso", &"rich_mahogany", &"warm_bronze", &"golden_caramel"]
const OUTFIT_ORDER: Array[StringName] = [&"casual_teal", &"ankara_maroon", &"adire_indigo", &"sunny_ochre", &"crisp_white", &"green_heritage"]
const HEADWEAR_ORDER: Array[StringName] = [&"none", &"headtie", &"gele", &"fila", &"cap"]
const EYEWEAR_ORDER: Array[StringName] = [&"none", &"glasses", &"sunglasses"]
const BUILD_ORDER: Array[StringName] = [&"petite", &"average", &"tall", &"broad"]
const ORIGIN_ORDER: Array[StringName] = [&"local_resident", &"new_arrival", &"diaspora_returnee"]
const PRIORITY_ORDER: Array[StringName] = [&"livelihood", &"family", &"community"]

var _name_idx: int = 0
var _skin_idx: int = 1
var _outfit_idx: int = 1
var _headwear_idx: int = 0
var _eyewear_idx: int = 0
var _build_idx: int = 1
var _origin_idx: int = 0
var _priority_idx: int = 0
var _is_open: bool = false

@onready var _name_input: LineEdit = %NameInput
@onready var _skin_label: Label = %SkinValueLabel
@onready var _outfit_label: Label = %OutfitValueLabel
@onready var _headwear_label: Label = %HeadwearValueLabel
@onready var _eyewear_label: Label = %EyewearValueLabel
@onready var _build_label: Label = %BuildValueLabel
@onready var _origin_label: Label = %OriginValueLabel
@onready var _origin_summary: Label = %OriginSummaryLabel
@onready var _priority_label: Label = %PriorityValueLabel


func _ready() -> void:
	hide()
	%NameSuggestButton.pressed.connect(_cycle_name)
	%SkinPrevButton.pressed.connect(func() -> void: _cycle(&"skin", -1))
	%SkinNextButton.pressed.connect(func() -> void: _cycle(&"skin", 1))
	%OutfitPrevButton.pressed.connect(func() -> void: _cycle(&"outfit", -1))
	%OutfitNextButton.pressed.connect(func() -> void: _cycle(&"outfit", 1))
	%HeadwearPrevButton.pressed.connect(func() -> void: _cycle(&"headwear", -1))
	%HeadwearNextButton.pressed.connect(func() -> void: _cycle(&"headwear", 1))
	%EyewearPrevButton.pressed.connect(func() -> void: _cycle(&"eyewear", -1))
	%EyewearNextButton.pressed.connect(func() -> void: _cycle(&"eyewear", 1))
	%BuildPrevButton.pressed.connect(func() -> void: _cycle(&"build", -1))
	%BuildNextButton.pressed.connect(func() -> void: _cycle(&"build", 1))
	%OriginPrevButton.pressed.connect(func() -> void: _cycle(&"origin", -1))
	%OriginNextButton.pressed.connect(func() -> void: _cycle(&"origin", 1))
	%PriorityPrevButton.pressed.connect(func() -> void: _cycle(&"priority", -1))
	%PriorityNextButton.pressed.connect(func() -> void: _cycle(&"priority", 1))
	%TurnLeftButton.pressed.connect(func() -> void: turntable_rotate_requested.emit(-0.55))
	%TurnRightButton.pressed.connect(func() -> void: turntable_rotate_requested.emit(0.55))
	%BeginDayButton.pressed.connect(_on_confirm)
	%BackButton.pressed.connect(_on_back)
	_refresh_labels()


func open_creator(default_name: String = "Ada") -> void:
	_is_open = true
	_name_input.text = default_name
	_refresh_labels()
	show()
	preview_profile_changed.emit(get_profile())


func close_creator() -> void:
	_is_open = false
	hide()


func is_creator_open() -> bool:
	return _is_open


func get_profile() -> Dictionary:
	var chosen := _name_input.text.strip_edges()
	return {
		"name": chosen if not chosen.is_empty() else "Ada",
		"skin": SKIN_ORDER[_skin_idx],
		"outfit": OUTFIT_ORDER[_outfit_idx],
		"headwear": HEADWEAR_ORDER[_headwear_idx],
		"eyewear": EYEWEAR_ORDER[_eyewear_idx],
		"build": BUILD_ORDER[_build_idx],
		"origin": ORIGIN_ORDER[_origin_idx],
		"priority": PRIORITY_ORDER[_priority_idx],
	}


func _cycle_name() -> void:
	_name_idx = (_name_idx + 1) % QUICK_NAMES.size()
	_name_input.text = QUICK_NAMES[_name_idx]


func _cycle(field: StringName, step: int) -> void:
	match field:
		&"skin":
			_skin_idx = posmod(_skin_idx + step, SKIN_ORDER.size())
		&"outfit":
			_outfit_idx = posmod(_outfit_idx + step, OUTFIT_ORDER.size())
		&"headwear":
			_headwear_idx = posmod(_headwear_idx + step, HEADWEAR_ORDER.size())
		&"eyewear":
			_eyewear_idx = posmod(_eyewear_idx + step, EYEWEAR_ORDER.size())
		&"build":
			_build_idx = posmod(_build_idx + step, BUILD_ORDER.size())
		&"origin":
			_origin_idx = posmod(_origin_idx + step, ORIGIN_ORDER.size())
		&"priority":
			_priority_idx = posmod(_priority_idx + step, PRIORITY_ORDER.size())
	_refresh_labels()
	preview_profile_changed.emit(get_profile())


func _refresh_labels() -> void:
	_skin_label.text = String(GameStateScript.SKIN_PRESETS[SKIN_ORDER[_skin_idx]].label)
	_outfit_label.text = String(GameStateScript.OUTFIT_PRESETS[OUTFIT_ORDER[_outfit_idx]].label)
	_headwear_label.text = String(GameStateScript.HEADWEAR_PRESETS[HEADWEAR_ORDER[_headwear_idx]])
	_eyewear_label.text = String(GameStateScript.EYEWEAR_PRESETS[EYEWEAR_ORDER[_eyewear_idx]])
	_build_label.text = String(GameStateScript.BUILD_PRESETS[BUILD_ORDER[_build_idx]])
	var origin_key := ORIGIN_ORDER[_origin_idx]
	_origin_label.text = String(GameStateScript.ORIGINS[origin_key].label)
	_origin_summary.text = String(GameStateScript.ORIGINS[origin_key].summary)
	_priority_label.text = String(GameStateScript.PRIORITY_PRESETS[PRIORITY_ORDER[_priority_idx]])


func _on_confirm() -> void:
	if not _is_open:
		return
	var profile := get_profile()
	close_creator()
	citizen_profile_confirmed.emit(profile)


func _on_back() -> void:
	if not _is_open:
		return
	close_creator()
	creator_cancelled.emit()
