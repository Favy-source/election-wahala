# Vertical Slice v28 Plan — State #16 Hand-Crafted Playground: Plateau State ("Home of Peace and Tourism" — Jos)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #16 of 37 (`16 / 37 Live!`)**  
(`SW`: Lagos, Oyo, Ogun · `NC`: FCT Abuja, **Plateau [LIVE]** · `SE`: Abia, Imo, Enugu, Anambra · `SS`: Rivers, Edo, Delta, Akwa Ibom · `NW`: Kano, Kaduna · `NE`: Borno)

---

## 1. Objective

Hand-craft **Plateau State ("Home of Peace and Tourism" — Jos)** (`scenes/states/plateau_playground.tscn`) as our 16th live 3D Nigerian playground and 2nd flagship North-Central state alongside FCT Abuja — featuring the **Jos Granite Highlands & Shere Hills Horizon**, **Jos Highland Civic Square**, **Plateau Highland Welcome Gate**, **Ahmadu Bello Way & Terminus Towers**, **10-stall Terminus Market**, **Terminus / Bukuru Park**, and **2 Jos Polling Venues**, live in both **Solo Roaming** and **Multi-State Multiplayer**!

## 2. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v28_plateau_playground_checks.gd`: **30 / 30 passed (0 failures)** — verified `16 / 37` live states, `NigeriaWorldMap` Plateau Solo & Multiplayer signals, Shere & Jos Granite Highlands + Jos Civic Square + Plateau Welcome Gate, 10 Terminus Highland Market kiosks, 2 Jos polling venues, 6 pedestrians, `CityMiniMap` district tracking, idempotent `₦450` Jos Strawberries & `₦500` Jos Suya/Potato purchases, Terminus/Bukuru Park travel actions, and `MultiplayerStateArena` loading `"plateau"` with Voting Booths, Rally Podium & shared Plateau Riders Express Bus.
  - Regressions: `run_v25_kaduna` (**31 / 31**), `run_v18_world_activities` (**23 / 23**), `run_dialogue_tests` (**147 / 147**, validating all 9 new Delta/Akwa Ibom/Plateau dialogues under Contract v1).
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v28_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 4 rendered PNGs under gitignored `docs/previews/slice_v28/`: `01` Nigeria Map (`16 / 37`, all 16 live `★` pins cleanly spaced with zero overlap), `02` Jos Highland Civic Square + cool blue-grey Shere Hills Granite Highlands + Terminus Towers, `03` 10-stall Terminus Highland Market + Nankyer, `04` `WELCOME TO PLATEAU STATE • PEACE & TOURISM` arch framing Jos Civic Square and the highlands — zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
