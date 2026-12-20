# Vertical Slice v21 Plan — State #9 Hand-Crafted Playground: Enugu State ("Coal City State")

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #9 of 37** (3rd South-East Flagship Playground alongside Abia & Imo; All 6 Geopolitical Zones Live)  
(`SW`: Lagos, Oyo · `NC`: FCT Abuja · `SE`: Abia, Imo, **Enugu [LIVE]** · `SS`: Rivers · `NW`: Kano · `NE`: Borno)

---

## 1. Objective

Hand-craft **Enugu State ("Coal City State")** (`scenes/states/enugu_playground.tscn`) as the 9th live 3D Nigerian playground — playable simultaneously in **Solo Roaming** and **Multi-State Live Multiplayer** (`MultiplayerStateArena`) with physical in-world Polling Unit voting, **Okpara Civic Square Rallies**, and a shared drivable **Emerald-Gold Enugu Coal City Express Bus**.

## 2. Enugu (Coal City) Architectural & District Design (`160m × 160m`)

1. **Coal City Hills Horizon (Udi & Milliken Hill Ridge — North Horizon):** Rolling lush highland emerald-slate escarpment (`CityKit.spawn_rock_monolith` three-peak range along `z = -110..-118`) giving Enugu its signature misty-hill horizon backdrop.
2. **Okpara Civic Square (Centerpiece):** Grand colonnaded highland civic pavilion (`CityKit.spawn_civic_pavilion`) in deep Coal-City emerald & gold framing Enugu's iconic civic heart.
3. **Coal City Welcome Gate (South Entrance):** Limestone & charcoal-slate monument arch (`CityKit.spawn_monument_arch`) reading `WELCOME TO ENUGU STATE  •  COAL CITY STATE`.
4. **Independence Layout & New Haven Towers (NW):** Four slate-emerald, ivory & gold towers (*Coal City Civic Tower*, *Independence Layout Plaza*, *042 Innovation Heights*, *Ogui Commercial Centre*) + *New Haven Arcade* + *Coal Heritage Tech Hub*.
5. **Ogbete Main Market Bustling Kiosk Quarter (SW — 10 stalls!):** *Hot Enugu Okpa & Zobo*, *Abacha & Ugba (African Salad)*, *Nsukka Yellow Pepper*, *Ogbete George & Textiles*, *Fresh Enugu Palm Wine*, *042 Phones & POS*, *Isiagu & Igbo Red Caps*, *Ogui Leather & Footwear*, *Yam, Garri & Plantain*, *Ofe Nsala & Fresh Fish* + *Ogbete Main Market Plaza* + interactive **Adaeze (Ogbete Market)** selling **Hot Enugu Okpa & Zobo (`₦400`)** or **Fresh Abacha & Ugba Special (`₦550`)**.
6. **Holy Ghost Interstate Motor Park (East):** Emerald & crisp-white interstate coaches (*ENUGU - LAGOS EXECUTIVE*, *ENUGU - ABUJA EXPRESS*, *ENUGU - ABA / OWERRI*), Kekes, and **Chidi (Holy Ghost Park)** offering instant coach travel to **Abia**, **Imo**, **FCT Abuja**, **Lagos**, **Borno**, or the **36-State + FCT Nigeria Map**.
7. **Two Distinct Enugu Polling Venues (NE & SE):**
   - **Polling Unit 001 — Independence Layout Hall (NE)**
   - **Polling Unit 002 — Ogbete & Ogui New Layout Square (SE)**
8. **Multi-State Multiplayer Arena (`_build_enugu_arena`):** Full Enugu Coal City multiplayer arena in `scripts/world/multiplayer_state_arena.gd` with all v18 in-world activities (Physical Voting Booths, Okpara Square Rally Podium, shared drivable **Enugu Coal City Express Bus**).
9. **Nigeria World Map Spacing Polish:** Slightly separate `★ Enugu`, `Anambra`, and `Ebonyi` pin coordinates so `★ Enugu` renders cleanly with zero overlap.

