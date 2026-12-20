class_name VoiceComms
extends Node
## Real-time 3D Spatial Proximity & Room-Wide VoIP Engine for Election Wahala.
##
## - Captures real microphone input via AudioStreamMicrophone + AudioEffectCapture
##   on an isolated muted bus ("VoiceCapture") when audio input is enabled.
## - Encodes compact 16 kHz mono 16-bit PCM frames (~960 bytes/30ms) with RMS gating.
## - Plays back each remote human player via spatialized AudioStreamPlayer3D positioned
##   at their live 3D courtyard avatar coordinates with smooth proximity attenuation
##   (full clarity within 2.5m, roll-off to 14.0m) OR Room-Wide announcement channel.
## - Supports Push-to-Talk (V), Open Mic, Self Mute, Per-Peer Mute, and live speaker badges.

signal voice_frame_ready(pcm_bytes: PackedByteArray, rms: float)
signal speakers_changed

const VOICE_BUS_NAME := "VoiceCapture"
const TARGET_SAMPLE_RATE: int = 16000
const FRAME_SAMPLES: int = 480 # 30 ms at 16 kHz -> 960 bytes/packet
const NOISE_GATE_RMS: float = 0.014
const SPEAKER_HOLD_SEC: float = 0.45
const PROXIMITY_FULL_DISTANCE: float = 2.5
const PROXIMITY_MAX_DISTANCE: float = 14.0

enum VoiceMode { PUSH_TO_TALK, OPEN_MIC, MUTED }
enum VoiceChannel { PROXIMITY, ROOM_WIDE }

var voice_mode: VoiceMode = VoiceMode.PUSH_TO_TALK
var voice_channel: VoiceChannel = VoiceChannel.PROXIMITY
var ptt_active: bool = false
var mic_available: bool = false
var local_input_rms: float = 0.0
var listener_position: Vector3 = Vector3.ZERO
var peer_positions: Dictionary = {} # account_id -> Vector3
var muted_peers: Dictionary = {} # account_id -> true
var speaking_peers: Dictionary = {} # account_id -> { name: String, timer: float, distance: float, channel: int, gain: float }
var sent_frames_count: int = 0
var received_frames_count: int = 0
var last_received_gain: float = 1.0

var _capture_effect: AudioEffectCapture
var _mic_player: AudioStreamPlayer
var _capture_bus_idx: int = -1
var _peer_players: Dictionary = {} # account_id -> { player: AudioStreamPlayer3D, playback: AudioStreamGeneratorPlayback }
var _source_rate: float = 44100.0


func _ready() -> void:
	_source_rate = maxf(float(AudioServer.get_mix_rate()), 8000.0)
	_setup_microphone_capture()


func _exit_tree() -> void:
	if _mic_player != null:
		_mic_player.stop()
	clear_remote_peers()


func _process(delta: float) -> void:
	_poll_microphone()
	_decay_speaking_timers(delta)


func is_transmitting() -> bool:
	if voice_mode == VoiceMode.MUTED:
		return false
	if voice_mode == VoiceMode.PUSH_TO_TALK:
		return ptt_active
	return local_input_rms >= NOISE_GATE_RMS


func set_ptt_active(active: bool) -> void:
	if ptt_active == active:
		return
	ptt_active = active
	speakers_changed.emit()


func cycle_voice_mode() -> VoiceMode:
	match voice_mode:
		VoiceMode.PUSH_TO_TALK:
			voice_mode = VoiceMode.OPEN_MIC
		VoiceMode.OPEN_MIC:
			voice_mode = VoiceMode.MUTED
		_:
			voice_mode = VoiceMode.PUSH_TO_TALK
	speakers_changed.emit()
	return voice_mode


func toggle_voice_channel() -> VoiceChannel:
	voice_channel = VoiceChannel.ROOM_WIDE if voice_channel == VoiceChannel.PROXIMITY else VoiceChannel.PROXIMITY
	speakers_changed.emit()
	return voice_channel


