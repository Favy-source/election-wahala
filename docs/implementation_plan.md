# Election Wahala — 1-Week Vertical Slice Plan

## Goal
Ship a **complete, emotionally grounded, playable Desktop vertical slice** of *Election Wahala: The People’s Story* by next week—preserving the citizen-first vision, existing architecture contracts, and automated test discipline.

By the end of this sprint, a player launching the desktop build can play a cohesive **10–15 minute loop** from start to finish:
1. **Title Screen → Arrive at Ilupeju Community Primary School (Polling Unit 001)** as an animated civilian with fictional cash (`₦3,000`) and a live Journal/Phone.
2. **Ordinary Morning & Queue:** Meet recurring cast members (**Chidi**, **Bisi**, **Mrs. Akinola**, **Tunde**, **Efe**), verify rumours on the school noticeboard, and navigate the PVC/accreditation queue.
3. **Meaningful Choices (No Forced Politics):**
   - **Bribery/Shortcut Dilemma:** Pay Tunde `₦1,500` to jump the queue (with real risk/consequence), refuse and wait legitimately, or report him to Mrs. Akinola.
   - **Optional Political Path:** Accept or decline Efe’s political meeting/inducement offer—staying completely unaffiliated remains a full, rewarding path.
4. **Emotional Fluctuation & Election-Day Incident:** Warm morning → queue frustration → brief relief → sudden commotion & distant gunshot cue outside the gate → NPCs react/take cover and Chidi gets separated → player chooses how to respond as a civilian (take cover, check on Chidi, leave safely, or return after the all-clear to cast a secret ballot).
5. **Aftermath & Replayable Epilogue:** Post-incident conversations and a final Citizen Story Summary reflecting your exact choices, relationships, wallet, and vote status—plus working save/load and replay.

---

