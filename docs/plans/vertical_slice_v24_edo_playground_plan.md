# Vertical Slice v24 Plan — State #12 Hand-Crafted Playground: Edo State ("Heartbeat of the Nation" — Benin City)

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Rollout Position:** **State #12 of 37 (`12 / 37 Live!`)**  
(`SW`: Lagos, Oyo, Ogun · `NC`: FCT Abuja · `SE`: Abia, Imo, Enugu, Anambra · `SS`: Rivers, **Edo [LIVE]** · `NW`: Kano · `NE`: Borno)

---

## 1. Objective

Hand-craft **Edo State ("Heartbeat of the Nation" — Benin City)** (`scenes/states/edo_playground.tscn`) as our 12th live 3D Nigerian playground and 2nd flagship South-South state alongside Rivers — live in both **Solo Roaming** and **Multi-State Multiplayer** (`MultiplayerStateArena`) with in-world voting, **King's Square (Ring Road) Rallies**, and a shared drivable **Benin Royal-Crimson & Bronze Edo Line Express Bus**.

## 2. Edo (Benin City) Architectural & District Design (`160m × 160m`)

1. **King's Square (Ring Road) Benin Bronze Monument (Centerpiece):** Regal Benin bronze-gold & deep royal-crimson fluted heritage tower (`CityKit.spawn_heritage_tower`) at the heart of Ring Road (`KING'S SQUARE (RING ROAD)\nBENIN CITY • HEARTBEAT OF THE NATION`).
2. **Benin Royal Heritage Gate (South Entrance):** Warm terracotta-sandstone & royal-crimson monument arch (`WELCOME TO EDO STATE  •  HEARTBEAT OF THE NATION`).
3. **Sapele Road & Igun Guild Commercial Towers (NW):** Four bronze-trimmed terracotta & cream towers (*Benin Bronze Heritage Tower*, *Sapele Road Finance Plaza*, *Edo Tech & Culture Heights*, *Oredo Civic Secretariat*) + *Igun Street Guild Arcade* + *Ring Road Heritage Gallery*.
4. **Oba Market & Igun Bronze Kiosk Quarter (SW — 10 stalls!):** *Igun Street Bronze Guild*, *Benin Coral Beads (Ivie)*, *Edo Black Soup & Pounded Yam*, *Oba Market Textiles & George*, *Banga Soup & Fresh Fish*, *Ring Road Phones & POS*, *Bini Ivory-Style Crafts*, *Uselu Plantain & Palm Oil*, *Chilled Palm Wine & Suya*, *New Benin Footwear & Leather* + *Oba Market Ultra-Plaza* + interactive **Osas (Oba Market & Igun Guild)** selling **Igun Street Benin Bronze Medallion (`₦550`)** or **Edo Black Soup & Pounded Yam (`₦450`)**.
5. **New Benin Interstate Motor Park (East):** Royal-crimson & bronze-gold *Edo Line* coaches (*BENIN - LAGOS EXPRESS*, *BENIN - ABUJA EXECUTIVE*, *BENIN - PORT HARCOURT / ONITSHA*), Kekes, and **Nosakhare (New Benin Park)** offering direct travel to **Lagos**, **Anambra**, **Rivers**, **FCT Abuja**, or the **36-State + FCT Nigeria Map**.
6. **Two Distinct Benin City Polling Venues (NE & SE):**
   - **Polling Unit 001 — GRA Sapele Road Hall (NE)**
   - **Polling Unit 002 — King's Square & Oba Market (SE)**
7. **Multi-State Multiplayer Arena (`_build_edo_arena`):** Full Edo arena in `scripts/world/multiplayer_state_arena.gd` with King's Square Rally Podium, Physical Polling Booths & shared drivable **EDO LINE EXPRESS BUS**.

---

## 3. Verification Log

- **Automated Headless Verification (`Godot 4.7.2.stable`, GL Compatibility):**
  - `tests/slice/run_v24_edo_playground_checks.gd`: **29 / 29 passed (0 failures)** — verified `12 / 37` live states, `NigeriaWorldMap` Edo Solo & Multiplayer signals, Title Screen live count, King's Square (Ring Road) Monument + Benin Royal Gate landmarks, 10 Oba Market & Igun Bronze kiosks, 2 Benin City polling venues, 6 pedestrians, `CityMiniMap` live district tracking, idempotent `₦550` Benin Bronze Medallion & `₦450` Black Soup purchases, New Benin Park travel actions, and `MultiplayerStateArena` loading `"edo"` with Voting Booths, Rally Podium & shared Edo Line Express Bus.
- **Intel Iris Xe Live Visual Audit (`tests/slice/capture_v24_previews.gd`, `1280×720`, Mesa 26.2.4 GL Compatibility):**
  - Inspected all 4 rendered PNGs under gitignored `docs/previews/slice_v24/`: `01` Nigeria Map (`★ Edo` cleanly spaced between `Ondo`, `Delta`, and `★ Anambra`), `02` King's Square (Ring Road) bronze-and-crimson monument + Sapele Road towers, `03` 10-stall Oba Market & Igun Bronze Guild + Osas, `04` `WELCOME TO EDO STATE • HEARTBEAT OF THE NATION` gate sightline — zero clipping or overlap.
- **Owner Manual Playtest:** Pending live playtest by Favour in Godot Editor.
