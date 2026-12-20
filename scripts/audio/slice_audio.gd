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
var _generator_player: AudioStreamPlayer
var _chime_stream: AudioStreamWAV
var _relief_stream: AudioStreamWAV
var _incident_stream: AudioStreamWAV
var _footstep_stream: AudioStreamWAV
var _ambient_stream: AudioStreamWAV
var _horn_stream: AudioStreamWAV
var _generator_stream: AudioStreamWAV
var _pa_chime_stream: AudioStreamWAV
var _applause_stream: AudioStreamWAV
var _radio_jingle_stream: AudioStreamWAV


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

	_generator_player = AudioStreamPlayer.new()
	_generator_player.name = "GeneratorBed"
	add_child(_generator_player)

	_chime_stream = _build_tone_wav([523.25, 659.25], 0.16, 0.18)
	_relief_stream = _build_tone_wav([440.0, 554.37, 659.25], 0.28, 0.20)
	_incident_stream = _build_distant_commotion_wav()
	_footstep_stream = _build_footstep_wav()
	_ambient_stream = _build_ambient_bed_wav()
	_horn_stream = _build_danfo_horn_wav()
	_generator_stream = _build_generator_hum_wav()
	_pa_chime_stream = _build_pa_mic_chime_wav()
	_applause_stream = _build_crowd_applause_wav()
	_radio_jingle_stream = _build_radio_jingle_wav()
	_ambient_player.stream = _ambient_stream
	_generator_player.stream = _generator_stream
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
	if _generator_player != null:
		_generator_player.volume_db = db - 26.0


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


func set_generator_hum_enabled(enabled: bool) -> void:
	if _generator_player == null:
		return
	if enabled and DisplayServer.get_name() != "headless" and master_volume > 0.001:
		if not _generator_player.playing:
			_generator_player.play()
	elif _generator_player.playing:
		_generator_player.stop()


func play_pa_mic_chime() -> void:
	if _sfx_player != null and _pa_chime_stream != null and master_volume > 0.001:
		_sfx_player.stream = _pa_chime_stream
		_sfx_player.play()
	_emit_subtitle("[PA Speaker — Ding-Dong] \"Testing, testing... Ward 04 Town Hall microphone is live!\"", false)


func play_crowd_applause() -> void:
	if _secondary_player != null and _applause_stream != null and master_volume > 0.001:
		_secondary_player.stream = _applause_stream
		_secondary_player.play()
	_emit_subtitle("[Ward 04 Crowd] Neighbours clap and murmur in agreement around the canopy.", false)


func play_radio_jingle() -> void:
	if _sfx_player != null and _radio_jingle_stream != null and master_volume > 0.001:
		_sfx_player.stream = _radio_jingle_stream
		_sfx_player.play()
	_emit_subtitle("[Lagos Morning Radio] \"Good morning Lagos! Post-election Monday traffic is back on Unity Row...\"", false)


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
	return _make_wav(data)


func _build_distant_commotion_wav() -> AudioStreamWAV:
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
	return _make_wav(data)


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
	return _make_wav(data)


func _build_ambient_bed_wav() -> AudioStreamWAV:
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
	return _make_wav(data, true, sample_count)


func _build_danfo_horn_wav() -> AudioStreamWAV:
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
	return _make_wav(data)


func _build_generator_hum_wav() -> AudioStreamWAV:
	var duration_sec := 1.0
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		var pulse := 0.88 + 0.12 * sin(TAU * 4.0 * t)
		var sig := (sin(TAU * 50.0 * t) * 0.55 + sin(TAU * 100.0 * t) * 0.30 + sin(TAU * 150.0 * t) * 0.12) * pulse * 0.18
		var s16 := clampi(int(sig * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF
	return _make_wav(data, true, sample_count)


func _build_pa_mic_chime_wav() -> AudioStreamWAV:
	var duration_sec := 0.62
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		var sig := 0.0
		if t < 0.28:
			sig = sin(TAU * 783.99 * t) * exp(-t * 6.5) * 0.24
		else:
			var t2 := t - 0.28
			sig = (sin(TAU * 523.25 * t2) + 0.3 * sin(TAU * 1046.5 * t2)) * exp(-t2 * 5.2) * 0.22
		var s16 := clampi(int(sig * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF
	return _make_wav(data)


func _build_crowd_applause_wav() -> AudioStreamWAV:
	var duration_sec := 1.15
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261220
	var lp := 0.0
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.18)
		var env := sin(PI * clampf(t / duration_sec, 0.0, 1.0)) * 0.24
		var clap_mod := 0.72 + 0.28 * sin(TAU * 13.0 * t)
		var s16 := clampi(int(lp * env * clap_mod * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF
	return _make_wav(data)


func _build_radio_jingle_wav() -> AudioStreamWAV:
	# Bright 3-note Lagos morning news-bulletin chime (C5 -> E5 -> G5).
	var duration_sec := 0.54
	var sample_count := int(SAMPLE_RATE * duration_sec)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var notes: Array[float] = [523.25, 659.25, 783.99]
	for i: int in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		var idx := mini(int(t / 0.18), 2)
		var local_t := t - float(idx) * 0.18
		var f := notes[idx]
		var sig := (sin(TAU * f * local_t) + 0.25 * sin(TAU * f * 2.0 * local_t)) * exp(-local_t * 7.0) * 0.22
		var s16 := clampi(int(sig * 32767.0), -32768, 32767)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF
	return _make_wav(data)


func _make_wav(data: PackedByteArray, loop: bool = false, loop_end: int = 0) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = loop_end
	wav.data = data
	return wav
