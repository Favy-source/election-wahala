# Election Wahala — Vertical Slice v6 Plan (Chapter 3: Campaign Season & Town Hall, Nigerian Audio Polish & Title Chapter Select)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Base:** v5 staged changes (`728 / 728` automated checks passing across 7 suites)  
**Policy:** Local worktree only; never push to remotes.

---

## 1. Story Bridge — Chapter 3: "Posters on Every Pole" (`scenes/world/campaign_town_hall.tscn`)
Completes the full continuous citizen journey before Election Day:
`Create Citizen` → **Chapter 1: Home & Errand** → **Chapter 2: PVC Collection Centre** → **Chapter 3: Campaign Season & Ward 04 Town Hall** → **Unity Row Election Morning** → **Polling Unit 001**.

### Golden-Hour Ward 04 Town Hall Square
- Textured sandy plaza (`EnvironmentTextures`), warm sunlit plaster community hall, corrugated zinc speaker canopy, wooden citizen benches, PA speaker podium, glowing overhead bunting banners for all 3 fictional parties (*People's Tomorrow*, *Common Ground Movement*, *Forward Together Party*), and official Ward 04 Noticeboard.

### Four Citizen-First Interactive Beats (Contract v1 Dialogues)
1. **The "Stomach Infrastructure" Stand (`ch3_stomach_infra.json`):** Tunde distributes branded rice packs and `₦2,000` "transport money" before the rally. Citizens can:
   - Refuse outright (*"My vote is not for sale"*),
   - Take the `₦2,000` idempotently while keeping their conscience and secret ballot independent (*"Chop & clean mouth"*), or
   - Press him publicly on why Unity Row's broken drainage crossing hasn't been fixed yet.
2. **Ward 04 Town Hall Microphone (`ch3_town_hall_mic.json`):** Step up to the community PA podium hosted by fictional moderator **Mrs. Okafor** to ask a direct citizen question (Drainage & Power, Fair Market Levies, or Peaceful Polling Security) — or observe quietly from the crowd without aligning with any party.
3. **Viral WhatsApp Voice-Note Rumour Check (`ch3_viral_rumour.json` + `ch3_ward_noticeboard.json`):** Bisi & Efe share a panicked voice-note claiming Polling Unit 001 moved to the Expressway. Players can cross-check the official **Ward 04 Noticeboard** to debunk the rumour as `[FACT]` and calm neighbours, ignore the noise, or forward it unverified.
4. **Optional Pre-Election Role & Departure (`ch3_eve_departure.json`):** Choose to stay an **Independent Citizen**, sign on as a volunteer **Ward 04 Civic Observer**, or assist **Efe's Voter-Education Desk** (`+₦800` idempotent stipend), then head home to sleep before Election Morning on Unity Row.

---

## 2. Deeper Procedural Nigerian Soundscape (`scripts/audio/slice_audio.gd`)
Zero external audio packs required — lightweight pure PCM synthesis comfortable on laptop speakers:
- **Subtle Lagos Generator Purr (`set_generator_hum_enabled(bool)`):** Gentle warm low-harmonic ambient hum suitable for evening town halls and dusk counting.
- **PA Microphone Chime (`play_pa_mic_chime()`):** Classic two-tone community speaker chime with subtitle cue.
- **Crowd Murmur / Applause Cue (`play_crowd_applause()`):** Warm filtered-noise applause swell when a citizen asks a tough Town Hall question.

---

## 3. State Continuity & Title Screen Chapter Select
- Extend [game_state.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/story/game_state.gd) with backwards-compatible v6 fields (`town_hall_attended`, `stomach_infra_choice`, `rumour_fact_checked`, `ch3_role_choice`) serialized in save/load and reflected in the Journal & Epilogue summary.
- Wire Chapter 2 ([pvc_collection_centre.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/world/pvc_collection_centre.gd)) → Chapter 3 (`campaign_town_hall.tscn`) → Election Morning (`unity_row_morning.tscn`).
- Add a collapsible **Chapter Select** panel on the Title Screen ([slice_ui.tscn](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scenes/ui/slice_ui.tscn), [slice_ui.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/ui/slice_ui.gd), [election_day_slice.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/world/election_day_slice.gd)) so players/testers can jump directly to Chapter 1, Chapter 2, Chapter 3, Unity Row Morning, or Polling Unit 001 while keeping **Start New Election Day** as the full connected story.

---

## 4. Verified Results (Executed 2026-12-20)

### Automated Headless Test Suites (766 / 766 checks passing, 0 failures)
- `tests/slice/run_v6_campaign_and_polish_checks.gd` — **33 / 33 passed** (Ch. 3 Ward 04 Town Hall beats, idempotent `₦2,000` "chop & clean mouth" handout, Town Hall PA Q&A, WhatsApp rumour vs. Official Ward 04 Noticeboard fact-check, optional `₦800` voter-ed stipend, v6 save/load round-trip & Epilogue reflection, `SliceAudio` generator hum / PA chime / crowd applause cues, Ch. 2 → Ch. 3 routing, and Title Screen Chapter Select).
- `tests/slice/run_v5_chapters_and_mp_checks.gd` — **43 / 43 passed**
- `tests/slice/run_vertical_slice_checks.gd` — **137 / 137 passed**
- `tests/multiplayer/run_m4_authority_checks.gd` — **38 / 38 passed**
- `tests/dialogue/run_dialogue_tests.gd` — **95 / 95 passed** (validating all 5 new Ch. 3 dialogues under Contract v1)
- `tests/interaction/interaction_checks.gd` — **53 / 53 passed**
- `tests/integration/run_integration_checks.gd` — **315 / 315 passed**
- `tests/characters/run_character_checks.gd` — **52 / 52 passed**

### Intel Iris Xe `1280×720` Rendered Visual Audit (`docs/previews/slice_v6/`, gitignored)
- Inspected all 3 rendered PNGs (`01_ch3_town_hall_square.png`, `02_ch3_town_hall_podium_dialogue.png`, `03_title_screen_chapter_select.png`).
- Caught and fixed during audit:
  1. Escaped literal `100%` → `100%%` in `campaign_town_hall.gd` `%` format string for the "chop & clean mouth" journal entry.
  2. Tightened Title Screen vertical spacing and switched `ChapterSelectGrid` to 3 compact columns so the entire Title Card stays centered with clean top/bottom margins inside `1280×720` even when Chapter Select is expanded.
- Still recommended for manual playtesting: walking the full continuous citizen journey (`Create Citizen → Ch. 1 → Ch. 2 → Ch. 3 → Unity Row → Unit 001`) with live audio (generator hum, PA chime, applause, danfo horn) and 2-window LAN multiplayer.
