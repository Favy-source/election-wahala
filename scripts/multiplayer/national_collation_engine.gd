class_name NationalCollationEngine
extends RefCounted
## Authoritative Nigerian National Presidential Results Collation Engine (Section 134(2)).
##
## Aggregates strictly anonymous per-state party tallies across all 36 States + FCT Abuja
## (37 regions) and evaluates Nigeria's constitutional threshold:
##   1) Highest total valid popular votes nationally (plurality), AND
##   2) At least 25% of valid votes cast in at least 24 of the 36 States + FCT Abuja.
##
## Preserves 100% secret ballot privacy: never stores or accepts voter identities.

const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")

const REQUIRED_STATES_25: int = 24
const SPREAD_THRESHOLD: float = 0.25

const PARTIES: Array[Dictionary] = [
	{
		"id": "cand_pt",
		"code": "PT",
		"name": "People's Tomorrow",
		"color": Color(0.16, 0.78, 0.44, 1.0),
		"bg_tint": Color(0.08, 0.34, 0.20, 0.96),
	},
	{
		"id": "cand_cgm",
		"code": "CGM",
		"name": "Citizens Green Movement",
		"color": Color(0.95, 0.72, 0.18, 1.0),
		"bg_tint": Color(0.38, 0.28, 0.06, 0.96),
	},
	{
		"id": "cand_ftp",
		"code": "FTP",
		"name": "Forward Together Party",
		"color": Color(0.24, 0.68, 0.96, 1.0),
		"bg_tint": Color(0.08, 0.26, 0.42, 0.96),
	},
]


static func get_party_meta(candidate_id: String) -> Dictionary:
	for p: Dictionary in PARTIES:
		if String(p.id) == candidate_id:
			return p
	return {"id": candidate_id, "code": candidate_id.to_upper(), "name": candidate_id, "color": Color(0.62, 0.68, 0.72, 1.0), "bg_tint": Color(0.16, 0.20, 0.24, 0.96)}


