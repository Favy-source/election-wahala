# Vertical Slice v22 Plan — State #10 Hand-Crafted Playground: Anambra State ("Light of the Nation" — Awka & Onitsha)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #10 of 37 (`10 / 37 Live!` — Double Digits Milestone!)**  
(`SW`: Lagos, Oyo · `NC`: FCT Abuja · `SE`: Abia, Imo, Enugu, **Anambra [LIVE]** · `SS`: Rivers · `NW`: Kano · `NE`: Borno)

---

## 1. Objective

Hand-craft **Anambra State ("Light of the Nation" — Onitsha & Awka)** (`scenes/states/anambra_playground.tscn`) as our milestone **10th live 3D Nigerian playground** — introducing a reusable **Iconic Nigerian River Bridge Span** (`NigerianCityKit.spawn_bridge_span`) spanning the **River Niger Waterfront** along the north horizon, plus live **Solo Roaming** and **Multi-State Multiplayer** (`MultiplayerStateArena`) with in-world voting, **Awka Civic Hub Rallies**, and a shared drivable **Royal-Navy & Gold Anambra Light Express Bus**.

## 2. Anambra Architectural & District Design (`160m × 160m`)

1. **River Niger Waterfront & Niger Bridge Approach (North Horizon):** Shimmering River Niger promenade (`CityKit.spawn_waterfront_promenade`) crossed by a monumental **Steel-Arch & Twin-Pylon River Niger Bridge** (`CityKit.spawn_bridge_span`) with glowing twin towers, suspension cables, and fascia (`RIVER NIGER BRIDGE  •  ONITSHA APPROACH`).
2. **Awka Civic Hub — Light of the Nation Monument (Centerpiece):** Regal royal-navy & burnished-gold fluted tower (`CityKit.spawn_heritage_tower`) celebrating Anambra's motto *Light of the Nation*.
3. **Anambra Welcome Monument Gate (South Entrance):** Alabaster & royal-navy arch (`WELCOME TO ANAMBRA STATE  •  LIGHT OF THE NATION`).
4. **Onitsha Main Market & Awka Commercial Towers (NW):** Four towering commercial skyscrapers (*Onitsha Main Market Tower*, *Light of the Nation Plaza*, *Awka Tech & Commerce*, *Nnewi Industrial Exchange*) + *Zik Avenue Arcade* + *Nnewi Auto & Solar Hub*.
5. **Onitsha Main Market Bustling Kiosk Quarter (SW — 10 stalls!):** *Nnewi Auto & Solar Parts*, *Onitsha Hollandis & Lace*, *Awka Crafts & Coral Beads*, *Ofe Onugbu & Pounded Yam*, *Main Market Phones & POS*, *Igbo Isiagu & Red Caps*, *Ochanja Footwear & Bags*, *Anambra Yam & Palm Oil*, *Chilled Palm Wine & Nkwobi*, *Ochanja Books & Print* + *Onitsha Main Market Ultra-Plaza* + interactive **Ogechi (Onitsha Main Market)** selling **Handwoven Awka Coral & Bead Set (`₦500`)** or **Ofe Onugbu & Palm Wine (`₦450`)**.
6. **Upper Iweka / Bridgehead Interstate Motor Park (East):** Royal-navy & gold *Anambra Light Express* coaches (*ONITSHA - LAGOS LUXURY*, *AWKA - ABUJA EXECUTIVE*, *ONITSHA - ENUGU EXPRESS*), Kekes, and **Emeka (Bridgehead Park)** offering direct coach travel to **Enugu**, **Imo**, **Abia**, **Lagos**, **FCT Abuja**, or the **36-State + FCT Nigeria Map**.
7. **Two Distinct Anambra Polling Venues (NE & SE):**
   - **Polling Unit 001 — Awka Aroma Civic Hall (NE)**
   - **Polling Unit 002 — Onitsha Bridgehead Square (SE)**
8. **Multi-State Multiplayer Arena (`_build_anambra_arena`):** Full Anambra arena in `scripts/world/multiplayer_state_arena.gd` with River Niger Waterfront, Niger Bridge Span, Awka Civic Hub Rally Podium, Physical Polling Booths, and shared drivable **ANAMBRA LIGHT EXPRESS BUS**.

