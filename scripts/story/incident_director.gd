class_name IncidentDirector
extends Node
## Drives environmental mood lighting and NPC waypoint reactions across phases.
##
## Keeps NPCs along safe, clear courtyard routes so no one snags on chairs or
## canopy poles, and supports instant state sync on save/load.

const GameStateScript := preload("res://scripts/story/game_state.gd")

const WAYPOINTS: Dictionary = {
	&"akinola_table": Vector3(4.2, 0.0, -0.2),
	&"akinola_cover": Vector3(2.8, 0.0, -6.5),
	&"chidi_morning": Vector3(2.2, 0.0, 4.5),
	&"chidi_gate_scare": Vector3(-2.8, 0.0, 11.8),
	&"chidi_aftermath": Vector3(1.5, 0.0, 3.8),
	&"bisi_morning": Vector3(-1.6, 0.0, 2.4),
	&"bisi_cover": Vector3(-0.4, 0.0, -6.5),
	&"tunde_entrance": Vector3(3.0, 0.0, 9.6),
	&"efe_west": Vector3(-3.2, 0.0, 7.8),
	&"efe_cover": Vector3(-4.0, 0.0, -6.5),
	&"veranda_safe": Vector3(-2.2, 0.0, -6.5),
}

var _npcs: Dictionary = {} # StringName -> SliceNPC
var _crowd_npcs: Array[SliceNPC] = []
var _crowd_home: Array[Vector3] = []
var _crowd_cover: Array[Vector3] = [
	Vector3(1.2, 0.0, -6.5),
	Vector3(4.2, 0.0, -6.5),
	Vector3(-5.4, 0.0, -6.5),
	Vector3(5.6, 0.0, -6.5),
	Vector3(-6.8, 0.0, -6.5),
]
var _crowd_dusk: Array[Vector3] = [
	Vector3(2.9, 0.0, 1.2),
	Vector3(4.1, 0.0, 2.0),
	Vector3(5.5, 0.0, 1.5),
	Vector3(2.8, 0.0, -1.0),
	Vector3(5.7, 0.0, -1.3),
]
var _dusk_torchlights: Node3D
var _daylight: DirectionalLight3D
var _world_env: WorldEnvironment
var _audio: SliceAudio
var _base_light_color: Color = Color(1.0, 0.97, 0.90, 1.0)
var _base_light_energy: float = 1.0
var _base_ambient_color: Color = Color(0.82, 0.85, 0.90, 1.0)
var _base_ambient_energy: float = 0.6
var _base_sky_top: Color = Color(0.33, 0.57, 0.77, 1.0)
var _base_sky_horizon: Color = Color(0.86, 0.85, 0.74, 1.0)


func setup(npcs: Dictionary, daylight: DirectionalLight3D, world_env: WorldEnvironment, audio: SliceAudio, crowd_npcs: Array[SliceNPC] = [], dusk_torchlights: Node3D = null) -> void:
	_npcs = npcs
	_daylight = daylight
	_world_env = world_env
	_audio = audio
	_crowd_npcs = crowd_npcs
	_crowd_home = []
	for voter: SliceNPC in _crowd_npcs:
		_crowd_home.append(voter.global_position)
	_dusk_torchlights = dusk_torchlights
	if _daylight != null:
		_base_light_color = _daylight.light_color
		_base_light_energy = _daylight.light_energy
	if _world_env != null and _world_env.environment != null:
		_base_ambient_color = _world_env.environment.ambient_light_color
		_base_ambient_energy = _world_env.environment.ambient_light_energy
		var sky_mat := _get_sky_material()
		if sky_mat != null:
			_base_sky_top = sky_mat.sky_top_color
			_base_sky_horizon = sky_mat.sky_horizon_color


func _get_sky_material() -> ProceduralSkyMaterial:
	if _world_env == null or _world_env.environment == null or _world_env.environment.sky == null:
		return null
	return _world_env.environment.sky.sky_material as ProceduralSkyMaterial


func trigger_incident() -> void:
	_apply_mood(&"incident", true)
	if _audio != null:
		_audio.play_incident_cue()
	_move_npc(&"bisi", &"bisi_cover", true, 0.0)
	_move_npc(&"efe", &"efe_cover", true, 0.0)
	_move_npc(&"mrs_akinola", &"akinola_cover", true, 0.0)
	_move_npc(&"chidi", &"chidi_gate_scare", true, PI)
	_set_npc_alert(&"chidi", true)
	var tunde: SliceNPC = _npcs.get(&"tunde")
	if is_instance_valid(tunde):
		tunde.set_npc_visible(false)
	for i: int in range(_crowd_npcs.size()):
		var cover_pos := _crowd_cover[i % _crowd_cover.size()]
		_crowd_npcs[i].move_to(cover_pos, true, 0.0)
	if _dusk_torchlights != null:
		_dusk_torchlights.visible = false


