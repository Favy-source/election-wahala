# Vertical Slice v25 Plan — State #13 Hand-Crafted Playground: Kaduna State ("Centre of Learning")

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #13 of 37 (`13 / 37 Live!`)**  
(`SW`: Lagos, Oyo, Ogun · `NC`: FCT Abuja · `SE`: Abia, Imo, Enugu, Anambra · `SS`: Rivers, Edo · `NW`: Kano, **Kaduna [LIVE]** · `NE`: Borno)

---

## 1. Objective

Hand-craft **Kaduna State ("Centre of Learning")** (`scenes/states/kaduna_playground.tscn`) as our 13th live 3D Nigerian playground and 2nd flagship North-West state alongside Kano — featuring the **River Kaduna Waterfront & Kawo / Kaduna Cable-Stayed Bridge**, **Murtala Civic Square**, **Kaduna Sahel Heritage Gate**, **Ahmadu Bello Way Commercial Towers**, **10-stall Kaduna Central Market**, **Kawo Interstate Motor Park**, and **2 Kaduna Polling Venues**, live in both **Solo Roaming** and **Multi-State Multiplayer**!

## 2. Kaduna Architectural & District Design (`160m × 160m`)

1. **River Kaduna Waterfront & Kawo / Kaduna Bridge Span (North Waterfront):** Shimmering River Kaduna promenade (`CityKit.spawn_waterfront_promenade`) spanned by a sweeping savannah-emerald & white bridge (`CityKit.spawn_bridge_span` — `KADUNA BRIDGE & KAWO FLYOVER  •  CENTRE OF LEARNING`).
2. **Murtala Civic Square (Centerpiece):** Grand savannah-emerald & royal-gold colonnaded pavilion (`CityKit.spawn_civic_pavilion` — `MURTALA CIVIC SQUARE\nKADUNA • CENTRE OF LEARNING`).
3. **Kaduna Sahel Heritage Gate (South Entrance):** Northern sandstone & savannah-emerald Sahel bastion gate (`CityKit.spawn_sahel_city_gate` — `WELCOME TO KADUNA STATE  •  CENTRE OF LEARNING`).
4. **Ahmadu Bello Way Commercial Towers (NW):** Four stately towers (*Ahmadu Bello Way Tower*, *Arewa Heritage Plaza*, *Centre of Learning Tech Hub*, *Barnawa Commerce Heights*) + *Lugard Hall Arcade* + *Zaria & Kaduna Crafts Exchange*.
5. **Kaduna Central Market Kiosk Quarter (SW — 10 stalls!):** *Kaduna Spiced Kilishi*, *Hot Masa & Miyan Taushe*, *Zaria Embroidered Caps*, *Ahmadu Bello Phones & POS*, *Northern Leather & Sandals*, *Ginger, Honey & Grains*, *Atampa & Shadda Textiles*, *Chilled Kunu & Fura Bar*, *Solar & Agri-Tech Stalls*, *Books & Academic Press* + *Kaduna Central Market Plaza* + interactive **Hajiya Amina (Central Market)** selling **Kaduna Spiced Kilishi & Masa (`₦450`)** or **Zaria Embroidered Cap & Fabric (`₦500`)**.
6. **Kawo Interstate Motor Park (East):** Emerald & savannah-gold *Kaduna Express (KSTA)* coaches (*KADUNA - ABUJA EXPRESS*, *KADUNA - KANO LUXURY*, *KADUNA - LAGOS EXECUTIVE*), Kekes, and **Ibrahim (Kawo Motor Park)** offering direct travel to **FCT Abuja**, **Kano**, **Borno**, **Lagos**, or the **36-State + FCT Nigeria Map**.
7. **Two Distinct Kaduna Polling Venues (NE & SE):**
   - **Polling Unit 001 — Barnawa / GRA Civic Hall (NE)**
   - **Polling Unit 002 — Ahmadu Bello Way Square (SE)**
8. **Multi-State Multiplayer Arena (`_build_kaduna_arena`):** Full Kaduna arena in `scripts/world/multiplayer_state_arena.gd` with River Kaduna Bridge, Murtala Square Rally Podium, Physical Polling Booths & shared drivable **KADUNA LEARNING EXPRESS BUS**.

---

## 3. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v25_kaduna_playground_checks.gd`: **31 / 31 passed (0 failures)** — verified `13 / 37` live states, `NigeriaWorldMap` Kaduna Solo & Multiplayer signals, Title Screen live count, River Kaduna Waterfront + Kaduna/Kawo Bridge + Murtala Civic Square + Kaduna Sahel Gate landmarks, 10 Central Market kiosks, 2 Kaduna polling venues, 6 pedestrians, `CityMiniMap` live district tracking, idempotent `₦450` Kilishi & Masa and `₦500` Zaria Cap purchases, Kawo Park travel actions, and `MultiplayerStateArena` loading `"kaduna"` with Voting Booths, Rally Podium & shared Kaduna Learning Express Bus.
  - Regressions: `run_v22_anambra` (**36 / 36**), `run_v18_world_activities` (**23 / 23**), `run_dialogue_tests` (**138 / 138**, validating all 9 new Ogun/Edo/Kaduna dialogues under Contract v1).
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v25_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 4 rendered PNGs under gitignored `docs/previews/slice_v25/`: `01` Nigeria Map (`13 / 37`, all 13 glowing pins cleanly spaced with zero overlap), `02` Murtala Civic Square + Ahmadu Bello Way towers + Kaduna/Kawo Bridge, `03` 10-stall Kaduna Central Market + Hajiya Amina, `04` `WELCOME TO KADUNA STATE • CENTRE OF LEARNING` Sahel gate framing Murtala Square and the cable-stayed bridge — zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
