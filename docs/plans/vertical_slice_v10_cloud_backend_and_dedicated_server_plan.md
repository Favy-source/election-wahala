# Election Wahala — Vertical Slice v10 Plan (Dedicated Server, Online Room Discovery, Cloud Auth & WebSocket Relay)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Base:** v5–v9 staged (`854 / 854` checks passing across 11 suites)  
**Policy:** Local worktree only; never push to remotes.

---

## 1. Goal: Cross-Network Multiplayer With Zero LAN IP Setup
Friends on completely different home/mobile networks should be able to:
1. **Sign up / sign in** with a real cloud account (persistent SQLite storage, PBKDF2-HMAC-SHA256 salted password hashes, Bearer tokens — zero mock accounts).
2. **Create an Online Room** (Invite-Only or Public) and receive a short Friend Invite Code (`WD04-XXXX-XX`).
3. **Discover Public Rooms** OR **join by Invite Code** with one click over standard HTTP + WebSocket (`ws://` / `wss://`), punching through home routers & mobile carrier NAT with zero UDP port-forwarding.
4. **Play together live** with synced 3D custom avatars, 3D spatial proximity VoIP (`PROX 14m` / `ROOM-WIDE`), compact `12px` chat, and server-authoritative Election Room rules.

---

## 2. Architecture Components

### A. Cloud Auth, Room Directory & WebSocket Relay Backend (`backend/`)
- `backend/server.py`: Zero-external-dependency Python 3 + `sqlite3` + `asyncio` service:
  - **HTTP/JSON API (`EW_HTTP_PORT`, default `8780`):**
    - `GET /health`
    - `POST /api/v1/auth/signup` (PBKDF2-HMAC-SHA256 120,000 iterations + 16-byte random salt, unique username/email, stores custom citizen appearance)
    - `POST /api/v1/auth/login` & `GET /api/v1/auth/me` & `PATCH /api/v1/auth/appearance`
    - `POST /api/v1/rooms` (creates Invite-Only or Public room + cryptographic `WD04-XXXX-XX` invite code)
    - `GET /api/v1/rooms` (lists active Public rooms for discovery)
    - `POST /api/v1/rooms/resolve` (validates & resolves a Friend Invite Code to `room_id` + `relay_ws_url`)
    - `POST /api/v1/rooms/{room_id}/invites` & `DELETE /api/v1/rooms/{room_id}/invites/{code}`
  - **Built-In RFC 6455 WebSocket Relay (`EW_WS_PORT`, default `8781`):**
    - Authenticates each `WebSocketPeer` with its real Bearer `session_token` and room admission.
    - Relays live 3D avatar transforms, custom avatar appearance updates, compact room chat, Election Room authority state/commands, and base64-encoded 16 kHz mono PCM proximity voice frames across the internet.
- `backend/Dockerfile` & `backend/README.md`: Ready for 1-command local launch or cloud deploy (Render / Fly.io / Railway / VPS).

### B. Dedicated Headless Godot ENet Room Server (`scripts/network/dedicated_room_server.gd`)
- Run `godot --headless --script res://scripts/network/dedicated_room_server.gd -- --port=49740 --invite-only=true` to host a standalone authoritative ENet room server on a VPS or LAN host using `ElectionRoomAuthority`, `AuthService`, and `InviteManager`.

### C. Godot Cloud Client & Online Room Mode (`scripts/network/cloud_backend_client.gd` + `scripts/world/multiplayer_election_room.gd`)
- Native Godot `HTTPRequest` + `WebSocketPeer` client (`CloudBackendClient`) integrated directly into the Multiplayer Election Room lobby:
  - Switch seamlessly between **Online Cloud (Invite Code / Public Discovery)** and **Direct LAN (ENet)**.
  - Includes **Cloud URL** input (`http://127.0.0.1:8780` default), **Browse Public Rooms** list, **Host Online Room**, and **Join Online by Invite Code**.
  - Live WebSocket relay drives the exact same 3D synced custom avatars, 3D proximity voice (`PROX 14m` / `ROOM-WIDE`), compact `12px` chat, and `ElectionRoomAuthority` dashboard!

---

## 3. Verified Results (Executed 2026-12-20)

### Automated Test Suites (890 / 890 checks passing across 13 suites, 0 failures)
- `backend/test_backend.py` — **19 / 19 passed** (Python SQLite PBKDF2-HMAC-SHA256 cloud auth, duplicate rejection, public room discovery, invite-only room admission & code resolution, single-port RFC 6455 WebSocket 2-client relay for custom avatars, chat, proximity VoIP PCM, generic ballot receipts, and ballot secrecy enforcement).
- `tests/multiplayer/run_v10_cloud_and_dedicated_checks.gd` — **17 / 17 passed** (live end-to-end 2-client Godot `HTTPRequest` + `WebSocketPeer` against running `backend/server.py`: real signup, public discovery, invite-only resolution, synced Gele/Fila custom avatars, compact chat, live 3D Proximity VoIP PCM relay, atomic presidential slots, secret ballot tally, plus headless dedicated server compilation).
- `tests/multiplayer/run_v9_avatar_and_proximity_voice_checks.gd` — **15 / 15 passed**
- `tests/multiplayer/run_v8_auth_invites_voip_checks.gd` — **42 / 42 passed**
- `tests/slice/run_v7_ch5_and_mp_comms_checks.gd` — **27 / 27 passed**
- `tests/slice/run_v6_campaign_and_polish_checks.gd` — **33 / 33 passed**
- `tests/slice/run_v5_chapters_and_mp_checks.gd` — **43 / 43 passed**
- `tests/slice/run_vertical_slice_checks.gd` — **137 / 137 passed**
- `tests/multiplayer/run_m4_authority_checks.gd` — **38 / 38 passed**
- `tests/dialogue/run_dialogue_tests.gd` — **99 / 99 passed**
- `tests/interaction/interaction_checks.gd` — **53 / 53 passed**
- `tests/integration/run_integration_checks.gd` — **315 / 315 passed**
- `tests/characters/run_character_checks.gd` — **52 / 52 passed**

### Intel Iris Xe `1280×720` Rendered Visual Audit (`docs/previews/slice_v10/`, gitignored)
- Inspected `01_mp_online_cloud_lobby.png`: centered inside `1280×720` with clean margins, side-by-side `Auth: Sign Up` / `Network: Online Cloud` toggles, inline `Avatar:` preset customizer, `Cloud Server URL`, `Friend Invite Code`, and `Host Room | Join by Invite | Browse Public Rooms`.
- Still recommended for manual live deployment testing: deploying `backend/Dockerfile` to Render / Fly.io / Railway and having two friends on different mobile/Wi-Fi networks join the same room with a `WD04-XXXX-XX` invite code over HTTPS/WSS.
