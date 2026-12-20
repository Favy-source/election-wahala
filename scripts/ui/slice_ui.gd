class_name SliceUI
extends Control
## Unified HUD and overlay controller for the vertical slice:
## Title Screen, Gameplay HUD + Subtitles, Journal/Phone (J), Pause/Settings, and Epilogue.

signal start_new_game_requested
signal continue_game_requested
signal danfo_shift_requested
signal multiplayer_room_requested
signal nigeria_map_requested
signal chapter_jump_requested(chapter_id: StringName)
signal continue_chapter5_requested
signal resume_requested
signal save_requested
signal restart_requested
signal quit_requested
signal overlay_state_changed(any_overlay_open: bool)
signal settings_changed(sensitivity: float, volume: float, subtitles: bool)

const GameStateScript := preload("res://scripts/story/game_state.gd")
const NigeriaCatalog := preload("res://scripts/world/nigeria_states_catalog.gd")

enum Mode { TITLE, GAMEPLAY, JOURNAL, PAUSE, EPILOGUE }

var _mode: Mode = Mode.TITLE
var _state: ElectionGameState
var _phase_override: String = ""
var _toast_timer: float = 0.0
var _subtitle_timer: float = 0.0

@onready var _hud: Control = %HUD
@onready var _phase_label: Label = %PhaseLabel
@onready var _objective_label: Label = %ObjectiveLabel
@onready var _cash_label: Label = %CashLabel
@onready var _toast_panel: PanelContainer = %ToastPanel
@onready var _toast_label: Label = %ToastLabel
@onready var _subtitle_panel: PanelContainer = %SubtitlePanel
@onready var _subtitle_label: Label = %SubtitleLabel
@onready var _waypoint_panel: PanelContainer = %WaypointMarker
@onready var _waypoint_label: Label = %WaypointLabel

@onready var _title_screen: Control = %TitleScreen
@onready var _continue_button: Button = %ContinueButton
@onready var _controls_hint: Label = %ControlsHint

@onready var _journal_panel: Control = %JournalOverlay
@onready var _journal_text: RichTextLabel = %JournalText

@onready var _pause_panel: Control = %PauseOverlay
@onready var _save_status_label: Label = %SaveStatusLabel
@onready var _sensitivity_slider: HSlider = %SensitivitySlider
@onready var _volume_slider: HSlider = %VolumeSlider
@onready var _subtitles_check: CheckBox = %SubtitlesCheck

@onready var _epilogue_panel: Control = %EpilogueOverlay
@onready var _epilogue_headline: Label = %EpilogueHeadline
@onready var _epilogue_body: RichTextLabel = %EpilogueBody


func _ready() -> void:
	%NewGameButton.pressed.connect(func() -> void: start_new_game_requested.emit())
	_continue_button.pressed.connect(func() -> void: continue_game_requested.emit())
	%DanfoShiftButton.pressed.connect(func() -> void: danfo_shift_requested.emit())
	if has_node("%MultiplayerRoomButton"):
		%MultiplayerRoomButton.pressed.connect(func() -> void: multiplayer_room_requested.emit())
	if has_node("%NigeriaMapButton"):
		var live_cnt := NigeriaCatalog.get_live_states().size()
		%NigeriaMapButton.text = "Nigeria World Map (36 States + FCT — %d / 37 Live!)" % live_cnt
		%NigeriaMapButton.pressed.connect(func() -> void: nigeria_map_requested.emit())
	if has_node("%ChapterSelectButton") and has_node("%ChapterSelectGrid"):
		%ChapterSelectButton.pressed.connect(func() -> void: %ChapterSelectGrid.visible = not %ChapterSelectGrid.visible)
		%JumpCh1Button.pressed.connect(func() -> void: chapter_jump_requested.emit(&"ch1"))
		%JumpCh2Button.pressed.connect(func() -> void: chapter_jump_requested.emit(&"ch2"))
		%JumpCh3Button.pressed.connect(func() -> void: chapter_jump_requested.emit(&"ch3"))
		%JumpUnityButton.pressed.connect(func() -> void: chapter_jump_requested.emit(&"unity"))
		%JumpUnit001Button.pressed.connect(func() -> void: chapter_jump_requested.emit(&"unit001"))
		if has_node("%JumpCh5Button"):
			%JumpCh5Button.pressed.connect(func() -> void: chapter_jump_requested.emit(&"ch5"))
	%ControlsButton.pressed.connect(func() -> void: _controls_hint.visible = not _controls_hint.visible)
	%TitleQuitButton.pressed.connect(func() -> void: quit_requested.emit())

	%JournalCloseButton.pressed.connect(func() -> void: set_mode(Mode.GAMEPLAY))

	%ResumeButton.pressed.connect(func() -> void:
		set_mode(Mode.GAMEPLAY)
		resume_requested.emit()
	)
	%SaveButton.pressed.connect(func() -> void: save_requested.emit())
	%RestartButton.pressed.connect(func() -> void: restart_requested.emit())
	%PauseQuitButton.pressed.connect(func() -> void: quit_requested.emit())

	_sensitivity_slider.value_changed.connect(_emit_settings)
	_volume_slider.value_changed.connect(_emit_settings)
	_subtitles_check.toggled.connect(func(_v: bool) -> void: _emit_settings(0.0))

	if has_node("%ContinueCh5Button"):
		%ContinueCh5Button.pressed.connect(func() -> void: continue_chapter5_requested.emit())
	if has_node("%ContinueMultiplayerButton"):
		%ContinueMultiplayerButton.pressed.connect(func() -> void: multiplayer_room_requested.emit())
	%PlayAgainButton.pressed.connect(func() -> void: restart_requested.emit())
	%EpilogueQuitButton.pressed.connect(func() -> void: quit_requested.emit())

	_toast_panel.hide()
	_subtitle_panel.hide()
	_waypoint_panel.hide()
	_controls_hint.hide()
	set_mode(Mode.TITLE)


