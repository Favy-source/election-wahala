extends SceneTree
## Automated verification suite for v6 Expansion:
## - Chapter 3 ("Posters on Every Pole"): golden-hour Ward 04 Town Hall Square
## - Tunde's "stomach infrastructure" handout (refuse, idempotent ₦2,000 chop & clean mouth, press issues)
## - Mrs. Okafor's Town Hall PA microphone Q&A + crowd applause & PA chime cues
## - Bisi's viral WhatsApp voice-note rumour + Official Ward 04 Noticeboard fact-check debunking
## - Efe's optional civic role (+₦800 idempotent voter-ed / Civic Observer / Independent) -> Unity Row transition
## - ElectionGameState v6 save/load round-trip & Epilogue reflection
## - SliceAudio procedural Nigerian soundscape (generator hum, PA mic chime, crowd applause)
## - Chapter 2 -> Chapter 3 continuity & Title Screen Chapter Select UI

const Ch3Scene := preload("res://scenes/world/campaign_town_hall.tscn")
const Ch2Scene := preload("res://scenes/world/pvc_collection_centre.tscn")
const SliceScene := preload("res://scenes/world/election_day_slice.tscn")

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("FAIL: " + label)


func _run() -> void:
	await _test_chapter_3_town_hall_and_state()
	await _test_audio_cues()
	await _test_ch2_to_ch3_and_title_chapter_select()

	print("v6 campaign & polish checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_chapter_3_town_hall_and_state() -> void:
	SliceSession.clear()
	var ch3 := Ch3Scene.instantiate()
	root.add_child(ch3)
	await process_frame
	await process_frame

	_check(ch3.state != null, "Ch3 initializes ElectionGameState")
	_check(ch3.get_node_or_null("TownHallDecor") != null, "Ch3 spawns fictional party posters and canopy bunting")
	var start_cash: int = ch3.state.cash_naira

	# 1. "Chop & Clean Mouth" ₦2,000 idempotent transaction
	ch3._on_response_selected(&"ch3_stomach_infra", &"pitch", &"chop_and_clean_mouth")
	_check(ch3.state.stomach_infra_choice == &"chop_and_clean_mouth", "Ch3 records chop_and_clean_mouth choice")
	_check(ch3.state.cash_naira == start_cash + 2000, "Ch3 grants exact ₦2,000 handout once")
	ch3._on_response_selected(&"ch3_stomach_infra", &"pitch", &"chop_and_clean_mouth")
	_check(ch3.state.cash_naira == start_cash + 2000, "Ch3 ₦2,000 handout is strictly idempotent")

	# 2. Town Hall PA Q&A
	ch3._on_response_selected(&"ch3_town_hall_mic", &"podium", &"ask_drainage_power")
	_check(ch3.state.town_hall_attended, "Ch3 marks Ward 04 Town Hall attended")

	# 3. Viral WhatsApp Rumour -> Noticeboard Fact-Check Debunking
	ch3._on_response_selected(&"ch3_viral_rumour", &"voice_note", &"check_noticeboard_first")
	ch3._on_response_selected(&"ch3_ward_noticeboard", &"read_board", &"debunk_rumour_fact")
	_check(ch3.state.rumour_fact_checked, "Ch3 marks Expressway relocation rumour fact-checked")

	# 4. Optional Voter-Ed Stipend (+₦800 idempotent) & Departure Flag
	ch3._on_response_selected(&"ch3_eve_departure", &"wrap", &"help_voter_ed_eve")
	_check(ch3.state.ch3_role_choice == &"voter_ed_helper", "Ch3 records optional voter_ed_helper role")
	_check(ch3.state.cash_naira == start_cash + 2800, "Ch3 grants exact ₦800 voter-education stipend")
	ch3._on_response_selected(&"ch3_eve_departure", &"wrap", &"help_voter_ed_eve")
	_check(ch3.state.cash_naira == start_cash + 2800, "Ch3 ₦800 stipend is strictly idempotent")
	ch3._on_response_selected(&"ch3_eve_departure", &"leaving_paid", &"go_to_unity_morning_paid")
	_check(ch3._pending_unity, "Ch3 exit arms seamless transition to Unity Row Election Morning")
	ch3._pending_unity = false

	# 5. Save/Load Round-Trip & Epilogue Reflection
	var saved: bool = ch3.state.save_to_file()
	_check(saved, "GameState saves v6 fields cleanly")
	var loaded := ElectionGameState.new()
	_check(loaded.load_from_file(), "GameState loads v6 save cleanly")
	_check(loaded.town_hall_attended and loaded.rumour_fact_checked, "v6 town_hall_attended & rumour_fact_checked survive save/load")
	_check(loaded.stomach_infra_choice == &"chop_and_clean_mouth" and loaded.ch3_role_choice == &"voter_ed_helper", "v6 choices survive save/load")

	var ep: Dictionary = loaded.build_epilogue_summary()
	var ep_text := "\n".join(ep.get("bullets", []))
	_check("Ward 04 Town Hall" in ep_text, "Epilogue mentions Chapter 3 Ward 04 Town Hall")
	_check("chop and clean mouth" in ep_text, "Epilogue reflects stomach-infrastructure choice")
	_check("debunked the viral WhatsApp" in ep_text, "Epilogue reflects rumour fact-checking")
	_check("voter-education desk" in ep_text, "Epilogue reflects optional Chapter 3 civic role")

	ch3.queue_free()
	await process_frame


func _test_audio_cues() -> void:
	var audio := SliceAudio.new()
	root.add_child(audio)
	await process_frame

	var subtitles: Array[String] = []
	audio.subtitle_cue.connect(func(txt: String, _urgent: bool) -> void: subtitles.append(txt))

	_check(audio._generator_stream != null, "SliceAudio synthesizes Lagos generator hum bed")
	_check(audio._pa_chime_stream != null, "SliceAudio synthesizes PA microphone chime")
	_check(audio._applause_stream != null, "SliceAudio synthesizes Town Hall applause swell")

	audio.set_generator_hum_enabled(true)
	audio.set_generator_hum_enabled(false)
	audio.play_pa_mic_chime()
	audio.play_crowd_applause()
	_check(subtitles.size() == 2, "PA chime & applause cues emit accessible subtitles")
	_check("PA Speaker" in subtitles[0] and "Ward 04 Crowd" in subtitles[1], "Subtitle text matches Nigerian Town Hall cues")

	audio.queue_free()
	await process_frame


func _test_ch2_to_ch3_and_title_chapter_select() -> void:
	SliceSession.clear()
	var ch2 := Ch2Scene.instantiate()
	root.add_child(ch2)
	await process_frame
	_check(ch2.CHAPTER3_SCENE_PATH == "res://scenes/world/campaign_town_hall.tscn", "Ch2 routes onward to Chapter 3 Campaign Town Hall")
	ch2.queue_free()
	await process_frame

	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	var ui := slice.get_node("UILayer/SliceUI")
	_check(ui.has_node("%ChapterSelectButton") and ui.has_node("%ChapterSelectGrid"), "Title Screen includes collapsible Chapter Select")
	var grid: Control = ui.get_node("%ChapterSelectGrid")
	_check(not grid.visible, "Chapter Select grid starts collapsed cleanly")
	ui.get_node("%ChapterSelectButton").emit_signal("pressed")
	_check(grid.visible, "Clicking Chapter Select reveals direct jump buttons")
	for btn_name: String in ["%JumpCh1Button", "%JumpCh2Button", "%JumpCh3Button", "%JumpUnityButton", "%JumpUnit001Button"]:
		_check(ui.has_node(btn_name), "Chapter Select exposes %s" % btn_name)
	slice.queue_free()
	await process_frame