## 3. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v22_anambra_playground_checks.gd`):** Verify **10 / 37** live states (double digits!), all 6 geopolitical zones live with 4 South-East states (`Abia`, `Imo`, `Enugu`, `Anambra`), `NigeriaWorldMap` Anambra Solo & Multiplayer signals, Title Screen `10 / 37 Live!`, River Niger Waterfront + Niger Bridge Span + Awka Civic Hub + Anambra Welcome Gate landmarks, 10 Onitsha Main Market kiosks, 2 distinct Anambra polling venues, 6 pedestrians, `CityMiniMap` live district tracking, idempotent `₦500` Coral Beads & `₦450` Ofe Onugbu purchases, Bridgehead Park travel actions, and `MultiplayerStateArena` loading `"anambra"` with Voting Booths, Rally Podium & shared Anambra Express Bus.
2. **Regressions:** `run_v21`, `run_v18`, `run_dialogue_tests.gd`.
3. **Intel Iris Xe Visual Audit (`tests/slice/capture_v22_previews.gd`):** Capture & inspect 5 live screenshots (`1280×720`) to gitignored `docs/previews/slice_v22/`.

---

## 4. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v22_anambra_playground_checks.gd`: **36 / 36 passed (0 failures)** — verified **10 / 37** live states (double digits!), all 6 geopolitical zones live with 4 South-East playgrounds (`Abia`, `Imo`, `Enugu`, `Anambra`), `NigeriaWorldMap` Anambra Solo & Multiplayer drop signals, Title Screen `10 / 37 Live!`, River Niger Waterfront Promenade + Cable-Stayed River Niger Bridge + Awka Civic Hub + Anambra Welcome Gate landmarks, 10 Onitsha Main Market kiosks, 2 distinct Anambra polling venues (`Awka Aroma` & `Onitsha Bridgehead`), 6 strolling citizens, `CityMiniMap` live district tracking, idempotent `₦500` Coral Beads & `₦450` Ofe Onugbu purchases, Bridgehead Park interstate travel actions, and `MultiplayerStateArena` loading `"anambra"` with Physical Voting Booths, Awka Civic Hub Rally Podium, and shared drivable Royal-Navy & Gold Anambra Light Express Bus.
  - `tests/slice/run_v21_enugu_playground_checks.gd`: **35 / 35 passed (0 failures)** — Enugu Coal City regression clean.
  - `tests/multiplayer/run_v18_world_activities_checks.gd`: **23 / 23 passed (0 failures)** — Multi-State Multiplayer Voting, Rally, and Shared Bus activities clean.
  - `tests/dialogue/run_dialogue_tests.gd`: **129 / 129 passed (0 failures)** — all 3 new Anambra dialogues (`anambra_onitsha_market.json`, `anambra_bridgehead_park.json`, `anambra_polling_venue_info.json`) validated under DialoguePanel Contract v1.
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v22_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 5 rendered PNGs under gitignored `docs/previews/slice_v22/`:
    1. `01_nigeria_map_anambra_ten_states_live.png`: `Hand-Crafted Live: 10 / 37`, `★ Anambra`, `Edo`, `★ Enugu`, `★ Imo`, `★ Abia`, `Ebonyi`, and `Delta` all cleanly spaced with zero overlap; Solo + Multiplayer Anambra drop buttons verified.
    2. `02_anambra_awka_hub_and_onitsha_towers.png`: Awka Civic Hub golden fluted tower, Onitsha Main Market royal-blue/emerald/gold towers, royal-blue median, and the cable-stayed River Niger Bridge rising cleanly in the background (`ANAMBRA • Awka Civic Hub`).
    3. `03_anambra_river_niger_bridge_waterfront.png`: Monumental twin-pylon Cable-Stayed River Niger Bridge spanning the shimmering River Niger above moored river barges and the promenade rail.
    4. `04_anambra_onitsha_main_market_kiosks.png`: 10 bustling Onitsha Main Market stalls, Ogechi interactive trader label, yellow Keke, Onitsha skyline, and `ANAMBRA • Onitsha Main Market` radar readout.
    5. `05_anambra_bridgehead_park_and_welcome_gate.png`: Alabaster & royal-navy `WELCOME TO ANAMBRA STATE • LIGHT OF THE NATION` gate framing a straight axial sightline through Awka Civic Hub all the way to the River Niger Bridge.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
