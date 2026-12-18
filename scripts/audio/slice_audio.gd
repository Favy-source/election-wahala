class_name SliceAudio
extends Node
## Lightweight procedural audio & accessible subtitle cue provider.
##
## Generates short, safely-leveled PCM cues in memory so the vertical slice has
## clean audio feedback with zero external licensing dependencies, and pairs
## every diegetic cue with an optional subtitle signal.

signal subtitle_cue(text: String, urgent: bool)

const SAMPLE_RATE: int = 22050

var subtitles_enabled: bool = true
var master_volume: float = 0.75

var _sfx_player: AudioStreamPlayer
var _secondary_player: AudioStreamPlayer
var _footstep_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _chime_stream: AudioStreamWAV
var _relief_stream: AudioStreamWAV
var _incident_stream: AudioStreamWAV
var _footstep_stream: AudioStreamWAV
var _ambient_stream: AudioStreamWAV
var _horn_stream: AudioStreamWAV


func _ready() -> void:
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "PrimarySFX"
	add_child(_sfx_player)

	_secondary_player = AudioStreamPlayer.new()
	_secondary_player.name = "SecondarySFX"
	add_child(_secondary_player)

	_footstep_player = AudioStreamPlayer.new()
	_footstep_player.name = "FootstepSFX"
	add_child(_footstep_player)

	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.name = "AmbientBed"
	add_child(_ambient_player)

	_chime_stream = _build_tone_wav([523.25, 659.25], 0.16, 0.18)
	_relief_stream = _build_tone_wav([440.0, 554.37, 659.25], 0.28, 0.20)
	_incident_stream = _build_distant_commotion_wav()
	_footstep_stream = _build_footstep_wav()
	_ambient_stream = _build_ambient_bed_wav()
	_horn_stream = _build_danfo_horn_wav()
	_ambient_player.stream = _ambient_stream
	set_master_volume(master_volume)
	if DisplayServer.get_name() != "headless":
		_ambient_player.play()


func set_master_volume(linear_vol: float) -> void:
	master_volume = clampf(linear_vol, 0.0, 1.0)
	var db := linear_to_db(maxf(master_volume, 0.0001))
	if master_volume <= 0.001:
		db = -80.0
	if _sfx_player != null:
		_sfx_player.volume_db = db
	if _secondary_player != null:
		_secondary_player.volume_db = db
	if _footstep_player != null:
		_footstep_player.volume_db = db - 8.0
	if _ambient_player != null:
		_ambient_player.volume_db = db - 22.0


func play_footstep(is_running: bool) -> void:
	if _footstep_player == null or _footstep_stream == null or master_volume <= 0.001:
		return
	_footstep_player.stream = _footstep_stream
	_footstep_player.pitch_scale = randf_range(1.05, 1.2) if is_running else randf_range(0.88, 1.02)
	_footstep_player.play()


func play_ui_chime() -> void:
	if _sfx_player != null and _chime_stream != null and master_volume > 0.001:
		_sfx_player.stream = _chime_stream
		_sfx_player.play()


func play_relief_cue() -> void:
	if _sfx_player != null and _relief_stream != null and master_volume > 0.001:
		_sfx_player.stream = _relief_stream
		_sfx_player.play()
	_emit_subtitle("[Courtyard] Voices lift in relief — the accreditation line is moving.", false)


func play_incident_cue() -> void:
	if _secondary_player != null and _incident_stream != null and master_volume > 0.001:
		_secondary_player.stream = _incident_stream
		_secondary_player.play()
	_emit_subtitle("[Outside South Gate] Shouting on the road — two sharp bangs echo in the distance!", true)


func play_danfo_horn() -> void:
	if _sfx_player != null and _horn_stream != null and master_volume > 0.001:
		_sfx_player.stream = _horn_stream
		_sfx_player.play()
	_emit_subtitle("[Danfo Horn — Beep-Beep!] \"Ilupeju! Primary School! Hold your change o!\"", false)


func play_all_clear_cue() -> void:
	if _sfx_player != null and _relief_stream != null and master_volume > 0.001:
		_sfx_player.stream = _relief_stream
		_sfx_player.play()
	_emit_subtitle("[Street Quiets] Patrol sirens fade down the road. Mrs. Akinola calls an all-clear.", false)


func _emit_subtitle(text: String, urgent: bool) -> void:
	if subtitles_enabled:
		subtitle_cue.emit(text, urgent)


func _build_tone_wav(freqs: Array[float], duration_sec: float, amplitude: float) -> AudioStreamWAV:
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		var env := sin(PI * clampf(t / duration_sec, 0.0, 1.0))
		var sample := 0.0
		for f: float in freqs:
			sample += sin(TAU * f * t)
		sample = (sample / maxf(float(freqs.size()), 1.0)) * env * amplitude
		var s16 := clampi(int(sample * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _build_distant_commotion_wav() -> AudioStreamWAV:
	# Two muffled distant percussive pops followed by soft low street rumble.
	var duration_sec := 1.4
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260116
	var lp := 0.0
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		var noise := rng.randf_range(-1.0, 1.0)
		# Simple one-pole low-pass so pops sound muffled and distant, not harsh.
		lp = lerpf(lp, noise, 0.14)
		var env := 0.0
		if t < 0.28:
			env = exp(-t * 14.0) * 0.42
		elif t >= 0.48 and t < 0.85:
			env = exp(-(t - 0.48) * 13.0) * 0.36
		var rumble := sin(TAU * 72.0 * t) * exp(-t * 1.4) * 0.10
		var sample := clampf(lp * env + rumble, -0.65, 0.65)
		var s16 := clampi(int(sample * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _build_footstep_wav() -> AudioStreamWAV:
	var duration_sec := 0.075
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4041
	var lp := 0.0
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.25)
		var env := exp(-t * 48.0) * 0.35
		var s16 := clampi(int(lp * env * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _build_ambient_bed_wav() -> AudioStreamWAV:
	# Soft loopable outdoor courtyard breeze bed.
	var duration_sec := 2.4
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	var lp := 0.0
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.03)
		var swell := 0.65 + 0.35 * sin(TAU * t / duration_sec)
		var sample := clampf(lp * swell * 0.22, -0.5, 0.5)
		var s16 := clampi(int(sample * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = sample_count
	wav.data = data
	return wav


func _build_danfo_horn_wav() -> AudioStreamWAV:
	# Friendly two-tone Lagos danfo double-honk.
	var duration_sec := 0.58
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		var env := 0.0
		if t < 0.18:
			env = sin(PI * t / 0.18) * 0.24
		elif t >= 0.28 and t < 0.54:
			env = sin(PI * (t - 0.28) / 0.26) * 0.26
		var sig := (sin(TAU * 392.0 * t) + 0.85 * sin(TAU * 493.88 * t) + 0.25 * sin(TAU * 784.0 * t)) * 0.45
		var s16 := clampi(int(sig * env * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
