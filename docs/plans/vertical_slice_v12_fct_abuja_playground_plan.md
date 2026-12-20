# Vertical Slice v12 Plan — State #2 Hand-Crafted Playground: FCT Abuja

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #2 of 37** (Flagship-First Order: `#1 Lagos` [Live] → **`#2 FCT Abuja` [Building Now]** → `#3 Abia` → `#4 Imo` → `#5 Rivers` → `#6 Kano` → remaining 31 states)

---

## 1. Objective

Hand-craft **FCT Abuja** (`scenes/states/fct_abuja_playground.tscn`) as Nigeria's second full multi-district 3D city playground, giving it a distinct architectural, geographical, and cultural identity from Lagos while proving seamless **Interstate Travel (`Lagos ↔ FCT Abuja`)** via the **36-State + FCT Nigeria World Map** (`M` key or Motor Park dispatchers).

## 2. Abuja Architectural & District Design (`160m × 160m`)

Unlike Lagos's coastal yellow-danfo hustle and Eko Roundabout, Abuja reflects Nigeria's planned Federal Capital Territory:

1. **Aso Rock Granite Monolith Horizon (North Backdrop):** Layered inselberg granite cliffs rising high behind the CBD skyline so players always feel Abuja's unmistakable geography.
2. **Abuja City Gate Monument Arch (South Entrance):** Iconic ceremonial gateway arch with green-white-green civic trim framing arrival into the Federal Capital.
3. **Central Business District (CBD) Skyscrapers (NW):** Four tall bronze-gold & emerald-glass federal/finance towers (*Central Bank Plaza*, *Unity Finance Towers*, *Federal Secretariat Annex*, *Capital Energy Heights*) plus sleek corporate plazas.
4. **Eagle Civic Square (Center):** Grand ceremonial parade pavilion with twin arched colonnades, manicured lawns, golden eagle/civic spire, and flanking green-white-green flagpoles.
5. **Wuse Bustling Market & Kiosk Quarter (SW):** 8 colourful market kiosks (*Suya & Masa Corner*, *Wuse Fabric & Kaftan*, *Abuja Phones & POS*, *Kilishi & Kunu Zaki*, *Fresh Tomatoes & Yam*, *Cold Tiger Nut Drink*, *Tailoring & Baban Riga*, *Solar & Inverter Hub*) plus Wuse Market Plaza and interactive trader **Alhaja Halima**.
6. **Utako Interstate Motor Park (East):** Green-and-white Abuja Interstate Coach Buses & Kekes plus **Mallam Yusuf (Utako Park Dispatcher)** offering instant interstate travel to **Lagos** or opening the full 36-State + FCT Map.
7. **Two Distinct Abuja Polling Venues (NE & SE):**
   - **Polling Unit 001 — Wuse Zone 3 Community Centre (NE)**
   - **Polling Unit 002 — Garki Area 11 Civic Pavilion (SE)**

## 3. Reusable City Kit Extensions (`scripts/world/nigerian_city_kit.gd`)

Add modular Iris-Xe-friendly builders that will also accelerate future rocky/gateway/capital states (`Ogun/Olumo Rock`, `Niger/Zuma Rock`, `Kano/Kofar Gates`, `Plateau/Jos Highlands`, `Anambra`, `Rivers`):
- `spawn_rock_monolith(...)` — Multi-tiered granite inselberg rock mass.
- `spawn_monument_arch(...)` — Ceremonial city gate / civic triumphal arch with fascia signage.
- `spawn_civic_pavilion(...)` — Grand Abuja Eagle Square-style ceremonial civic square with colonnade columns, terraced podium, and spire.
- `spawn_transit_bus(...)` — Styled Abuja Green-White BRT / Interstate Coach Bus (`StaticBody3D` prop with tinted windows, roof AC pod, destination header, and wheels).

## 4. Interactive Dialogues (Contract v1 Compliant)

- `data/dialogue/abuja_utako_park.json` — Utako Interstate Park Dispatcher (jump directly to Lagos, open 36-State Nigeria Map, or keep exploring Abuja).
- `data/dialogue/abuja_wuse_trader.json` — Alhaja Halima at Wuse Market (buy chilled Kunu Zaki & Suya for `₦400`, idempotent wallet transaction, plus Abuja election-day chatter).
- `data/dialogue/abuja_polling_venue_info.json` — FCT Abuja Polling Venue Observer at Wuse Zone 3 / Garki Area 11 (inspect local Abuja polling rules, jump to Story Unit 001, or enter Multiplayer World).