static func merge_state_tallies(base_tallies: Dictionary, overlay_tallies: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for src: Dictionary in [base_tallies, overlay_tallies]:
		for raw_sid: Variant in src.keys():
			var sid := String(raw_sid).strip_edges().to_lower()
			if sid.is_empty():
				continue
			var st_dict: Dictionary = out.get(sid, {"cand_pt": 0, "cand_cgm": 0, "cand_ftp": 0})
			var inc: Variant = src[raw_sid]
			if inc is Dictionary:
				for p: Dictionary in PARTIES:
					var cid := String(p.id)
					st_dict[cid] = maxi(int(st_dict.get(cid, 0)), int((inc as Dictionary).get(cid, 0)))
			out[sid] = st_dict
	return out


static func collate_national(raw_state_tallies: Dictionary) -> Dictionary:
	var all_states := Catalog.get_all_states()
	var party_totals: Dictionary = {}
	var party_states_won: Dictionary = {}
	var party_states_25: Dictionary = {}  # Count of 36 states (excluding FCT) with >= 25%
	var party_fct_25: Dictionary = {}     # Whether party scored >= 25% in FCT Abuja
	var party_regions_25: Dictionary = {} # Count of all 37 regions with >= 25%

	for p: Dictionary in PARTIES:
		var cid := String(p.id)
		party_totals[cid] = 0
		party_states_won[cid] = 0
		party_states_25[cid] = 0
		party_fct_25[cid] = false
		party_regions_25[cid] = 0

	var states_report: Dictionary = {}
	var zone_report: Dictionary = {}
	var reporting_regions: int = 0
	var reporting_36_states: int = 0
	var fct_reported: bool = false
	var grand_total_votes: int = 0

	for s: Dictionary in all_states:
		var sid := String(s.id)
		var zone := String(s.zone)
		if not zone_report.has(zone):
			zone_report[zone] = {"total_regions": 0, "reporting_regions": 0, "total_votes": 0, "wins": {"cand_pt": 0, "cand_cgm": 0, "cand_ftp": 0}}
		var zinfo: Dictionary = zone_report[zone]
		zinfo["total_regions"] = int(zinfo["total_regions"]) + 1

		var st_raw: Dictionary = raw_state_tallies.get(sid, {}) if raw_state_tallies.get(sid) is Dictionary else {}
		var counts: Dictionary = {}
		var st_total: int = 0
		for p: Dictionary in PARTIES:
			var cid := String(p.id)
			var v := maxi(0, int(st_raw.get(cid, 0)))
			counts[cid] = v
			st_total += v
			party_totals[cid] = int(party_totals[cid]) + v

		grand_total_votes += st_total
		var pcts: Dictionary = {}
		var spread_25_ids: Array[String] = []
		var winner_id := "pending"

		if st_total > 0:
			reporting_regions += 1
			if sid == "fct_abuja":
				fct_reported = true
			else:
				reporting_36_states += 1
			zinfo["reporting_regions"] = int(zinfo["reporting_regions"]) + 1
			zinfo["total_votes"] = int(zinfo["total_votes"]) + st_total

			var best_votes: int = -1
			var top_ids: Array[String] = []
			for p: Dictionary in PARTIES:
				var cid := String(p.id)
				var v := int(counts[cid])
				var share := float(v) / float(st_total)
				pcts[cid] = share
				if share + 0.000001 >= SPREAD_THRESHOLD:
					spread_25_ids.append(cid)
					party_regions_25[cid] = int(party_regions_25[cid]) + 1
					if sid == "fct_abuja":
						party_fct_25[cid] = true
					else:
						party_states_25[cid] = int(party_states_25[cid]) + 1
				if v > best_votes:
					best_votes = v
					top_ids = [cid]
				elif v == best_votes:
					top_ids.append(cid)

			if top_ids.size() == 1:
				winner_id = top_ids[0]
				party_states_won[winner_id] = int(party_states_won[winner_id]) + 1
				var zwins: Dictionary = zinfo["wins"]
				zwins[winner_id] = int(zwins.get(winner_id, 0)) + 1
			else:
				winner_id = "tie"
		else:
			for p: Dictionary in PARTIES:
				pcts[String(p.id)] = 0.0

		states_report[sid] = {
			"state_id": sid,
			"name": String(s.name),
			"capital": String(s.capital),
			"zone": zone,
			"total_votes": st_total,
			"counts": counts,
			"pcts": pcts,
			"winner_id": winner_id,
			"spread_25_ids": spread_25_ids,
		}

	# Rank parties by total popular votes
	var leaderboard: Array[Dictionary] = []
	for p: Dictionary in PARTIES:
		var cid := String(p.id)
		var v := int(party_totals[cid])
		var pct := (float(v) / float(grand_total_votes)) if grand_total_votes > 0 else 0.0
		var s25 := int(party_states_25[cid])
		var f25 := bool(party_fct_25[cid])
		leaderboard.append({
			"id": cid,
			"code": String(p.code),
			"name": String(p.name),
			"color": p.color,
			"votes": v,
			"pct": pct,
			"states_won": int(party_states_won[cid]),
			"states_25_count": s25,
			"fct_25_met": f25,
			"regions_25_count": int(party_regions_25[cid]),
			"spread_met": s25 >= REQUIRED_STATES_25 and f25,
		})

	leaderboard.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.votes) != int(b.votes):
			return int(a.votes) > int(b.votes)
		return int(a.states_25_count) > int(b.states_25_count)
	)

	var leader: Dictionary = leaderboard[0] if not leaderboard.is_empty() else {}
	var runner_up: Dictionary = leaderboard[1] if leaderboard.size() > 1 else {}
	var has_unique_popular_leader := (
		grand_total_votes > 0
		and not leader.is_empty()
		and (runner_up.is_empty() or int(leader.votes) > int(runner_up.votes))
	)

	var verdict_code := "awaiting_returns"
	var verdict_title := "AWAITING POLLING UNIT RETURNS ACROSS 36 STATES + FCT"
	var verdict_detail := "Cast secret ballots inside any of the 37 State Playgrounds (Polling Units 001 / 002) to begin live National Collation."
	var winner_party_id := ""

	if grand_total_votes > 0:
		if has_unique_popular_leader and bool(leader.get("spread_met", false)):
			verdict_code = "winner_declared"
			winner_party_id = String(leader.id)
			verdict_title = "★ CONSTITUTIONAL WINNER: %s (%s) — SEC. 134(2) MET!" % [String(leader.name).to_upper(), String(leader.code)]
			verdict_detail = "%s leads nationally with %d votes (%.1f%%) AND met ≥25%% in %d / 24 required states + FCT Abuja!" % [
				String(leader.name), int(leader.votes), float(leader.pct) * 100.0, int(leader.states_25_count)
			]
		elif reporting_regions >= 37:
			verdict_code = "runoff_required"
			verdict_title = "⚖ RUNOFF ELECTION REQUIRED (SECTION 134(3) CONSTITUTION)"
			if has_unique_popular_leader:
				verdict_detail = "All 37 regions reported! %s leads popular vote (%d votes, %.1f%%) but reached ≥25%% in %d/24 states (FCT: %s) — runoff triggered!" % [
					String(leader.name), int(leader.votes), float(leader.pct) * 100.0, int(leader.states_25_count), ("MET" if bool(leader.fct_25_met) else "NOT MET")
				]
			else:
				verdict_detail = "All 37 regions reported with a national popular-vote tie — constitutional runoff triggered!"
		else:
			verdict_code = "collation_in_progress"
			verdict_title = "LIVE NATIONAL COLLATION: %d / 37 REGIONS REPORTING" % reporting_regions
			if has_unique_popular_leader:
				verdict_detail = "%s leads (%d votes, %.1f%%) • Spread: %d / 24 states ≥25%% • FCT ≥25%%: %s." % [
					String(leader.name), int(leader.votes), float(leader.pct) * 100.0, int(leader.states_25_count), ("MET ✓" if bool(leader.fct_25_met) else "Pending")
				]
			else:
				verdict_detail = "Deadlock at the top (%d total votes across %d regions) — rally & vote in swing states!" % [grand_total_votes, reporting_regions]

	return {
		"total_regions": all_states.size(),
		"reporting_regions": reporting_regions,
		"reporting_36_states": reporting_36_states,
		"fct_reported": fct_reported,
		"grand_total_votes": grand_total_votes,
		"required_states_25": REQUIRED_STATES_25,
		"spread_threshold": SPREAD_THRESHOLD,
		"verdict_code": verdict_code,
		"verdict_title": verdict_title,
		"verdict_detail": verdict_detail,
		"winner_party_id": winner_party_id,
		"leaderboard": leaderboard,
		"states": states_report,
		"zones": zone_report,
	}
