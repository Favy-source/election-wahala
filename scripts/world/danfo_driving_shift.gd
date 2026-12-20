extends Node3D
## Playable 3-Stop Pre-Election Lagos Danfo Driving Shift (Development Guide §6.6).
##
## Steer Mr. Sanni's yellow danfo along Unity Row -> Market Junction -> Ilupeju
## Primary School Gate, board/drop passengers, maintain passenger comfort, honk
## the danfo horn (Space), recover if stuck (R), and earn idempotent fictional ₦.

const EnvTex := preload("res://scripts/world/environment_textures.gd")
const MAIN_SLICE_PATH := "res://scenes/world/election_day_slice.tscn"

const MAX_FORWARD_SPEED: float = 13.5
const MAX_REVERSE_SPEED: float = 4.5
const ACCEL: float = 11.0
const BRAKE_DECEL: float = 18.0
const COAST_DECEL: float = 5.5
const STEER_RATE: float = 1.65
const STOP_RADIUS: float = 5.5
const MAX_BOARDING_SPEED: float = 2.6

const STOPS: Array[Dictionary] = [
	{
		"name": "Unity Row Stop",
		"pos": Vector3(0.0, 0.0, 10.0),
		"action": "board",
		"count": 3,
		"callout": "Chidi: \"Ilupeju! School Gate! Three seats left — enter with your change o!\"",
	},
	{
		"name": "Market Junction",
		"pos": Vector3(0.0, 0.0, -18.0),
		"action": "board",
		"count": 2,
		"callout": "Passenger: \"Easy over the crossing, driver — we're all trying to reach Unit 001 early!\"",
	},
	{
		"name": "Ilupeju Primary School Gate",
		"pos": Vector3(0.0, 0.0, -46.0),
		"action": "dropoff",
		"count": 5,
		"callout": "Chidi: \"School Gate! Everybody down safely — good shift, boss!\"",
	},
]

var _speed: float = 0.0
var _stop_index: int = 0
var _passengers_onboard: int = 0
var _passengers_served: int = 0
var _comfort: int = 100
var _bump_cooldown: float = 0.0
var _shift_complete: bool = false
var _payout_awarded: bool = false
var _payout_naira: int = 0
var _subtitle_timer: float = 0.0

@onready var _bus: CharacterBody3D = $DanfoVehicle
@onready var _camera: Camera3D = $ChaseCamera
@onready var _audio: SliceAudio = $SliceAudio
@onready var _stop_markers: Array[Node3D] = [$Stops/Stop1Marker, $Stops/Stop2Marker, $Stops/Stop3Marker]
@onready var _stop_crowds: Array[Node3D] = [$Stops/Stop1Passengers, $Stops/Stop2Passengers]

@onready var _status_label: Label = %ShiftStatusLabel
@onready var _stats_label: Label = %ShiftStatsLabel
@onready var _prompt_label: Label = %StopPromptLabel
@onready var _callout_panel: PanelContainer = %CalloutPanel
@onready var _callout_label: Label = %CalloutLabel
@onready var _summary_overlay: Control = %SummaryOverlay
@onready var _summary_body: Label = %SummaryBodyLabel


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_apply_corridor_art_polish()
	var inner_col := _bus.get_node_or_null("DanfoVisual/Collision") as CollisionShape3D
	if inner_col != null:
		inner_col.disabled = true
	_audio.subtitle_cue.connect(func(txt: String, _u: bool) -> void: _show_callout(txt))
	%DriveAgainButton.pressed.connect(reset_shift)
	%ToPollingUnitButton.pressed.connect(func() -> void: get_tree().change_scene_to_file(MAIN_SLICE_PATH))
	%BackTitleButton.pressed.connect(func() -> void:
		SliceSession.clear()
		get_tree().change_scene_to_file(MAIN_SLICE_PATH)
	)
	reset_shift()