## 5. Catalog, UI & Interstate Travel Wiring

- Update `scripts/world/nigeria_states_catalog.gd`: mark `fct_abuja` as `"status": "live"` with `"scene_path": "res://scenes/states/fct_abuja_playground.tscn"`.
- Update `scripts/ui/slice_ui.gd`: dynamically populate `%NigeriaMapButton.text` with live count (`Nigeria World Map (36 States + FCT — 2 / 37 Live!)`).
- Update `scripts/ui/nigeria_world_map.gd`: allow highlighting the currently active state if opened from inside a state playground, and keep smooth travel between Lagos and FCT Abuja.

## 6. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v12_fct_abuja_playground_checks.gd`):**
   - Confirm `NigeriaStatesCatalog` reports `2` live flagship states (`lagos` and `fct_abuja`) out of `37`.
   - Confirm `NigeriaWorldMap` unlocks FCT Abuja's `Drop Into FCT Abuja Playground →` button and emits `res://scenes/states/fct_abuja_playground.tscn`.
   - Instantiate `fct_abuja_playground.tscn`, verify 6 Abuja venues, Aso Rock monolith & City Gate landmark nodes, 2 distinct polling venues (`PollingVenueTarget`), 6 walking Abuja pedestrians, `CityMiniMap` live district tracking (`CBD`, `Wuse`, `Eagle`, `Utako`), `₦400` Wuse Kunu Zaki purchase, and `M`-key Nigeria World Map toggle.
2. **Regression Suites:** Run `run_v11_nigeria_map_and_lagos_checks.gd`, `run_dialogue_tests.gd`, and `run_vertical_slice_checks.gd`.
3. **Real Iris Xe Rendered Visual Audit (`tests/slice/capture_v12_previews.gd`):** Capture 4 screenshots (`1280×720`) to gitignored `docs/previews/slice_v12/` covering:
   - Updated Nigeria World Map with **2 ★ Live States (Lagos + FCT Abuja)** & FCT Abuja Inspector Card
   - Abuja CBD Skyscrapers, Eagle Civic Square & Aso Rock Monolith horizon
   - Wuse Bustling Kiosk Market & bottom-right `CityMiniMap`
   - Abuja City Gate Arch, Utako Interstate Coaches & Polling Venues

---

## 7. Verification Log

- **Headless Automated Suites (post-final polish):**
  - `tests/slice/run_v12_fct_abuja_playground_checks.gd`: **26 / 26 passed, 0 failures** (2 live flagship states, `NigeriaWorldMap` FCT Abuja drop signal, Title Screen dynamic `2 / 37 Live!` label, Aso Rock / Abuja City Gate / Eagle Civic Square landmarks, 2 distinct polling venues, 6 walking Abuja pedestrians, `CityMiniMap` live district detection, idempotent `₦400` Wuse Kunu Zaki & Suya purchase, `M`-key toggle, Utako → Lagos interstate travel action).
  - `tests/slice/run_v11_nigeria_map_and_lagos_checks.gd`: **37 / 37 passed, 0 failures**.
  - `tests/dialogue/run_dialogue_tests.gd`: **105 / 105 passed** (all 3 new Abuja dialogues + updated `lagos_interstate_park.json` validated under Contract v1).
  - `tests/slice/run_vertical_slice_checks.gd`: **137 / 137 passed, 0 failures**.
  - **Combined verified total across 15 suites:** **959 / 959 passed, 0 failures**.
- **Rendered Visual Audit on Intel Iris Xe (`1280×720`, GL Compatibility):**
  - Captured 5 live screenshots via `tests/slice/capture_v12_previews.gd` to gitignored `docs/previews/slice_v12/`.
  - Caught & fixed 3 visual polish items on first capture and re-verified on second capture:
    1. Adjusted `fct_abuja` / `nasarawa` map pin coordinates so `★ FCT Abuja` has clean spacing with zero overlap.
    2. Added a deep emerald fascia banner behind `"WELCOME TO FCT ABUJA • CENTRE OF UNITY"` on `spawn_monument_arch` for crisp contrast.
    3. Widened `CityMiniMap` (`212px`) with `OVERRUN_TRIM_ELLIPSIS` so long state + district labels never clip at the border.
- **Manual Interactive Playtest:** Pending owner playtest in the live Godot editor window.
