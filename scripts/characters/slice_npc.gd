class_name SliceNPC
extends CharacterBody3D
## Reusable animated NPC for the vertical slice.
##
## Drives CharacterBody3D velocity along simple waypoint movement so the child
## CivilianVisual automatically plays idle/walk/run animations and turns toward
## travel direction without duplicating animation code.

@export var npc_id: StringName = &"npc"
@export var display_name: String = "Citizen"
@export var role_subtitle: String = ""
@export var default_conversation_id: StringName = &""
@export var show_name_label: bool = true
@export var interactable: bool = true
@export var skin_color: Color = Color(0.34, 0.20, 0.12, 1.0)
@export var hair_color: Color = Color(0.045, 0.035, 0.027, 1.0)
@export var shirt_color: Color = Color(0.24, 0.37, 0.40, 1.0)
@export var trousers_color: Color = Color(0.20, 0.24, 0.28, 1.0)
@export var shoe_color: Color = Color(0.08, 0.085, 0.08, 1.0)
@export var accent_color: Color = Color(0.88, 0.72, 0.26, 1.0)
@export var fabric_pattern: StringName = &"solid"
@export var headwear: StringName = &"none"
@export var eyewear: StringName = &"none"
@export var body_accessory: StringName = &"none"
@export var build_preset: StringName = &"average"
@export var initial_facing_yaw: float = 0.0

const WALK_SPEED: float = 2.6
const RUN_SPEED: float = 7.0
const ARRIVE_RADIUS: float = 0.35
const LABEL_VISIBLE_DISTANCE: float = 8.0

var _move_target: Vector3 = Vector3.ZERO
var _has_move_target: bool = false
var _move_speed: float = WALK_SPEED
var _target_facing_yaw: float = 0.0
var _alert_highlighted: bool = false

@onready var visual: Node3D = $CharacterVisual
@onready var interaction_target: InteractionTarget = $InteractionTarget
@onready var name_label: Label3D = $NameLabel


func _ready() -> void:
	_target_facing_yaw = initial_facing_yaw
	if visual != null:
		visual.set(&"hair_color", hair_color)
		visual.rotation.y = initial_facing_yaw
		if visual.has_method(&"apply_appearance"):
			visual.call(
				&"apply_appearance",
				skin_color,
				shirt_color,
				trousers_color,
				shoe_color,
				fabric_pattern,
				accent_color,
				headwear,
				eyewear,
				body_accessory,
				build_preset
			)

	if interaction_target != null:
		interaction_target.target_id = npc_id
		interaction_target.conversation_id = default_conversation_id
		interaction_target.display_name = display_name
		interaction_target.enabled = interactable and default_conversation_id != &""

	_refresh_label()


func _refresh_label() -> void:
	if name_label == null:
		return
	name_label.visible = show_name_label
	if role_subtitle.is_empty():
		name_label.text = display_name
	else:
		name_label.text = "%s\n%s" % [display_name, role_subtitle]


func set_alert_highlight(active: bool) -> void:
	_alert_highlighted = active
	if name_label == null:
		return
	name_label.modulate = Color(1.0, 0.86, 0.35, 1.0) if active else Color(0.95, 0.96, 0.92, 1.0)


func update_label_visibility(reference_pos: Vector3, allow_labels: bool) -> void:
	if name_label == null:
		return
	if not show_name_label or not visible or not allow_labels:
		name_label.visible = false
		return
	if _alert_highlighted:
		name_label.visible = true
		return
	var dist := global_position.distance_to(reference_pos)
	name_label.visible = dist <= LABEL_VISIBLE_DISTANCE


func move_to(world_pos: Vector3, run: bool = false, facing_yaw: float = 0.0) -> void:
	_move_target = Vector3(world_pos.x, global_position.y, world_pos.z)
	_move_speed = RUN_SPEED if run else WALK_SPEED
	_target_facing_yaw = facing_yaw
	_has_move_target = true


func teleport_to(world_pos: Vector3, facing_yaw: float = 0.0) -> void:
	_has_move_target = false
	velocity = Vector3.ZERO
	global_position = Vector3(world_pos.x, 0.0, world_pos.z)
	_target_facing_yaw = facing_yaw
	if visual != null:
		visual.rotation.y = facing_yaw


func set_npc_visible(is_shown: bool) -> void:
	visible = is_shown
	$Collision.disabled = not is_shown
	if interaction_target != null and not is_shown:
		interaction_target.enabled = false


func _physics_process(delta: float) -> void:
	if not visible:
		velocity = Vector3.ZERO
		return
	if not _has_move_target:
		velocity = Vector3.ZERO
		if visual != null:
			visual.rotation.y = lerp_angle(visual.rotation.y, _target_facing_yaw, minf(6.0 * delta, 1.0))
		return

	var to_target := _move_target - global_position
	to_target.y = 0.0
	var dist := to_target.length()
	if dist <= ARRIVE_RADIUS:
		_has_move_target = false
		velocity = Vector3.ZERO
		return

	var dir := to_target / dist
	velocity.x = dir.x * _move_speed
	velocity.z = dir.z * _move_speed
	velocity.y = 0.0
	move_and_slide()
