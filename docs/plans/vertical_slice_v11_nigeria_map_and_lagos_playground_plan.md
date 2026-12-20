# Election Wahala — Vertical Slice v11 Plan (36-State + FCT Nigeria Map, Reusable Nigerian City Kit & State #1: Lagos Multi-District Playground)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Build Order Approved by Owner:** **Flagship States First** (`#1 Lagos` → `#2 FCT Abuja` → `#3 Abia` → `#4 Imo` → `#5 Rivers` → `#6 Kano` → remaining 31 states one by one until all 37 are hand-crafted).  
**Base:** v5–v10 staged (`890 / 890` checks passing across 13 suites)  
**Policy:** Local worktree only; never push to remotes.

---

## 1. Full 36 States + FCT Nigeria Registry (`scripts/world/nigeria_states_catalog.gd`)
- Authoritative catalog of **all 36 Nigerian States + FCT Abuja (37 total)** with:
  - State ID, Name, Capital, Geopolitical Zone (`South-West`, `South-East`, `South-South`, `North-Central`, `North-West`, `North-East`), normalized 2D map coordinates, regional biome/skyline profile, signature landmarks, venue list, build status (`live` vs. `in_development`), and dedicated `.tscn` scene path.
- Tracks live rollout progress (`1 / 37 Hand-Crafted Live: Lagos`, expanding state-by-state in v12+).

## 2. Interactive Nigeria World Map (`scenes/ui/nigeria_world_map.tscn` + `scripts/ui/nigeria_world_map.gd`)
- PUBG-inspired playable **Nigeria Drop-Zone & Travel Map**:
  - Interactive 2D Nigeria map showing all **36 States + FCT Abuja** positioned geographically and colour-coded by Geopolitical Zone, with zone filter tabs and glowing badges on live hand-crafted states.
  - Right-hand State Inspector showing capital, geopolitical zone, signature landmarks, venues inside that state, and **`Drop Into Playground →`** button.
  - Accessible from the Title Screen (`Nigeria World Map (36 States + FCT)`) and from inside any state playground via **`M`** or the Motor Park Interstate Travel Board (`E`).

## 3. Reusable Nigerian City Kit & Live Mini-Map
- `scripts/world/nigerian_city_kit.gd` (`NigerianCityKit`): Modular, Iris-Xe-friendly 3D architectural builders using `EnvironmentTextures`:
  - **Skyscrapers / CBD Towers** (multi-storey glass/concrete frames, lit window strips, rooftop masts, building signs)
  - **Commercial Plazas** (2–3 storey Nigerian shop/bank blocks with colonnades, shutters, zinc overhangs)
  - **Bustling Market Kiosks & Umbrellas** (wooden stalls, colourful market umbrellas, coolers, goods boxes, trader signs)
  - **Central Roundabouts, Streetlights, Palm & Shade Trees, Overhead Billboards, and Multi-Unit Polling Canopies**
- `scripts/ui/city_minimap.gd` (`CityMiniMap`): Crisp corner `188×188` radar mini-map showing city roads, roundabout, colour-coded venue pins, live rotating player arrow, and current district name.

## 4. State #1 (Flagship Hand-Crafted Playground): LAGOS (`scenes/states/lagos_playground.tscn`)
A large **`160m × 160m` walkable multi-district Lagos playground** uniting **5 bustling venues** in one seamless open space:
1. **Marina / Victoria Island Skyscraper Avenue (NW):** High-rise glass & concrete towers (`MARINA HARBOUR HEIGHTS`, `LAGOS FINTECH PLAZA`, `ATLANTIC TRADE CENTRE`, `ECOWAS COMMERCE TOWER`), billboards, and streetlights.
2. **Balogun Bustling Market & Kiosk Quarter (SW):** Dense rows of colourful market kiosks, bright umbrellas, provision stalls, coolers, and lively Lagos traders.
3. **Eko Freedom Roundabout & Civic Plaza (Center):** Wide cross-boulevards, central monument roundabout, palm trees, and overhead civic banners.
4. **Ojuelegba Motor Park & Interstate Hub (East):** Yellow Danfos, Keke Napeps, conductors, and an interactable **Interstate Travel Board** opening the 36-State + FCT Nigeria Map.
5. **Two Distinct Polling Venues (NE & SE):** `Polling Unit 001 (Ilupeju School Gate)` and `Polling Unit 002 (Balogun Market Square)` — plus walking Lagos pedestrians and in-world venue interactions!

## 5. Verified Results (Executed 2026-12-20)

### Automated Test Suites (930 / 930 checks passing across 14 suites, 0 failures)
- `tests/slice/run_v11_nigeria_map_and_lagos_checks.gd` — **37 / 37 passed** (exact 37 unique regions in `NigeriaStatesCatalog` across all 6 geopolitical zones, `NigeriaWorldMap` 37-pin rendering + zone filtering + Abia/Imo/Lagos inspection + drop signal, `LagosPlayground` 6 districts/venues + 2 separate polling venues + walking pedestrians + live `CityMiniMap` district detection + Balogun zobo transaction + `M` Nigeria Map toggle + Title Screen button).
- `tests/dialogue/run_dialogue_tests.gd` — **102 / 102 passed** (validating all 3 new Lagos Playground JSON dialogues under Contract v1)
- `tests/slice/run_vertical_slice_checks.gd` — **137 / 137 passed**
- Plus all 11 prior suites (`backend`: 19, `v10`: 17, `v9`: 15, `v8`: 42, `v7`: 27, `v6`: 33, `v5`: 43, `m4`: 38, `interaction`: 53, `integration`: 315, `characters`: 52).

### Intel Iris Xe `1280×720` Rendered Visual Audit (`docs/previews/slice_v11/`, gitignored)
- Inspected all 4 rendered PNGs (`01_nigeria_36_states_world_map.png`, `02_lagos_marina_skyscrapers_and_roundabout.png`, `03_lagos_balogun_kiosks_and_minimap.png`, `04_lagos_motor_park_and_polling_venues.png`):
  - Full 36-State + FCT Nigeria map displays all 37 regions in accurate geographic layout colour-coded by Geopolitical Zone, with `★ Lagos` highlighted live.
  - Lagos Playground renders towering Marina skyscrapers with reflective glass & rooftop beacons, Eko Freedom Roundabout, colourful Balogun Market umbrella kiosks + Keke, Ojuelegba Motor Park yellow Danfos, walking pedestrians, and 2 distinct polling venues.
  - **Caught & fixed during audit:** Moved `CityMiniMap` from top-right to bottom-right so it never overlaps `SliceUI`'s top-right toast/subtitle banners.

### Next State in Flagship Build Queue
- **State #2: FCT Abuja** (`scenes/states/fct_abuja_playground.tscn` — Aso Rock granite horizon, CBD glass towers, Eagle Civic Square, Wuse bustling market kiosks, Utako Motor Park, and Abuja Polling Units)
- Followed by **#3 Abia** → **#4 Imo** → **#5 Rivers** → **#6 Kano** → all 37 states one after the other!
