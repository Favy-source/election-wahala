extends SceneTree
## Automated verification suite for v7 Expansion:
## - Chapter 5 ("The Morning After"): Monday Unity Row street, Baba Musa news & radio stand,
##   Bisi community drainage action, Chidi ₦600 idempotent hustle, Dara phone call -> full Epilogue
## - ElectionGameState v7 save/load round-trip & Epilogue reflection
## - SliceAudio Lagos morning radio jingle & subtitle cue
## - Compact Multiplayer Comms HUD (12px feed, Room Invite Code, Voice PTT toggle, live 2-client ENet chat sync)
## - Unit 001 Epilogue -> Ch. 5 button & Title Screen 3x2 Chapter Select wiring

const Ch5Scene := preload("res://scenes/world/morning_after_aftermath.tscn")
const MPScene := preload("res://scenes/world/multiplayer_election_room.tscn")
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
	await _test_chapter_5_morning_after()
	await _test_radio_audio_cue()
	await _test_compact_mp_comms_and_live_chat()
	await _test_epilogue_and_title_ch5_wiring()

	print("v7 chapter 5 & mp comms checks: %d checks, %d failures." % [_checks, _failures])
	quit(0 if _failures == 0 else 1)


func _test_chapter_5_morning_after() -> void:
	SliceSession.clear()
	var ch5 := Ch5Scene.instantiate()
	root.add_child(ch5)
	await process_frame
	await process_frame

	_check(ch5.state != null, "Ch5 initializes ElectionGameState")
	_check(ch5.get_node_or_null("MondayStreetDetails") != null, "Ch5 spawns Monday Unity Row banners & details")
	var start_cash: int = ch5.state.cash_naira

	# 1. Baba Musa's News Stand (buy paper ₦200 idempotent)
	ch5._on_response_selected(&"ch5_news_stand", &"headline", &"buy_paper_200")
	_check(ch5.state.ch5_news_read, "Ch5 marks Monday news stand read")
	_check(ch5.state.cash_naira == start_cash - 200, "Ch5 deducts ₦200 once for The Lagos Pulse")
	ch5._on_response_selected(&"ch5_news_stand", &"headline", &"buy_paper_200")
	_check(ch5.state.cash_naira == start_cash - 200, "Ch5 newspaper purchase is idempotent")

	# 2. Bisi's Reopened Tailoring Shop -> Community Drainage Action
	ch5._on_response_selected(&"ch5_bisi_morning_after", &"morning", &"organize_drainage_fix")
	_check(ch5.state.ch5_community_action == &"drainage_action", "Ch5 records Unity Row community drainage follow-through")

	# 3. Chidi back on Danfo Route -> ₦600 idempotent hustle payout
	ch5._on_response_selected(&"ch5_chidi_back_to_work", &"hustle", &"collect_chidi_600")
	_check(ch5.state.cash_naira == start_cash + 400, "Ch5 grants exact ₦600 from Mr. Sanni via Chidi")
	ch5._on_response_selected(&"ch5_chidi_back_to_work", &"hustle", &"collect_chidi_600")
	_check(ch5.state.cash_naira == start_cash + 400, "Ch5 Chidi payout is strictly idempotent")

	# 4. Dara's Closing Call -> Full 5-Chapter Epilogue
	ch5._on_response_selected(&"ch5_dara_epilogue_call", &"closing_warm", &"open_full_epilogue")
	_check(ch5.state.ch5_story_completed and ch5._pending_epilogue, "Ch5 Dara call arms full 5-Chapter Citizen Epilogue")
	ch5._on_conversation_closed(&"ch5_dara_epilogue_call")
	_check(ch5._slice_ui.get_mode() == SliceUI.Mode.EPILOGUE, "Closing Dara call opens SliceUI Epilogue overlay")

	# 5. Save/Load Round-Trip & Epilogue Reflection
	var saved: bool = ch5.state.save_to_file()
	_check(saved, "GameState saves v7 Ch5 fields cleanly")
	var loaded := ElectionGameState.new()
	_check(loaded.load_from_file(), "GameState loads v7 Ch5 save cleanly")
	_check(loaded.ch5_news_read and loaded.ch5_story_completed and loaded.ch5_community_action == &"drainage_action", "v7 Ch5 state survives save/load round-trip")

	var ep: Dictionary = loaded.build_epilogue_summary()
	var ep_text := "\n".join(ep.get("bullets", []))
	_check("The Lagos Pulse" in ep_text, "Epilogue mentions Chapter 5 Monday news & radio")
	_check("community drainage fix" in ep_text, "Epilogue mentions Chapter 5 Unity Row follow-through")

	ch5.queue_free()
	await process_frame


