class_name ElectionGameState
extends RefCounted
## Authoritative local story state for the Election Day vertical slice.
##
## Separates persistent story facts, relationships, wallet ledger, journal
## (verified facts vs. rumours), and secret-ballot status from UI presentation.
## Ballot candidate choices are intentionally never persisted or exposed to NPCs.

signal state_changed
signal phase_changed(new_phase: StringName)
signal cash_changed(new_cash: int, delta: int)
signal journal_updated(entry: Dictionary)
signal notification_posted(message: String)

const SAVE_VERSION: int = 1
const DEFAULT_SAVE_PATH: String = "user://election_wahala_save_v1.json"
const STARTING_CASH: int = 3000

const PHASE_MORNING: StringName = &"morning_arrival"
const PHASE_QUEUE: StringName = &"queue_and_dilemma"
const PHASE_RELIEF: StringName = &"accreditation_ready"
const PHASE_INCIDENT: StringName = &"incident_active"
const PHASE_RECOVERY: StringName = &"recovery_and_vote"
const PHASE_AFTERMATH: StringName = &"aftermath"

const VALID_PHASES: Array[StringName] = [
	PHASE_MORNING,
	PHASE_QUEUE,
	PHASE_RELIEF,
	PHASE_INCIDENT,
	PHASE_RECOVERY,
	PHASE_AFTERMATH,
]

const SKIN_PRESETS: Dictionary = {
	&"deep_espresso": {
		"label": "Deep Espresso",
		"color": Color(0.20, 0.11, 0.07, 1.0),
	},
	&"rich_mahogany": {
		"label": "Rich Mahogany",
		"color": Color(0.30, 0.17, 0.10, 1.0),
	},
	&"warm_bronze": {
		"label": "Warm Bronze",
		"color": Color(0.40, 0.24, 0.14, 1.0),
	},
	&"golden_caramel": {
		"label": "Golden Caramel",
		"color": Color(0.52, 0.34, 0.21, 1.0),
	},
}

const OUTFIT_PRESETS: Dictionary = {
	&"casual_teal": {
		"label": "Everyday Teal Check & Jeans",
		"shirt": Color(0.20, 0.40, 0.45, 1.0),
		"trousers": Color(0.18, 0.23, 0.31, 1.0),
		"shoes": Color(0.09, 0.09, 0.09, 1.0),
		"pattern": &"checked_casual",
		"accent": Color(0.76, 0.88, 0.88, 1.0),
	},
	&"ankara_maroon": {
		"label": "Ankara Maroon Diamond & Navy",
		"shirt": Color(0.56, 0.16, 0.24, 1.0),
		"trousers": Color(0.14, 0.18, 0.28, 1.0),
		"shoes": Color(0.12, 0.09, 0.07, 1.0),
		"pattern": &"ankara_diamond",
		"accent": Color(0.95, 0.78, 0.26, 1.0),
	},
	&"adire_indigo": {
		"label": "Adire Indigo Wave & Charcoal",
		"shirt": Color(0.16, 0.24, 0.48, 1.0),
		"trousers": Color(0.16, 0.18, 0.22, 1.0),
		"shoes": Color(0.10, 0.09, 0.08, 1.0),
		"pattern": &"adire_indigo",
		"accent": Color(0.72, 0.84, 0.96, 1.0),
	},
	&"sunny_ochre": {
		"label": "Lagos Ochre Native Stripe",
		"shirt": Color(0.78, 0.54, 0.16, 1.0),
		"trousers": Color(0.18, 0.19, 0.21, 1.0),
		"shoes": Color(0.10, 0.09, 0.08, 1.0),
		"pattern": &"stripe_native",
		"accent": Color(0.96, 0.88, 0.58, 1.0),
	},
	&"crisp_white": {
		"label": "Crisp White Senator & Indigo",
		"shirt": Color(0.88, 0.89, 0.85, 1.0),
		"trousers": Color(0.16, 0.22, 0.38, 1.0),
		"shoes": Color(0.15, 0.11, 0.08, 1.0),
		"pattern": &"stripe_native",
		"accent": Color(0.70, 0.72, 0.68, 1.0),
	},
	&"green_heritage": {
		"label": "Forest Ankara & Khaki",
		"shirt": Color(0.16, 0.42, 0.26, 1.0),
		"trousers": Color(0.50, 0.45, 0.35, 1.0),
		"shoes": Color(0.11, 0.09, 0.07, 1.0),
		"pattern": &"ankara_diamond",
		"accent": Color(0.92, 0.78, 0.30, 1.0),
	},
}

