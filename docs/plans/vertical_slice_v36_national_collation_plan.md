# Vertical Slice v36 — National Multi-State Election Finale & Live 37-State Results Collation Board

## Goal
Connect live multiplayer election ballots cast across all **36 States + FCT Abuja (`37` live playgrounds)** into a unified **National 36-State + FCT Results Collation Board** implementing Nigeria's constitutional **Section 134(2)** presidential election rules (popular vote plurality + `>= 25%` valid votes in at least **24 of 36 states** + **FCT Abuja**) while preserving **100% secret ballot privacy** (only aggregated per-state party totals are ever collated or transmitted — never individual voter choices).

## Architectural Plan
1. **Authoritative Collation Engine (`scripts/multiplayer/national_collation_engine.gd`):**
   - Evaluates any `state_id -> {cand_pt, cand_cgm, cand_ftp}` map across all 37 regions in `NigeriaStatesCatalog`.
   - Computes per-state winners, percentages, `>= 25%` spread flags, geopolitical zone summaries (SW/SE/SS/NC/NW/NE), national popular vote totals, and exact **Section 134(2)** constitutional status (`awaiting_returns`, `collation_in_progress`, `runoff_required`, `winner_declared`).
   - Persists cross-state LAN/local session tallies in `SliceSession.national_state_tallies` so hopping between states accumulates live results even offline/LAN.
2. **Cloud Backend Persistent Collation (`backend/server.py` + `scripts/network/cloud_backend_client.gd`):**
   - Additive SQLite table `national_tallies(state_id, candidate_id, votes)` storing strictly anonymous aggregated counts.
   - `submit_ballot` in any room atomically increments `national_tallies` for that room's `state_id` and broadcasts a `national_collation_update` signal.
   - Public read endpoint **`GET /api/v1/collation/national`** returns live state-by-state tallies, national popular vote, Section 134(2) spread counts, and active room count across all 37 states.
   - `CloudBackendClient.fetch_national_collation()` fetches live national results natively inside Godot.
3. **Interactive National 37-State Collation Board UI (`scripts/ui/national_collation_board.gd` + `scenes/ui/national_collation_board.tscn`):**
   - Broadcast-studio overlay showing all **37 states on the Nigeria map** dynamically color-coded by state winner (`PT` Emerald, `CGM` Gold, `FTP` Royal Blue, `Tied` Purple, `Pending` Slate).
   - Live **National Popular Vote** progress bars + **Section 134(2) `25%-in-24-States` + FCT** constitutional progress meters for every party.
   - Clickable state inspector showing exact state votes, percentages, `25%` spread badges, and a one-click **"Play Live Multiplayer in `<State>` →"** button.
4. **Seamless Integration:**
   - Accessible inside `MultiplayerElectionRoom` via Dashboard button **"National 37-State Collation"** & hotkey **`N`** (auto-pulls live Cloud backend collation when online, merges live room tallies on LAN).
   - Accessible directly from the 37-State `NigeriaWorldMap` (`M` key) via top-bar button **"National Collation Board"**.

## Verification Criteria
- `tests/multiplayer/run_v36_national_collation_checks.gd` verifies:
  - Exact Section 134(2) math (awaiting returns, collation in progress, plurality without 24-state 25% spread -> `runoff_required`, 24 states + FCT `>= 25%` + plurality -> `winner_declared`, FCT-missing edge case, tie-state handling).
  - Live Cloud Backend (`backend/server.py`) multi-state end-to-end test: real players cast secret ballots across multiple state rooms (`lagos`, `fct_abuja`, `kano`, `rivers`, `yobe`) -> `GET /api/v1/collation/national` aggregates exact state counts with zero ballot secrecy leakage.
  - `NationalCollationBoard` UI instantiation, state selection, color coding, and live `MultiplayerElectionRoom` + `NigeriaWorldMap` wiring.
- Real Intel Iris Xe `1280×720` preview renders (`docs/previews/slice_v36/`, gitignored) visually audited (Mid-Collation 20-State Map, Runoff Scenario, and Full 37-State Winner Declared Finale!).
- Regression checks (`run_v18_world_activities_checks.gd`, `run_v35_all_37_nigeria_complete_checks.gd`, `run_dialogue_tests.gd`) all stay 100% green.
- All files cleanly staged (`git add -A`) — never committed or pushed.

## Verification Log
- `tests/multiplayer/run_v36_national_collation_checks.gd`: **19 / 19 passed, 0 failures** (Section 134(2) awaiting returns, collation in progress, tie-state credit, popular-vote-without-24-states runoff, missing-FCT-25% runoff, constitutional winner declared, standalone `NationalCollationBoard` UI, `NigeriaWorldMap` launch button, and live `MultiplayerElectionRoom` Kano secret ballot -> `SliceSession` -> live Collation Board).
- `tests/multiplayer/test_backend_national_collation.py`: **8 / 8 passed, 0 failures** (SQLite `national_tallies` persistence across Lagos, FCT Abuja, Kano & Yobe, invalid candidate rejection, live HTTP `GET /api/v1/collation/national`, and zero voter identity/secrecy leakage).
- `tests/multiplayer/run_v18_world_activities_checks.gd`: **23 / 23 passed, 0 failures** (full regression green).
- Real Intel Iris Xe GPU (`1280×720`, Mesa 26.2.4 GL Compatibility) previews rendered via `tests/slice/capture_v36_collation_previews.gd` to `docs/previews/slice_v36/` (gitignored) and visually audited across all 3 scenarios (Live 20-State Collation, Constitutional Runoff Sec. 134(3), and Constitutional President-Elect Declared Sec. 134(2)); caught & polished top-right header fit and compact pin prefixes so all 37 pins and right-pane bars sit with zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