func trigger_all_clear() -> void:
	_apply_mood(&"aftermath", true)
	if _audio != null:
		_audio.play_all_clear_cue()
	_set_npc_alert(&"chidi", false)
	_move_npc(&"mrs_akinola", &"akinola_table", false, PI)
	_move_npc(&"chidi", &"chidi_aftermath", false, PI)
	_move_npc(&"bisi", &"bisi_morning", false, 0.6)
	_move_npc(&"efe", &"efe_west", false, 1.2)
	for i: int in range(_crowd_npcs.size()):
		if i < _crowd_home.size():
			_crowd_npcs[i].move_to(_crowd_home[i], false, PI)


func move_npc_to_named_waypoint(npc_id: StringName, waypoint_name: StringName) -> void:
	if waypoint_name == &"veranda_safe":
		_set_npc_alert(npc_id, false)
	_move_npc(npc_id, waypoint_name, true, 0.0)


func sync_to_state(state: ElectionGameState) -> void:
	if state == null:
		return
	match state.phase:
		GameStateScript.PHASE_MORNING, GameStateScript.PHASE_QUEUE, GameStateScript.PHASE_RELIEF:
			_apply_mood(&"morning", false)
			_teleport_npc(&"mrs_akinola", &"akinola_table", PI)
			_teleport_npc(&"chidi", &"chidi_morning", PI)
			_teleport_npc(&"bisi", &"bisi_morning", 0.6)
			_teleport_npc(&"tunde", &"tunde_entrance", -0.8)
			_teleport_npc(&"efe", &"efe_west", 1.2)
			_set_npc_alert(&"chidi", false)
			_set_npc_visible(&"tunde", true)
			for i: int in range(_crowd_npcs.size()):
				if i < _crowd_home.size():
					_crowd_npcs[i].teleport_to(_crowd_home[i], PI)
			if _dusk_torchlights != null:
				_dusk_torchlights.visible = false
		GameStateScript.PHASE_INCIDENT:
			_apply_mood(&"incident", false)
			_teleport_npc(&"mrs_akinola", &"akinola_cover", 0.0)
			_teleport_npc(&"bisi", &"bisi_cover", 0.0)
			_teleport_npc(&"efe", &"efe_cover", 0.0)
			_set_npc_visible(&"tunde", false)
			if state.has_flag("checked_on_chidi"):
				_teleport_npc(&"chidi", &"veranda_safe", 0.0)
				_set_npc_alert(&"chidi", false)
			else:
				_teleport_npc(&"chidi", &"chidi_gate_scare", PI)
				_set_npc_alert(&"chidi", true)
			for i: int in range(_crowd_npcs.size()):
				_crowd_npcs[i].teleport_to(_crowd_cover[i % _crowd_cover.size()], 0.0)
			if _dusk_torchlights != null:
				_dusk_torchlights.visible = false
		GameStateScript.PHASE_RECOVERY:
			_apply_mood(&"recovery", false)
			_teleport_npc(&"mrs_akinola", &"akinola_table", PI)
			_teleport_npc(&"chidi", &"chidi_aftermath", PI)
			_teleport_npc(&"bisi", &"bisi_morning", 0.6)
			_teleport_npc(&"efe", &"efe_west", 1.2)
			_set_npc_alert(&"chidi", false)
			_set_npc_visible(&"tunde", false)
			for i: int in range(_crowd_npcs.size()):
				if i < _crowd_home.size():
					_crowd_npcs[i].teleport_to(_crowd_home[i], PI)
			if _dusk_torchlights != null:
				_dusk_torchlights.visible = false
		GameStateScript.PHASE_AFTERMATH:
			_apply_mood(&"dusk", false)
			_teleport_npc(&"mrs_akinola", &"akinola_table", PI)
			_teleport_npc(&"chidi", &"chidi_aftermath", PI)
			_teleport_npc(&"bisi", &"bisi_morning", 0.6)
			_teleport_npc(&"efe", &"efe_west", 1.2)
			_set_npc_alert(&"chidi", false)
			_set_npc_visible(&"tunde", false)
			for i: int in range(_crowd_npcs.size()):
				_crowd_npcs[i].teleport_to(_crowd_dusk[i % _crowd_dusk.size()], 0.0)
			if _dusk_torchlights != null:
				_dusk_torchlights.visible = true


