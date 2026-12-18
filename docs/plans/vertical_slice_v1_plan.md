# Election Wahala — 1-Week Vertical Slice Plan (v1)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Base Commit:** `736127e` (`main`) + local merges of `integration/interaction-dialogue`, `feature/dialogue-layout`, and `feature/human-characters`  
**Owner:** Favour Chinemerem Nwachukwu  
**Target:** Complete playable Desktop vertical slice (Linux x86_64 first; Windows Desktop preset prepared)  
**Status:** Approved by owner; Phase 1–6 implemented and verified headlessly; awaiting windowed playtest, cultural/dialogue review, and desktop export template download.

---

## 1. Objective
Ship a **complete, emotionally grounded, playable Desktop vertical slice** of *Election Wahala: The People’s Story* without breaking existing architecture contracts (`DialoguePanel` Contract v1) or mutating the 3,101-line `polling_unit.tscn`.

### Playable Loop ("Election Day at Polling Unit 001")
1. **Title Screen → Arrival:** Launch over the live sunlit school courtyard with `Start New Election Day`, `Continue Saved Day`, `Controls`, and `Quit`. Begin with `₦3,000` fictional cash and a live Journal/Phone (`J`).
2. **Ordinary Morning & Rumour Verification:** Meet **Chidi** and **Bisi**, hear an unverified WhatsApp rumour that Unit 001 moved, and verify it at the **School Noticeboard** or with **Mrs. Akinola**.
3. **Meaningful Citizen Choices (Optional Politics):**
   - **Queue / Bribery Dilemma:** **Tunde "Chairman"** offers a `₦1,500` shortcut to jump the line. Paying costs cash and fails when Mrs. Akinola insists on the proper register; refusing or reporting preserves the honest route.
   - **Optional Political Path:** **Efe** (People’s Tomorrow ward organiser) invites you to a meeting or offers `₦1,000` "transport support." Declining keeps a complete, unaffiliated citizen story; accepting never exposes or controls your secret ballot.
4. **Emotional Fluctuation & Election-Day Incident:** Warm morning → queue wait → brief relief as accreditation opens → sudden commotion and muffled distant gunshot cues outside the gate (paired with visible subtitles) → lighting shifts tense, NPCs take cover along safe waypoints, and Chidi gets separated near the gate.
5. **Civilian Agency, Secret Ballot & Aftermath:** Choose to shelter under the veranda, check on Chidi, leave safely through the gate (`left_voluntarily`), or return after the all-clear to enter the **Secret Ballot Booth** (fictional parties or Abstain; choice never stored or readable by NPCs). Finish with quiet aftermath conversations and a personalized **Citizen Story Summary / Epilogue**.

---

## 2. Phased Plan & Status

| Phase | Scope | Status |
|---|---|---|
| **Phase 1: Branch Integration & Core Fixes** | Create `feature/vertical-slice` worktree; merge `integration/interaction-dialogue`, `feature/dialogue-layout`, `feature/human-characters`; revert `"device":16` churn in `project.godot`; move `InteractionController` raycast to `_physics_process` + add optional `facing_bias`; add spawn-marker respawn & sensitivity setting in `player.gd`; tighten `DialogueLibrary` schema version check. | Done (470/470 baseline checks passed) |
| **Phase 2: Game State, Journal & Story Director** | Build `ElectionGameState` (`scripts/story/game_state.gd`) with phase progression, idempotent ₦ wallet ledger, verified facts vs. unverified rumours journal, relationship notes, atomic versioned save/load, and epilogue summary; build `StoryDirector` (`scripts/story/story_director.gd`) reacting to `DialoguePanel` signals without coupling UI to state. | Done |
| **Phase 3: Cast, Queue & Secret Ballot** | Build reusable animated `SliceNPC` (`scenes/characters/slice_npc.tscn`) using the Quaternius civilian rig; place Mrs. Akinola, Chidi, Bisi, Tunde, and Efe plus Noticeboard, Ballot Booth, Veranda Cover, and Gate targets; author 24 schema-v1 `slice_*.json` dialogue files (`content_status: "proposed"`); build private `BallotOverlay`. | Done (74/74 dialogue checks passed) |
| **Phase 4: Tension Incident Director & Audio** | Build `IncidentDirector` (`scripts/story/incident_director.gd`) for morning/incident/aftermath lighting and NPC cover waypoints (with instant save/load sync); build `SliceAudio` (`scripts/audio/slice_audio.gd`) for safely leveled procedural cues paired with accessible subtitles. | Done |
| **Phase 5: Title, HUD, Pause, Scene & Export Preset** | Build `SliceUI` (`scenes/ui/slice_ui.tscn`), wire `scenes/world/election_day_slice.tscn` as `run/main_scene` wrapping `polling_unit.tscn`, and create `export_presets.cfg` for Linux/Windows desktop builds (`data/dialogue/*.json` included, `tests/*` and `docs/*` excluded). | Done |
| **Phase 6: Automated Verification & Desktop Polish** | Write `tests/slice/run_vertical_slice_checks.gd` covering honest + bribery/safety-exit routes, save/load, wallet idempotency, and secret ballot; run all 5 Godot suites and headless main-scene startup check. | Done (585/585 checks passed); windowed playtest & export templates pending |

