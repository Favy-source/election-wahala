# Vertical Slice v18 Plan — Interactive World Activities Inside All 6 Multi-State Multiplayer Playgrounds

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Scope:** Transform all 6 live Multi-State Multiplayer Playgrounds (`#1 Lagos`, `#2 FCT Abuja`, `#3 Abia`, `#4 Imo`, `#5 Rivers`, `#6 Kano`) into living, tactile multiplayer sandboxes where real human friends physically walk up to 3D landmarks and engage in **In-World Polling Unit Secret Voting**, **Civic Square Rallies**, and **Shared Drivable Danfos / State Express Buses** — synced across both **Direct LAN (ENet)** and **Online Cloud (WebSocket Relay)**.

---

## 1. Three Synced In-World Multiplayer Activities

### A. Physical In-World Polling Booth Secret Voting (`[E]` at Polling Unit 001 & 002)
- Every live State Arena spawns glowing emerald civic interaction markers at **Polling Unit 001 (NE)** and **Polling Unit 002 (SE)**.
- Walking within `5.5m` of either physical polling canopy displays a live bottom-center proximity prompt: `[E] Cast Secret Ballot — Polling Unit 001 (<Venue>)`.
- Pressing `E` opens a sleek **In-World Secret Ballot Booth** panel right over the 3D polling canopy to cast a strictly secret vote (`submit_ballot`) for **People's Tomorrow (PT)**, **Citizens Green Movement (CGM)**, or **Forward Together Party (FTP)**.
- Server records the deterministic tally without linking choice to voter identity, issues a generic receipt, plays `play_ui_chime()`, and broadcasts an anonymous civic update to the compact `12px` comms feed.

### B. Civic Square Rally & Megaphone Podium (`[E]` at Centerpiece Square)
- Every State Arena spawns a golden **Civic Rally Podium** (`Vector3(0.0, 0.0, 14.5)`) facing the centerpiece monument (*Eko Roundabout*, *Eagle Civic Square*, *Umuahia Golden Tower*, *Assumpta Square*, *Garrison Garden Square*, *Kofar Nassarawa Square*).
- Walking up and pressing `E` opens the **Civic Rally Podium** panel where players can:
  1. **Address the City (Rally Speech / Chant):** Broadcasts a live golden Rally Banner, `play_pa_mic_chime()` + `play_crowd_applause()`, and spawns an expanding golden civic ring effect above the square visible to all connected players.
  2. **Claim an Atomic Presidential Candidate Slot** directly from the podium.
  3. **Complete a Live Shared Campaign Rally Task (`+₦500`)** if enrolled in the room's Political Group.

### C. Shared Drivable City Transit — Drive a Danfo / State Express Bus Together (`[E]` to Drive / Ride, `WASD` to Drive, `H` to Honk!)
- Every State Arena spawns a state-styled **Drivable Shared Transit Vehicle** (`Vector3(22.0, 0.0, 15.0)`):
  - **Lagos:** Yellow Lagos Danfo (`scenes/props/lagos_danfo.tscn`)
  - **FCT Abuja / Abia / Imo / Rivers / Kano:** Custom State-Livery Express Shuttle Bus matching that state's signature colours.
- **Driver & Passenger Co-Op Mechanics:**
  - First player to press `E` near the bus takes the **Driver's Seat** (`W/S` forward/reverse up to `16 m/s`, `A/D` smooth steering, clamped cleanly within `±72m` boulevards, `H` honks the horn for everyone, `E` parks & exits safely).
  - Any other friend walking up to the occupied bus and pressing `E` **boards as a Passenger**, riding seamlessly with the moving bus across the city while chatting via **3D Proximity Voice (`PROX 14m`)**! Press `E` anytime to disembark.
  - Vehicle transform (`pos`, `yaw`), `driver_id`, `driver_name`, `passengers`, and horn events sync over **Direct LAN (ENet)** and **Online Cloud (`backend/server.py` WebSocket Relay)**.
  - `CityMiniMap` plots the live moving vehicle as a bright gold **`BUS`** marker so friends can always locate the shared ride!

