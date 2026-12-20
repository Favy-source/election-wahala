class_name NationalCollationBoard
extends Control
## Broadcast-Studio Live National 36-State + FCT Results Collation Board.
##
## Visualizes real-time cross-state multiplayer election returns across all 37 regions
## of Nigeria with state-by-state winner coloring and the authentic Nigerian
## Section 134(2) constitutional tracker (Popular Vote Plurality + >= 25% in 24 States + FCT).

signal back_requested
signal refresh_requested
signal state_multiplayer_requested(state_id: String)

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const EngineScript := preload("res://scripts/multiplayer/national_collation_engine.gd")
const MULTIPLAYER_SCENE_PATH := "res://scenes/world/multiplayer_election_room.tscn"

var selected_state_id: String = "lagos"
var current_report: Dictionary = {}
var current_raw_tallies: Dictionary = {}
var source_label_text: String = "LIVE SESSION COLLATION"

var _source_badge: Label
var _verdict_panel: PanelContainer
var _verdict_title: Label
var _verdict_detail: Label
var _map_canvas: Control
var _pin_buttons: Dictionary = {}
var _zone_labels: Dictionary = {}
var _party_rows: Dictionary = {}
var _state_title_lbl: Label
var _state_meta_lbl: Label
var _state_breakdown_lbl: RichTextLabel
var _state_mp_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	apply_tallies(SliceSession.national_state_tallies, "LIVE SESSION COLLATION")
	select_state(selected_state_id)


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.035, 0.055, 0.050, 0.98)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override(&"margin_left", 20)
	margin.add_theme_constant_override(&"margin_right", 20)
	margin.add_theme_constant_override(&"margin_top", 14)
	margin.add_theme_constant_override(&"margin_bottom", 14)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override(&"separation", 8)
	margin.add_child(root_v)

	# 1. Top Broadcast Header
	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override(&"separation", 10)
	root_v.add_child(hdr_row)

	var title := Label.new()
	title.text = "NATIONAL COLLATION CENTRE  •  36 STATES + FCT"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override(&"font_size", 16)
	title.add_theme_color_override(&"font_color", Color(0.98, 0.88, 0.44, 1.0))
	hdr_row.add_child(title)

	_source_badge = Label.new()
	_source_badge.add_theme_font_size_override(&"font_size", 12)
	_source_badge.add_theme_color_override(&"font_color", Color(0.54, 0.94, 0.72, 1.0))
	hdr_row.add_child(_source_badge)

	var refresh_btn := Button.new()
	refresh_btn.text = "↻ Refresh Live"
	refresh_btn.add_theme_font_size_override(&"font_size", 12)
	refresh_btn.pressed.connect(func() -> void: refresh_requested.emit())
	hdr_row.add_child(refresh_btn)

	var close_btn := Button.new()
	close_btn.text = "← Close Board"
	close_btn.add_theme_font_size_override(&"font_size", 12)
	close_btn.pressed.connect(func() -> void: back_requested.emit())
	hdr_row.add_child(close_btn)

	# 2. Constitutional Verdict Banner
	_verdict_panel = PanelContainer.new()
	_verdict_panel.add_theme_stylebox_override(&"panel", _make_panel(Color(0.08, 0.14, 0.12, 0.98), Color(0.28, 0.64, 0.46, 0.9), 8))
	root_v.add_child(_verdict_panel)

	var v_box := VBoxContainer.new()
	v_box.add_theme_constant_override(&"separation", 2)
	_verdict_panel.add_child(v_box)

	_verdict_title = Label.new()
	_verdict_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_verdict_title.add_theme_font_size_override(&"font_size", 14)
	_verdict_title.add_theme_color_override(&"font_color", Color(0.98, 0.92, 0.56, 1.0))
	v_box.add_child(_verdict_title)

	_verdict_detail = Label.new()
	_verdict_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_verdict_detail.add_theme_font_size_override(&"font_size", 12)
	_verdict_detail.add_theme_color_override(&"font_color", Color(0.86, 0.93, 0.90, 1.0))
	v_box.add_child(_verdict_detail)

	# 3. Main Split: Left 37-State Electoral Map + Right Sec. 134 Tracker & State Inspector
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 14)
	root_v.add_child(body)

	# LEFT: Map Panel
	var left_v := VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.size_flags_stretch_ratio = 1.48
	left_v.add_theme_constant_override(&"separation", 6)
	body.add_child(left_v)

	# Color Legend Bar
	var legend := HBoxContainer.new()
	legend.add_theme_constant_override(&"separation", 12)
	left_v.add_child(legend)
	for leg: Array in [
		["● PT (People's Tomorrow)", Color(0.16, 0.78, 0.44, 1.0)],
		["● CGM (Citizens Green)", Color(0.95, 0.72, 0.18, 1.0)],
		["● FTP (Forward Together)", Color(0.24, 0.68, 0.96, 1.0)],
		["● Tied", Color(0.76, 0.46, 0.96, 1.0)],
		["○ Pending", Color(0.56, 0.64, 0.62, 1.0)],
	]:
		var ll := Label.new()
		ll.text = String(leg[0])
		ll.add_theme_font_size_override(&"font_size", 11)
		ll.add_theme_color_override(&"font_color", leg[1])
		legend.add_child(ll)

	var map_frame := PanelContainer.new()
	map_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_frame.add_theme_stylebox_override(&"panel", _make_panel(Color(0.06, 0.095, 0.085, 0.98), Color(0.24, 0.56, 0.40, 0.85), 6))
	left_v.add_child(map_frame)

	_map_canvas = Control.new()
	_map_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_canvas.clip_contents = true
	_map_canvas.resized.connect(_layout_map_pins)
	map_frame.add_child(_map_canvas)

	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		var btn := Button.new()
		btn.text = String(s.name)
		btn.add_theme_font_size_override(&"font_size", 11)
		btn.pressed.connect(func() -> void: select_state(sid))
		_map_canvas.add_child(btn)
		_pin_buttons[sid] = btn

	# 6 Geopolitical Zones Strip
	var z_strip := GridContainer.new()
	z_strip.columns = 6
	z_strip.add_theme_constant_override(&"h_separation", 6)
	left_v.add_child(z_strip)
	for z: String in ["South-West", "South-East", "South-South", "North-Central", "North-West", "North-East"]:
		var zp := PanelContainer.new()
		zp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		zp.add_theme_stylebox_override(&"panel", _make_panel(Color(0.08, 0.12, 0.10, 0.95), Color(0.22, 0.44, 0.34, 0.7), 5))
		z_strip.add_child(zp)
		var zl := Label.new()
		zl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		zl.add_theme_font_size_override(&"font_size", 10)
		zl.add_theme_color_override(&"font_color", Color(0.84, 0.92, 0.88, 1.0))
		zp.add_child(zl)
		_zone_labels[z] = zl

	# RIGHT: Constitutional Section 134(2) Tracker + State Inspector
	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.size_flags_stretch_ratio = 1.0
	right_v.add_theme_constant_override(&"separation", 8)
	body.add_child(right_v)

	# Constitutional Tracker Panel
	var tracker_panel := PanelContainer.new()
	tracker_panel.add_theme_stylebox_override(&"panel", _make_panel(Color(0.08, 0.12, 0.10, 0.98), Color(0.84, 0.72, 0.32, 0.85), 10))
	right_v.add_child(tracker_panel)

	var tv := VBoxContainer.new()
	tv.add_theme_constant_override(&"separation", 7)
	tracker_panel.add_child(tv)

	var t_hdr := Label.new()
	t_hdr.text = "SECTION 134(2) CONSTITUTIONAL TRACKER"
	t_hdr.add_theme_font_size_override(&"font_size", 13)
	t_hdr.add_theme_color_override(&"font_color", Color(0.98, 0.88, 0.46, 1.0))
	tv.add_child(t_hdr)

	var t_sub := Label.new()
	t_sub.text = "To Win Outright: Popular Vote Lead + ≥25% in 24/36 States + FCT"
	t_sub.add_theme_font_size_override(&"font_size", 11)
	t_sub.add_theme_color_override(&"font_color", Color(0.74, 0.84, 0.80, 1.0))
	tv.add_child(t_sub)

	for p: Dictionary in EngineScript.PARTIES:
		var cid := String(p.id)
		var col: Color = p.color
		var row_v := VBoxContainer.new()
		row_v.add_theme_constant_override(&"separation", 3)
		tv.add_child(row_v)

		var top_line := Label.new()
		top_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		top_line.add_theme_font_size_override(&"font_size", 11)
		top_line.add_theme_color_override(&"font_color", col)
		row_v.add_child(top_line)

		var vote_bar := ProgressBar.new()
		vote_bar.max_value = 100.0
		vote_bar.show_percentage = false
		vote_bar.custom_minimum_size = Vector2(0, 9)
		vote_bar.add_theme_stylebox_override(&"background", _make_bar_style(Color(0.14, 0.18, 0.16, 1.0)))
		vote_bar.add_theme_stylebox_override(&"fill", _make_bar_style(col))
		row_v.add_child(vote_bar)

		var spread_line := Label.new()
		spread_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		spread_line.add_theme_font_size_override(&"font_size", 10)
		spread_line.add_theme_color_override(&"font_color", Color(0.86, 0.92, 0.88, 1.0))
		row_v.add_child(spread_line)

		var spread_bar := ProgressBar.new()
		spread_bar.max_value = 24.0
		spread_bar.show_percentage = false
		spread_bar.custom_minimum_size = Vector2(0, 7)
		spread_bar.add_theme_stylebox_override(&"background", _make_bar_style(Color(0.14, 0.18, 0.16, 1.0)))
		spread_bar.add_theme_stylebox_override(&"fill", _make_bar_style(col.lightened(0.18)))
		row_v.add_child(spread_bar)

		_party_rows[cid] = {
			"top_line": top_line,
			"vote_bar": vote_bar,
			"spread_line": spread_line,
			"spread_bar": spread_bar,
		}

	# Selected State Inspector Panel
	var state_panel := PanelContainer.new()
	state_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	state_panel.add_theme_stylebox_override(&"panel", _make_panel(Color(0.08, 0.12, 0.11, 0.98), Color(0.32, 0.68, 0.50, 0.85), 10))
	right_v.add_child(state_panel)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override(&"separation", 5)
	state_panel.add_child(sv)

	_state_title_lbl = Label.new()
	_state_title_lbl.add_theme_font_size_override(&"font_size", 17)
	_state_title_lbl.add_theme_color_override(&"font_color", Color(0.98, 0.88, 0.44, 1.0))
	sv.add_child(_state_title_lbl)

	_state_meta_lbl = Label.new()
	_state_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_state_meta_lbl.add_theme_font_size_override(&"font_size", 11)
	_state_meta_lbl.add_theme_color_override(&"font_color", Color(0.76, 0.86, 0.82, 1.0))
	sv.add_child(_state_meta_lbl)

	_state_breakdown_lbl = RichTextLabel.new()
	_state_breakdown_lbl.bbcode_enabled = true
	_state_breakdown_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_state_breakdown_lbl.add_theme_font_size_override(&"normal_font_size", 12)
	_state_breakdown_lbl.add_theme_font_size_override(&"bold_font_size", 12)
	sv.add_child(_state_breakdown_lbl)

	_state_mp_btn = Button.new()
	_state_mp_btn.custom_minimum_size = Vector2(0, 34)
	_state_mp_btn.add_theme_font_size_override(&"font_size", 13)
	_state_mp_btn.pressed.connect(_on_state_mp_pressed)
	sv.add_child(_state_mp_btn)

	call_deferred("_layout_map_pins")


