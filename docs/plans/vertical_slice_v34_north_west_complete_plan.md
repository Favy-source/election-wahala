# Vertical Slice v34 — Completing 100% of North-West (`7 / 7`) -> `32 / 37 Live!`

## Goal
Build and wire the remaining **5 North-West State Playgrounds** (`#28 Katsina`, `#29 Jigawa`, `#30 Kebbi`, `#31 Sokoto`, `#32 Zamfara`) end-to-end across `NigeriaStatesCatalog`, Solo 3D Playgrounds (via `StatePlaygroundBase`), 15 authentic cultural/market/transit/polling JSON dialogues, `MultiplayerStateArena` (all 5 custom 3D cities + bespoke Express Bus liveries + Kebbi Argungu River waterfront north clamp + all 3 v18 Interactive World Activities), automated test suites, and real Intel Iris Xe GPU preview renders.

Completing Batch `#28–#32` brings **5 of Nigeria's 6 geopolitical zones to 100% completion**:
- **South-West:** `6 / 6` (100%)
- **South-East:** `5 / 5` (100%)
- **South-South:** `6 / 6` (100%)
- **North-Central:** `7 / 7` (100%)
- **North-West:** `7 / 7` (100% — Kano, Kaduna + **Katsina, Jigawa, Kebbi, Sokoto, Zamfara**)
- **Total Live States:** `32 / 37` (only 5 North-East states remain to finish 100% of Nigeria!)

## Architectural Plan
1. **#28 Katsina (*Home of Hospitality* — Katsina):** Gobarau Heritage Minaret Square, Kofar Sauri Terracotta Gate, Secretariat & Cotton Exchange Towers, 10-stall Central & Chake Market, Kofar Kaura Park, GRA PU 001 & Kofar Marusa PU 002, `KATSINA STATE TRANSIT`.
2. **#29 Jigawa (*The New World* — Dutse):** Dutse Granite Rock Outcrops Horizon, Dutse New World Square, Kiyawa Road Solar & Agro Towers, 10-stall Shuwarin Market, Dutse Express Park, GRA PU 001 & Kiyawa Road PU 002, `JIGAWA NEW WORLD EXPRESS`.
3. **#30 Kebbi (*Land of Equity* — Birnin Kebbi):** Argungu Fishing River Waterfront (`has_waterfront = true`, `north_bound_z = -68.0`, bus clamp `-66.0`) + Argungu Heritage Arch, Birnin Kebbi Equity Square, Lake Rice Mill Towers, 10-stall Birnin Kebbi Market, Birnin Kebbi Park, GRA PU 001 & Ahmadu Bello Way PU 002, `KEBBI EQUITY EXPRESS`.
4. **#31 Sokoto (*Seat of the Caliphate* — Sokoto):** Sokoto Caliphate Terracotta Arches & Sultan Abubakar Square, Rima Valley Horizon, Caliphate Leather & Secretariat Towers, 10-stall Sokoto Old Market, Sokoto Central Park, GRA PU 001 & Sultan Abubakar Way PU 002, `SOKOTO CALIPHATE EXPRESS`.
5. **#32 Zamfara (*Farming is Our Pride* — Gusau):** Kwatarkwashi Granite Rock Ridge Horizon, Gusau Civic Square, Agro-Gold & Commercial Towers, 10-stall Tudun Wada Market, Gusau Park, GRA PU 001 & Tudun Wada PU 002, `ZAMFARA PRIDE EXPRESS`.

## Verification Criteria
- `tests/slice/run_v34_north_west_complete_checks.gd` passes 100% (`32 / 37` live, 5 zones 100% complete, all 5 solo scenes, dialogues, wallet transactions, multiplayer arenas & express buses).
- `tests/multiplayer/run_all_live_states_wiring_audit.gd` updated for `32` live states (+ `kebbi` waterfront bound `-68.0`), passes 100% with 0 failures.
- `tests/dialogue/run_dialogue_tests.gd` passes 100% (validating all 15 new North-West dialogues + all prior dialogues = `195` checks).
- `tests/multiplayer/run_v18_world_activities_checks.gd` passes 100%.
- Real Intel Iris Xe `1280×720` previews captured (`docs/previews/slice_v34/`, gitignored) and visually audited.
- All files cleanly staged (`git add -A`) — never committed or pushed.

## Verification Log
- `tests/slice/run_v34_north_west_complete_checks.gd`: **71 / 71 passed, 0 failures** (`32 / 37` live; 5 of 6 geopolitical zones 100% complete: South-West `6/6`, South-East `5/5`, South-South `6/6`, North-Central `7/7`, North-West `7/7`; all 5 solo scenes, market wallet transactions, multiplayer arenas & custom express buses).
- `tests/multiplayer/run_all_live_states_wiring_audit.gd`: **621 / 621 passed, 0 failures** across all **32 live states** (including Kebbi Argungu River `-68.0` waterfront north bounds clamping for the shared drivable bus).
- `tests/dialogue/run_dialogue_tests.gd`: **195 / 195 passed, 0 failures** (all 15 new North-West dialogues + all prior dialogues valid).
- `tests/multiplayer/run_v18_world_activities_checks.gd`: **23 / 23 passed, 0 failures**.
- Real Intel Iris Xe GPU (`1280×720`, Mesa 26.2.4 GL Compatibility) previews rendered via `tests/slice/capture_v34_previews.gd` to `docs/previews/slice_v34/` (gitignored) and visually verified: zero pin overlap on the 32 / 37 Nigeria World Map, crisp Gobarau Heritage Minaret, Dutse Rock Outcrops, Argungu River Waterfront, Sokoto Caliphate Arch, and Kwatarkwashi Rock & Gusau Square.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