func get_voice_mode_label() -> String:
	match voice_mode:
		VoiceMode.PUSH_TO_TALK:
			return "PTT [V]"
		VoiceMode.OPEN_MIC:
			return "OPEN MIC"
		_:
			return "MUTED"


func get_voice_channel_label() -> String:
	return "PROX (%dm)" % int(PROXIMITY_MAX_DISTANCE) if voice_channel == VoiceChannel.PROXIMITY else "ROOM-WIDE"


func set_listener_position(pos: Vector3) -> void:
	listener_position = pos


func update_peer_position(account_id: String, world_pos: Vector3) -> void:
	if account_id.is_empty():
		return
	peer_positions[account_id] = world_pos
	if _peer_players.has(account_id):
		var entry: Dictionary = _peer_players[account_id]
		var player: AudioStreamPlayer3D = entry.get("player") as AudioStreamPlayer3D
		if player != null and is_instance_valid(player):
			player.global_position = world_pos


func toggle_peer_mute(account_id: String) -> bool:
	if muted_peers.has(account_id):
		muted_peers.erase(account_id)
		return false
	muted_peers[account_id] = true
	if speaking_peers.has(account_id):
		speaking_peers.erase(account_id)
		speakers_changed.emit()
	return true


func is_peer_muted(account_id: String) -> bool:
	return muted_peers.has(account_id)


func get_active_speaker_names() -> PackedStringArray:
	var names := PackedStringArray()
	for aid: String in speaking_peers:
		var entry: Dictionary = speaking_peers[aid]
		names.append(String(entry.get("name", "Citizen")))
	return names


func get_active_speaker_badges() -> PackedStringArray:
	var badges := PackedStringArray()
	for aid: String in speaking_peers:
		var entry: Dictionary = speaking_peers[aid]
		var nm := String(entry.get("name", "Citizen"))
		var ch := int(entry.get("channel", VoiceChannel.PROXIMITY))
		var dist := float(entry.get("distance", -1.0))
		if ch == VoiceChannel.ROOM_WIDE:
			badges.append("%s [ROOM]" % nm)
		elif dist >= 0.0:
			badges.append("%s (%dm)" % [nm, int(round(dist))])
		else:
			badges.append(nm)
	return badges


static func compute_proximity_gain(listener_pos: Vector3, speaker_pos: Vector3, max_dist: float = PROXIMITY_MAX_DISTANCE) -> float:
	var dist := listener_pos.distance_to(speaker_pos)
	if dist <= PROXIMITY_FULL_DISTANCE:
		return 1.0
	if dist >= max_dist:
		return 0.0
	var t := (dist - PROXIMITY_FULL_DISTANCE) / maxf(max_dist - PROXIMITY_FULL_DISTANCE, 0.01)
	# Smooth quadratic falloff for natural outdoor Nigerian courtyard attenuation.
	return clampf((1.0 - t) * (1.0 - t), 0.0, 1.0)


## Injects raw stereo PCM frames through the exact same codec & gate pipeline as a live mic.
func inject_test_pcm_frame(frames: PackedVector2Array, source_rate: float = 16000.0) -> bool:
	if frames.is_empty() or voice_mode == VoiceMode.MUTED:
		return false
	local_input_rms = compute_rms(frames)
	if voice_mode == VoiceMode.PUSH_TO_TALK and not ptt_active:
		return false
	if voice_mode == VoiceMode.OPEN_MIC and local_input_rms < NOISE_GATE_RMS:
		return false
	var encoded := encode_pcm_frame(frames, source_rate)
	if encoded.is_empty():
		return false
	sent_frames_count += 1
	voice_frame_ready.emit(encoded, local_input_rms)
	return true


