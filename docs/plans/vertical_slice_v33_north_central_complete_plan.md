# Vertical Slice v33 — Completing 100% of North-Central (`7 / 7`) -> `27 / 37 Live!`

## Goal
Build and wire the remaining **4 North-Central State Playgrounds** (`#24 Benue`, `#25 Kogi`, `#26 Nasarawa`, `#27 Niger`) end-to-end across `NigeriaStatesCatalog`, Solo 3D Playgrounds (via `StatePlaygroundBase`), 12 authentic cultural/market/transit/polling JSON dialogues, `MultiplayerStateArena` (all 4 custom 3D cities + bespoke Express Bus liveries + waterfront north bounds clamping for Benue & Kogi + all 3 v18 Interactive World Activities), automated test suites, and real Intel Iris Xe GPU preview screenshots.

Completing Batch `#24–#27` brings **4 of Nigeria's 6 geopolitical zones to 100% completion**:
- **South-West:** `6 / 6` (100%)
- **South-East:** `5 / 5` (100%)
- **South-South:** `6 / 6` (100%)
- **North-Central:** `7 / 7` (100% — FCT Abuja, Plateau, Kwara + **Benue, Kogi, Nasarawa, Niger**)
- **Total Live States:** `27 / 37` (only 10 Northern states left: 5 North-West + 5 North-East!)

## Architectural Plan
1. **State #24 — Benue ("Food Basket of the Nation" — Makurdi):**
   - **Landmarks:** River Benue Waterfront + Cable-Stayed Makurdi Bridge (`RiverBenueBridge`), Food Basket Civic Arch & High-Level Plaza (`MakurdiFoodBasketSquare`), Benue Yam & Agro Exchange Towers, 10-stall Wurukum Market, North Bank Motor Park, Makurdi GRA PU 001 & Wurukum PU 002.
   - **Waterfront Clamp:** `has_waterfront = true` (`north_bound_z = -68.0`, bus north clamp `-66.0`).
   - **Multiplayer Livery:** `BENUE LINKS EXPRESS` (Agricultural Emerald + Golden Yam Accent).
2. **State #25 — Kogi ("Confluence State" — Lokoja):**
   - **Landmarks:** Niger–Benue Two-Tone Confluence Waterfront + Confluence Bridge (`NigerBenueConfluence`), Mount Patti Flat-Topped Mesa Ridge Horizon (`MountPattiHorizon`), Lokoja Confluence Unity Monument (`ConfluenceUnitySquare`), Ganaja & Lokoja International Market (10 stalls), Felele Motor Park, Lokoja GRA PU 001 & Ganaja PU 002.
   - **Waterfront Clamp:** `has_waterfront = true` (`north_bound_z = -68.0`, bus north clamp `-66.0`).
   - **Multiplayer Livery:** `KOGI CONFLUENCE EXPRESS` (River Confluence Teal-Blue + Terracotta Gold).
3. **State #26 — Nasarawa ("Home of Solid Minerals" — Lafia):**
   - **Landmarks:** Eggon & Nasarawa Granite Hills Horizon (`EggonHillsHorizon`), Solid Minerals Heritage Arch & Lafia Civic Square (`LafiaCivicSquare`), Solid Minerals Exchange & Lafia Secretariat Towers, 10-stall Lafia & Mararaba Strip Market, Lafia Motor Park, Lafia GRA PU 001 & Mararaba PU 002.
   - **Multiplayer Livery:** `NASARAWA MINERALS EXPRESS` (Mineral Ochre-Bronze + Crisp White).
4. **State #27 — Niger ("Power State" — Minna):**
   - **Landmarks:** Iconic Zuma Rock Monolith Gateway Horizon (`ZumaRockHorizon`), Power State Hydro Arch & Minna Civic Square (`MinnaPowerSquare`), Kainji-Shiroro Power Grid Towers, 10-stall Kure Ultra-Modern Market, Abdulsalami Park, Minna GRA PU 001 & Bosso PU 002.
   - **Multiplayer Livery:** `NIGER POWER EXPRESS` (Hydro Royal Blue + Electric Gold).

## Verification Criteria
- `tests/slice/run_v33_north_central_complete_checks.gd` passes 100% (catalog `27 / 37`, North-Central `7 / 7`, all 4 solo scenes, dialogues, wallet transactions, multiplayer arenas & custom express buses).
- `tests/multiplayer/run_all_live_states_wiring_audit.gd` updated to assert `27` live states + Benue & Kogi waterfront bounds, passes 100% with 0 failures.
- `tests/dialogue/run_dialogue_tests.gd` passes 100% (validating all 12 new JSON dialogue files + all existing dialogues).
- `tests/multiplayer/run_v18_world_activities_checks.gd` passes 100%.
- Real Intel Iris Xe `1280×720` screenshots captured (`docs/previews/slice_v33_*.png`, gitignored) and visually audited for lighting, horizon landmarks, zero clipping, and crisp map pins.
- All files cleanly staged (`git add -A`) — never committed or pushed.

## Verification Log
- `tests/slice/run_v33_north_central_complete_checks.gd`: **57 / 57 passed, 0 failures** (27 / 37 live, South-West `6/6`, South-East `5/5`, South-South `6/6`, North-Central `7/7`, all 4 solo scenes, market wallet transactions, multiplayer arenas & custom express buses).
- `tests/multiplayer/run_all_live_states_wiring_audit.gd`: **526 / 526 passed, 0 failures** across all 27 live states (including Benue & Kogi `-68.0` waterfront north bounds clamping for the shared drivable bus).
- `tests/dialogue/run_dialogue_tests.gd`: **180 / 180 passed, 0 failures** (all 12 new North-Central dialogues + all prior dialogues valid).
- `tests/multiplayer/run_v18_world_activities_checks.gd`: **23 / 23 passed, 0 failures**.
- Real Intel Iris Xe GPU (`1280×720`, Mesa 26.2.4 GL Compatibility) previews rendered via `tests/slice/capture_v33_previews.gd` to `docs/previews/slice_v33/` (gitignored) and visually verified: zero pin overlap on the 27 / 37 Nigeria World Map, crisp landmarks (River Benue Bridge, Niger–Benue Confluence + Mount Patti, Eggon Hills + Solid Minerals Square, Zuma Rock + Minna Power Square), clean shadows & lighting, zero script errors.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
