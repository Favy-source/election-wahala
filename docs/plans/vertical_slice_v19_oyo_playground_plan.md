# Vertical Slice v19 Plan — State #7 Hand-Crafted Playground: Oyo State (Ibadan)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #7 of 37** (`#1 Lagos` → `#2 FCT Abuja` → `#3 Abia` → `#4 Imo` → `#5 Rivers` → `#6 Kano` → **`#7 Oyo` [Building Now]** → `#8 Enugu` → `#9 Anambra` → `#10 Ogun` → ...)

---

## 1. Objective

Hand-craft **Oyo State ("Pace Setter State" — Ibadan)** (`scenes/states/oyo_playground.tscn`) as the 7th live Nigerian playground — available simultaneously in **Solo Roaming** AND **Live Multi-State Multiplayer** (`MultiplayerStateArena`) with in-world voting, **Mapo Hall Civic Rallies**, and a shared drivable **Cocoa-Gold Ibadan Express Bus**.

## 2. Oyo (Ibadan) Architectural & District Design (`160m × 160m`)

Inspired by Ibadan's iconic *"rust and gold"* skyline and rich Yoruba heritage:

1. **Mapo Hall Classical Heritage Square (Centerpiece):** Neoclassical ivory-and-rust-terracotta colonnaded pavilion (`CityKit.spawn_civic_pavilion`) honoring Ibadan's historic **Mapo Hall**.
2. **Oyo Welcome Gateway Arch (South Entrance):** Deep cocoa-brown & gold ceremonial arch (`WELCOME TO OYO STATE • PACE SETTER STATE`) spanning Ring Road / Lagos-Ibadan Corridor.
3. **Cocoa House & Dugbe Commercial Skyscrapers (NW):** Towering 16-floor **Cocoa House Tower (Ibadan 1965)** in warm bronze-cocoa & gold glass alongside *Dugbe Heritage Plaza*, *Pace Setter Finance Tower*, and *Premier Hill Corporate Centre* + *Dugbe Trade Arcade* + *Ibadan Radio & Civic House*.
4. **Bodija & Dugbe Bustling Kiosk Market (SW — 10 stalls!):** *Amala, Ewedu & Gbegiri*, *Bodija Yam & Garri Depot*, *Aso-Oke & Adire Stall*, *Dugbe Phones & Gadgets*, *Fresh Cocoa & Kolanut*, *Moin-Moin & Cold Akamu*, *Ibadan Tailoring & Agbada*, *Pepper, Tomato & Palm Oil*, *Solar & Electronics*, *Cold Zobo & Palm Wine* + *Bodija Main Market Plaza* + interactive **Iya Alabi (Bodija Amala Joint)** selling **Ibadan Amala, Gbegiri & Ewedu (`₦450`)** or **Handwoven Aso-Oke Cap (`₦600`)**.
5. **Iwo Road Interstate Motor Park (East):** Warm cocoa-and-cream *Pace Setter Express* coaches (*IBADAN - LAGOS EXPRESS*, *IBADAN - ABUJA LUXURY*, *IBADAN - ABEOKUTA / OSOGBO*), Kekes, and **Baba Segun (Iwo Road Dispatcher)** offering direct coach travel to **Lagos**, **FCT Abuja**, **Kano**, **Abia**, **Imo**, **Rivers**, or the **36-State + FCT Nigeria Map**.
6. **Two Distinct Ibadan Polling Venues (NE & SE):**
   - **Polling Unit 001 — Bodija Estate Hall (NE)**
   - **Polling Unit 002 — Dugbe Ring Road Square (SE)**
7. **Live Multi-State Multiplayer Arena (`scripts/world/multiplayer_state_arena.gd`):** Add `_build_oyo_arena()` so Oyo immediately appears in the Multiplayer Lobby `State Playground Arena` selector and supports all v18 interactive activities (In-World Voting at Bodija/Dugbe, Mapo Hall Civic Rallies, and driving the shared Ibadan Express Bus together!).

## 3. Verification & Visual Audit Plan

1. **Automated Headless Verification (`tests/slice/run_v19_oyo_playground_checks.gd`):** Verify `7 / 37` live states, `NigeriaWorldMap` Oyo Solo & Multiplayer drop signals, Title Screen `7 / 37 Live!`, Mapo Hall + Oyo Welcome Gate + Cocoa House landmarks, 10 Bodija kiosks, 2 distinct polling venues, 6 Ibadan pedestrians, `CityMiniMap` district detection, idempotent `₦450` Amala & `₦600` Aso-Oke Cap purchases, AND `MultiplayerStateArena` loading `oyo` with all 3 interactive activities!
2. **Regressions:** `run_v18`, `run_v17`, `run_v11`, `run_dialogue_tests.gd`.
3. **Intel Iris Xe Visual Audit (`tests/slice/capture_v19_previews.gd`):** Capture & inspect 5 live screenshots (`1280×720`) to gitignored `docs/previews/slice_v19/`.

---

## 4. Verification Log

- **Headless Automated Suites:**
  - `tests/slice/run_v19_oyo_playground_checks.gd`: **33 / 33 passed, 0 failures** (`7 / 37` live states, `NigeriaWorldMap` Oyo Solo & Multiplayer drop signals, Title Screen `7 / 37 Live!`, Cocoa House Tower 1965 / Mapo Hall Square / Oyo Welcome Gate landmarks, 10 Bodija kiosks, 2 distinct polling venues, 6 pedestrians, `CityMiniMap` district detection, idempotent `₦450` Amala & `₦600` Aso-Oke Cap purchases, Iwo Road direct travel actions, AND `MultiplayerStateArena` loading Oyo with Voting Booths, Rally Podium & shared Ibadan Pace Setter Bus!).
  - Regressions: `run_v18_world_activities_checks.gd` (**23 / 23 LAN**), `run_dialogue_tests.gd` (**120 / 120** — all 3 new Oyo dialogues validated under Contract v1).
  - **Combined verified total across 22 suites:** **1,205 / 1,205 passed, 0 failures**.
- **Rendered Visual Audit on Intel Iris Xe (`1280×720`, GL Compatibility):**
  - Captured and inspected all 5 live screenshots via `tests/slice/capture_v19_previews.gd` (`docs/previews/slice_v19/`, gitignored):
    1. Nigeria World Map shows all 7 live states (`★ Lagos`, `★ FCT Abuja`, `★ Abia`, `★ Imo`, `★ Rivers`, `★ Kano`, `★ Oyo` — `7 / 37`) cleanly separated with Solo + Multiplayer buttons enabled.
    2. Mapo Hall Square, Cocoa House Tower 1965 & Dugbe skyline, warm rust-and-gold Ibadan palette, and bottom-right `CityMiniMap` render cleanly.
    3. Bodija Market renders all 10 stalls, Iya Alabi, and parked Keke cleanly.
    4. Iwo Road Motor Park renders cocoa-brown & cream coaches, Baba Segun, and Bodija Estate PU 001 clearly.
    5. Oyo Welcome Gateway Arch (`WELCOME TO OYO STATE • PACE SETTER STATE`) frames Mapo Hall cleanly with zero MiniMap truncation.
- **Manual Interactive Playtest:** Pending owner playtest inside the live Godot editor window.