func bind_state(game_state: ElectionGameState) -> void:
	_state = game_state
	if not _state.state_changed.is_connected(refresh_from_state):
		_state.state_changed.connect(refresh_from_state)
	if not _state.notification_posted.is_connected(show_toast):
		_state.notification_posted.connect(show_toast)
	refresh_from_state()


func set_continue_available(available: bool) -> void:
	if _continue_button != null:
		_continue_button.disabled = not available


func set_continue_chapter5_visible(vis: bool) -> void:
	if has_node("%ContinueCh5Button"):
		%ContinueCh5Button.visible = vis


func set_continue_multiplayer_visible(vis: bool) -> void:
	if has_node("%ContinueMultiplayerButton"):
		%ContinueMultiplayerButton.visible = vis


func get_mode() -> Mode:
	return _mode


func is_any_overlay_open() -> bool:
	return _mode != Mode.GAMEPLAY


func set_mode(new_mode: Mode) -> void:
	_mode = new_mode
	_title_screen.visible = (_mode == Mode.TITLE)
	_hud.visible = (_mode == Mode.GAMEPLAY)
	_journal_panel.visible = (_mode == Mode.JOURNAL)
	_pause_panel.visible = (_mode == Mode.PAUSE)
	_epilogue_panel.visible = (_mode == Mode.EPILOGUE)

	if _mode == Mode.JOURNAL:
		_refresh_journal()
	elif _mode == Mode.PAUSE:
		_save_status_label.text = ""
	elif _mode == Mode.EPILOGUE:
		_refresh_epilogue()

	overlay_state_changed.emit(is_any_overlay_open())


func toggle_journal() -> void:
	if _mode == Mode.GAMEPLAY:
		set_mode(Mode.JOURNAL)
	elif _mode == Mode.JOURNAL:
		set_mode(Mode.GAMEPLAY)


func toggle_pause() -> void:
	if _mode == Mode.GAMEPLAY:
		set_mode(Mode.PAUSE)
	elif _mode == Mode.PAUSE:
		set_mode(Mode.GAMEPLAY)
		resume_requested.emit()
	elif _mode == Mode.JOURNAL:
		set_mode(Mode.GAMEPLAY)


func show_save_feedback(success: bool) -> void:
	if _save_status_label != null:
		_save_status_label.text = "Progress saved locally." if success else "Could not write save file."


func show_toast(message: String) -> void:
	if _toast_label == null or _toast_panel == null:
		return
	_toast_label.text = message
	_toast_panel.show()
	_toast_timer = 5.0


func show_subtitle(text: String, urgent: bool) -> void:
	if _subtitle_label == null or _subtitle_panel == null:
		return
	_subtitle_label.text = text
	_subtitle_label.add_theme_color_override(
		&"font_color",
		Color(1.0, 0.84, 0.45, 1.0) if urgent else Color(0.92, 0.96, 0.92, 1.0)
	)
	_subtitle_panel.show()
	_subtitle_timer = 6.5 if urgent else 4.5


func update_waypoint(camera: Camera3D, player_pos: Vector3, target_pos: Vector3, label: String, active: bool) -> void:
	if _waypoint_panel == null or _waypoint_label == null:
		return
	if not active or camera == null or _mode != Mode.GAMEPLAY:
		_waypoint_panel.hide()
		return
	var dist := int(round(player_pos.distance_to(target_pos)))
	if dist <= 2:
		_waypoint_panel.hide()
		return
	var viewport_size := get_viewport_rect().size
	var is_behind := camera.is_position_behind(target_pos)
	var screen_pos := camera.unproject_position(target_pos)
	if is_behind:
		screen_pos.x = viewport_size.x - screen_pos.x
		screen_pos.y = viewport_size.y - 60.0
	var half_w := maxf(_waypoint_panel.size.x * 0.5 + 18.0, 145.0)
	var pad_y := 54.0
	screen_pos.x = clampf(screen_pos.x, half_w, maxf(half_w, viewport_size.x - half_w))
	screen_pos.y = clampf(screen_pos.y, pad_y, maxf(pad_y, viewport_size.y - 110.0))
	_waypoint_label.text = "◆ %s (%dm)" % [label, dist]
	_waypoint_panel.reset_size()
	half_w = maxf(_waypoint_panel.size.x * 0.5 + 18.0, 110.0)
	screen_pos.x = clampf(screen_pos.x, half_w, maxf(half_w, viewport_size.x - half_w))
	_waypoint_panel.position = screen_pos - _waypoint_panel.size * 0.5
	_waypoint_panel.show()