---

## 2. Files Created & Updated

- `scripts/world/multiplayer_state_arena.gd` — Spawn state-themed **Shared Drivable Vehicle**, **Civic Rally Podium** (with pulsing civic ring effect), and **Polling Unit 001 & 002** proximity zones; expose structured `get_activity_zones()` & `shared_vehicle` node.
- `scripts/ui/city_minimap.gd` — Add `set_vehicle_marker(pos: Vector3, has_driver: bool)` to plot the live moving shared Danfo / Bus on the radar.
- `backend/server.py` — Relay `world_rally`, `vehicle_claim`, `vehicle_update`, `vehicle_exit`, `vehicle_horn` across room WebSocket clients and maintain authoritative room `vehicle_state` for newcomers.
- `scripts/world/multiplayer_election_room.gd` — Add bottom-center proximity prompt HUD (`[E] ...`), **In-World Secret Ballot Booth** modal, **Civic Rally Podium** modal, full **Shared Vehicle Driver/Passenger Physics & Sync** (`WASD`, `H` horn, `E` enter/exit), and golden rally broadcast banner.
- `backend/test_backend.py` — Add live Cloud WebSocket tests for `world_rally` and `vehicle_claim`/`vehicle_update`/`vehicle_horn` relay.
- `tests/multiplayer/run_v18_world_activities_checks.gd` — Comprehensive automated verification across **Direct LAN** and **Live Online Cloud** covering all 3 activities (in-world voting at PU 001, Civic Rally broadcast, Driver driving + Passenger boarding + synced vehicle transform & MiniMap `BUS` marker).
- `tests/slice/capture_v18_previews.gd` — Capture 4 real Intel Iris Xe (`1280×720`) screenshots to gitignored `docs/previews/slice_v18/`.

---

## 3. Verification Log

- **Headless Automated Suites:**
  - `backend/test_backend.py`: **26 / 26 passed, 0 failures** (including Cloud WS `world_rally`, `vehicle_enter` driver/passenger co-op, `vehicle_update`, and `vehicle_horn` relay).
  - `tests/multiplayer/run_v18_world_activities_checks.gd` (with live `backend/server.py`): **30 / 30 passed, 0 failures, 0 script errors** — verified over BOTH **Direct LAN (ENet)** and **Live Online Cloud (WebSocket)**:
    1. Physical In-World Polling Booth Secret Voting at Polling Unit 001 (authoritative +1 tally with secret receipt).
    2. Civic Square Rally Podium speech broadcast + golden flare ring across connected friends.
    3. Shared Drivable Yellow Danfo (Lagos) & Green-White Express Bus (FCT Abuja) — Driver driving, Passenger boarding & riding along, synced city coordinates, horn honk relay, and live golden `BUS` MiniMap marker.
  - Regressions: `run_v17_multi_state_multiplayer_checks.gd` (**42 / 42**).
  - **Combined verified total across 21 suites:** **1,169 / 1,169 passed, 0 failures**.
- **Rendered Visual Audit on Intel Iris Xe (`1280×720`, GL Compatibility):**
  - Captured and inspected all 4 live previews via `tests/slice/capture_v18_previews.gd` (`docs/previews/slice_v18/`, gitignored):
    1. In-World Secret Ballot Booth inside Lagos Polling Unit 001 with emerald canopy beacon and golden `BUS` marker on `CityMiniMap`.
    2. Driving Shared Yellow Lagos Danfo past Eko Roundabout with passenger riding together & bottom control prompt bar.
    3. Live Civic Square Rally Banner + glowing expanding golden flare ring rising over Eagle Civic Square in FCT Abuja.
    4. Driving Shared Green-White Abuja Express Bus cleanly along the open asphalt avenue past Eagle Square (caught & fixed initial sidewalk tree obstruction by aligning `vehicle_home_pos` to open asphalt lane `Vector3(24.0, 0.0, 4.0)` and re-verified cleanly!).
- **Manual Interactive Playtest:** Pending owner playtest inside the live Godot editor window.