## Decodes and plays incoming PCM voice audio with 3D proximity or room-wide attenuation.
func receive_remote_voice(
	account_id: String,
	display_name: String,
	pcm_bytes: PackedByteArray,
	channel: int = VoiceChannel.PROXIMITY,
	has_world_pos: bool = false,
	speaker_world_pos: Vector3 = Vector3.ZERO
) -> bool:
	if account_id.is_empty() or pcm_bytes.is_empty() or is_peer_muted(account_id):
		return false

	var effective_pos := speaker_world_pos
	var know_pos := has_world_pos
	if not know_pos and peer_positions.has(account_id):
		effective_pos = peer_positions[account_id]
		know_pos = true
	elif know_pos:
		update_peer_position(account_id, effective_pos)

	var gain := 1.0
	var dist := -1.0
	if channel == VoiceChannel.PROXIMITY and know_pos:
		dist = listener_position.distance_to(effective_pos)
		gain = compute_proximity_gain(listener_position, effective_pos)
		if gain <= 0.005:
			# Out of proximity earshot (> 14m): silently drop packet.
			last_received_gain = 0.0
			if speaking_peers.has(account_id):
				speaking_peers.erase(account_id)
				speakers_changed.emit()
			return false
	elif know_pos:
		dist = listener_position.distance_to(effective_pos)

	var decoded := decode_pcm_frame(pcm_bytes)
	if decoded.is_empty():
		return false

	last_received_gain = gain
	received_frames_count += 1
	var was_speaking := speaking_peers.has(account_id)
	speaking_peers[account_id] = {
		"name": display_name,
		"timer": SPEAKER_HOLD_SEC,
		"distance": dist,
		"channel": channel,
		"gain": gain,
	}
	if not was_speaking:
		speakers_changed.emit()

	if DisplayServer.get_name() != "headless":
		var entry := _ensure_peer_playback(account_id, effective_pos if know_pos else listener_position)
		var player: AudioStreamPlayer3D = entry.get("player") as AudioStreamPlayer3D
		var playback: AudioStreamGeneratorPlayback = entry.get("playback") as AudioStreamGeneratorPlayback
		if player != null and is_instance_valid(player):
			player.global_position = listener_position if channel == VoiceChannel.ROOM_WIDE else (effective_pos if know_pos else listener_position)
			player.volume_db = linear_to_db(maxf(gain, 0.001))
		if playback != null and playback.get_frames_available() > 0:
			var count := mini(decoded.size(), playback.get_frames_available())
			if count == decoded.size():
				playback.push_buffer(decoded)
			else:
				playback.push_buffer(decoded.slice(0, count))
	return true


func clear_remote_peers() -> void:
	for aid: String in _peer_players:
		var entry: Dictionary = _peer_players[aid]
		var player: AudioStreamPlayer3D = entry.get("player") as AudioStreamPlayer3D
		if player != null and is_instance_valid(player):
			player.stop()
			player.queue_free()
	_peer_players.clear()
	peer_positions.clear()
	if not speaking_peers.is_empty():
		speaking_peers.clear()
		speakers_changed.emit()


static func compute_rms(frames: PackedVector2Array) -> float:
	if frames.is_empty():
		return 0.0
	var acc := 0.0
	for s: Vector2 in frames:
		var mono := (s.x + s.y) * 0.5
		acc += mono * mono
	return sqrt(acc / float(frames.size()))


static func encode_pcm_frame(frames: PackedVector2Array, source_rate: float = 16000.0) -> PackedByteArray:
	if frames.is_empty():
		return PackedByteArray()
	var ratio := maxf(source_rate, 8000.0) / float(TARGET_SAMPLE_RATE)
	var out_count := maxi(1, int(floor(float(frames.size()) / ratio)))
	var out := PackedByteArray()
	out.resize(out_count * 2)
	for i: int in range(out_count):
		var src_idx := mini(int(floor(float(i) * ratio)), frames.size() - 1)
		var v := frames[src_idx]
		var mono := clampf((v.x + v.y) * 0.5, -1.0, 1.0)
		var s16 := clampi(int(round(mono * 32767.0)), -32768, 32767)
		out[i * 2] = s16 & 0xFF
		out[i * 2 + 1] = (s16 >> 8) & 0xFF
	return out