const HEADWEAR_PRESETS: Dictionary = {
	&"none": "Natural Hair",
	&"headtie": "Everyday Headtie",
	&"gele": "Festive Gele",
	&"fila": "Traditional Fila Cap",
	&"cap": "Street Cap",
}

const EYEWEAR_PRESETS: Dictionary = {
	&"none": "None",
	&"glasses": "Reading Glasses",
	&"sunglasses": "Sunglasses",
}

const BUILD_PRESETS: Dictionary = {
	&"petite": "Compact",
	&"average": "Average",
	&"tall": "Tall",
	&"broad": "Broad-Shouldered",
}

const PRIORITY_PRESETS: Dictionary = {
	&"livelihood": "Steady Livelihood",
	&"family": "Family Connection",
	&"community": "Community Belonging",
}

const ORIGINS: Dictionary = {
	&"local_resident": {
		"label": "Local Resident (Unity Row)",
		"summary": "You live nearby and know Chidi and Bisi well. Balanced starting cash (₦3,000).",
		"starting_cash": 3000,
	},
	&"new_arrival": {
		"label": "New Arrival in Lagos",
		"summary": "Recently relocated for work; tight budget (₦2,500) and building new roots.",
		"starting_cash": 2500,
	},
	&"diaspora_returnee": {
		"label": "Diaspora Returnee",
		"summary": "Flew home on limited leave to vote in person at your registered unit (₦4,500 cash on hand).",
		"starting_cash": 4500,
	},
}

var citizen_name: String = "Ada"
var origin: StringName = &"local_resident"
var skin_preset: StringName = &"rich_mahogany"
var outfit_preset: StringName = &"casual_teal"
var headwear_preset: StringName = &"none"
var eyewear_preset: StringName = &"none"
var build_preset: StringName = &"average"
var personal_priority: StringName = &"livelihood"
var transport_choice: StringName = &""
var pvc_status: StringName = &"pending_collection"
var errand_completed: bool = false
var dara_message_read: bool = false
var town_hall_attended: bool = false
var stomach_infra_choice: StringName = &"none"
var rumour_fact_checked: bool = false
var ch3_role_choice: StringName = &"independent"
var ch5_news_read: bool = false
var ch5_community_action: StringName = &"none"
var ch5_story_completed: bool = false

var phase: StringName = PHASE_MORNING
var cash_naira: int = STARTING_CASH
var vote_status: StringName = &"not_voted"
var political_stance: StringName = &"independent"
var current_objective: String = ""
var flags: Dictionary = {}
var ledger: Dictionary = {}
var relationships: Dictionary = {}
var relationship_notes: Dictionary = {}
var journal: Array[Dictionary] = []
var player_position: Vector3 = Vector3(0.0, 1.0, 12.0)


func _init() -> void:
	reset()