## Git & Worktree Plan
To follow [AI_COLLABORATION_RULES.md](file:///home/favour-nwachukwu/Projects/election-wahala/docs/AI_COLLABORATION_RULES.md) cleanly:
- Leave `main` and all 5 existing worktrees untouched.
- Create one fresh integration worktree: `/home/favour-nwachukwu/Projects/election-wahala-vertical-slice` on branch `feature/vertical-slice` (branched from `main`).
- Merge `integration/interaction-dialogue`, `feature/dialogue-layout`, and `feature/human-characters` into `feature/vertical-slice`, and revert the `"device":16` input-event noise in `project.godot` back to `main`’s clean input map.
- Leave final commits/pushes under your control (or commit locally only when you explicitly ask).

---

## Staged Execution Plan

### Phase 1: Branch Integration & Core Tech Fixes
- Create `election-wahala-vertical-slice` worktree and merge the 3 branches cleanly.
- Revert `"device":16` churn in `project.godot`; ensure `DialoguePanel` maintains comfortable click/touch sizing and scroll behavior.
- **Fix [interaction_controller.gd](file:///home/favour-nwachukwu/Projects/election-wahala/scripts/interaction/interaction_controller.gd):**
  - Move `direct_space_state.intersect_ray` out of `_process` into `_physics_process` (caching the reachable target safely).
  - Add a subtle facing/camera-direction tie-breaker so talking to a specific NPC in a crowded queue feels natural.
- **Fix [player.gd](file:///home/favour-nwachukwu/Projects/election-wahala/player.gd):**
  - Replace hard-coded `(0, 1, 0)` fall-respawn with the player’s initial spawn transform / `Marker3D` spawn point.
- Run all 4 existing Godot test suites (`dialogue`, `interaction`, `integration`, `characters`) to confirm a green baseline.

### Phase 2: Game State, Journal & Story Director (Contract v1 Preserved)
- Keep `DialoguePanel` pure (no game-state mutations inside UI).
- Add [scripts/story/game_state.gd](file:///home/favour-nwachukwu/Projects/election-wahala/scripts/story/game_state.gd):
  - Tracks phase (`morning`, `queue`, `relief`, `incident`, `recovery`, `aftermath`), fictional `cash_naira`, `vote_status`, `political_stance`, `relationships`, `flags`, and `journal` (separating `objective`, `verified_fact`, and `rumour`).
  - Versioned atomic local save/load (`user://election_wahala_save_v1.json`) with clean reset.
- Add `scripts/story/story_director.gd`:
  - Listens to `DialoguePanel.response_selected` and `conversation_closed`.
  - Applies state changes, wallet debits (with idempotent guards and insufficient-funds handling), journal entries, and dynamically updates each NPC’s active `conversation_id` and enabled state as the day progresses.

### Phase 3: Cast, Neighbourhood Life, Queue & Voting Flow
- Create a clean wrapper main scene `scenes/world/election_day_slice.tscn` that instances [polling_unit.tscn](file:///home/favour-nwachukwu/Projects/election-wahala/polling_unit.tscn) (avoiding merge bloat on the 3,100-line environment file).
- Populate 5 distinct animated human NPCs using the existing `civilian_visual.gd` rig with individualized skin tones, outfits, and safe waypoint locomotion:
  - **Mrs. Akinola** (Polling/Collection Officer — canopy table)
  - **Chidi** (Friendly conductor/neighbour — queue & companion)
  - **Bisi** (Local tailor/neighbour — veranda/queue)
  - **Tunde "Chairman"** (Unofficial shortcut intermediary — near entrance/queue)
  - **Efe** (Local party organiser — optional political branch)
- Add interactive world targets:
  - **School Noticeboard** (verify election-day rumours)
  - **Secret Ballot Station** (private ballot UI when accredited — choice never exposed to NPCs; supports voting or abstaining)
  - **Compound Safe Exit / Veranda Cover** (active during the incident phase)
- Author modular, schema-v1 validated JSON conversations in `data/dialogue/` for each phase and branch (clearly tagged `content_status: "proposed"` for your cultural/tone review).

### Phase 4: Emotional Pacing, Incident Director & Aftermath
- Add `scripts/story/incident_director.gd`:
  - Drives the authored emotional beats:
    1. Calm warm morning → queue chatter & choices.
    2. Brief relief when accreditation clears and Mrs. Akinola calls the line forward.
    3. Escalation: directional commotion + muffled gunshot sound cue + visible directional subtitle/banner; subtle lighting/sky tension shift; NPCs move to safe cover waypoints; Chidi gets separated near the gate.
    4. Civilian response choices: shelter at the veranda, locate and escort/check on Chidi, exit safely (recording `left_voluntarily`), or return after the all-clear to finish voting.
    5. Quiet aftermath: surviving/reunited NPCs react specifically to your decisions, leading to the **Citizen Story Summary / Epilogue** screen.

### Phase 5: UI Polish, Audio, Save/Pause & Desktop Export
- **HUD & Overlays:**
  - Compact top-left Objective + `₦` wallet badge.
  - Toggleable **Journal / Phone (`J`)** showing current objective, Verified Facts vs. Unverified Rumours, and People/Relationships.
  - **Title Screen** (`New Story`, `Continue`, `Controls`, `Quit`), **Pause Menu** (`Resume`, `Save`, `Settings`, `Restart`, `Quit`), and **Settings** (mouse sensitivity, master volume, subtitles on/off).
- **Audio & Accessibility:**
  - Lightweight ambient soundscape, footsteps, UI feedback, crowd murmur shift, and safely leveled incident cues—always paired with readable subtitles.
- **Desktop Export & Verification:**
  - Configure Linux (and Windows if templates are installed) export preset with `data/dialogue/*.json` in the non-resource export filter and `tests/*` excluded.
  - Add an automated headless end-to-end test suite (`tests/slice/run_vertical_slice_checks.gd`) covering honest path, bribery path, political decline/accept paths, incident escape/reunion branches, secret ballot, and save/load round-trip.

---

## Verification Plan
- **Automated (Godot headless):**
  - All 4 existing suites (`run_dialogue_tests.gd`, `interaction_checks.gd`, `run_integration_checks.gd`, `run_character_checks.gd`).
  - New `run_vertical_slice_checks.gd` verifying every story branch, wallet idempotency, save/load persistence, and dialogue JSON schema validation.
- **Windowed & Exported Desktop Playtest:**
  - Manual playthrough of at least two contrasting runs (e.g., Honest Unaffiliated Citizen who helps Chidi & votes vs. Bribery/Political-Curious Citizen who leaves during the incident) on your Ubuntu/Iris Xe machine, checking FPS, readability, mouse capture, and export packaging.

---

## Key Decisions for Your Sign-Off
1. **Worktree setup:** Confirm creating `/home/favour-nwachukwu/Projects/election-wahala-vertical-slice` (`feature/vertical-slice`) and merging the 3 existing branches there (leaving `main` untouched for your review).
2. **Provisional dialogue & fictional branding:** All new dialogue and fictional party/candidate names in this slice will be marked `proposed` and avoid real-world INEC/party names, ready for your Nigerian English/Pidgin and tone pass before release.
3. **Export target:** Prioritize Linux x86_64 desktop build first (plus Windows `.exe` if Godot export templates are already installed on your machine).