func _apply_corridor_art_polish() -> void:
	EnvTex.apply_material_texture(($Ground/Mesh.mesh as PrimitiveMesh).material as StandardMaterial3D, &"soil", Color(0.50, 0.45, 0.37, 1.0), 0.3)
	EnvTex.apply_material_texture(($AsphaltRoad.mesh as PrimitiveMesh).material as StandardMaterial3D, &"asphalt", Color(0.24, 0.25, 0.26, 1.0), 0.42)
	EnvTex.apply_material_texture(($StreetScenery/ShopW1.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.70, 0.64, 0.53, 1.0), 0.4)
	EnvTex.apply_material_texture(($StreetScenery/ShopW2.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.22, 0.44, 0.42, 1.0), 0.4)
	EnvTex.apply_material_texture(($StreetScenery/ShopW3.mesh as PrimitiveMesh).material as StandardMaterial3D, &"plaster", Color(0.68, 0.50, 0.30, 1.0), 0.4)

	var details := Node3D.new()
	details.name = "CorridorFacadeDetails"
	$StreetScenery.add_child(details)

	var shutter_mat := StandardMaterial3D.new()
	shutter_mat.albedo_color = Color(0.18, 0.25, 0.28, 1.0)
	shutter_mat.roughness = 0.85

	var zinc_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(zinc_mat, &"zinc_roof", Color(0.50, 0.53, 0.56, 1.0), 0.7)

	# Add shutters, zinc awnings, and fictional community posters to roadside shops
	var west_shops := [$StreetScenery/ShopW1, $StreetScenery/ShopW2, $StreetScenery/ShopW3]
	var posters := [
		["UNITY ROW PROVISIONS\nCOLD WATER & BREAD", Color(0.14, 0.44, 0.32, 1.0)],
		["PEOPLE'S TOMORROW\nWARD 04 TOWN HALL", Color(0.76, 0.32, 0.16, 1.0)],
		["CHECK YOUR POLLING UNIT\nPEACEFUL VOTE", Color(0.18, 0.34, 0.58, 1.0)],
	]
	for i: int in range(west_shops.size()):
		var shop: Node3D = west_shops[i]
		var s_pos := shop.position
		var shutter := MeshInstance3D.new()
		var sbox := BoxMesh.new()
		sbox.size = Vector3(0.12, 2.2, 2.0)
		sbox.material = shutter_mat
		shutter.mesh = sbox
		shutter.position = Vector3(s_pos.x + 2.82, 1.1, s_pos.z - 1.4)
		details.add_child(shutter)

		var awning := MeshInstance3D.new()
		var abox := BoxMesh.new()
		abox.size = Vector3(1.5, 0.1, 7.8)
		abox.material = zinc_mat
		awning.mesh = abox
		awning.position = Vector3(s_pos.x + 3.4, 2.95, s_pos.z)
		awning.rotation.z = -0.12
		details.add_child(awning)

		var board := MeshInstance3D.new()
		var pbox := BoxMesh.new()
		pbox.size = Vector3(0.06, 1.05, 2.2)
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = posters[i][1]
		pmat.roughness = 0.88
		pbox.material = pmat
		board.mesh = pbox
		board.position = Vector3(s_pos.x + 2.84, 2.05, s_pos.z + 1.8)
		details.add_child(board)

		var lbl := Label3D.new()
		lbl.position = Vector3(s_pos.x + 2.92, 2.05, s_pos.z + 1.8)
		lbl.rotation.y = PI * 0.5
		lbl.text = String(posters[i][0])
		lbl.font_size = 26
		lbl.outline_size = 5
		lbl.pixel_size = 0.0052
		lbl.shaded = false
		details.add_child(lbl)


func reset_shift() -> void:
	_speed = 0.0
	_stop_index = 0
	_passengers_onboard = 0
	_passengers_served = 0
	_comfort = 100
	_bump_cooldown = 0.0
	_shift_complete = false
	_payout_awarded = false
	_payout_naira = 0
	_bus.global_position = Vector3(0.0, 0.0, 26.0)
	_bus.rotation = Vector3.ZERO
	_bus.velocity = Vector3.ZERO
	for crowd: Node3D in _stop_crowds:
		crowd.visible = true
	_summary_overlay.hide()
	_callout_panel.hide()
	_refresh_stop_markers()
	_refresh_hud()
	_show_callout("Shift started: pull smoothly into Unity Row Stop ahead and press E to board passengers.")


func recover_bus() -> void:
	if _shift_complete:
		return
	_speed = 0.0
	_bus.velocity = Vector3.ZERO
	_bus.global_position = Vector3(0.0, 0.0, clampf(_bus.global_position.z, -48.0, 26.0))
	_bus.rotation = Vector3.ZERO
	_show_callout("Bus recovered cleanly onto the Unity Row centerline.")


func try_stop_interaction() -> bool:
	if _shift_complete or _stop_index >= STOPS.size():
		return false
	var stop := STOPS[_stop_index]
	var stop_pos: Vector3 = stop.pos
	if _bus.global_position.distance_to(stop_pos) > STOP_RADIUS:
		return false
	if absf(_speed) > MAX_BOARDING_SPEED:
		_show_callout("Slow down to a smooth stop before pressing E to open the door!")
		return false

	_speed = 0.0
	_bus.velocity = Vector3.ZERO
	if stop.action == "board":
		_passengers_onboard += int(stop.count)
		if _stop_index < _stop_crowds.size():
			_stop_crowds[_stop_index].visible = false
		_audio.play_danfo_horn()
		_show_callout(String(stop.callout))
		_stop_index += 1
		_refresh_stop_markers()
		_refresh_hud()
		return true

	# Final drop-off completes shift idempotently.
	_passengers_served = _passengers_onboard
	_passengers_onboard = 0
	_stop_index += 1
	_complete_shift()
	return true


