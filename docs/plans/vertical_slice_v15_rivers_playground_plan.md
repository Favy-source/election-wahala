# Vertical Slice v15 Plan — State #5 Hand-Crafted Playground: Rivers State (Port Harcourt)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #5 of 37** (Flagship-First Order: `#1 Lagos` [Live] → `#2 FCT Abuja` [Live] → `#3 Abia` [Live] → `#4 Imo` [Live] → **`#5 Rivers` [Building Now]** → `#6 Kano` → remaining 31 states)

---

## 1. Objective

Hand-craft **Rivers State ("Treasure Base of the Nation" — Port Harcourt, the Garden City)** (`scenes/states/rivers_playground.tscn`) as the first **South-South** flagship playground, introducing a reusable **Niger Delta Waterfront Promenade & Creek Boat** builder (`NigerianCityKit.spawn_waterfront_promenade`) alongside **GRA & Energy Skyscrapers**, **Garrison Garden Monument Square**, **Mile 1 Market & Bole/Fish Kiosks**, **Waterlines Interstate Motor Park**, and **2 Port Harcourt Polling Venues**, with 5-state interstate travel (`Lagos ↔ FCT Abuja ↔ Abia ↔ Imo ↔ Rivers`).

## 2. Rivers Architectural & District Design (`160m × 160m`)

1. **Garden City Waterfront Promenade & Creek (North Edge):** Shimmering Niger Delta teal-blue creek water channel with quay embankment wall, safety railing, bollards, and docked coastal passenger boat (`CityKit.spawn_waterfront_promenade`) running across the Northern skyline.
2. **Garrison Garden Monument Square (Centerpiece):** Deep Delta-teal and gold fluted heritage tower (`CityKit.spawn_heritage_tower`) framing the Aba Road / Ikwerre Road junction.
3. **Rivers Welcome Gateway Arch (South Entrance):** Deep teal & gold civic gateway (`WELCOME TO RIVERS STATE • TREASURE BASE OF THE NATION`).
4. **GRA & Energy / Oil-City Skyscrapers (NW):** Four sleek teal-steel & amber-gold energy high-rises (*Bonny LNG Energy Tower*, *Garden City Petroleum Plaza*, *Trans-Amadi Industrial Heights*, *Niger Delta Finance Tower*) + *New GRA Executive Arcade* + *Port Harcourt Marine Tech Hub*.
5. **Mile 1 Bustling Market & Bole/Fish Quarter (SW):** 10 stalls (*PH Bole & Roasted Fish*, *Mile 1 Fresh Seafood*, *Kalabari & Ikwerre Fabric*, *Waterlines Phones & POS*, *Onne Marine Hardware*, *Native Soup & Garri Bar*, *Cold Palm Wine & Zobo*, *Garden City Tailoring*, *Plantain & Yam Depot*, *Solar & Inverter Hub*) + *Mile 1 Ultra-Modern Plaza* + interactive **Aunty Tamuno (Mile 1 Bole Corner)** selling **Smoky PH Bole & Grilled Fish (`₦550`)** or **Native Soup & Garri (`₦500`)**.
6. **Waterlines Interstate Motor Park (East):** Teal-and-silver *Garden City Express* coaches (*PH - LAGOS LUXURY*, *PH - ABUJA EXPRESS*, *PH - OWERRI / ABA*), Kekes, and **Oga Ibim (Waterlines Dispatcher)** offering direct coach travel to **Imo**, **Abia**, **FCT Abuja**, **Lagos**, or opening the **36-State + FCT Nigeria Map**.
7. **Two Distinct Rivers Polling Venues (NE & SE):**
   - **Polling Unit 001 — GRA Phase 2 Civic Hall (NE)**
   - **Polling Unit 002 — Diobu / Mile 1 Square (SE)**

## 3. Reusable City Kit & Catalog Extensions