func reset() -> void:
	citizen_name = "Ada"
	origin = &"local_resident"
	skin_preset = &"rich_mahogany"
	outfit_preset = &"casual_teal"
	headwear_preset = &"none"
	eyewear_preset = &"none"
	build_preset = &"average"
	personal_priority = &"livelihood"
	transport_choice = &""
	pvc_status = &"pending_collection"
	errand_completed = false
	dara_message_read = false
	town_hall_attended = false
	stomach_infra_choice = &"none"
	rumour_fact_checked = false
	ch3_role_choice = &"independent"
	ch5_news_read = false
	ch5_community_action = &"none"
	ch5_story_completed = false
	phase = PHASE_MORNING
	cash_naira = STARTING_CASH
	vote_status = &"not_voted"
	political_stance = &"independent"
	current_objective = "Speak with Chidi or Mrs. Akinola near the voting canopy to check in."
	flags = {}
	ledger = {}
	relationships = {
		"chidi": 1,
		"bisi": 1,
		"mrs_akinola": 0,
		"efe": 0,
		"tunde": 0,
	}
	relationship_notes = {
		"chidi": ["Friendly conductor from Unity Row; waiting in line with you."],
		"bisi": ["Your neighbour and tailor; arrived early before the heat builds."],
		"mrs_akinola": ["Presiding officer running accreditation at Unit 001."],
		"efe": ["Local organiser for People's Tomorrow near the school gate."],
		"tunde": ["Unofficial fixer lingering near the entrance."],
	}
	journal = []
	player_position = Vector3(0.0, 1.0, 12.0)
	add_journal_entry(
		"morning_unit_001",
		"fact",
		"Polling Unit 001 — Ilupeju Primary School",
		"You arrived with ₦3,000 in fictional cash and your voter card. Talk to neighbours, check the school noticeboard, or check in at the canopy table.",
		true
	)
	state_changed.emit()


func configure_citizen(
	p_name: String,
	p_origin: StringName,
	p_skin: StringName,
	p_outfit: StringName,
	p_headwear: StringName = &"none",
	p_eyewear: StringName = &"none",
	p_build: StringName = &"average",
	p_priority: StringName = &"livelihood"
) -> void:
	var cleaned := p_name.strip_edges()
	citizen_name = cleaned if not cleaned.is_empty() else "Ada"
	origin = p_origin if ORIGINS.has(p_origin) else &"local_resident"
	skin_preset = p_skin if SKIN_PRESETS.has(p_skin) else &"rich_mahogany"
	outfit_preset = p_outfit if OUTFIT_PRESETS.has(p_outfit) else &"casual_teal"
	headwear_preset = p_headwear if HEADWEAR_PRESETS.has(p_headwear) else &"none"
	eyewear_preset = p_eyewear if EYEWEAR_PRESETS.has(p_eyewear) else &"none"
	build_preset = p_build if BUILD_PRESETS.has(p_build) else &"average"
	personal_priority = p_priority if PRIORITY_PRESETS.has(p_priority) else &"livelihood"

	var origin_info: Dictionary = ORIGINS[origin]
	cash_naira = int(origin_info.get("starting_cash", STARTING_CASH))
	if origin == &"local_resident":
		relationships["chidi"] = 1
		relationships["bisi"] = 1
		add_journal_entry(
			"morning_unit_001",
			"fact",
			"%s — Local Resident at Unit 001" % citizen_name,
			"You woke up early on Unity Row with ₦%d and your voter card. Neighbours Chidi and Bisi are already heading to Ilupeju Primary School." % cash_naira,
			true
		)
	elif origin == &"new_arrival":
		relationships["chidi"] = 0
		relationships["bisi"] = 1
		add_journal_entry(
			"morning_unit_001",
			"fact",
			"%s — New Arrival in Lagos" % citizen_name,
			"Still finding your footing in this neighbourhood with ₦%d in your pocket. Today is your first election at Polling Unit 001." % cash_naira,
			true
		)
	elif origin == &"diaspora_returnee":
		relationships["chidi"] = 1
		relationships["bisi"] = 0
		add_journal_entry(
			"morning_unit_001",
			"fact",
			"%s — Returned From Abroad to Vote" % citizen_name,
			"With no remote diaspora voting available, you took four days off work and flew home to vote in person at your registered Polling Unit 001 (₦%d cash on hand)." % cash_naira,
			true
		)
	state_changed.emit()


