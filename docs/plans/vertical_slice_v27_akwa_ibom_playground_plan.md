# Vertical Slice v27 Plan — State #15 Hand-Crafted Playground: Akwa Ibom State ("Land of Promise" — Uyo)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #15 of 37 (`15 / 37 Live!`)**  
(`SW`: Lagos, Oyo, Ogun · `NC`: FCT Abuja · `SE`: Abia, Imo, Enugu, Anambra · `SS`: Rivers, Edo, Delta, **Akwa Ibom [LIVE]** · `NW`: Kano, Kaduna · `NE`: Borno)

---

## 1. Objective

Hand-craft **Akwa Ibom State ("Land of Promise" — Uyo)** (`scenes/states/akwa_ibom_playground.tscn`) as our 15th live 3D Nigerian playground and 4th flagship South-South state — featuring **Ibom Plaza Amphitheatre Pavilion**, **Uyo Wide Palm-Lined Boulevards**, **Land of Promise Welcome Gate**, **Oron Road Commercial Towers**, **10-stall Itam Market**, **Itam / Oron Road Interstate Park**, and **2 Uyo Polling Venues**, live in both **Solo Roaming** and **Multi-State Multiplayer**!

## 2. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v27_akwa_ibom_playground_checks.gd`: **29 / 29 passed (0 failures)** — verified `15 / 37` live states, `NigeriaWorldMap` Akwa Ibom Solo & Multiplayer signals, Ibom Plaza Amphitheatre + Land of Promise Welcome Gate, 10 Itam Market kiosks, 2 Uyo polling venues, 6 pedestrians, `CityMiniMap` district tracking, idempotent `₦450` Afang Soup & `₦550` Edikang Ikong purchases, AKTC Park travel actions, and `MultiplayerStateArena` loading `"akwa_ibom"` with Voting Booths, Rally Podium & shared Akwa Ibom AKTC Bus.
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v27_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 4 rendered PNGs under gitignored `docs/previews/slice_v27/`: `01` Nigeria Map (`★ Akwa Ibom` cleanly spaced beside `★ Rivers`), `02` Ibom Plaza Amphitheatre + lush Uyo greenery + Oron Road towers, `03` 10-stall Itam Market + Inemesit, `04` `WELCOME TO AKWA IBOM • LAND OF PROMISE` gate over wide 17m boulevard — zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