func _move_npc(npc_id: StringName, waypoint_name: StringName, run: bool, facing_yaw: float) -> void:
	var npc: SliceNPC = _npcs.get(npc_id)
	if is_instance_valid(npc) and WAYPOINTS.has(waypoint_name):
		npc.set_npc_visible(true)
		npc.move_to(WAYPOINTS[waypoint_name], run, facing_yaw)


func _teleport_npc(npc_id: StringName, waypoint_name: StringName, facing_yaw: float) -> void:
	var npc: SliceNPC = _npcs.get(npc_id)
	if is_instance_valid(npc) and WAYPOINTS.has(waypoint_name):
		npc.set_npc_visible(true)
		npc.teleport_to(WAYPOINTS[waypoint_name], facing_yaw)


func _set_npc_visible(npc_id: StringName, shown: bool) -> void:
	var npc: SliceNPC = _npcs.get(npc_id)
	if is_instance_valid(npc):
		npc.set_npc_visible(shown)


func _set_npc_alert(npc_id: StringName, active: bool) -> void:
	var npc: SliceNPC = _npcs.get(npc_id)
	if is_instance_valid(npc):
		npc.set_alert_highlight(active)


func trigger_dusk_aftermath() -> void:
	_apply_mood(&"dusk", true)
	for i: int in range(_crowd_npcs.size()):
		_crowd_npcs[i].move_to(_crowd_dusk[i % _crowd_dusk.size()], false, 0.0)
	if _dusk_torchlights != null:
		_dusk_torchlights.visible = true


func _apply_mood(mood: StringName, animate: bool) -> void:
	var target_light_color := _base_light_color
	var target_light_energy := _base_light_energy
	var target_ambient_color := _base_ambient_color
	var target_ambient_energy := _base_ambient_energy
	var target_sky_top := _base_sky_top
	var target_sky_horizon := _base_sky_horizon

	if mood == &"incident":
		target_light_color = Color(0.84, 0.86, 0.92, 1.0)
		target_light_energy = _base_light_energy * 0.72
		target_ambient_color = Color(0.68, 0.72, 0.79, 1.0)
		target_ambient_energy = _base_ambient_energy * 0.85
		target_sky_top = Color(0.30, 0.36, 0.44, 1.0)
		target_sky_horizon = Color(0.68, 0.69, 0.66, 1.0)
	elif mood == &"aftermath" or mood == &"recovery":
		target_light_color = Color(1.0, 0.89, 0.74, 1.0)
		target_light_energy = _base_light_energy * 0.92
		target_ambient_color = Color(0.84, 0.80, 0.76, 1.0)
		target_ambient_energy = _base_ambient_energy * 0.95
		target_sky_top = Color(0.28, 0.46, 0.66, 1.0)
		target_sky_horizon = Color(0.92, 0.78, 0.56, 1.0)
	elif mood == &"dusk":
		# Rich golden-amber Lagos dusk so phone torchlights glow vividly around the table.
		target_light_color = Color(0.98, 0.64, 0.38, 1.0)
		target_light_energy = _base_light_energy * 0.48
		target_ambient_color = Color(0.46, 0.44, 0.56, 1.0)
		target_ambient_energy = _base_ambient_energy * 0.65
		target_sky_top = Color(0.14, 0.19, 0.36, 1.0)
		target_sky_horizon = Color(0.90, 0.52, 0.30, 1.0)

	var sky_mat := _get_sky_material()
	if not animate or not is_inside_tree():
		if _daylight != null:
			_daylight.light_color = target_light_color
			_daylight.light_energy = target_light_energy
		if _world_env != null and _world_env.environment != null:
			_world_env.environment.ambient_light_color = target_ambient_color
			_world_env.environment.ambient_light_energy = target_ambient_energy
		if sky_mat != null:
			sky_mat.sky_top_color = target_sky_top
			sky_mat.sky_horizon_color = target_sky_horizon
			sky_mat.ground_horizon_color = target_sky_horizon
		return

	var tween := create_tween().set_parallel(true)
	if _daylight != null:
		tween.tween_property(_daylight, "light_color", target_light_color, 1.4)
		tween.tween_property(_daylight, "light_energy", target_light_energy, 1.4)
	if _world_env != null and _world_env.environment != null:
		tween.tween_property(_world_env.environment, "ambient_light_color", target_ambient_color, 1.4)
		tween.tween_property(_world_env.environment, "ambient_light_energy", target_ambient_energy, 1.4)
	if sky_mat != null:
		tween.tween_property(sky_mat, "sky_top_color", target_sky_top, 1.4)
		tween.tween_property(sky_mat, "sky_horizon_color", target_sky_horizon, 1.4)
		tween.tween_property(sky_mat, "ground_horizon_color", target_sky_horizon, 1.4)