func record_morning_transport(mode: StringName) -> bool:
	if transport_choice != &"":
		return false
	match mode:
		&"danfo":
			if not apply_cash_transaction("morning_transport", -500):
				return false
			transport_choice = &"danfo"
			adjust_relationship("chidi", 1, "Rode Mr. Sanni's morning danfo to the school gate.")
			add_journal_entry(
				"morning_transport",
				"event",
				"Arrived by Mr. Sanni's Danfo (₦500)",
				"You caught the early yellow danfo ('Ilupeju! Primary School! Hold your change!') and stepped off right outside the gate.",
				true
			)
		&"keke":
			if not apply_cash_transaction("morning_transport", -400):
				return false
			transport_choice = &"keke"
			adjust_relationship("bisi", 1, "Shared a morning keke ride with Bisi and her chilled cooler.")
			add_journal_entry(
				"morning_transport",
				"event",
				"Shared a Morning Keke with Bisi (₦400)",
				"You split a keke fare with Bisi while she packed chilled pure water and Gala for the queue.",
				true
			)
		&"trek":
			transport_choice = &"trek"
			ledger["morning_transport"] = 0
			add_journal_entry(
				"morning_transport",
				"event",
				"Trekked Unity Row to Unit 001 (₦0)",
				"You saved your fare by walking past the worn drainage crossing and neighbourhood boys setting up slippers for street football.",
				true
			)
		_:
			return false
	state_changed.emit()
	return true


func get_skin_color() -> Color:
	return SKIN_PRESETS.get(skin_preset, SKIN_PRESETS[&"rich_mahogany"]).color


func get_outfit_colors() -> Dictionary:
	return OUTFIT_PRESETS.get(outfit_preset, OUTFIT_PRESETS[&"casual_teal"])


func has_flag(flag_name: String) -> bool:
	return bool(flags.get(flag_name, false))


func set_flag(flag_name: String, value: bool = true) -> void:
	if flags.get(flag_name) == value:
		return
	flags[flag_name] = value
	state_changed.emit()


func set_phase(new_phase: StringName, objective_text: String = "") -> void:
	if new_phase not in VALID_PHASES:
		push_warning("ElectionGameState: ignored unknown phase '%s'." % new_phase)
		return
	var changed := phase != new_phase
	phase = new_phase
	if not objective_text.is_empty():
		current_objective = objective_text
	if changed:
		phase_changed.emit(new_phase)
	state_changed.emit()


func set_objective(objective_text: String) -> void:
	if current_objective == objective_text:
		return
	current_objective = objective_text
	state_changed.emit()


## Idempotent wallet transaction. Returns false if already applied or unaffordable.
func apply_cash_transaction(transaction_id: String, delta_naira: int) -> bool:
	if ledger.has(transaction_id):
		return false
	if cash_naira + delta_naira < 0:
		return false
	ledger[transaction_id] = delta_naira
	cash_naira += delta_naira
	cash_changed.emit(cash_naira, delta_naira)
	state_changed.emit()
	return true


func adjust_relationship(npc_id: String, delta: int, note: String = "") -> void:
	var current: int = int(relationships.get(npc_id, 0))
	relationships[npc_id] = clampi(current + delta, -5, 5)
	if not note.is_empty():
		var notes: Array = relationship_notes.get(npc_id, [])
		if note not in notes:
			notes.append(note)
			relationship_notes[npc_id] = notes
	state_changed.emit()


func add_journal_entry(entry_id: String, kind: String, title: String, detail: String, verified: bool = false) -> void:
	for i: int in range(journal.size()):
		if journal[i].get("id") == entry_id:
			var existing := journal[i]
			if existing.get("detail") == detail and existing.get("verified") == verified and existing.get("kind") == kind:
				return
			existing["kind"] = kind
			existing["title"] = title
			existing["detail"] = detail
			existing["verified"] = verified
			journal[i] = existing
			journal_updated.emit(existing)
			state_changed.emit()
			return
	var entry := {
		"id": entry_id,
		"kind": kind,
		"title": title,
		"detail": detail,
		"verified": verified,
	}
	journal.append(entry)
	journal_updated.emit(entry)
	state_changed.emit()


func post_notification(message: String) -> void:
	notification_posted.emit(message)