func set_phase_header_override(text: String) -> void:
	_phase_override = text
	refresh_from_state()


func refresh_from_state() -> void:
	if _state == null:
		return
	_phase_label.text = _phase_override if not _phase_override.is_empty() else _phase_title(_state.phase)
	_objective_label.text = _state.current_objective
	_cash_label.text = "₦%d  |  E: Interact  •  J: Journal  •  Esc: Pause" % _state.cash_naira
	if _mode == Mode.JOURNAL:
		_refresh_journal()
	elif _mode == Mode.EPILOGUE:
		_refresh_epilogue()


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.hide()
	if _subtitle_timer > 0.0:
		_subtitle_timer -= delta
		if _subtitle_timer <= 0.0:
			_subtitle_panel.hide()


func _emit_settings(_ignored: float) -> void:
	settings_changed.emit(
		float(_sensitivity_slider.value),
		float(_volume_slider.value),
		bool(_subtitles_check.button_pressed)
	)


func _phase_title(phase: StringName) -> String:
	match phase:
		GameStateScript.PHASE_MORNING:
			return "POLLING UNIT 001  •  EARLY MORNING"
		GameStateScript.PHASE_QUEUE:
			return "POLLING UNIT 001  •  THE QUEUE"
		GameStateScript.PHASE_RELIEF:
			return "POLLING UNIT 001  •  ACCREDITATION OPEN"
		GameStateScript.PHASE_INCIDENT:
			return "POLLING UNIT 001  •  COMMOTION OUTSIDE"
		GameStateScript.PHASE_RECOVERY:
			return "POLLING UNIT 001  •  ALL-CLEAR"
		GameStateScript.PHASE_AFTERMATH:
			return "POLLING UNIT 001  •  AFTERMATH"
		_:
			return "POLLING UNIT 001"


func _refresh_journal() -> void:
	if _state == null or _journal_text == null:
		return
	var lines: PackedStringArray = []
	var origin_label := String(GameStateScript.ORIGINS.get(_state.origin, GameStateScript.ORIGINS[&"local_resident"]).label)
	lines.append("[b]Citizen Profile[/b]\n%s  •  %s\n" % [_state.citizen_name, origin_label])
	lines.append("[b]Current Objective[/b]\n%s\n" % _state.current_objective)
	lines.append("[b]Citizen Status[/b]\nWallet: ₦%d   •   Political Stance: %s   •   Ballot: %s\n" % [
		_state.cash_naira,
		String(_state.political_stance).replace("_", " ").capitalize(),
		String(_state.vote_status).replace("_", " ").capitalize(),
	])
	lines.append("[b]Facts, Rumours & Events[/b]")
	for entry: Dictionary in _state.journal:
		var badge := "[FACT]"
		if entry.get("kind") == "rumour" and not bool(entry.get("verified", false)):
			badge = "[UNVERIFIED RUMOUR]"
		elif entry.get("kind") == "event":
			badge = "[EVENT]"
		lines.append("• %s [b]%s[/b]: %s" % [badge, entry.get("title", ""), entry.get("detail", "")])

	lines.append("\n[b]People at Unit 001[/b]")
	var names := {
		"chidi": "Chidi",
		"bisi": "Bisi",
		"mrs_akinola": "Mrs. Akinola",
		"efe": "Efe",
		"tunde": "Tunde",
	}
	for npc_id: String in ["chidi", "bisi", "mrs_akinola", "efe", "tunde"]:
		var notes: Array = _state.relationship_notes.get(npc_id, [])
		var latest := String(notes.back()) if not notes.is_empty() else ""
		lines.append("• [b]%s[/b] (%+d): %s" % [names[npc_id], int(_state.relationships.get(npc_id, 0)), latest])

	_journal_text.text = "\n".join(lines)


func _refresh_epilogue() -> void:
	if _state == null:
		return
	var summary := _state.build_epilogue_summary()
	_epilogue_headline.text = String(summary.get("headline", "Your Day at Unit 001"))
	var lines: PackedStringArray = []
	lines.append("[b]How Your Day Unfolded[/b]")
	for bullet: String in summary.get("bullets", []):
		lines.append("• " + bullet)
	lines.append("\n[i]Fictional prototype slice — Election Wahala: The People’s Story.\nPlay again to test the honest queue, shortcut dilemma, optional political path, or safety-first exit.[/i]")
	_epilogue_body.text = "\n".join(lines)