static func decode_pcm_frame(pcm_bytes: PackedByteArray) -> PackedVector2Array:
	var count := pcm_bytes.size() / 2
	var out := PackedVector2Array()
	if count <= 0:
		return out
	out.resize(count)
	for i: int in range(count):
		var lo := int(pcm_bytes[i * 2])
		var hi := int(pcm_bytes[i * 2 + 1])
		var raw := lo | (hi << 8)
		if raw >= 32768:
			raw -= 65536
		var f := clampf(float(raw) / 32767.0, -1.0, 1.0)
		out[i] = Vector2(f, f)
	return out


func _setup_microphone_capture() -> void:
	if DisplayServer.get_name() == "headless":
		mic_available = false
		return
	if not bool(ProjectSettings.get_setting("audio/driver/enable_input", false)):
		mic_available = false
		return

	_capture_bus_idx = AudioServer.get_bus_index(VOICE_BUS_NAME)
	if _capture_bus_idx == -1:
		_capture_bus_idx = AudioServer.bus_count
		AudioServer.add_bus(_capture_bus_idx)
		AudioServer.set_bus_name(_capture_bus_idx, VOICE_BUS_NAME)
		AudioServer.set_bus_mute(_capture_bus_idx, true)

	_capture_effect = null
	for i: int in range(AudioServer.get_bus_effect_count(_capture_bus_idx)):
		var fx := AudioServer.get_bus_effect(_capture_bus_idx, i)
		if fx is AudioEffectCapture:
			_capture_effect = fx as AudioEffectCapture
			break
	if _capture_effect == null:
		_capture_effect = AudioEffectCapture.new()
		_capture_effect.buffer_length = 0.25
		AudioServer.add_bus_effect(_capture_bus_idx, _capture_effect)

	_mic_player = AudioStreamPlayer.new()
	_mic_player.name = "LiveMicCapture"
	_mic_player.bus = VOICE_BUS_NAME
	_mic_player.stream = AudioStreamMicrophone.new()
	add_child(_mic_player)
	_mic_player.play()
	mic_available = true


func _poll_microphone() -> void:
	if not mic_available or _capture_effect == null:
		return
	var min_src_frames := maxi(64, int(round(float(FRAME_SAMPLES) * (_source_rate / float(TARGET_SAMPLE_RATE)))))
	if _capture_effect.get_frames_available() < min_src_frames:
		return

	var frames := _capture_effect.get_buffer(min_src_frames)
	local_input_rms = compute_rms(frames)
	if voice_mode == VoiceMode.MUTED:
		return
	if voice_mode == VoiceMode.PUSH_TO_TALK and not ptt_active:
		return
	if voice_mode == VoiceMode.OPEN_MIC and local_input_rms < NOISE_GATE_RMS:
		return

	var encoded := encode_pcm_frame(frames, _source_rate)
	if not encoded.is_empty():
		sent_frames_count += 1
		voice_frame_ready.emit(encoded, local_input_rms)


func _ensure_peer_playback(account_id: String, initial_pos: Vector3) -> Dictionary:
	if _peer_players.has(account_id):
		return _peer_players[account_id]

	var gen := AudioStreamGenerator.new()
	gen.mix_rate = float(TARGET_SAMPLE_RATE)
	gen.buffer_length = 0.35

	var player := AudioStreamPlayer3D.new()
	player.name = "VoicePeer3D_%s" % account_id
	player.stream = gen
	player.max_distance = PROXIMITY_MAX_DISTANCE
	player.unit_size = 3.0
	add_child(player)
	player.global_position = initial_pos
	player.play()
	var pb := player.get_stream_playback() as AudioStreamGeneratorPlayback
	var entry := {"player": player, "playback": pb}
	_peer_players[account_id] = entry
	return entry


func _decay_speaking_timers(delta: float) -> void:
	var expired: Array[String] = []
	for aid: String in speaking_peers:
		var entry: Dictionary = speaking_peers[aid]
		var remaining := float(entry.get("timer", 0.0)) - delta
		if remaining <= 0.0:
			expired.append(aid)
		else:
			entry["timer"] = remaining
	if not expired.is_empty():
		for aid: String in expired:
			speaking_peers.erase(aid)
		speakers_changed.emit()
