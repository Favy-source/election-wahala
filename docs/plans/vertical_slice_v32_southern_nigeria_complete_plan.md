# Vertical Slice v32 Plan — States #20–#23: Complete 100% of Southern Nigeria (`23 / 37 Live!`)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **States #20, #21, #22, #23 of 37 (`23 / 37 Live!`)**  
**Historic Zone Completions:**
- **South-West (`6 / 6` — 100% COMPLETE!):** Lagos, Oyo, Ogun, Osun, **Ondo (#20)**, **Ekiti (#21)**
- **South-East (`5 / 5` — 100% COMPLETE!):** Abia, Imo, Enugu, Anambra, **Ebonyi (#22)**
- **South-South (`6 / 6` — 100% COMPLETE!):** Rivers, Edo, Delta, Akwa Ibom, Cross River, **Bayelsa (#23)**
- **Northern Flagships Already Live (6):** FCT Abuja, Kano, Borno, Kaduna, Plateau, Kwara

---

## 1. Objective

1. Introduce a clean, zero-duplication base class `scripts/states/state_playground_base.gd` (`StatePlaygroundBase`) shared by States #20–#37 while preserving 100% hand-crafted per-state landmarks, skies, soil, commercial towers, 10-stall markets, unique dialogues, interstate motor parks, 2 polling units, and Multi-State Multiplayer arenas.
2. Hand-craft and launch all 4 remaining Southern states simultaneously in **Solo Roaming** and **Multi-State Live Multiplayer**:
   - **#20 Ondo (Akure — Sunshine State):** Idanre Hill Horizon, Oba Adesida Square, Alagbaka Towers, 10-stall Oja Oba Market (Iya Sade), Benin–Ore Park, 2 Akure Polling Units, shared **ONDO SUNSHINE EXPRESS** bus.
   - **#21 Ekiti (Ado-Ekiti — Fountain of Knowledge):** Ikogosi & Ekiti Rolling Hills, Fajuyi Park Memorial Tower, Campus Corridor Towers, 10-stall Oja Bisi Market (Mama Kemi), Ado Park, 2 Ado-Ekiti Polling Units, shared **EKITI KNOWLEDGE EXPRESS** bus.
   - **#22 Ebonyi (Abakaliki — Salt of the Nation):** Salt City Cable-Stayed Flyover & Ebonyi River Promenade, Ochudo Civic Square, Centenary City Towers, 10-stall Abakaliki International Market (Nneka), Abakaliki Park, 2 Abakaliki Polling Units, shared **EBONYI SALT CITY BUS**.
   - **#23 Bayelsa (Yenagoa — Glory of All Lands):** Oxbow Lake Waterfront & Niger Delta Ferries, Melford Okilo Square, Yenagoa Energy Towers, 10-stall Swali Creek Market (Tari), Ekeki Park, 2 Yenagoa Polling Units, shared **BAYELSA GLORY EXPRESS** bus.

---

## 2. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v32_southern_nigeria_complete_checks.gd`: **54 / 54 passed (0 failures)** — verified **23 / 37 live states**, **South-West 6 / 6**, **South-East 5 / 5**, and **South-South 6 / 6** (100% of Southern Nigeria!), Title Screen `23 / 37 Live!`, all 4 Solo Playgrounds (6 venues, 10 market stalls, 2 polling venues, 6 pedestrians, landmarks, idempotent market transactions, interstate park routing), and all 4 Live Multi-State Multiplayer Arenas (`ondo`, `ekiti`, `ebonyi`, `bayelsa`) with Physical Voting Booths, Rally Podiums & Express Buses.
  - Regressions: `run_v31_osun` (**13 / 13**), `run_v18_world_activities` (**23 / 23**), `run_v11_nigeria_map_and_lagos` (**37 / 37**), `run_dialogue_tests` (**168 / 168**, validating all 12 new Ondo/Ekiti/Ebonyi/Bayelsa dialogues under Contract v1).
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v32_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 5 rendered PNGs under gitignored `docs/previews/slice_v32/`: `01` Nigeria Map (`23 / 37` with the entire Southern half glowing gold/emerald & zero pin overlap), `02` Ondo Oba Adesida Square & Idanre Hills, `03` Ekiti Fajuyi Memorial & Ikogosi Hills, `04` Ebonyi Salt Gate framing Ochudo Square & Salt City Cable-Stayed Flyover, `05` Bayelsa Oxbow Lake Waterfront & moored ferries — zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.

## All-23-States Wiring & Interactive World Activities Audit (Post-v32)
- **Audit Scope:** Programmatically verified all 23 live states (`NigeriaStatesCatalog.get_live_states()`) end-to-end across Catalog, Solo Playgrounds, 37-State Nigeria World Map (Solo + Live Multiplayer buttons), Multiplayer Lobby dropdown, `MultiplayerStateArena`, Cloud/LAN backend, and all 3 v18 Interactive World Activities (Physical PU 001 / 002 Secret Ballot, Civic Square Rally Podium, Shared Drivable Danfo / Custom State Express Bus).
- **3 Subtle Wiring Gaps Caught & Fixed:**
  1. **Waterfront Bus Clamp (`scripts/world/multiplayer_state_arena.gd`, `scripts/world/multiplayer_election_room.gd`):** Replaced hardcoded `selected_state_id == "rivers"` clamp with dynamic `active_north_bound_z + 2.0` so all 8 waterfront states (`rivers`, `anambra`, `kaduna`, `delta`, `cross_river`, `osun`, `ebonyi`, `bayelsa`) and future waterfront states keep the shared drivable bus safely on dry road.
  2. **Solo-to-Multiplayer Portal State Retention (`scripts/states/{lagos,fct_abuja,abia,imo,rivers,kano}_playground.gd`):** Set `SliceSession.multiplayer_state_id = "<state_id>"` when entering Live Multiplayer from a Polling Unit NPC in States #1–#6 (matching States #7–#23).
  3. **World Map Multiplayer Session Parity (`scripts/states/{lagos..borno}_playground.gd`, `scripts/world/election_day_slice.gd`):** Connected `world_map.multiplayer_launch_requested` so launching Live Multiplayer from the `M` Nigeria World Map preserves `SliceSession.active_state` (avatar, wallet, journal) identically across all 23 states and the main menu.
- **Automated Verification Log:**
  - `tests/multiplayer/run_all_live_states_wiring_audit.gd`: **450 / 450 passed, 0 failures** across all 23 live states (plus live 2-peer LAN Bayelsa PU 002 secret vote + Civic Square rally + shared Bayelsa Glory Express driver/passenger ride).
  - `tests/multiplayer/run_v18_world_activities_checks.gd`: **23 / 23 passed, 0 failures**.
  - `tests/slice/run_v32_southern_nigeria_complete_checks.gd`: **54 / 54 passed, 0 failures**.
  - `tests/dialogue/run_dialogue_tests.gd`: **168 / 168 passed, 0 failures**.