---

## 3. Executed File & System Map

### Modified Files
- `project.godot` — cleaned `"device":16` input noise, added `toggle_journal` (`J`), pointed `run/main_scene` to `res://scenes/world/election_day_slice.tscn`.
- `player.gd` — added `respawn_marker_path`, `respawn_position`, and `mouse_sensitivity`.
- `scripts/interaction/interaction_controller.gd` — moved continuous raycast scanning to `_physics_process` and added optional `facing_bias`.
- `scripts/dialogue/dialogue_library.gd` — tightened `schema_version` float validation.

### New Systems, Scenes & Content
- **State & Story:** `scripts/story/game_state.gd` (`ElectionGameState`), `scripts/story/story_director.gd` (`StoryDirector`), `scripts/story/incident_director.gd` (`IncidentDirector`).
- **Audio & Subtitles:** `scripts/audio/slice_audio.gd` (`SliceAudio`).
- **Animated Cast:** `scripts/characters/slice_npc.gd` (`SliceNPC`), `scenes/characters/slice_npc.tscn`.
- **UI Overlays:** `scripts/ui/ballot_overlay.gd`, `scenes/ui/ballot_overlay.tscn`, `scripts/ui/slice_ui.gd`, `scenes/ui/slice_ui.tscn`.
- **Main Slice Scene:** `scripts/world/election_day_slice.gd`, `scenes/world/election_day_slice.tscn` (instances `polling_unit.tscn` cleanly without modifying it).
- **Dialogue Data (`content_status: "proposed"`):** 24 files under `data/dialogue/slice_*.json` (incorporating biro queue-numbering & street-football banter, handheld device network-glitch relief, Bisi’s ₦300 pure-water/Gala cooler, and dusk phone-torchlight counting aftermath; see `docs/research/relatable_election_stories.md`).
- **Desktop Export:** `export_presets.cfg` (Linux x86_64 + Windows Desktop, bundling `data/dialogue/*.json` and excluding `tests/*,docs/*`).
- **Verification:** `tests/slice/run_vertical_slice_checks.gd` (91/91 passed; 585/585 total across all 5 Godot suites; headless main scene startup passed with 0 errors).

---

## 4. Key Decisions Signed Off by Owner
1. **Worktree isolation:** Created local worktree `/home/favour-nwachukwu/Projects/election-wahala-vertical-slice` (`feature/vertical-slice`) and merged `integration/interaction-dialogue`, `feature/dialogue-layout`, and `feature/human-characters` locally while leaving `main` and all 5 existing worktrees untouched.
2. **Provisional narrative & naming:** All 24 new `slice_*.json` conversations and fictional parties are tagged `content_status: "proposed"` and avoid real-world INEC/party branding pending owner review.
3. **Desktop delivery priority:** Configured Linux Desktop and Windows Desktop export presets (export templates to be installed locally in Godot 4.7.2 before building binaries).

---

## 5. Standing Boundaries Preserved
- **Citizen-first & optional politics:** Staying unaffiliated reaches a complete, rewarding ending.
- **Secret ballot integrity:** Candidate choice in `BallotOverlay` is discarded immediately upon submission and never written to save data or exposed to NPCs.
- **No real personal/electoral data:** All names, parties, notices, and cash values are fictional; dialogue files are explicitly tagged `content_status: "proposed"` pending owner cultural and Nigerian English/Pidgin review.
- **Owner-controlled commits & publishing:** All new vertical-slice implementation files remain uncommitted and unstaged; no remote pushes were executed.