func apply_tallies(raw_state_tallies: Dictionary, source_label: String = "LIVE SESSION COLLATION") -> Dictionary:
	current_raw_tallies = raw_state_tallies.duplicate(true)
	source_label_text = source_label
	current_report = EngineScript.collate_national(current_raw_tallies)
	_refresh_visuals()
	return current_report


func select_state(state_id: String) -> void:
	var clean := state_id.strip_edges().to_lower()
	if Catalog.get_state(clean).is_empty():
		clean = "lagos"
	selected_state_id = clean
	_refresh_state_inspector()
	_refresh_pin_styles()


func _refresh_visuals() -> void:
	if current_report.is_empty():
		return
	var rep_regions := int(current_report.get("reporting_regions", 0))
	var grand_votes := int(current_report.get("grand_total_votes", 0))
	_source_badge.text = "%s  •  %d / 37 Reporting  •  %d Votes" % [source_label_text, rep_regions, grand_votes]

	var vcode := String(current_report.get("verdict_code", "awaiting_returns"))
	_verdict_title.text = String(current_report.get("verdict_title", ""))
	_verdict_detail.text = String(current_report.get("verdict_detail", ""))
	match vcode:
		"winner_declared":
			_verdict_panel.add_theme_stylebox_override(&"panel", _make_panel(Color(0.08, 0.24, 0.14, 0.98), Color(0.98, 0.84, 0.28, 1.0), 8))
			_verdict_title.add_theme_color_override(&"font_color", Color(0.99, 0.90, 0.36, 1.0))
		"runoff_required":
			_verdict_panel.add_theme_stylebox_override(&"panel", _make_panel(Color(0.24, 0.12, 0.08, 0.98), Color(0.98, 0.54, 0.24, 1.0), 8))
			_verdict_title.add_theme_color_override(&"font_color", Color(0.99, 0.74, 0.36, 1.0))
		"collation_in_progress":
			_verdict_panel.add_theme_stylebox_override(&"panel", _make_panel(Color(0.08, 0.18, 0.15, 0.98), Color(0.28, 0.78, 0.56, 0.95), 8))
			_verdict_title.add_theme_color_override(&"font_color", Color(0.60, 0.96, 0.76, 1.0))
		_:
			_verdict_panel.add_theme_stylebox_override(&"panel", _make_panel(Color(0.08, 0.12, 0.11, 0.98), Color(0.32, 0.50, 0.44, 0.85), 8))
			_verdict_title.add_theme_color_override(&"font_color", Color(0.96, 0.86, 0.48, 1.0))

	# Update Party Leaderboard & Sec. 134(2) Bars
	for entry: Dictionary in current_report.get("leaderboard", []):
		var cid := String(entry.id)
		if not _party_rows.has(cid):
			continue
		var r: Dictionary = _party_rows[cid]
		var top_lbl := r["top_line"] as Label
		var vbar := r["vote_bar"] as ProgressBar
		var sp_lbl := r["spread_line"] as Label
		var sbar := r["spread_bar"] as ProgressBar
		var pct_val := float(entry.pct) * 100.0
		var s25 := int(entry.states_25_count)
		var f25 := bool(entry.fct_25_met)
		var met_tag := "  ★ SEC. 134 MET" if bool(entry.spread_met) else ""
		top_lbl.text = "%s (%s): %d votes (%.1f%%)  •  %d states won%s" % [String(entry.name), String(entry.code), int(entry.votes), pct_val, int(entry.states_won), met_tag]
		vbar.value = clampf(pct_val, 0.0, 100.0)
		sp_lbl.text = "25%% Spread: %d / 24 States  •  FCT Abuja ≥25%%: %s" % [s25, ("MET ✓" if f25 else "Not Yet")]
		sbar.value = clampf(float(s25), 0.0, 24.0)

	# Update 6 Zone Summaries
	var zones: Dictionary = current_report.get("zones", {})
	var short_zone := {"South-West": "SW", "South-East": "SE", "South-South": "SS", "North-Central": "NC", "North-West": "NW", "North-East": "NE"}
	for z: String in _zone_labels.keys():
		var zinfo: Dictionary = zones.get(z, {})
		var rep := int(zinfo.get("reporting_regions", 0))
		var tot := int(zinfo.get("total_regions", 0))
		var wins: Dictionary = zinfo.get("wins", {})
		var lead_code := "—"
		var best_w := 0
		for p: Dictionary in EngineScript.PARTIES:
			var w := int(wins.get(String(p.id), 0))
			if w > best_w:
				best_w = w
				lead_code = String(p.code)
		(_zone_labels[z] as Label).text = "%s\n%d/%d • %s" % [String(short_zone.get(z, z)), rep, tot, lead_code]

	_refresh_pin_styles()
	_refresh_state_inspector()