func record_secret_ballot(did_vote: bool) -> bool:
	if vote_status == &"voted" or vote_status == &"abstained":
		return false
	vote_status = &"voted" if did_vote else &"abstained"
	set_flag("ballot_resolved", true)
	if did_vote:
		set_flag("voted", true)
		add_journal_entry(
			"ballot_cast",
			"fact",
			"Ballot Cast at Unit 001",
			"You completed accreditation and cast a secret ballot. Your choice remains private.",
			true
		)
	else:
		set_flag("abstained", true)
		add_journal_entry(
			"ballot_abstained",
			"fact",
			"Chose Not to Mark a Ballot",
			"You reached the booth after accreditation and chose to abstain.",
			true
		)
	state_changed.emit()
	return true


func record_counting_verification(spotted_discrepancy: bool, action: StringName) -> void:
	set_flag("counting_assessed", true)
	set_flag("spotted_discrepancy", spotted_discrepancy)
	set_flag("counting_action_" + String(action), true)
	match action:
		&"log_verified_evidence":
			adjust_relationship("mrs_akinola", 1, "Helped verify and preserve a clean photo of the signed Unit 001 sheet.")
			adjust_relationship("chidi", 1, "Shared verified facts instead of panicking over the viral forward.")
			add_journal_entry(
				"unit_001_verified_count",
				"fact",
				"Verified Unit 001 Signed Result Sheet",
				"Photographed Form EC-001 under phone torchlights (142 accredited: PT 48, CGM 57, FTP 31, Invalid 6) — proving the 156-vote WhatsApp forward was doctored.",
				true
			)
		&"share_viral_unchecked":
			adjust_relationship("mrs_akinola", -1, "Shared an unverified viral tally contradicting the public count.")
			add_journal_entry(
				"unit_001_verified_count",
				"rumour",
				"Shared Unverified Unit 001 Forward",
				"You forwarded the conflicting 156-vote WhatsApp image despite the public count of 142 accredited voters.",
				false
			)
		_:
			add_journal_entry(
				"unit_001_verified_count",
				"event",
				"Witnessed Torchlit Counting Quietly",
				"You watched Mrs. Akinola finish sorting under phone torchlights and chose to head home safely.",
				true
			)
	state_changed.emit()


func to_dictionary() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"citizen_name": citizen_name,
		"origin": String(origin),
		"skin_preset": String(skin_preset),
		"outfit_preset": String(outfit_preset),
		"headwear_preset": String(headwear_preset),
		"eyewear_preset": String(eyewear_preset),
		"build_preset": String(build_preset),
		"personal_priority": String(personal_priority),
		"transport_choice": String(transport_choice),
		"pvc_status": String(pvc_status),
		"errand_completed": errand_completed,
		"dara_message_read": dara_message_read,
		"town_hall_attended": town_hall_attended,
		"stomach_infra_choice": String(stomach_infra_choice),
		"rumour_fact_checked": rumour_fact_checked,
		"ch3_role_choice": String(ch3_role_choice),
		"ch5_news_read": ch5_news_read,
		"ch5_community_action": String(ch5_community_action),
		"ch5_story_completed": ch5_story_completed,
		"phase": String(phase),
		"cash_naira": cash_naira,
		"vote_status": String(vote_status),
		"political_stance": String(political_stance),
		"current_objective": current_objective,
		"flags": flags.duplicate(true),
		"ledger": ledger.duplicate(true),
		"relationships": relationships.duplicate(true),
		"relationship_notes": relationship_notes.duplicate(true),
		"journal": journal.duplicate(true),
		"player_position": [player_position.x, player_position.y, player_position.z],
	}