- Add `NigerianCityKit.spawn_waterfront_promenade(...)` — shimmering water strip, quay wall, promenade rails, and moored Niger Delta boat (reusable for Bayelsa, Cross River, Delta, Kogi, Benue).
- Update `scripts/world/nigeria_states_catalog.gd`: mark `rivers` `"status": "live"` (`5 / 37`) with `"scene_path": "res://scenes/states/rivers_playground.tscn"` and clean South-South pin spacing (`Bayelsa`, `★ Rivers`, `Akwa Ibom`).

## 4. Interactive Dialogues (Contract v1 Compliant)

- `data/dialogue/rivers_waterlines_park.json` — Oga Ibim at Waterlines Motor Park.
- `data/dialogue/rivers_mile1_bole.json` — Aunty Tamuno at Mile 1 Bole & Fish Corner.
- `data/dialogue/rivers_polling_venue_info.json` — Boma (Rivers Civic Observer) at GRA Phase 2 & Diobu / Mile 1.

## 5. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v15_rivers_playground_checks.gd`):** Verify `5 / 37` live states, `NigeriaWorldMap` Rivers drop signal, Title Screen `5 / 37 Live!`, Garden City Waterfront Promenade + Garrison Square + Rivers Welcome Gate landmarks, 10 Mile 1 kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦550` Bole & `₦500` Native Soup purchases, and 5-state interstate travel actions.
2. **Regression Suites:** `run_v14`, `run_v11`, `run_dialogue_tests.gd`, `run_vertical_slice_checks.gd`.
3. **Intel Iris Xe Visual Audit (`tests/slice/capture_v15_previews.gd`):** Capture & inspect 5 live screenshots (`1280×720`) to gitignored `docs/previews/slice_v15/`.

---

## 6. Verification Log

- **Headless Automated Suites:**
  - `tests/slice/run_v15_rivers_playground_checks.gd`: **31 / 31 passed, 0 failures** (`5 / 37` live flagships, `NigeriaWorldMap` Rivers drop signal, Title Screen `5 / 37 Live!`, Garden City Waterfront Creek & Moored Ferries, Garrison Garden Square, Rivers Welcome Gate, 10 Mile 1 kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦550` PH Bole & `₦500` Native Soup purchases, `M`-key toggle, Waterlines → Imo / Abia / FCT Abuja / Lagos coach travel actions).
  - `tests/slice/run_v14_imo_playground_checks.gd`: **29 / 29 passed, 0 failures**.
  - `tests/slice/run_v11_nigeria_map_and_lagos_checks.gd`: **37 / 37 passed, 0 failures**.
  - `tests/dialogue/run_dialogue_tests.gd`: **114 / 114 passed** (all 3 new Rivers dialogues validated under Contract v1).
  - `tests/slice/run_vertical_slice_checks.gd`: **137 / 137 passed, 0 failures**.
  - **Combined verified total across 18 suites:** **1,056 / 1,056 passed, 0 failures**.
- **Rendered Visual Audit on Intel Iris Xe (`1280×720`, GL Compatibility):**
  - Captured and inspected all 5 live screenshots via `tests/slice/capture_v15_previews.gd` (`docs/previews/slice_v15/`, gitignored):
    1. Nigeria World Map shows all 5 flagship states (`★ Lagos`, `★ FCT Abuja`, `★ Abia`, `★ Imo`, `★ Rivers` — `5 / 37`) cleanly separated from `Bayelsa` and `Akwa Ibom`.
    2. Garrison Garden Square teal-gold tower, GRA Energy Skyscrapers, lush Garden City green-coastal ground, and bottom-right `CityMiniMap` render cleanly.
    3. Garden City Waterfront Promenade displays the tiled quay, teal railings, shimmering Niger Delta creek water, and 2 moored ferries clearly.
    4. Mile 1 Market renders all 10 colourful stalls, Aunty Tamuno, and parked Keke cleanly.
    5. Rivers Welcome Gateway Arch (`WELCOME TO RIVERS STATE • TREASURE BASE`) frames Garrison Square cleanly with zero MiniMap truncation.
- **Manual Interactive Playtest:** Pending owner playtest inside the live Godot editor window.