func _refresh_pin_styles() -> void:
	var states_rep: Dictionary = current_report.get("states", {})
	for sid: String in _pin_buttons.keys():
		var btn := _pin_buttons[sid] as Button
		var st_info: Dictionary = states_rep.get(sid, {})
		var winner := String(st_info.get("winner_id", "pending"))
		var is_sel := (sid == selected_state_id)
		var bg := Color(0.11, 0.16, 0.15, 0.94)
		var border := Color(0.34, 0.44, 0.42, 0.82)
		var prefix := ""
		match winner:
			"cand_pt":
				bg = Color(0.08, 0.40, 0.22, 0.96)
				border = Color(0.24, 0.92, 0.54, 1.0)
				prefix = "● "
			"cand_cgm":
				bg = Color(0.46, 0.32, 0.06, 0.96)
				border = Color(0.98, 0.80, 0.24, 1.0)
				prefix = "● "
			"cand_ftp":
				bg = Color(0.08, 0.30, 0.50, 0.96)
				border = Color(0.32, 0.78, 0.98, 1.0)
				prefix = "● "
			"tie":
				bg = Color(0.34, 0.16, 0.44, 0.96)
				border = Color(0.82, 0.54, 0.98, 1.0)
				prefix = "◆ "

		var meta := Catalog.get_state(sid)
		btn.text = prefix + String(meta.get("name", sid))
		if is_sel:
			border = Color(1.0, 0.96, 0.72, 1.0)
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg.lightened(0.12) if is_sel else bg
		sb.border_color = border
		sb.set_border_width_all(3 if is_sel else 1)
		sb.set_corner_radius_all(5)
		sb.set_content_margin_all(4)
		btn.add_theme_stylebox_override(&"normal", sb)
		var hv := sb.duplicate() as StyleBoxFlat
		hv.bg_color = bg.lightened(0.18)
		btn.add_theme_stylebox_override(&"hover", hv)
		btn.add_theme_stylebox_override(&"pressed", hv)
		btn.add_theme_color_override(&"font_color", Color(0.97, 0.99, 0.98, 1.0))