func from_dictionary(data: Dictionary) -> bool:
	if typeof(data.get("save_version")) != TYPE_FLOAT and typeof(data.get("save_version")) != TYPE_INT:
		return false
	if int(data.get("save_version", -1)) != SAVE_VERSION:
		return false
	var loaded_phase := StringName(String(data.get("phase", "")))
	if loaded_phase not in VALID_PHASES:
		return false

	reset()
	citizen_name = String(data.get("citizen_name", "Ada"))
	var loaded_origin := StringName(String(data.get("origin", "local_resident")))
	origin = loaded_origin if ORIGINS.has(loaded_origin) else &"local_resident"
	var loaded_skin := StringName(String(data.get("skin_preset", "rich_mahogany")))
	skin_preset = loaded_skin if SKIN_PRESETS.has(loaded_skin) else &"rich_mahogany"
	var loaded_outfit := StringName(String(data.get("outfit_preset", "casual_teal")))
	outfit_preset = loaded_outfit if OUTFIT_PRESETS.has(loaded_outfit) else &"casual_teal"
	var loaded_hw := StringName(String(data.get("headwear_preset", "none")))
	headwear_preset = loaded_hw if HEADWEAR_PRESETS.has(loaded_hw) else &"none"
	var loaded_ew := StringName(String(data.get("eyewear_preset", "none")))
	eyewear_preset = loaded_ew if EYEWEAR_PRESETS.has(loaded_ew) else &"none"
	var loaded_build := StringName(String(data.get("build_preset", "average")))
	build_preset = loaded_build if BUILD_PRESETS.has(loaded_build) else &"average"
	var loaded_prio := StringName(String(data.get("personal_priority", "livelihood")))
	personal_priority = loaded_prio if PRIORITY_PRESETS.has(loaded_prio) else &"livelihood"
	transport_choice = StringName(String(data.get("transport_choice", "")))
	pvc_status = StringName(String(data.get("pvc_status", "pending_collection")))
	errand_completed = bool(data.get("errand_completed", false))
	dara_message_read = bool(data.get("dara_message_read", false))
	town_hall_attended = bool(data.get("town_hall_attended", false))
	stomach_infra_choice = StringName(String(data.get("stomach_infra_choice", "none")))
	rumour_fact_checked = bool(data.get("rumour_fact_checked", false))
	ch3_role_choice = StringName(String(data.get("ch3_role_choice", "independent")))
	ch5_news_read = bool(data.get("ch5_news_read", false))
	ch5_community_action = StringName(String(data.get("ch5_community_action", "none")))
	ch5_story_completed = bool(data.get("ch5_story_completed", false))
	phase = loaded_phase
	cash_naira = maxi(0, int(data.get("cash_naira", STARTING_CASH)))
	vote_status = StringName(String(data.get("vote_status", "not_voted")))
	political_stance = StringName(String(data.get("political_stance", "independent")))
	current_objective = String(data.get("current_objective", current_objective))

	var loaded_flags: Variant = data.get("flags")
	if loaded_flags is Dictionary:
		flags = loaded_flags.duplicate(true)
	var loaded_ledger: Variant = data.get("ledger")
	if loaded_ledger is Dictionary:
		ledger = loaded_ledger.duplicate(true)
	var loaded_rel: Variant = data.get("relationships")
	if loaded_rel is Dictionary:
		for key: Variant in loaded_rel:
			relationships[String(key)] = int(loaded_rel[key])
	var loaded_notes: Variant = data.get("relationship_notes")
	if loaded_notes is Dictionary:
		for key: Variant in loaded_notes:
			if loaded_notes[key] is Array:
				relationship_notes[String(key)] = loaded_notes[key].duplicate(true)
	var loaded_journal: Variant = data.get("journal")
	if loaded_journal is Array:
		journal = []
		for item: Variant in loaded_journal:
			if item is Dictionary:
				journal.append(item.duplicate(true))
	var loaded_pos: Variant = data.get("player_position")
	if loaded_pos is Array and loaded_pos.size() == 3:
		player_position = Vector3(float(loaded_pos[0]), float(loaded_pos[1]), float(loaded_pos[2]))

	phase_changed.emit(phase)
	state_changed.emit()
	return true


