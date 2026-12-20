class_name NigeriaWorldMap
extends Control
## Interactive PUBG-style 36 States + FCT Nigeria World Map & Drop-Zone Selector.
##
## Displays all 37 Nigerian regions geographically colour-coded by Geopolitical Zone,
## tracks hand-crafted live playgrounds vs upcoming states in Flagship-First order,
## and lets players drop straight into any live State Playground (Single-Player or Multiplayer).

signal state_launch_requested(state_id: String, scene_path: String)
signal multiplayer_launch_requested(state_id: String)
signal back_requested

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const CollationBoardScript := preload("res://scripts/ui/national_collation_board.gd")
const CollationBoardScene := preload("res://scenes/ui/national_collation_board.tscn")
const MULTIPLAYER_SCENE_PATH := "res://scenes/world/multiplayer_election_room.tscn"

var selected_state_id: String = "lagos"
var active_zone_filter: String = "All"
var collation_board: CollationBoardScript
var _pin_buttons: Dictionary = {} # state_id -> Button

var _map_canvas: Control
var _zone_bar: HBoxContainer
var _progress_label: Label
var _state_title_label: Label
var _state_meta_label: Label
var _state_status_badge: Label
var _state_landmarks_label: RichTextLabel
var _drop_btn: Button
var _mp_drop_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_populate_map_pins()
	select_state("lagos")


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.08, 0.07, 0.94)
	add_child(bg)

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override(&"margin_left", 24)
	outer.add_theme_constant_override(&"margin_right", 24)
	outer.add_theme_constant_override(&"margin_top", 18)
	outer.add_theme_constant_override(&"margin_bottom", 18)
	add_child(outer)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 10)
	outer.add_child(vbox)

	# Top Header Bar
	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", 12)
	vbox.add_child(top)

	var hdr := Label.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.text = "NIGERIA WORLD MAP  •  36 STATES + FCT ABUJA (37 PLAYGROUNDS)"
	hdr.add_theme_font_size_override(&"font_size", 20)
	hdr.add_theme_color_override(&"font_color", Color(0.96, 0.86, 0.46, 1.0))
	top.add_child(hdr)

	_progress_label = Label.new()
	_progress_label.add_theme_font_size_override(&"font_size", 13)
	_progress_label.add_theme_color_override(&"font_color", Color(0.55, 0.94, 0.72, 1.0))
	var live_count := Catalog.get_live_states().size()
	if live_count >= 37:
		_progress_label.text = "★ ALL 37 / 37 LIVE — 36 STATES + FCT ABUJA!"
		_progress_label.add_theme_color_override(&"font_color", Color(0.98, 0.88, 0.40, 1.0))
	else:
		_progress_label.text = "Hand-Crafted Live: %d / 37 (Flagship Order)" % live_count
	top.add_child(_progress_label)

	var col_btn := Button.new()
	col_btn.text = "National Collation Board"
	col_btn.add_theme_font_size_override(&"font_size", 12)
	col_btn.pressed.connect(open_national_collation)
	top.add_child(col_btn)

	var back_btn := Button.new()
	back_btn.text = "← Close Map"
	back_btn.pressed.connect(func() -> void: back_requested.emit())
	top.add_child(back_btn)

	# Geopolitical Zone Filter Bar
	_zone_bar = HBoxContainer.new()
	_zone_bar.add_theme_constant_override(&"separation", 6)
	vbox.add_child(_zone_bar)
	for z: String in ["All", "South-West", "South-East", "South-South", "North-Central", "North-West", "North-East"]:
		var zb := Button.new()
		zb.text = z
		zb.add_theme_font_size_override(&"font_size", 12)
		var zone_key := z
		zb.pressed.connect(func() -> void: set_zone_filter(zone_key))
		_zone_bar.add_child(zb)

	# Main Split: Interactive Map Canvas (Left) + State Inspector Card (Right)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 16)
	vbox.add_child(body)

	var map_frame := PanelContainer.new()
	map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_frame.size_flags_stretch_ratio = 1.65
	map_frame.add_theme_stylebox_override(&"panel", _make_panel(Color(0.07, 0.11, 0.09, 0.96), Color(0.24, 0.58, 0.40, 0.85)))
	body.add_child(map_frame)

	_map_canvas = Control.new()
	_map_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_canvas.clip_contents = true
	_map_canvas.resized.connect(_layout_map_pins)
	map_frame.add_child(_map_canvas)

	# Subtle geographic compass & ocean hint labels on the map canvas
	var north_lbl := Label.new()
	north_lbl.text = "N ↑  SAHEL & SAVANNAH NORTH"
	north_lbl.position = Vector2(14, 8)
	north_lbl.add_theme_font_size_override(&"font_size", 11)
	north_lbl.add_theme_color_override(&"font_color", Color(0.68, 0.78, 0.72, 0.65))
	_map_canvas.add_child(north_lbl)

	var coast_lbl := Label.new()
	coast_lbl.text = "ATLANTIC COASTLINE  •  GULF OF GUINEA"
	coast_lbl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	coast_lbl.offset_left = 14
	coast_lbl.offset_top = -24
	coast_lbl.add_theme_font_size_override(&"font_size", 11)
	coast_lbl.add_theme_color_override(&"font_color", Color(0.46, 0.74, 0.88, 0.72))
	_map_canvas.add_child(coast_lbl)

	# Right-Hand State Inspector Card
	var inspector := PanelContainer.new()
	inspector.custom_minimum_size = Vector2(360, 0)
	inspector.add_theme_stylebox_override(&"panel", _make_panel(Color(0.09, 0.13, 0.11, 0.98), Color(0.32, 0.68, 0.48, 0.92)))
	body.add_child(inspector)

	var iv := VBoxContainer.new()
	iv.add_theme_constant_override(&"separation", 10)
	inspector.add_child(iv)

	_state_title_label = Label.new()
	_state_title_label.add_theme_font_size_override(&"font_size", 24)
	_state_title_label.add_theme_color_override(&"font_color", Color(0.96, 0.88, 0.50, 1.0))
	iv.add_child(_state_title_label)

	_state_meta_label = Label.new()
	_state_meta_label.add_theme_font_size_override(&"font_size", 13)
	_state_meta_label.add_theme_color_override(&"font_color", Color(0.80, 0.90, 0.84, 1.0))
	iv.add_child(_state_meta_label)

	_state_status_badge = Label.new()
	_state_status_badge.add_theme_font_size_override(&"font_size", 13)
	iv.add_child(_state_status_badge)

	_state_landmarks_label = RichTextLabel.new()
	_state_landmarks_label.bbcode_enabled = true
	_state_landmarks_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_state_landmarks_label.add_theme_font_size_override(&"normal_font_size", 13)
	iv.add_child(_state_landmarks_label)

	_drop_btn = Button.new()
	_drop_btn.custom_minimum_size = Vector2(0, 42)
	_drop_btn.text = "Drop Into Lagos Playground →"
	_drop_btn.pressed.connect(_on_drop_pressed)
	iv.add_child(_drop_btn)

	_mp_drop_btn = Button.new()
	_mp_drop_btn.custom_minimum_size = Vector2(0, 38)
	_mp_drop_btn.text = "Play Live Multiplayer in Lagos →"
	_mp_drop_btn.pressed.connect(_on_mp_drop_pressed)
	iv.add_child(_mp_drop_btn)


