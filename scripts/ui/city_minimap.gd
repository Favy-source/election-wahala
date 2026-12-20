class_name CityMiniMap
extends PanelContainer
## Live PUBG/GTA-style Corner Radar Mini-Map for Nigerian State Playgrounds.
##
## Displays city roads, central roundabout, colour-coded district/venue markers,
## live rotating player arrow, current district title, and Nigeria Map shortcut.

var state_name: String = "Lagos"
var world_half_extent: float = 80.0
var venues: Array[Dictionary] = [] # { name, short_label, pos: Vector3, color: Color, radius: float }
var player_pos: Vector3 = Vector3.ZERO
var player_yaw: float = 0.0
var current_district: String = "Eko Freedom Roundabout"
var remote_players: Array[Dictionary] = [] # { name: String, pos: Vector3 }
var has_vehicle_marker: bool = false
var vehicle_marker_pos: Vector3 = Vector3.ZERO
var vehicle_marker_occupied: bool = false

var _radar: Control
var _district_label: Label
var _hint_label: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	offset_left = -228.0
	offset_top = -248.0
	offset_right = -16.0
	offset_bottom = -14.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.10, 0.08, 0.88)
	sb.border_color = Color(0.28, 0.66, 0.46, 0.90)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(8)
	add_theme_stylebox_override(&"panel", sb)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override(&"separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vb)

	_radar = Control.new()
	_radar.custom_minimum_size = Vector2(180, 174)
	_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radar.draw.connect(_draw_radar)
	vb.add_child(_radar)

	_district_label = Label.new()
	_district_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_district_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_district_label.add_theme_font_size_override(&"font_size", 11)
	_district_label.add_theme_color_override(&"font_color", Color(0.96, 0.88, 0.54, 1.0))
	_district_label.text = "%s • Central" % state_name.to_upper()
	vb.add_child(_district_label)

	_hint_label = Label.new()
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override(&"font_size", 10)
	_hint_label.add_theme_color_override(&"font_color", Color(0.74, 0.86, 0.78, 0.90))
	_hint_label.text = "M: Nigeria Map (36 States + FCT)"
	vb.add_child(_hint_label)


func set_hint_text(text: String) -> void:
	if _hint_label != null:
		_hint_label.text = text


func set_remote_players(peers: Array[Dictionary]) -> void:
	remote_players = peers
	if _radar != null:
		_radar.queue_redraw()


func set_vehicle_marker(pos: Vector3, occupied: bool = false) -> void:
	has_vehicle_marker = true
	vehicle_marker_pos = pos
	vehicle_marker_occupied = occupied
	if _radar != null:
		_radar.queue_redraw()


func configure(p_state_name: String, p_half_extent: float, p_venues: Array[Dictionary]) -> void:
	state_name = p_state_name
	world_half_extent = maxf(20.0, p_half_extent)
	venues = p_venues.duplicate(true)
	if _radar != null:
		_radar.queue_redraw()


func update_player(pos: Vector3, yaw: float) -> void:
	player_pos = pos
	player_yaw = yaw
	current_district = _resolve_district_name(pos)
	if _district_label != null:
		_district_label.text = "%s • %s" % [state_name.to_upper(), current_district]
	if _radar != null:
		_radar.queue_redraw()


func _resolve_district_name(pos: Vector3) -> String:
	var best_name := "Central Boulevard"
	var best_dist := 9999.0
	for v: Dictionary in venues:
		var vpos: Vector3 = v.get("pos", Vector3.ZERO)
		var d := Vector2(pos.x, pos.z).distance_to(Vector2(vpos.x, vpos.z))
		if d < best_dist:
			best_dist = d
			best_name = String(v.get("name", "District"))
	return best_name


func _world_to_map(pos: Vector3, sz: Vector2) -> Vector2:
	var nx := clampf((pos.x / world_half_extent) * 0.5 + 0.5, 0.04, 0.96)
	var nz := clampf((pos.z / world_half_extent) * 0.5 + 0.5, 0.04, 0.96)
	return Vector2(nx * sz.x, nz * sz.y)


func _draw_radar() -> void:
	var sz := _radar.size
	var center := sz * 0.5
	# Dark tactical map background
	_radar.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.08, 0.13, 0.11, 1.0), true)

	# Cross-boulevard roads & roundabout ring
	var road_col := Color(0.24, 0.28, 0.29, 1.0)
	_radar.draw_rect(Rect2(Vector2(center.x - 10.0, 0.0), Vector2(20.0, sz.y)), road_col, true)
	_radar.draw_rect(Rect2(Vector2(0.0, center.y - 10.0), Vector2(sz.x, 20.0)), road_col, true)
	_radar.draw_circle(center, 15.0, road_col)
	_radar.draw_circle(center, 9.0, Color(0.18, 0.42, 0.24, 1.0))

	# Venue markers + crisp labels
	var font := ThemeDB.fallback_font
	for v: Dictionary in venues:
		var mp := _world_to_map(v.get("pos", Vector3.ZERO), sz)
		var col: Color = v.get("color", Color(0.96, 0.82, 0.32, 1.0))
		_radar.draw_circle(mp, 5.0, col)
		if font != null:
			_radar.draw_string(font, mp + Vector2(-14.0, -7.0), String(v.get("short_label", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.96, 0.92, 0.95))

	# Shared drivable Danfo / State Bus marker (bright gold square + BUS tag)
	if has_vehicle_marker:
		var vmp := _world_to_map(vehicle_marker_pos, sz)
		var vcol := Color(1.0, 0.86, 0.20, 1.0) if vehicle_marker_occupied else Color(0.95, 0.78, 0.34, 0.90)
		_radar.draw_rect(Rect2(vmp - Vector2(4.5, 4.5), Vector2(9.0, 9.0)), vcol, true)
		if font != null:
			_radar.draw_string(font, vmp + Vector2(6.0, 3.0), "BUS", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.92, 0.54, 1.0))

	# Live remote multiplayer friend markers (glowing cyan dots + short tag)
	for rp: Dictionary in remote_players:
		var rpos: Vector3 = rp.get("pos", Vector3.ZERO)
		var rmp := _world_to_map(rpos, sz)
		_radar.draw_circle(rmp, 5.2, Color(0.18, 0.88, 0.98, 0.35))
		_radar.draw_circle(rmp, 3.2, Color(0.36, 0.96, 1.0, 1.0))
		if font != null:
			var rname := String(rp.get("name", "")).substr(0, 6)
			if not rname.is_empty():
				_radar.draw_string(font, rmp + Vector2(5.0, 3.0), rname, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.74, 0.96, 1.0, 0.95))

	# Live rotating player arrow
	var pp := _world_to_map(player_pos, sz)
	var fwd := Vector2(-sin(player_yaw), -cos(player_yaw))
	var right := Vector2(-fwd.y, fwd.x)
	var pts := PackedVector2Array([
		pp + fwd * 8.0,
		pp - fwd * 5.0 + right * 5.5,
		pp - fwd * 5.0 - right * 5.5,
	])
	_radar.draw_colored_polygon(pts, Color(1.0, 0.96, 0.52, 1.0))