func save_to_file(path: String = DEFAULT_SAVE_PATH) -> bool:
	var tmp_path := path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_warning("ElectionGameState: could not open '%s' for writing." % tmp_path)
		return false
	file.store_string(JSON.stringify(to_dictionary(), "\t"))
	file.flush()
	file.close()

	var abs_tmp := ProjectSettings.globalize_path(tmp_path)
	var abs_target := ProjectSettings.globalize_path(path)
	var err := DirAccess.rename_absolute(abs_tmp, abs_target)
	if err != OK:
		# Fallback copy if rename across devices fails.
		var direct := FileAccess.open(path, FileAccess.WRITE)
		if direct == null:
			return false
		direct.store_string(JSON.stringify(to_dictionary(), "\t"))
		direct.close()
	return true


func load_from_file(path: String = DEFAULT_SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		push_warning("ElectionGameState: corrupted save file '%s'." % path)
		return false
	if not json.data is Dictionary:
		return false
	return from_dictionary(json.data)


static func save_exists(path: String = DEFAULT_SAVE_PATH) -> bool:
	return FileAccess.file_exists(path)


static func delete_save(path: String = DEFAULT_SAVE_PATH) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func build_epilogue_summary() -> Dictionary:
	var headline := "A Citizen’s Day at Unit 001"
	if vote_status == &"voted" and has_flag("checked_on_chidi"):
		headline = "Stood Ground, Looked Out for a Friend"
	elif vote_status == &"voted":
		headline = "Your Ballot Made It Into the Box"
	elif vote_status == &"left_voluntarily":
		headline = "Safety First — You Made It Home"
	elif vote_status == &"abstained":
		headline = "Present at the Unit, Unconvinced by the Ballot"

	var bullets: Array[String] = []
	var origin_label := String(ORIGINS.get(origin, ORIGINS[&"local_resident"]).label)
	var prio_label := String(PRIORITY_PRESETS.get(personal_priority, "Steady Livelihood"))
	bullets.append("Citizen: %s (%s • Priority: %s)." % [citizen_name, origin_label, prio_label])
	if errand_completed:
		bullets.append("Chapter 1 Livelihood: Collected ₦1,200 owed for your work through Mariam's counter on Unity Row.")
	if pvc_status == &"card_collected":
		bullets.append("Chapter 2 PVC Collection: Verified your fictional register status and collected your voter card in person at the Ward Civic Centre.")
	elif pvc_status == &"deferred":
		bullets.append("Chapter 2 PVC Collection: Deferred card collection after queue delays.")
	if town_hall_attended:
		bullets.append("Chapter 3 Ward 04 Town Hall: Attended the golden-hour community Q&A before election day.")
	if stomach_infra_choice == &"refused":
		bullets.append("Campaign Eve: Refused Tunde's ₦2,000 'transport money' handout — kept your civic independence.")
	elif stomach_infra_choice == &"chop_and_clean_mouth":
		bullets.append("Campaign Eve: Took Tunde's ₦2,000 'transport money' ('chop and clean mouth') while keeping your ballot strictly secret.")
	elif stomach_infra_choice == &"pressed_issues":
		bullets.append("Campaign Eve: Challenged Tunde in front of neighbours over Unity Row's broken drainage crossing.")
	if rumour_fact_checked:
		bullets.append("Information Hygiene: Cross-checked the official Ward 04 noticeboard and debunked the viral WhatsApp Unit 001 relocation rumour.")
	if ch3_role_choice == &"civic_observer":
		bullets.append("Civic Role: Volunteered as an independent Ward 04 Citizen Observer.")
	elif ch3_role_choice == &"voter_ed_helper":
		bullets.append("Civic Role: Assisted Efe's Ward 04 voter-education desk ahead of polls (+₦800 stipend).")
	if ch5_news_read:
		bullets.append("Chapter 5 Morning After: Checked 'The Lagos Pulse' and street radio on Monday morning as everyday life resumed on Unity Row.")
	if ch5_community_action == &"drainage_action":
		bullets.append("Aftermath Follow-Through: Joined Bisi and neighbours to organize a Unity Row community drainage fix after the vote.")
	elif ch5_community_action == &"steady_hustle":
		bullets.append("Aftermath Follow-Through: Focused on steady personal livelihood and neighbourhood peace as shops reopened.")
	if transport_choice == &"danfo":
		bullets.append("Morning journey: Rode Mr. Sanni's yellow danfo to the school gate (₦500).")
	elif transport_choice == &"keke":
		bullets.append("Morning journey: Shared a keke ride with Bisi and her chilled cooler (₦400).")
	elif transport_choice == &"trek":
		bullets.append("Morning journey: Trekked Unity Row past the drainage crossing and street football (₦0).")

	match vote_status:
		&"voted":
			bullets.append("Ballot: Cast a secret ballot at Polling Unit 001 (choice kept private).")
		&"abstained":
			bullets.append("Ballot: Reached the booth after accreditation and chose to abstain.")
		&"left_voluntarily":
			bullets.append("Ballot: Left the compound when trouble broke out near the gate. Staying safe is a valid choice.")
		_:
			bullets.append("Ballot: Accreditation was interrupted before voting completed.")

	if has_flag("paid_tunde"):
		bullets.append("Queue dilemma: Paid Tunde ₦1,500 for an unofficial shortcut — Mrs. Akinola spotted it and sent you to the proper queue anyway.")
	elif has_flag("reported_tunde"):
		bullets.append("Queue dilemma: Refused Tunde’s shortcut and alerted Mrs. Akinola, earning her respect.")
	elif has_flag("refused_tunde"):
		bullets.append("Queue dilemma: Refused Tunde’s shortcut and waited your turn legitimately.")
	else:
		bullets.append("Queue dilemma: Kept clear of Tunde near the entrance.")

	if political_stance == &"party_volunteer":
		bullets.append("Politics: Agreed to attend People’s Tomorrow’s next ward meeting as an optional political path.")
	elif has_flag("accepted_efe_stipend"):
		bullets.append("Politics: Took Efe’s ₦1,000 'transport support' while keeping your vote completely secret.")
	elif has_flag("declined_party"):
		bullets.append("Politics: Stayed an independent citizen — no party badge required to finish your story.")
	else:
		bullets.append("Politics: Remained an unaffiliated citizen throughout the day.")

	if has_flag("checked_on_chidi"):
		bullets.append("Election-day scare: Found Chidi near the gate during the commotion and made sure he got under cover.")
	elif has_flag("took_cover"):
		bullets.append("Election-day scare: Sheltered under the school veranda until the all-clear was called.")
	elif has_flag("left_during_incident"):
		bullets.append("Election-day scare: Exited the compound calmly when shots were heard down the road.")

	if has_flag("verified_queue_rumour"):
		bullets.append("Information: Verified the 'moved polling unit' rumour against the posted noticeboard instead of panicking.")

	if has_flag("shared_water_snacks"):
		bullets.append("Everyday kindness: Spent ₦300 on chilled pure water and Gala from Bisi's cooler to share with Chidi and Mrs. Akinola.")

	if has_flag("counting_action_log_verified_evidence"):
		bullets.append("Torchlit counting: Spotted the doctored 156-vote WhatsApp forward and photographed the verified 142-vote signed sheet.")
	elif has_flag("counting_action_share_viral_unchecked"):
		bullets.append("Torchlit counting: Shared the conflicting viral WhatsApp tally instead of verifying against the signed sheet.")
	elif has_flag("counting_action_keep_quiet_safe"):
		bullets.append("Torchlit counting: Witnessed the public count under phone torchlights and quietly prioritized getting home safely.")
	elif vote_status == &"voted":
		bullets.append("Dusk counting: As evening settled without grid power, neighbours lifted their phone torchlights around Mrs. Akinola's table so public sorting stayed visible.")

	bullets.append("Wallet remaining: ₦%d fictional cash." % cash_naira)

	return {
		"headline": headline,
		"bullets": bullets,
		"relationships": relationships.duplicate(true),
		"relationship_notes": relationship_notes.duplicate(true),
	}