func _populate_map_pins() -> void:
	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		var is_live := String(s.status) == "live"
		var zone_color: Color = Catalog.ZONE_COLORS.get(String(s.zone), Color(0.6, 0.8, 0.7, 1.0))

		var btn := Button.new()
		btn.text = ("★ " + String(s.name)) if is_live else String(s.name)
		btn.add_theme_font_size_override(&"font_size", 11 if not is_live else 12)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.10, 0.34, 0.22, 0.96) if is_live else Color(0.11, 0.15, 0.14, 0.86)
		sb.border_color = Color(0.98, 0.86, 0.34, 1.0) if is_live else zone_color
		sb.set_border_width_all(2 if is_live else 1)
		sb.set_corner_radius_all(4)
		sb.set_content_margin_all(4)
		btn.add_theme_stylebox_override(&"normal", sb)
		btn.pressed.connect(func() -> void: select_state(sid))
		_map_canvas.add_child(btn)
		_pin_buttons[sid] = btn
	_layout_map_pins.call_deferred()


func _layout_map_pins() -> void:
	if _map_canvas == null:
		return
	var sz := _map_canvas.size
	if sz.x < 100.0 or sz.y < 100.0:
		sz = Vector2(760.0, 560.0)
	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		var btn: Button = _pin_buttons.get(sid)
		if btn == null:
			continue
		var norm: Vector2 = s.map_pos
		btn.reset_size()
		var px := clampf(norm.x * sz.x - btn.size.x * 0.5, 8.0, maxf(8.0, sz.x - btn.size.x - 8.0))
		var py := clampf(norm.y * sz.y - btn.size.y * 0.5, 28.0, maxf(28.0, sz.y - btn.size.y - 26.0))
		btn.position = Vector2(px, py)


