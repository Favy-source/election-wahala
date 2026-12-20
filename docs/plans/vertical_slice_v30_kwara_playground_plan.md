# Vertical Slice v30 Plan — State #18 Hand-Crafted Playground: Kwara State ("State of Harmony" — Ilorin)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #18 of 37 (`18 / 37 Live!`)**  
(`SW`: Lagos, Oyo, Ogun · `NC`: FCT Abuja, Plateau, **Kwara [LIVE]** · `SE`: Abia, Imo, Enugu, Anambra · `SS`: Rivers, Edo, Delta, Akwa Ibom, Cross River · `NW`: Kano, Kaduna · `NE`: Borno)

---

## 1. Objective

Hand-craft **Kwara State ("State of Harmony" — Ilorin)** (`scenes/states/kwara_playground.tscn`) as our 18th live 3D Nigerian playground and 3rd flagship North-Central state — featuring **Ilorin Harmony Plaza**, **Ilorin Sahel-Yoruba Heritage Gate**, **Taiwo Commercial Road Towers**, **10-stall Oja Oba & Baboko Market**, **Challenge Interstate Park**, and **2 Ilorin Polling Venues**, live in both **Solo Roaming** and **Multi-State Multiplayer**!

## 2. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v30_kwara_playground_checks.gd`: **12 / 12 passed (0 failures)** — verified `18 / 37` live states, `NigeriaWorldMap` Kwara Solo & Multiplayer signals, Ilorin Heritage Gate + Ilorin Harmony Plaza, 10 Oja Oba kiosks, 2 Ilorin polling venues, 6 pedestrians, idempotent `₦500` Aso-Ofi & `₦450` Wara/Tuwo purchases, Challenge Park travel, and `MultiplayerStateArena` loading `"kwara"` with Voting Booths, Rally Podium & Kwara Harmony Express Bus.
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v30_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 3 rendered PNGs under gitignored `docs/previews/slice_v30/`: `01` Nigeria Map (`★ Kwara` cleanly spaced above `★ Oyo`), `02` Ilorin Harmony Plaza + Taiwo Road towers, `03` `WELCOME TO KWARA STATE • STATE OF HARMONY` Sahel-Yoruba gate sightline — zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