func _refresh_state_inspector() -> void:
	var meta := Catalog.get_state(selected_state_id)
	if meta.is_empty():
		return
	var states_rep: Dictionary = current_report.get("states", {})
	var st_info: Dictionary = states_rep.get(selected_state_id, {})
	var total := int(st_info.get("total_votes", 0))
	var winner := String(st_info.get("winner_id", "pending"))

	_state_title_lbl.text = String(meta.name).to_upper()
	var status_str := "Awaiting Polling Unit Returns"
	if winner == "tie":
		status_str = "TIED (%d votes)" % total
	elif winner != "pending":
		var pm := EngineScript.get_party_meta(winner)
		status_str = "%s (%s) LEADS • %d votes" % [String(pm.name), String(pm.code), total]
	_state_meta_lbl.text = "Capital: %s  •  Zone: %s  •  %s" % [String(meta.capital), String(meta.zone), status_str]

	var counts: Dictionary = st_info.get("counts", {})
	var pcts: Dictionary = st_info.get("pcts", {})
	var lines: PackedStringArray = []
	if total == 0:
		lines.append("[i]No secret ballots collated in %s yet.[/i]" % String(meta.name))
		lines.append("Jump into [b]%s Live Multiplayer[/b], walk to Polling Unit 001 / 002, and cast your secret ballot!" % String(meta.name))
	else:
		lines.append("[b]State Polling Unit Returns (100% Secret Ballot):[/b]")
		for p: Dictionary in EngineScript.PARTIES:
			var cid := String(p.id)
			var v := int(counts.get(cid, 0))
			var pct := float(pcts.get(cid, 0.0)) * 100.0
			var tag := "  [color=#6ef7a0][≥25% ✓][/color]" if float(pcts.get(cid, 0.0)) + 0.000001 >= 0.25 else ""
			lines.append("• [b]%s (%s):[/b] %d votes (%.1f%%)%s" % [String(p.name), String(p.code), v, pct, tag])
		if selected_state_id == "fct_abuja":
			lines.append("\n[i]FCT Abuja plays a key constitutional role under Section 134(2) (≥25% threshold).[/i]")

	_state_breakdown_lbl.text = "\n".join(lines)
	_state_mp_btn.text = "Deploy to %s Live Multiplayer →" % String(meta.name)