func set_zone_filter(zone_name: String) -> void:
	active_zone_filter = zone_name
	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		var btn: Button = _pin_buttons.get(sid)
		if btn != null:
			var visible_match := (zone_name == "All") or (String(s.zone) == zone_name)
			btn.modulate = Color(1, 1, 1, 1) if visible_match else Color(0.45, 0.45, 0.45, 0.35)


func select_state(state_id: String) -> void:
	var s := Catalog.get_state(state_id)
	if s.is_empty():
		return
	selected_state_id = String(s.id)
	var is_live := String(s.status) == "live"
	_state_title_label.text = String(s.name).to_upper()
	_state_meta_label.text = "Capital: %s  •  Zone: %s  •  Build Queue #%d" % [
		String(s.capital), String(s.zone), int(s.build_order)
	]
	if is_live:
		_state_status_badge.text = "● LIVE HAND-CRAFTED 3D PLAYGROUND"
		_state_status_badge.add_theme_color_override(&"font_color", Color(0.46, 0.96, 0.64, 1.0))
		_drop_btn.disabled = false
		_drop_btn.text = "Drop Into %s Playground →" % String(s.name)
		if _mp_drop_btn != null:
			_mp_drop_btn.disabled = false
			_mp_drop_btn.text = "Play Live Multiplayer in %s →" % String(s.name)
	else:
		_state_status_badge.text = "○ IN BUILD QUEUE (#%d of 37 — Flagship Order)" % int(s.build_order)
		_state_status_badge.add_theme_color_override(&"font_color", Color(0.95, 0.78, 0.44, 1.0))
		_drop_btn.disabled = true
		_drop_btn.text = "Coming Next in Queue (#%d: %s)" % [int(s.build_order), String(s.name)]
		if _mp_drop_btn != null:
			_mp_drop_btn.disabled = true
			_mp_drop_btn.text = "Multiplayer unlocks when %s goes live" % String(s.name)

	var venue_lines: PackedStringArray = []
	for v: String in s.get("venues", []):
		venue_lines.append("• " + v)
	var footer_note := (
		"All 36 States + FCT Abuja (37 / 37) are LIVE — explore solo or jump into live multiplayer in every Nigerian state!"
		if Catalog.get_live_states().size() >= 37
		else "All 36 States + FCT Abuja are being hand-crafted one after the other so every state feels distinct and alive."
	)
	_state_landmarks_label.text = (
		"[b]Signature Landmarks & Vibe[/b]\n%s\n\n[b]District Venues in %s[/b]\n%s\n\n[i]%s[/i]"
	) % [String(s.landmarks), String(s.name), "\n".join(venue_lines), footer_note]


func _on_drop_pressed() -> void:
	var s := Catalog.get_state(selected_state_id)
	if s.is_empty() or String(s.status) != "live":
		return
	var scene_path := String(s.get("scene_path", ""))
	if not scene_path.is_empty():
		state_launch_requested.emit(selected_state_id, scene_path)


func open_national_collation() -> void:
	if collation_board == null:
		collation_board = CollationBoardScene.instantiate() as CollationBoardScript
		add_child(collation_board)
		collation_board.back_requested.connect(func() -> void: collation_board.visible = false)
		collation_board.refresh_requested.connect(func() -> void:
			collation_board.apply_tallies(SliceSession.national_state_tallies, "LIVE SESSION COLLATION")
		)
		collation_board.state_multiplayer_requested.connect(func(sid: String) -> void:
			collation_board.visible = false
			selected_state_id = sid
			_on_mp_drop_pressed()
		)
	collation_board.apply_tallies(SliceSession.national_state_tallies, "LIVE SESSION COLLATION")
	collation_board.select_state(selected_state_id)
	collation_board.visible = true


func _on_mp_drop_pressed() -> void:
	var s := Catalog.get_state(selected_state_id)
	if s.is_empty() or String(s.status) != "live":
		return
	SliceSession.multiplayer_state_id = selected_state_id
	multiplayer_launch_requested.emit(selected_state_id)
	if multiplayer_launch_requested.get_connections().is_empty() and get_tree() != null:
		get_tree().change_scene_to_file(MULTIPLAYER_SCENE_PATH)


static func _make_panel(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(14)
	return sb
