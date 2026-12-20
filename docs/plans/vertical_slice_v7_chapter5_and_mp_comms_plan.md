# Election Wahala — Vertical Slice v7 Plan (Chapter 5: "The Morning After" & Compact Multiplayer Comms HUD)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Base:** v5 + v6 staged (`766 / 766` checks passing across 8 suites)  
**Policy:** Local worktree only; never push to remotes.

---

## 1. Chapter 5: "The Morning After" (`scenes/world/morning_after_aftermath.tscn`)
Completes the full 5-chapter citizen story arc:
`Create Citizen` → **Ch. 1: Before the Posters** → **Ch. 2: My Name on the Register** → **Ch. 3: Posters on Every Pole** → **Ch. 4: Election Day (Unity Row + Unit 001)** → **Ch. 5: The Morning After**.

### Post-Election Monday Morning on Unity Row
- Bright weekday Lagos morning: reopened shops, yellow **Danfo** & **Keke** parked back on the street, textured asphalt/plaster/soil/zinc (`EnvironmentTextures`), **Street Newspaper & Radio Stand**, Bisi's reopened tailoring stall, Chidi back calling passengers, and your doorstep bench to call Dara.

### Four Citizen-First Aftermath Beats (Contract v1 Dialogues)
1. **Newspaper & Street Radio Stand (`ch5_news_stand.json`):** Read the fictional front page (`THE LAGOS PULSE — WARD 04 RESULTS CERTIFIED`) and hear the street radio bulletin (`play_radio_jingle()`), reflecting how ordinary citizens process election results, tribunal talk, and verified facts vs. online noise.
2. **Bisi's Reopened Tailoring Shop (`ch5_bisi_morning_after.json`):** Reconnect with Bisi after election day. Decide whether to join neighbours in a **Unity Row Community Drainage Action** (civic follow-through after the vote!) or focus steadily on **Personal Livelihood & Shop Recovery**.
3. **Chidi Back on the Danfo Route (`ch5_chidi_back_to_work.json`):** Chidi calls passengers again (*"Election don finish, hustle continue!"*) — check in on your friendship and collect a neighbourly `₦600` morning errand/tip (idempotent) or share a quiet word about staying united.
4. **Dara's Final Call & Full-Story Epilogue (`ch5_dara_epilogue_call.json`):** Call Dara back to reflect on your entire 5-chapter journey, opening the full-story **SliceUI Epilogue** summarizing Chapters 1–5.

---

## 2. Compact Multiplayer Comms Upgrade (`scripts/world/multiplayer_election_room.gd`)
Aligning the live Multiplayer Election Room with [multiplayer_auth_voice_vision.md](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/docs/plans/multiplayer_auth_voice_vision.md):
- **Compact Corner Comms Feed (`12px` crisp text, CoD/PUBG/LoL style):** Bottom-left translucent live chat & activity feed with `T` / `Enter` real-time ENet chat messages between connected human players (`{"cmd": "chat", "text": ...}` -> broadcast `{"type": "chat_msg"}`).
- **Room Invite Code & Voice PTT Status Pill:** Displays a copyable/readable room invite code (e.g., `UNIT001-49740`) and a live **Voice Push-to-Talk (`V`)** indicator hook (ready to bind live microphone audio stream in the Auth + Voice milestone).

---

## 3. State Continuity & Story Wiring
- Extend [game_state.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/story/game_state.gd) with backwards-compatible Chapter 5 fields (`ch5_news_read`, `ch5_community_action`, `ch5_story_completed`) serialized in save/load and reflected in Epilogue bullets.
- Add `play_radio_jingle()` to [slice_audio.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/audio/slice_audio.gd).
- Add **"Continue to Chapter 5: The Morning After →"** on the Unit 001 Epilogue screen ([slice_ui.tscn](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scenes/ui/slice_ui.tscn), [slice_ui.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/ui/slice_ui.gd), [election_day_slice.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/world/election_day_slice.gd)) and add **Ch. 5: Morning After** to the Title Screen's 3×2 Chapter Select grid.

---

## 4. Verified Results (Executed 2026-12-20)

### Automated Headless Test Suites (797 / 797 checks passing, 0 failures)
- `tests/slice/run_v7_ch5_and_mp_comms_checks.gd` — **27 / 27 passed** (Ch. 5 Monday Unity Row beats, idempotent `₦200` newspaper & `₦600` Chidi payout, Bisi community drainage action, Dara call opening full Epilogue, save/load round-trip, Lagos morning radio jingle, compact `12px` Multiplayer Comms feed, Room Invite Code, Voice PTT indicator, live 2-client ENet text chat delivery, and Unit 001 Epilogue / Title Ch. 5 wiring).
- `tests/slice/run_v6_campaign_and_polish_checks.gd` — **33 / 33 passed**
- `tests/slice/run_v5_chapters_and_mp_checks.gd` — **43 / 43 passed**
- `tests/slice/run_vertical_slice_checks.gd` — **137 / 137 passed**
- `tests/multiplayer/run_m4_authority_checks.gd` — **38 / 38 passed**
- `tests/dialogue/run_dialogue_tests.gd` — **99 / 99 passed** (validating all 4 new Ch. 5 JSON dialogues under Contract v1)
- `tests/interaction/interaction_checks.gd` — **53 / 53 passed**
- `tests/integration/run_integration_checks.gd` — **315 / 315 passed**
- `tests/characters/run_character_checks.gd` — **52 / 52 passed**

### Intel Iris Xe `1280×720` Rendered Visual Audit (`docs/previews/slice_v7/`, gitignored)
- Inspected all 3 rendered PNGs (`01_ch5_monday_unity_row.png`, `02_ch5_baba_musa_news_dialogue.png`, `03_mp_compact_comms_hud.png`):
  - Clean Monday morning Unity Row lighting, seamless textures, yellow Danfo/Keke, Bisi's reopened shop, Baba Musa's news stand & street radio subtitle banner.
  - Compact `12px` bottom-left Multiplayer Comms HUD (`Invite Code`, live `[V] VOICE: TRANSMITTING` badge, crisp player chat feed) keeps the 3D Polling Unit 001 courtyard completely uncluttered.
- Still recommended for manual playtesting: walking the complete 5-chapter story arc end-to-end and testing live 2-window Multiplayer chat + Voice PTT feel.