func _on_state_mp_pressed() -> void:
	SliceSession.multiplayer_state_id = selected_state_id
	state_multiplayer_requested.emit(selected_state_id)
	if state_multiplayer_requested.get_connections().is_empty() and get_tree() != null:
		get_tree().change_scene_to_file(MULTIPLAYER_SCENE_PATH)


func _layout_map_pins() -> void:
	if _map_canvas == null:
		return
	var sz := _map_canvas.size
	if sz.x < 100.0 or sz.y < 100.0:
		return
	var pad_x := 46.0
	var pad_y := 26.0
	var usable_w := maxf(80.0, sz.x - pad_x * 2.0)
	var usable_h := maxf(80.0, sz.y - pad_y * 2.0)
	for s: Dictionary in Catalog.get_all_states():
		var sid := String(s.id)
		var btn := _pin_buttons.get(sid) as Button
		if btn == null:
			continue
		var mp: Vector2 = s.map_pos
		var psize := btn.get_combined_minimum_size()
		btn.size = psize
		btn.position = Vector2(
			pad_x + mp.x * usable_w - psize.x * 0.5,
			pad_y + mp.y * usable_h - psize.y * 0.5
		)


static func _make_panel(bg: Color, border: Color, pad: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(pad)
	return sb


static func _make_bar_style(col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(4)
	return sb