## 3. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v21_enugu_playground_checks.gd`):** Verify `9 / 37` live states, all 6 geopolitical zones live (with 3 South-East states: Abia, Imo, Enugu), `NigeriaWorldMap` Enugu Solo & Multiplayer signals, Title Screen `9 / 37 Live!`, Udi & Milliken Hills Horizon + Okpara Civic Square + Coal City Welcome Gate landmarks, 10 Ogbete Market kiosks, 2 distinct Enugu polling venues, 6 strolling citizens, `CityMiniMap` live district tracking, idempotent `₦400` Hot Okpa & `₦550` Abacha/Ugba purchases, Holy Ghost Park travel actions, and `MultiplayerStateArena` loading `"enugu"` with Voting Booths, Rally Podium, and shared Enugu Express Bus.
2. **Regressions:** `run_v20`, `run_v18`, `run_dialogue_tests.gd`.
3. **Intel Iris Xe Visual Audit (`tests/slice/capture_v21_previews.gd`):** Capture & inspect 5 live screenshots (`1280×720`) to gitignored `docs/previews/slice_v21/`.

---

## 4. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v21_enugu_playground_checks.gd`: **35 / 35 passed (0 failures)** — verified `9 / 37` live states, all 6 geopolitical zones live with 3 South-East playgrounds (`Abia`, `Imo`, `Enugu`), `NigeriaWorldMap` Enugu Solo & Multiplayer drop signals, Title Screen `9 / 37 Live!`, Coal City Hills Horizon (`Udi & Milliken Hills`), Okpara Civic Square pavilion, Coal City Welcome Gate, 10 Ogbete Main Market kiosks, 2 distinct Enugu polling venues (`Independence Layout` & `Ogbete/Ogui Square`), 6 strolling citizens, `CityMiniMap` live district tracking, idempotent `₦400` Hot Okpa & `₦550` Abacha/Ugba purchases, Holy Ghost Park interstate travel actions, and `MultiplayerStateArena` loading `"enugu"` with Physical Voting Booths, Okpara Square Rally Podium, and the shared drivable Emerald-Gold Enugu Coal City Bus.
  - `tests/slice/run_v20_borno_playground_checks.gd`: **37 / 37 passed (0 failures)** — Borno (Maiduguri) regression clean.
  - `tests/multiplayer/run_v18_world_activities_checks.gd`: **23 / 23 passed (0 failures)** — Multi-State Multiplayer Voting, Rally, and Shared Bus activities clean.
  - `tests/dialogue/run_dialogue_tests.gd`: **126 / 126 passed (0 failures)** — all 3 new Enugu dialogues (`enugu_ogbete_market.json`, `enugu_holy_ghost_park.json`, `enugu_polling_venue_info.json`) validated under DialoguePanel Contract v1.
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v21_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 5 rendered PNGs under gitignored `docs/previews/slice_v21/`:
    1. `01_nigeria_map_enugu_live_nine_states.png`: `★ Enugu`, `Anambra`, `Ebonyi`, `★ Imo`, and `★ Abia` render cleanly with zero pin overlap; `9 / 37` live banner and Solo + Multiplayer Enugu buttons verified.
    2. `02_enugu_okpara_square_and_udi_hills_horizon.png`: Rolling emerald Udi & Milliken Hills frame Okpara Civic Square's golden dome and Independence Layout's ivory-emerald & gold towers cleanly; `ENUGU • Okpara Civic Square` radar readout crisp.
    3. `03_enugu_ogbete_main_market_kiosks.png`: Terracotta highland earth, 10 vibrant Ogbete Main Market stalls, Adaeze interactive trader label, yellow Keke, and `ENUGU • Ogbete Main Market` radar readout.
    4. `04_enugu_holy_ghost_motor_park.png`: Emerald & white Holy Ghost Park interstate coaches, Chidi dispatcher, yellow Keke, and lush Udi Hills on the left horizon (`ENUGU • Holy Ghost Motor Park`).
    5. `05_enugu_coal_city_welcome_gate.png`: Ivory & emerald monument arch (`WELCOME TO ENUGU STATE • COAL CITY STATE`) with zero HUD overlap framing a straight sightline into Okpara Square and the Udi Hills horizon.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
