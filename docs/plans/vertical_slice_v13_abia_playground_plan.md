# Vertical Slice v13 Plan — State #3 Hand-Crafted Playground: Abia State

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #3 of 37** (Flagship-First Order: `#1 Lagos` [Live] → `#2 FCT Abuja` [Live] → **`#3 Abia` [Building Now]** → `#4 Imo` → `#5 Rivers` → `#6 Kano` → remaining 31 states)

---

## 1. Objective

Hand-craft **Abia State ("God's Own State")** (`scenes/states/abia_playground.tscn`) as the first South-East flagship playground, showcasing **Ariaria International Market (Made-in-Aba leather & craft hub)**, **Umuahia Golden Tower Square**, **Enyimba Commercial Towers**, **Osisioma Interstate Motor Park**, and **2 distinct Abia Polling Venues**, while expanding seamless interstate travel across all 3 live flagship states (`Lagos ↔ FCT Abuja ↔ Abia`).

## 2. Abia Architectural & District Design (`160m × 160m`)

1. **Umuahia Golden Tower Monument Square (Centerpiece):** Multi-tiered ceremonial monument tower (`CityKit.spawn_heritage_tower`) with concentric golden rings, red-gold Abia civic trim, landscaped lawn, and towering beacon visible across all four avenues.
2. **Abia Welcome Gateway Arch (South Entrance):** `"WELCOME TO ABIA STATE • GOD'S OWN STATE"` arched entrance in deep terracotta-crimson and forest green spanning Aba–Umuahia Expressway.
3. **Enyimba / Aba Commercial Towers (NW):** Four commercial & export high-rises (*Enyimba Trade Towers*, *Abia Leather Export Hub*, *Umuahia Finance House*, *God's Own Commerce Plaza*) + *Aba Textile & Electronics Arcade* + *Enyimba Civic Media Centre*.
4. **Ariaria International Market & Artisan Kiosk Quarter (SW):** 10 lively kiosks (*Ariaria Shoes & Leather*, *Made-in-Aba Boots*, *Isi-Agu & George Fabric*, *Bags & Belt Artisans*, *Abacha & Palm Wine Bar*, *Aba Phones & Repairs*, *Tailoring & Suit Row*, *Cold Okpa & Zobo*, *Solar & Gen Parts*, *Wholesale Textiles*) + *Ariaria International Plaza* + interactive **Mazi Chukwudi (Ariaria Artisan)** selling handcrafted **Made-in-Aba Sandals (`₦500`)** or **Abacha & Chilled Drink (`₦350`)**.
5. **Osisioma Interstate Motor Park (East):** Red-and-white South-East luxury express coaches (*ABA - LAGOS LUXURY*, *ABA - ABUJA EXPRESS*, *UMUAHIA - OWERRI*), Kekes, and **Oga Emeka (Osisioma Dispatcher)** offering direct travel to **Lagos**, **FCT Abuja**, or the **36-State + FCT Nigeria World Map**.
6. **Two Distinct Abia Polling Venues (NE & SE):**
   - **Polling Unit 001 — Aba North Town Hall (NE)**
   - **Polling Unit 002 — Umuahia Central Square (SE)**
7. **South-East Red-Earth & Oil-Palm Atmosphere:** Warm Igbo red-earth laterite ground, lush oil palms and tropical shade trees along the avenues, and 6 walking Abia citizens.

## 3. Reusable City Kit & Catalog Extensions

- Add `NigerianCityKit.spawn_heritage_tower(...)` — iconic tiered Nigerian civic monument tower (powers Umuahia Tower in Abia and future heritage towers/monuments across South-East & other regions).
- Update `scripts/world/nigeria_states_catalog.gd`: mark `abia` `"status": "live"` (`3 / 37`) with `"scene_path": "res://scenes/states/abia_playground.tscn"`, and ensure clean South-East pin spacing around `★ Abia`, `Imo`, and `Cross River`.
- Wire 3-way interstate travel (`Lagos ↔ FCT Abuja ↔ Abia`) across the Nigeria World Map (`M` key) and Motor Park dispatchers.

## 4. Interactive Dialogues (Contract v1 Compliant)

- `data/dialogue/abia_osisioma_park.json` — Osisioma Interstate Park Dispatcher (board coach to Lagos, board coach to FCT Abuja, or open the 36-State Map).
- `data/dialogue/abia_ariaria_artisan.json` — Mazi Chukwudi at Ariaria Market (buy Made-in-Aba Leather Sandals `₦500`, Abacha & Drink `₦350`, or chat about Aba craftsmanship & election day).
- `data/dialogue/abia_polling_venue_info.json` — Abia Civic Observer at Aba North Town Hall / Umuahia Central Square.

## 5. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v13_abia_playground_checks.gd`):** Verify `3 / 37` live states, `NigeriaWorldMap` Abia drop signal, Title Screen `3 / 37 Live!`, Umuahia Tower + Abia City Gate landmarks, 10+ Ariaria kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district tracking (`Enyimba`, `Ariaria`, `Umuahia`, `Osisioma`), idempotent Ariaria purchases (`₦500` sandals & `₦350` abacha), and 3-state interstate travel actions.
2. **Regression Suites:** `run_v12`, `run_v11`, `run_dialogue_tests.gd`, `run_vertical_slice_checks.gd`.
3. **Intel Iris Xe Visual Audit (`tests/slice/capture_v13_previews.gd`):** Capture 5 screenshots (`1280×720`) to gitignored `docs/previews/slice_v13/` and inspect every view.

---

## 6. Verification Log

- **Headless Automated Suites:**
  - `tests/slice/run_v13_abia_playground_checks.gd`: **28 / 28 passed, 0 failures** (`3 / 37` live flagships, `NigeriaWorldMap` Abia drop signal, Title Screen `3 / 37 Live!`, Umuahia Golden Tower & Abia Welcome Gate landmarks, 10 Ariaria kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦500` Made-in-Aba sandals & `₦350` Abacha purchases, `M`-key toggle, Osisioma → Lagos & FCT Abuja coach travel actions).
  - `tests/slice/run_v12_fct_abuja_playground_checks.gd`: **26 / 26 passed, 0 failures** (updated to dynamic live-count assertions).
  - `tests/slice/run_v11_nigeria_map_and_lagos_checks.gd`: **37 / 37 passed, 0 failures** (updated upcoming-state pin assertion to Yobe).
  - `tests/dialogue/run_dialogue_tests.gd`: **108 / 108 passed** (all 3 new Abia dialogues validated under Contract v1).
  - `tests/slice/run_vertical_slice_checks.gd`: **137 / 137 passed, 0 failures**.
  - **Combined verified total across 16 suites:** **990 / 990 passed, 0 failures**.
- **Rendered Visual Audit on Intel Iris Xe (`1280×720`, GL Compatibility):**
  - Captured and inspected all 5 live screenshots via `tests/slice/capture_v13_previews.gd` (`docs/previews/slice_v13/`, gitignored):
    1. Nigeria World Map shows `★ Lagos`, `★ FCT Abuja`, and `★ Abia` (`3 / 37`) cleanly separated from `Imo` and `Cross River` with zero overlap.
    2. Umuahia Golden Tower, Enyimba Commercial Towers, rich red-earth soil, oil palms, and bottom-right `CityMiniMap` render cleanly with zero HUD overlap.
    3. Ariaria International Market renders all 10 colourful stalls, Mazi Chukwudi, and parked Keke cleanly.
    4. Osisioma Motor Park renders red-and-white South-East luxury coaches, Oga Emeka, and Polling Unit 001 clearly.
    5. Abia Welcome Gateway Arch (`WELCOME TO ABIA STATE • GOD'S OWN STATE`) frames Umuahia Golden Tower with crisp crimson fascia contrast.
- **Manual Interactive Playtest:** Pending owner playtest inside the live Godot editor window.
