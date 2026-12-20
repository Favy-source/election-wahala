# Vertical Slice v16 Plan — State #6 Hand-Crafted Playground: Kano State

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #6 of 37** — completes the **6-State National Flagship Spine** (`#1 Lagos` [SW] → `#2 FCT Abuja` [NC] → `#3 Abia` [SE] → `#4 Imo` [SE] → `#5 Rivers` [SS] → **`#6 Kano` [NW — Building Now]**)

---

## 1. Objective

Hand-craft **Kano State ("Centre of Commerce")** (`scenes/states/kano_playground.tscn`) as the first **North-West / Sahel** flagship playground, adding a reusable **Hausa/Sahel Terracotta Mud-Plaster City Gate** (`NigerianCityKit.spawn_sahel_city_gate`) with tapered piers and *zankwaye* parapet pinnacles, alongside **Kofar Nassarawa Heritage Square**, **Bompai & Zoo Road Commercial Towers**, **Kurmi & Sabon Gari Bustling Kiosk Market**, **Naibawa Interstate Motor Park**, and **2 Kano Polling Venues**, uniting all 6 flagship states across Nigeria's map.

## 2. Kano Architectural & District Design (`160m × 160m`)

1. **Ancient Kofar Terracotta City Gate (South Entrance):** Monumental sun-baked mud-plaster Hausa city gate (`CityKit.spawn_sahel_city_gate`) with battered piers, *zankwaye* horn pinnacles, indigo relief stripes, and bold signage (`KOFAR KANO  •  CENTRE OF COMMERCE`).
2. **Kofar Nassarawa Heritage Square (Centerpiece):** Grand burnt-terracotta, sandstone, and golden-dome ceremonial pavilion (`CityKit.spawn_civic_pavilion`).
3. **Bompai & Zoo Road Commercial Skyscrapers (NW):** Four sandstone, indigo-glass & warm-amber commercial high-rises (*Kano Textile Exchange*, *Sahel Grain & Groundnut Tower*, *Bompai Industrial Heights*, *Murtala Trade Plaza*) + *Ado Bayero Commercial Arcade* + *Kano Leather & Indigo House*.
4. **Kurmi & Sabon Gari Kiosk Market (SW):** 10 lively stalls (*Kofar Mata Indigo Dye*, *Kurmi Leather & Shoes*, *Kilishi & Tsohuwa Suya*, *Fura da Nono Bar*, *Kano Baban Riga & Caps*, *Sabon Gari Phones & POS*, *Spices, Dates & Ginger*, *Groundnut Oil & Grains*, *Solar & Farm Tools*, *Shadda & Brocade Textiles*) + *Kurmi Heritage Market Plaza* + interactive **Mallam Sani (Kurmi Market)** selling **Authentic Kano Kilishi & Fura da Nono (`₦450`)** or **Kofar Mata Indigo Cap (`₦550`)**.
5. **Naibawa Interstate Motor Park (East):** Warm ochre-and-indigo Northern Express coaches (*KANO - LAGOS EXPRESS*, *KANO - ABUJA / KADUNA*, *KANO - PH / ABA LUXURY*), *Adaidaita Sahu* Kekes, and **Alhaji Garba (Naibawa Dispatcher)** offering direct travel to **FCT Abuja**, **Lagos**, **Abia**, **Imo**, **Rivers**, or the **36-State + FCT Nigeria Map**.
6. **Two Distinct Kano Polling Venues (NE & SE):**
   - **Polling Unit 001 — Nassarawa GRA Civic Hall (NE)**
   - **Polling Unit 002 — Sabon Gari Community Square (SE)**
7. **Sahel Golden-Ochre Atmosphere:** Warm ochre-sandstone ground, dry-belt neem/baobab shade trees, golden sunlight, and 6 walking Kano citizens in white/indigo/ochre kaftans & embroidered caps.

## 3. Reusable City Kit & Catalog Extensions

