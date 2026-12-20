# Vertical Slice v17 Plan — Multi-State Live Multiplayer Across All 6 Flagship Playgrounds

**Owner:** Favour Chinemerem Nwachukwu  
**Branch:** `feature/vertical-slice`  
**Scope:** Unify the **Real-Player Multiplayer Stack** (Cloud Auth + Invite Codes + Public Discovery + WebSocket Relay + Direct LAN + Synced Custom Nigerian Avatars + 3D Spatialized Proximity VoIP + Compact 12px Comms + Authoritative Election Room) with **all 6 Live Hand-Crafted State Playgrounds** (`#1 Lagos`, `#2 FCT Abuja`, `#3 Abia`, `#4 Imo`, `#5 Rivers`, `#6 Kano`) — and auto-scale to States `#7..#37` as they go live.

---

## 1. Objective

Replace the single small courtyard in `multiplayer_election_room.tscn` with a **selectable 160m × 160m Multi-District Nigerian State Playground Arena**:
- Hosts pick any live State Playground (`Lagos`, `FCT Abuja`, `Abia`, `Imo`, `Rivers`, `Kano`) in the Multiplayer Lobby — or jump directly from the **36-State + FCT Nigeria World Map** (`Play Live Multiplayer in <State> →`).
- Joining friends (via **Online Cloud Invite Code**, **Public Room Discovery**, or **Direct LAN**) automatically load into the host's exact 3D Nigerian City Arena with synced sky/atmosphere, landmarks, kiosks, skyscrapers, and polling venues.
- Players roam the entire `160m × 160m` state together with live **3D Spatialized Proximity Voice (`PROX 14m` vs `ROOM-WIDE`)**, **Synced Custom Avatars**, **Compact 12px CoD/PUBG/LoL-style Comms**, and a live bottom-right **`CityMiniMap` showing both city venues and real-time remote player radar dots**.

## 2. Architecture & Files

1. **Reusable 3D State Arena Builder (`scripts/world/multiplayer_state_arena.gd` — `MultiplayerStateArena`):**
   - Builds the full `160m × 160m` 3D city geometry, textured ground, perimeter bounds, state-specific atmosphere/sky tint, landmarks (Aso Rock, City Gate, Umuahia Tower, Assumpta Square, Garden City Waterfront Creek & Moored Ferries, Ancient Kofar Terracotta Gate), skyscrapers, bustling market kiosks, interstate coaches/danfos/kekes, and 2 Polling Venues for any live `state_id`.
   - Returns structured metadata (`state_id`, `state_name`, `venues`, `spawn_pos`, `sky_top`, `sky_horizon`) for `MultiplayerElectionRoom` and `CityMiniMap`.
2. **Live Remote-Player Radar Dots (`scripts/ui/city_minimap.gd`):**
   - Add `set_remote_players(peers: Array[Dictionary])` and customizable footer hint (`set_hint_text(text)`) so Multiplayer rooms plot glowing cyan markers for connected friends across the city alongside district labels and your rotating player arrow.
3. **Cloud Backend State Sync (`backend/server.py` & `scripts/network/cloud_backend_client.gd`):**
   - Add `state_id` column (default `'lagos'`, with safe `ALTER TABLE` migration for existing SQLite databases) to `rooms`.
   - Accept optional `state_id` in `POST /api/v1/rooms` and return `state_id` in room creation, `GET /api/v1/rooms` public discovery, `POST /api/v1/rooms/resolve`, `auth_join_result`, and `OnlineRoomAuthority.public_snapshot()`.
   - Update `CloudBackendClient.create_room(..., state_id: String = "lagos")`.
4. **Multiplayer Election Room Integration (`scripts/world/multiplayer_election_room.gd` & `scripts/story/slice_session.gd`):**
   - Add `SliceSession.multiplayer_state_id` handoff so `NigeriaWorldMap` can pre-select any live state when launching Multiplayer.
   - Hide the old tiny `$PollingUnit` courtyard geometry while preserving `$PollingUnit/Player` node path for 100% backwards compatibility with v5–v10 automated suites.
   - Add Lobby **`State Arena:`** dropdown (`OptionButton`) listing all live states from `NigeriaStatesCatalog.get_live_states()` — changing it previews that real 3D city behind the lobby immediately.
   - Sync `state_id` across both **Online Cloud** and **Direct LAN**, auto-loading the host's chosen State Arena on every joining client, displaying `[STATE]` badges in HUD / Public Room Discovery, and updating `CityMiniMap` with live remote player dots every frame.
5. **World Map Direct Multiplayer Entry (`scripts/ui/nigeria_world_map.gd`):**
   - Add `Play Live Multiplayer in <State> →` button right beside/below `Drop Into <State> Playground →` for all live states (emits `multiplayer_launch_requested(state_id)` with direct scene-handoff fallback).

## 3. Verification & Visual Audit Plan

