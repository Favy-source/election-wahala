# Vertical Slice v23 Plan — State #11 Hand-Crafted Playground: Ogun State ("Gateway State" — Abeokuta)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #11 of 37 (`11 / 37 Live!`)**  
(`SW`: Lagos, Oyo, **Ogun [LIVE]** · `NC`: FCT Abuja · `SE`: Abia, Imo, Enugu, Anambra · `SS`: Rivers · `NW`: Kano · `NE`: Borno)

---

## 1. Objective

Hand-craft **Ogun State ("Gateway State" — Abeokuta)** (`scenes/states/ogun_playground.tscn`) as our 11th live 3D Nigerian playground — live in both **Solo Roaming** and **Multi-State Multiplayer** (`MultiplayerStateArena`) with in-world voting, **Abeokuta Civic Plaza Rallies**, and a shared drivable **Adire-Indigo & Emerald Ogun Gateway Bus**.

## 2. Ogun (Abeokuta) Architectural & District Design (`160m × 160m`)

1. **Olumo Rock Granite Ridge (North Horizon):** Iconic multi-peak Abeokuta granite monolith formation (`CityKit.spawn_rock_monolith`) towering behind the skyline (`OLUMO ROCK  •  ABEOKUTA GATEWAY`).
2. **Abeokuta Civic Plaza (Centerpiece):** Colonnaded Adire-indigo & gold civic pavilion (`CityKit.spawn_civic_pavilion`) honoring Centenary Hall & Abeokuta's historic civic square.
3. **Gateway State Welcome Gate (South Entrance):** Warm limestone & indigo-emerald monument arch (`WELCOME TO OGUN STATE  •  GATEWAY STATE`).
4. **Oke-Mosan & Gateway Commercial Towers (NW):** Four modern towers (*Gateway Secretariat Tower*, *Ogun Industrial Plaza*, *Adire Heritage Centre*, *Agbara Commerce Heights*) + *Kuto Commercial Arcade* + *Abeokuta Tech & Creative Hub*.
5. **Kuto & Itoku Adire Market Kiosk Quarter (SW — 10 stalls!):** *Itoku Adire Indigo Cloth*, *Ofada Rice & Ayamase*, *Abeokuta Tie-Dye Fabrics*, *Kuto Fresh Palm Oil*, *Ogun Cashew & Cocoa*, *Panseke Phones & POS*, *Aso-Oke & Fila Caps*, *Lafenwa Footwear & Leather*, *Egba Garri & Yam*, *Chilled Zobo & Pepper Soup* + *Kuto Main Market Plaza* + interactive **Iya Funke (Itoku Adire Market)** selling **Hand-Dyed Abeokuta Adire Scarf (`₦500`)** or **Ofada Rice & Ayamase (`₦450`)**.
6. **Gateway Interstate Motor Park (East):** Indigo & emerald *Gateway Express* coaches (*ABEOKUTA - LAGOS EXPRESS*, *ABEOKUTA - IBADAN SHUTTLE*, *OGUN - ABUJA LUXURY*), Kekes, and **Tunde (Gateway Park)** offering direct travel to **Lagos**, **Oyo**, **Anambra**, **FCT Abuja**, or the **36-State + FCT Nigeria Map**.
7. **Two Distinct Abeokuta Polling Venues (NE & SE):**
   - **Polling Unit 001 — Oke-Mosan Civic Hall (NE)**
   - **Polling Unit 002 — Kuto & Itoku Square (SE)**
8. **Multi-State Multiplayer Arena (`_build_ogun_arena`):** Full Ogun arena in `scripts/world/multiplayer_state_arena.gd` with Olumo Rock Ridge, Abeokuta Civic Plaza Rally Podium, Physical Polling Booths & shared drivable **OGUN GATEWAY BUS**.

---

## 3. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v23_ogun_playground_checks.gd`: **30 / 30 passed (0 failures)** — verified `11 / 37` live states, `NigeriaWorldMap` Ogun Solo & Multiplayer signals, Title Screen live count, Olumo Rock Granite Ridge + Abeokuta Civic Plaza + Ogun Gateway Arch landmarks, 10 Kuto & Itoku Adire kiosks, 2 Abeokuta polling venues, 6 pedestrians, `CityMiniMap` live district tracking, idempotent `₦500` Adire Scarf & `₦450` Ofada Rice purchases, Gateway Park travel actions, and `MultiplayerStateArena` loading `"ogun"` with Voting Booths, Rally Podium & shared Ogun Gateway Bus.
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v23_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 4 rendered PNGs under gitignored `docs/previews/slice_v23/`: `01` Nigeria Map (`★ Ogun` clean between `★ Oyo` and `★ Lagos`), `02` Abeokuta Civic Plaza + Olumo Rock stacked granite boulders, `03` 10-stall Kuto & Itoku Adire Market + Iya Funke, `04` `WELCOME TO OGUN STATE • GATEWAY STATE` arch framing Olumo Rock — zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
