# Vertical Slice v20 Plan — State #8 Hand-Crafted Playground: Borno State (Maiduguri — North-East)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #8 of 37** — **ALL 6 Geopolitical Zones of Nigeria Now Live!**  
(`SW`: Lagos, Oyo · `NC`: FCT Abuja · `SE`: Abia, Imo · `SS`: Rivers · `NW`: Kano · **`NE`: Borno [LIVE]**)

---

## 1. Objective

Hand-craft **Borno State ("Home of Peace" — Maiduguri)** (`scenes/states/borno_playground.tscn`) as the first **North-East** flagship playground — live simultaneously in **Solo Roaming** and **Multi-State Multiplayer** (`MultiplayerStateArena`) with in-world voting, **Post Office Square Civic Rallies**, and a shared drivable **Crimson-Gold Borno Express Bus**.

## 2. Borno (Maiduguri) Architectural & District Design (`160m × 160m`)

1. **Kanem-Bornu Heritage City Gate (South Entrance):** Sun-baked desert-rose sandstone Sahel city gate (`CityKit.spawn_sahel_city_gate`) with *zankwaye* battlements and deep emerald-crimson fascia (`WELCOME TO BORNO STATE • HOME OF PEACE`).
2. **Post Office Heritage Square (Centerpiece):** Regal Kanem-Bornu crimson-rose & burnished-gold fluted tower (`CityKit.spawn_heritage_tower`) framing Maiduguri's iconic central junction.
3. **Lake Chad & Shehu Laminu Commercial Towers (NW):** Four desert-sandstone, rose-crimson & emerald-glass towers (*Lake Chad Trade Tower*, *Kanem-Bornu Heritage Plaza*, *Borno Civic Secretariat*, *El-Kanemi Finance Heights*) + *Shehu Laminu Arcade* + *Sahel Solar & Agri-Tech Hub*.
4. **Monday Market Bustling Kiosk Quarter (SW — 10 stalls!):** *Kanuri Incense & Turaren Wuta*, *Lake Chad Dried Fish*, *Maiduguri Leather & Shoes*, *Spiced Suya & Kilishi*, *Dates, Groundnut & Millet*, *Kanuri Embroidered Caps*, *Post Office Phones & POS*, *Chilled Zobo & Fura Bar*, *Shadda & Sahel Textiles*, *Solar Panels & Water Pumps* + *Monday Market Ultra-Modern Plaza* + interactive **Ya Zara (Monday Market)** selling **Kanuri Turaren Wuta & Dates (`₦450`)** or **Lake Chad Spiced Fish & Fura (`₦500`)**.
5. **Borno Express Interstate Motor Park (East):** Crimson-rose & desert-gold *Borno Express* coaches (*MAIDUGURI - ABUJA EXPRESS*, *MAIDUGURI - KANO LUXURY*, *MAIDUGURI - LAGOS TRANSIT*), Kekes, and **Mallam Bukar (Borno Express Dispatcher)** offering direct coach travel to **Kano**, **FCT Abuja**, **Lagos**, **Oyo**, or the **36-State + FCT Nigeria Map**.
6. **Two Distinct Maiduguri Polling Venues (NE & SE):**
   - **Polling Unit 001 — GRA Shehu Laminu Hall (NE)**
   - **Polling Unit 002 — Monday Market Civic Square (SE)**
7. **Lush Sahel Neem (*Dogonyaro*) Boulevards & Multi-State Multiplayer Arena:** Wide shade-tree boulevards + `_build_borno_arena()` in `multiplayer_state_arena.gd` with all v18 in-world multiplayer activities!

## 3. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v20_borno_playground_checks.gd`):** Verify `8 / 37` live states AND **all 6 geopolitical zones represented** among live states, `NigeriaWorldMap` Borno Solo & Multiplayer drop signals, Title Screen `8 / 37 Live!`, Kanem-Bornu City Gate + Post Office Heritage Square landmarks, 10 Monday Market kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦450` Turaren Wuta & `₦500` Lake Chad Fish purchases, Borno Express travel actions, AND `MultiplayerStateArena` loading `borno` with Voting Booths, Rally Podium & shared Borno Express Bus!
2. **Regressions:** `run_v19`, `run_v18`, `run_dialogue_tests.gd`.
3. **Intel Iris Xe Visual Audit (`tests/slice/capture_v20_previews.gd`):** Capture & inspect 5 live screenshots (`1280×720`) to gitignored `docs/previews/slice_v20/`.

---

## 4. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v20_borno_playground_checks.gd`: **37 / 37 passed (0 failures)** — verified `8 / 37` live states, **all 6 geopolitical zones of Nigeria represented** (`South-West`, `South-East`, `South-South`, `North-Central`, `North-West`, `North-East`), `NigeriaWorldMap` Borno Solo & Live Multiplayer drop signals, Title Screen `8 / 37 Live!`, Kanem-Bornu Sandstone City Gate & Post Office Heritage Square landmarks, 10 Monday Market kiosks, 2 distinct Maiduguri polling venues (`GRA Shehu Laminu Hall` & `Monday Market Civic Square`), 6 strolling citizens, `CityMiniMap` live district tracking, idempotent `₦450` Turaren Wuta & `₦500` Lake Chad Spiced Fish purchases, Borno Express interstate coach travel actions, and `MultiplayerStateArena` loading `"borno"` with Physical Polling Booths, Civic Rally Podium, and the shared drivable Crimson-Gold Borno Express Bus.
  - `tests/slice/run_v19_oyo_playground_checks.gd`: **33 / 33 passed (0 failures)** — Oyo (Ibadan) regression clean.
  - `tests/multiplayer/run_v18_world_activities_checks.gd`: **23 / 23 passed (0 failures)** — Multi-State Multiplayer Voting, Rally, and Shared Bus activities clean.
  - `tests/dialogue/run_dialogue_tests.gd`: **123 / 123 passed (0 failures)** — all 3 new Borno dialogues (`borno_express_park.json`, `borno_monday_market.json`, `borno_polling_venue_info.json`) validated under DialoguePanel Contract v1.
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v20_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 5 rendered PNGs under gitignored `docs/previews/slice_v20/`:
    1. `01_nigeria_map_all_six_zones_live.png`: `★ Borno` glows cleanly in the North-East with zero pin overlap against `Yobe`; all 6 geopolitical zones now show glowing `★` live state pins; `8 / 37` counter and Solo + Multiplayer Borno launch actions render crisply.
    2. `02_borno_post_office_square_and_lake_chad_towers.png`: Post Office Heritage Tower, crimson-rose road median, Lake Chad Commercial Towers, Neem shade trees, and `CityMiniMap` (`BORNO • Post Office Square`) frame cleanly.
    3. `03_borno_monday_kiosk_market.png`: Sunlit 10-stall Monday Market with vibrant canopies, Ya Zara interactive trader label, Keke, and `BORNO • Monday Kiosk Market` radar readout.
    4. `04_borno_express_park_coaches.png`: Crimson-rose & cream Borno Express interstate coaches, Keke, and Mallam Bukar aligned cleanly on the east park apron (`BORNO • Borno Express Park`).
    5. `05_borno_kanem_bornu_sandstone_gate.png`: Sun-baked desert-rose sandstone Kanem-Bornu City Gate with *zankwaye* battlements and `WELCOME TO BORNO STATE • HOME OF PEACE` fascia framing the boulevard sightline straight into Post Office Square.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
