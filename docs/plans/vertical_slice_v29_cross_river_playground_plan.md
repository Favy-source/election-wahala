# Vertical Slice v29 Plan — State #17 Hand-Crafted Playground: Cross River State ("The People's Paradise" — Calabar)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #17 of 37 (`17 / 37 Live!`)**  
(`SW`: Lagos, Oyo, Ogun · `NC`: FCT Abuja, Plateau · `SE`: Abia, Imo, Enugu, Anambra · `SS`: Rivers, Edo, Delta, Akwa Ibom, **Cross River [LIVE]** · `NW`: Kano, Kaduna · `NE`: Borno)

---

## 1. Objective

Hand-craft **Cross River State ("The People's Paradise" — Calabar)** (`scenes/states/cross_river_playground.tscn`) as our 17th live 3D Nigerian playground — featuring the **Calabar Marina Waterfront Promenade**, **Carnival Calabar Boulevard & Square**, **People's Paradise Welcome Arch**, **Marian & Tinapa Towers**, **10-stall Watt Market**, **Calabar Interstate Park**, and **2 Calabar Polling Venues**, live in both **Solo Roaming** and **Multi-State Multiplayer**!

## 2. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v29_cross_river_playground_checks.gd`: **18 / 18 passed (0 failures)** — verified `17 / 37` live states, `NigeriaWorldMap` Cross River Solo & Multiplayer signals, Calabar Marina Waterfront + Carnival Calabar Square + Carnival Welcome Gate, 10 Watt Market kiosks, 2 Calabar polling venues, 6 pedestrians, idempotent `₦450` Edikang Ikong & `₦500` Carnival Sash purchases, Calabar Park travel, and `MultiplayerStateArena` loading `"cross_river"` with Voting Booths, Rally Podium & Calabar Paradise Bus.
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v29_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 4 rendered PNGs under gitignored `docs/previews/slice_v29/`: `01` Nigeria Map (`★ Cross River` cleanly spaced), `02` Carnival Calabar Square + Marian/Tinapa Towers, `03` Calabar Marina Waterfront turquoise estuary & moored ferries, `04` `WELCOME TO CROSS RIVER • PEOPLE'S PARADISE` gate sightline — zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