func _test_radio_audio_cue() -> void:
	var audio := SliceAudio.new()
	root.add_child(audio)
	await process_frame
	var subs: Array[String] = []
	audio.subtitle_cue.connect(func(txt: String, _u: bool) -> void: subs.append(txt))
	_check(audio._radio_jingle_stream != null, "SliceAudio synthesizes Lagos morning radio jingle")
	audio.play_radio_jingle()
	_check(subs.size() == 1 and "Lagos Morning Radio" in subs[0], "Radio jingle emits accessible morning-after subtitle")
	audio.queue_free()
	await process_frame


func _test_compact_mp_comms_and_live_chat() -> void:
	SliceSession.clear()
	var port: int = 49752
	var host_room := MPScene.instantiate()
	var client_room := MPScene.instantiate()
	root.add_child(host_room)
	root.add_child(client_room)
	await process_frame
	await process_frame

	_check(host_room.host_room("FavourHost", port) == OK, "MP room hosts cleanly for comms test")
	_check(host_room.room_invite_code == "UNIT001-%d" % port, "MP room generates readable invite code")
	_check(client_room.join_room("ChidiGuest", "127.0.0.1", port) == OK, "Second real player dials MP room")
	for _i in range(40):
		await process_frame

	# Test Voice PTT indicator hook
	host_room.set_voice_ptt_active(true)
	_check(host_room.voice_ptt_active and "TRANSMITTING" in host_room._voice_badge.text, "Voice PTT indicator activates cleanly")
	host_room.set_voice_ptt_active(false)
	_check(not host_room.voice_ptt_active, "Voice PTT indicator releases cleanly")

	# Test compact 12px font size on comms feed
	_check(host_room._comms_feed.get_theme_font_size(&"normal_font_size") == 12, "Multiplayer comms feed uses compact 12px font")

	# Test real 2-client ENet text chat delivery (Client -> Host and Host -> Client)
	client_room.send_chat_message("Meet me by the canopy!")
	for _i in range(25):
		await process_frame
	var host_chat_joined := "\n".join(host_room.chat_history)
	_check("Meet me by the canopy!" in host_chat_joined, "Host receives Client real-time ENet chat message")

	host_room.send_chat_message("On my way — Unit 001 is calm!")
	for _i in range(25):
		await process_frame
	var client_chat_joined := "\n".join(client_room.chat_history)
	_check("On my way — Unit 001 is calm!" in client_chat_joined, "Client receives Host real-time ENet chat message")

	client_room.leave_room()
	host_room.leave_room()
	client_room.queue_free()
	host_room.queue_free()
	await process_frame


func _test_epilogue_and_title_ch5_wiring() -> void:
	SliceSession.clear()
	var slice := SliceScene.instantiate()
	root.add_child(slice)
	await process_frame
	var ui := slice.get_node("UILayer/SliceUI")
	_check(ui.has_node("%JumpCh5Button"), "Title Screen Chapter Select exposes Ch. 5: Morning After")
	_check(ui.has_node("%ContinueCh5Button") and ui.get_node("%ContinueCh5Button").visible, "Unit 001 Epilogue shows Continue to Ch. 5 button")
	slice.queue_free()
	await process_frame