func _complete_shift() -> void:
	if _payout_awarded:
		return
	_payout_awarded = true
	_shift_complete = true
	var comfort_bonus := int(round(float(_comfort) / 100.0 * 600.0))
	_payout_naira = 1200 + comfort_bonus
	_audio.play_relief_cue()
	_refresh_stop_markers()
	_refresh_hud()
	_summary_body.text = (
		"Passengers Delivered Safely: %d / 5\n"
		+ "Passenger Comfort Rating: %d%%\n"
		+ "Fictional Shift Earnings: ₦%d\n\n"
		+ "Smooth stops and steady steering keep Unity Row moving before election-day restrictions begin."
	) % [_passengers_served, _comfort, _payout_naira]
	_summary_overlay.show()


func _unhandled_input(event: InputEvent) -> void:
	if _shift_complete:
		return
	if event.is_action_pressed(&"interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		try_stop_interaction()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_SPACE:
			get_viewport().set_input_as_handled()
			_audio.play_danfo_horn()
		elif event.physical_keycode == KEY_R:
			get_viewport().set_input_as_handled()
			recover_bus()
	elif event.is_action_pressed(&"release_mouse") and not event.is_echo():
		get_viewport().set_input_as_handled()
		SliceSession.clear()
		get_tree().change_scene_to_file(MAIN_SLICE_PATH)


func _physics_process(delta: float) -> void:
	if _bump_cooldown > 0.0:
		_bump_cooldown -= delta
	if _subtitle_timer > 0.0:
		_subtitle_timer -= delta
		if _subtitle_timer <= 0.0:
			_callout_panel.hide()

	if _shift_complete:
		_bus.velocity = Vector3.ZERO
		return

	var throttle := Input.get_axis(&"move_backward", &"move_forward")
	var steer := Input.get_axis(&"move_right", &"move_left")

	if throttle > 0.05:
		_speed = minf(_speed + ACCEL * throttle * delta, MAX_FORWARD_SPEED)
	elif throttle < -0.05:
		if _speed > 0.2:
			_speed = maxf(_speed + BRAKE_DECEL * throttle * delta, 0.0)
		else:
			_speed = maxf(_speed + ACCEL * throttle * delta, -MAX_REVERSE_SPEED)
	else:
		_speed = move_toward(_speed, 0.0, COAST_DECEL * delta)

	if absf(_speed) > 0.25:
		var dir_sign := 1.0 if _speed >= 0.0 else -1.0
		var turn_factor := clampf(absf(_speed) / 6.0, 0.35, 1.0)
		_bus.rotation.y += steer * STEER_RATE * turn_factor * dir_sign * delta

	var forward := -_bus.global_basis.z
	_bus.velocity = Vector3(forward.x * _speed, 0.0, forward.z * _speed)
	_bus.move_and_slide()

	if _bus.get_slide_collision_count() > 0 and absf(_speed) > 2.2 and _bump_cooldown <= 0.0:
		_bump_cooldown = 1.2
		_comfort = maxi(20, _comfort - 10)
		_speed *= 0.45
		_show_callout("Careful! Bumping the roadside curb shakes passengers (-10% comfort).")

	# Smooth chase camera behind danfo.
	var desired_cam := _bus.global_position - forward * 9.2 + Vector3(0.0, 4.1, 0.0)
	_camera.global_position = _camera.global_position.lerp(desired_cam, minf(6.5 * delta, 1.0))
	_camera.look_at(_bus.global_position + forward * 4.0 + Vector3(0.0, 1.4, 0.0))

	_refresh_hud()


func _refresh_stop_markers() -> void:
	for i: int in range(_stop_markers.size()):
		_stop_markers[i].visible = (i == _stop_index and not _shift_complete)


func _refresh_hud() -> void:
	var kmh := int(round(absf(_speed) * 3.6))
	if _stop_index < STOPS.size():
		var stop := STOPS[_stop_index]
		var dist := int(round(_bus.global_position.distance_to(stop.pos)))
		_status_label.text = "NEXT STOP (%d/3): %s  •  %dm ahead" % [_stop_index + 1, stop.name, dist]
		var in_zone := dist <= int(STOP_RADIUS)
		if in_zone and absf(_speed) <= MAX_BOARDING_SPEED:
			var verb := "Board %d Passengers" % int(stop.count) if stop.action == "board" else "Drop Off All Passengers"
			_prompt_label.text = "Press E — %s at %s" % [verb, stop.name]
			_prompt_label.show()
		elif in_zone:
			_prompt_label.text = "Slow down smoothly to open the danfo door..."
			_prompt_label.show()
		else:
			_prompt_label.hide()
	else:
		_status_label.text = "SHIFT COMPLETE — ALL 3 STOPS SERVED"
		_prompt_label.hide()

	_stats_label.text = "Speed: %d km/h  •  Passengers: %d  •  Comfort: %d%%\nWASD: Drive  •  Space: Horn  •  E: Stop  •  R: Recover  •  Esc: Exit" % [
		kmh,
		_passengers_onboard,
		_comfort,
	]


func _show_callout(text: String) -> void:
	_callout_label.text = text
	_callout_panel.show()
	_subtitle_timer = 4.5