- Add `NigerianCityKit.spawn_sahel_city_gate(...)` — authentic Northern Hausa/Sahel earthen city gate with crenellated *zankwaye* pinnacles (reusable for Sokoto, Katsina, Bauchi, Borno, Kebbi, Kaduna).
- Update `scripts/world/nigeria_states_catalog.gd`: mark `kano` `"status": "live"` (`6 / 37`) with `"scene_path": "res://scenes/states/kano_playground.tscn"` and clean spacing beside `Jigawa`.

## 4. Interactive Dialogues (Contract v1 Compliant)

- `data/dialogue/kano_naibawa_park.json` — Alhaji Garba at Naibawa Interstate Motor Park.
- `data/dialogue/kano_kurmi_trader.json` — Mallam Sani at Kurmi Market.
- `data/dialogue/kano_polling_venue_info.json` — Amina (Kano Civic Observer) at Nassarawa GRA & Sabon Gari.

## 5. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v16_kano_playground_checks.gd`):** Verify `6 / 37` live states, `NigeriaWorldMap` Kano drop signal, Title Screen `6 / 37 Live!`, Ancient Kofar Terracotta City Gate + Kofar Nassarawa Square landmarks, 10 Kurmi/Sabon Gari kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦450` Kilishi/Fura & `₦550` Indigo Cap purchases, and 6-state interstate travel actions.
2. **Regression Suites:** `run_v15`, `run_v11`, `run_dialogue_tests.gd`, `run_vertical_slice_checks.gd`.
3. **Intel Iris Xe Visual Audit (`tests/slice/capture_v16_previews.gd`):** Capture & inspect 5 live screenshots (`1280×720`) to gitignored `docs/previews/slice_v16/`.

---

## 6. Verification Log

- **Headless Automated Suites:**
  - `tests/slice/run_v16_kano_playground_checks.gd`: **31 / 31 passed, 0 failures** (`6 / 37` flagship spine live, `NigeriaWorldMap` Kano drop signal, Title Screen `6 / 37 Live!`, Ancient Kofar Terracotta City Gate & Kofar Nassarawa Square landmarks, 10 Kurmi/Sabon Gari kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦450` Kilishi/Fura & `₦550` Indigo Cap purchases, `M`-key toggle, Naibawa → Abuja / Lagos / Rivers / Abia / Imo coach travel actions).
  - `tests/slice/run_v15_rivers_playground_checks.gd`: **31 / 31 passed, 0 failures**.
  - `tests/slice/run_v11_nigeria_map_and_lagos_checks.gd`: **37 / 37 passed, 0 failures**.
  - `tests/dialogue/run_dialogue_tests.gd`: **117 / 117 passed** (all 3 new Kano dialogues validated under Contract v1).
  - `tests/slice/run_vertical_slice_checks.gd`: **137 / 137 passed, 0 failures**.
  - **Combined verified total across 19 suites:** **1,090 / 1,090 passed, 0 failures**.
- **Rendered Visual Audit on Intel Iris Xe (`1280×720`, GL Compatibility):**
  - Captured and inspected all 5 live screenshots via `tests/slice/capture_v16_previews.gd` (`docs/previews/slice_v16/`, gitignored):
    1. Nigeria World Map shows all 6 flagship states (`★ Lagos`, `★ FCT Abuja`, `★ Abia`, `★ Imo`, `★ Rivers`, `★ Kano` — `6 / 37`) cleanly separated with zero pin overlap.
    2. Kofar Nassarawa Square terracotta-gold pavilion, Bompai indigo/ochre Commercial Towers, warm Sahel ground, dry-belt neem trees, and bottom-right `CityMiniMap` render cleanly.
    3. Kurmi & Sabon Gari Market renders all 10 stalls, Mallam Sani, and parked *Adaidaita Sahu* cleanly.
    4. Naibawa Interstate Motor Park renders ochre-and-indigo Northern Express coaches, Alhaji Garba, and Nassarawa GRA PU 001 clearly.
    5. Ancient Kofar Terracotta City Gate with *zankwaye* horn pinnacles and indigo fascia (`KOFAR KANO • CENTRE OF COMMERCE`) frames Kofar Nassarawa Square cleanly with zero MiniMap truncation.
- **Manual Interactive Playtest:** Pending owner playtest inside the live Godot editor window.