1. **Python Backend Unit Tests (`backend/test_backend.py`):** Extend with multi-state room creation, discovery `state_id` reporting, and WS `room_state` `state_id` sync verification.
2. **Godot Headless Multi-State Multiplayer Suite (`tests/multiplayer/run_v17_multi_state_multiplayer_checks.gd`):**
   - Verify `MultiplayerStateArena` builds all 6 live Flagship Playgrounds (`lagos`, `fct_abuja`, `abia`, `imo`, `rivers`, `kano`) with their signature landmarks and 6 venues each.
   - Verify `NigeriaWorldMap` exposes `Play Live Multiplayer in <State> →` and sets `SliceSession.multiplayer_state_id`.
   - Verify **2-Client Live LAN Multiplayer Sync**: Host selects `fct_abuja` (or `kano`), Client connects -> Client automatically loads the Host's exact State Arena (`fct_abuja` / `kano`), sees Host's custom avatar & live cyan dot on `CityMiniMap`, and exchanges chat/proximity voice!
   - Verify **2-Client Live Online Cloud Sync** against `backend/server.py`: Host creates a public `rivers` room -> Client discovers `[RIVERS]` in Public Room Discovery -> joins via Cloud WS -> Client automatically loads **Rivers (Port Harcourt Waterfront)** Arena!
3. **Full Regressions:** Run `run_v10_cloud_and_dedicated_checks.gd`, `run_v9`, `run_v8`, `run_v16`, and `run_vertical_slice_checks.gd`.
4. **Intel Iris Xe Rendered Visual Audit (`tests/slice/capture_v17_previews.gd`):** Capture & inspect 4 live screenshots (`1280×720`) to gitignored `docs/previews/slice_v17/` showing:
   - Nigeria World Map with Solo Drop + Play Live Multiplayer buttons
   - Multiplayer Lobby with State Arena selector over live 3D Lagos/Abuja skyline
   - Live Multiplayer inside **FCT Abuja** (HUD + Compact 12px Comms + Bottom-Right `CityMiniMap` with live remote friend dot + Aso Rock & Eagle Square + synced friend avatar!)
   - Live Multiplayer inside **Kano** (Ancient Kofar Gate + Kofar Nassarawa Square + live friend avatar + MiniMap + 12px Comms!)

---

## 4. Verification Log

- **Headless Automated Suites:**
  - `backend/test_backend.py`: **21 / 21 passed, 0 failures** (including multi-state `state_id` room creation and public room discovery reporting).
  - `tests/multiplayer/run_v17_multi_state_multiplayer_checks.gd` (with live `backend/server.py`): **42 / 42 passed, 0 failures, 0 script errors** — verified all 6 `MultiplayerStateArena` builds (`lagos`, `fct_abuja`, `abia`, `imo`, `rivers`, `kano`), `NigeriaWorldMap` Multiplayer button & `SliceSession.multiplayer_state_id`, **2-Client Live LAN Kano State Sync** (client auto-switches from Lagos to Host's Kano city, renders Kofar Gate, spawns Host avatar, tracks live cyan friend dot on `CityMiniMap`), and **2-Client Live Online Cloud Rivers State Sync** (Host creates public Rivers room -> Guest discovers `[RIVERS]` in Public Discovery -> joins via WebSocket -> auto-loads Port Harcourt Waterfront Creek & Moored Ferries!).
  - Regressions: `run_v9_avatar_and_proximity_voice_checks.gd` (**15 / 15**), `run_v8_auth_invites_voip_checks.gd` (**42 / 42**), `run_v16_kano_playground_checks.gd` (**31 / 31**), `run_vertical_slice_checks.gd` (**137 / 137**).
  - **Combined verified total across 20 suites:** **1,134 / 1,134 passed, 0 failures**.
- **Rendered Visual Audit on Intel Iris Xe (`1280×720`, GL Compatibility):**
  - Captured and inspected all 4 live screenshots via `tests/slice/capture_v17_previews.gd` (`docs/previews/slice_v17/`, gitignored):
    1. Nigeria World Map cleanly displays both `Drop Into FCT Abuja Playground →` and `Play Live Multiplayer in FCT Abuja →`.
    2. Multiplayer Lobby renders the `State Playground Arena: ★ FCT Abuja (North-Central)` dropdown over the live 3D Abuja skyline.
    3. Live Multiplayer in **FCT Abuja** renders the `[FCT ABUJA]` HUD bar, compact `12px` bottom-left Comms (`PTT [V] • PROX (14m)`), bottom-right `CityMiniMap` with live cyan friend radar dot (`Ada`), custom Ankara/Gele friend avatar, Eagle Civic Square, CBD Skyscrapers, Aso Rock, and crisp white lane dashes with zero overlap.
    4. Live Multiplayer in **Kano** renders `[KANO]` HUD, Ancient Kofar Terracotta City Gate, Kofar Nassarawa Square, synced friend avatar, live MiniMap dot, and 12px Comms cleanly.
- **Manual Interactive Playtest:** Pending owner playtest inside the live Godot editor window (and two-device Cloud/LAN friend test).
