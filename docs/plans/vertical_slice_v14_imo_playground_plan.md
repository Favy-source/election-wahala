# Vertical Slice v14 Plan — State #4 Hand-Crafted Playground: Imo State (Owerri)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #4 of 37** (Flagship-First Order: `#1 Lagos` [Live] → `#2 FCT Abuja` [Live] → `#3 Abia` [Live] → **`#4 Imo` [Building Now]** → `#5 Rivers` → `#6 Kano` → remaining 31 states)

---

## 1. Objective

Hand-craft **Imo State ("Eastern Heartland" — Owerri)** (`scenes/states/imo_playground.tscn`) as the fourth flagship Nigerian 3D playground, featuring **Assumpta Square Pavilion**, **New Owerri Hospitality & Hotel Towers**, **Relief & Eke Market Kiosks**, **Owerri Interstate Motor Park**, **Imo Welcome Gateway Arch**, and **2 distinct Owerri Polling Venues**, with live 4-state interstate travel (`Lagos ↔ FCT Abuja ↔ Abia ↔ Imo`).

## 2. Imo Architectural & District Design (`160m × 160m`)

1. **Assumpta Square Ceremonial Pavilion (Centerpiece):** Stately royal-blue, ivory, and gold pavilion (`CityKit.spawn_civic_pavilion`) honoring Owerri's iconic Assumpta Roundabout & civic heritage.
2. **Imo Welcome Gateway Arch (South Entrance):** Royal-blue and ivory ceremonial gateway (`WELCOME TO IMO STATE • EASTERN HEARTLAND`) spanning Wetheral Boulevard.
3. **New Owerri Hospitality Strip & Commercial Towers (NW):** Four gleaming sapphire-blue & gold hospitality towers (*Concorde Hospitality Tower*, *Eastern Heartland Grand Hotel*, *Wetheral Finance Plaza*, *New Owerri Civic Suites*) + *Ikenegbu Lounge & Grill* + *Douglas Road Tech Arcade*.
4. **Relief & Eke Market Kiosk Quarter (SW):** 9 bustling stalls (*Ofe Owerri & Pounded Yam*, *Fresh Palm Wine & Nkwobi*, *Relief Ankara & Lace*, *Owerri Phones & Gadgets*, *Plantain, Yam & Palm Oil*, *Isi-Ewu & Pepper Soup*, *Cold Zobo & Tigernut*, *Igbo Caps & Tailoring*, *Solar & Home Appliances*) + *Relief Market Main Plaza* + interactive **Lolo Adaeze (Relief Market Kitchen)** selling **Ofe Owerri & Cold Palm Wine (`₦600`)** or **Nkwobi & Fresh Drink (`₦450`)**.
5. **Owerri / Egbu Interstate Motor Park (East):** Royal-blue and gold **Heartland Express Coaches** (*OWERRI - LAGOS LUXURY*, *OWERRI - ABUJA EXPRESS*, *OWERRI - ABA / PH*), Kekes, and **Oga Chinedu (Owerri Dispatcher)** offering direct coach travel to **Abia**, **FCT Abuja**, **Lagos**, or the **36-State + FCT Nigeria Map**.
6. **Two Distinct Imo Polling Venues (NE & SE):**
   - **Polling Unit 001 — Owerri Municipal Council (NE)**
   - **Polling Unit 002 — Ikenegbu Layout Civic Hall (SE)**
7. **Eastern Heartland Palm Boulevard Atmosphere:** Warm red-gold laterite accents, manicured emerald-green hospitality road medians, coastal-belt oil palms, and 6 walking Owerri citizens.

## 3. Catalog & Interactive Dialogues (Contract v1 Compliant)

- Update `scripts/world/nigeria_states_catalog.gd`: mark `imo` `"status": "live"` (`4 / 37`) with `"scene_path": "res://scenes/states/imo_playground.tscn"` and clean pin spacing around `Delta`, `★ Imo`, `★ Abia`, and `Cross River`.
- `data/dialogue/imo_owerri_park.json` — Owerri Interstate Park Dispatcher (board coach to Abia, FCT Abuja, Lagos, or open 36-State Map).
- `data/dialogue/imo_relief_kitchen.json` — Lolo Adaeze at Relief Market Kitchen (buy Ofe Owerri & Palm Wine `₦600`, Nkwobi & Drink `₦450`, or chat about Owerri's hospitality & civic spirit).
- `data/dialogue/imo_polling_venue_info.json` — Uche (Imo Civic Observer) at Owerri Municipal / Ikenegbu Layout.

## 4. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v14_imo_playground_checks.gd`):** Verify `4 / 37` live states, `NigeriaWorldMap` Imo drop signal, Title Screen `4 / 37 Live!`, Assumpta Square + Imo Welcome Gate landmarks, 9 Relief Market kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦600` Ofe Owerri & `₦450` Nkwobi transactions, and 4-state interstate travel actions.
2. **Regression Suites:** `run_v13`, `run_v12`, `run_v11`, `run_dialogue_tests.gd`, `run_vertical_slice_checks.gd`.
3. **Intel Iris Xe Visual Audit (`tests/slice/capture_v14_previews.gd`):** Capture & inspect 5 live screenshots (`1280×720`) to gitignored `docs/previews/slice_v14/`.

---

## 5. Verification Log

- **Headless Automated Suites:**
  - `tests/slice/run_v14_imo_playground_checks.gd`: **29 / 29 passed, 0 failures** (`4 / 37` live flagships, `NigeriaWorldMap` Imo drop signal, Title Screen `4 / 37 Live!`, Assumpta Square & Imo Welcome Gate landmarks, 9 Relief Market kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦600` Ofe Owerri & `₦450` Nkwobi purchases, `M`-key toggle, Owerri → Abia / FCT Abuja / Lagos coach travel actions).
  - `tests/slice/run_v13_abia_playground_checks.gd`: **28 / 28 passed, 0 failures**.
  - `tests/slice/run_v11_nigeria_map_and_lagos_checks.gd`: **37 / 37 passed, 0 failures**.
  - `tests/dialogue/run_dialogue_tests.gd`: **111 / 111 passed** (all 3 new Imo dialogues validated under Contract v1).
  - `tests/slice/run_vertical_slice_checks.gd`: **137 / 137 passed, 0 failures**.
  - **Combined verified total across 17 suites:** **1,022 / 1,022 passed, 0 failures**.
- **Rendered Visual Audit on Intel Iris Xe (`1280×720`, GL Compatibility):**
  - Captured and inspected all 5 live screenshots via `tests/slice/capture_v14_previews.gd` (`docs/previews/slice_v14/`, gitignored):
    1. Nigeria World Map shows `★ Lagos`, `★ FCT Abuja`, `★ Abia`, and `★ Imo` (`4 / 37`) cleanly spaced with zero pin overlap.
    2. Assumpta Square royal-blue & gold pavilion, New Owerri Hospitality Towers, palm-lined boulevards, and bottom-right `CityMiniMap` render cleanly.
    3. Relief & Eke Market renders all 9 stalls, Lolo Adaeze, and parked Keke cleanly.
    4. Owerri Interstate Motor Park renders royal-blue Heartland Express coaches, Oga Chinedu, and Owerri Municipal PU 001 clearly.
    5. Imo Welcome Gateway Arch (`WELCOME TO IMO STATE • EASTERN HEARTLAND`) frames Assumpta Square cleanly with zero MiniMap truncation.
- **Manual Interactive Playtest:** Pending owner playtest inside the live Godot editor window.
