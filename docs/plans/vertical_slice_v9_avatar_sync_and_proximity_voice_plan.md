# Election Wahala — Vertical Slice v9 Plan (Synced Player Custom Avatars & 3D Proximity Voice Chat)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Base:** v5–v8 staged (`839 / 839` checks passing across 10 suites)  
**Policy:** Local worktree only; never push to remotes.

---

## 1. Live Synced Custom Player Avatars Across Multiplayer Rooms
- Every real signed-up human player brings their **exact customized citizen avatar** (`skin`, `outfit`, `headwear`, `eyewear`, `build`) into Multiplayer Election Rooms:
  - Restored automatically from `AuthService` on sign-in, initialized from `SliceSession.active_state` when continuing from Story Mode, OR customized directly in the Multiplayer Lobby's compact **Avatar Preset Bar** (`Skin`, `Outfit`, `Headwear`, `Eyewear`).
  - Validated server-side against `ElectionGameState` presets (`SKIN_PRESETS`, `OUTFIT_PRESETS`, `HEADWEAR_PRESETS`, `EYEWEAR_PRESETS`, `BUILD_PRESETS`) so malformed client payloads never break rendering.
  - Broadcast on `join` / `auth_signup` / `auth_login` AND live mid-room via `{"cmd": "appearance", "appearance": {...}}`, applying custom Ankara/Adire fabric patterns, headwear, eyewear, skin tone, and build directly onto remote 3D `SliceNPC` avatars (`CharacterVisual.apply_appearance(...)`).

## 2. True 3D Spatial Proximity Voice Chat (`scripts/network/voice_comms.gd`)
- Upgrades per-peer voice playback to spatialized **`AudioStreamPlayer3D`** positioned dynamically at each remote player's live 3D avatar coordinates (`update_peer_position(account_id, world_pos)` + `set_listener_position(local_pos)`).
- Supports two real-time voice channels:
  - **`VoiceChannel.PROXIMITY` (Default, `14.0 m` radius):** Full clarity within `2.5 m`, smooth roll-off out to `14.0 m`, and silent beyond `14.0 m` (`compute_proximity_gain(listener_pos, speaker_pos)`) so private corner huddles stay local while neighbours walk closer to hear you naturally in 3D space.
  - **`VoiceChannel.ROOM_WIDE`:** Full-courtyard voice (`gain = 1.0`) for room-wide announcements and Town Hall debates.
- Compact `11px` Comms HUD shows a **`PROX (14m)` / `ROOM`** toggle button and live distance next to active speakers (`Speaking: Chidi (4m)`).

## 3. Verified Results (Executed 2026-12-20)

### Automated Headless Test Suites (854 / 854 checks passing, 0 failures)
- `tests/multiplayer/run_v9_avatar_and_proximity_voice_checks.gd` — **15 / 15 passed** (deterministic 3D proximity gain curve `2m`/`8m`/`16m`, server-side appearance preset sanitization, live 2-client authenticated room custom avatar sync on join + mid-session live appearance update over ENet, `PROXIMITY (14m)` out-of-range drop at `22m` + nearby `4m` distance speaker badge + `ROOM-WIDE` full-courtyard override at `22m`).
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

### Intel Iris Xe `1280×720` Rendered Visual Audit (`docs/previews/slice_v9/`, gitignored)
- Inspected both rendered PNGs (`01_mp_lobby_avatar_customizer.png`, `02_mp_synced_custom_avatars_and_proximity_voice.png`):
  - Lobby fits cleanly inside `1280×720` with the compact `Avatar:` preset row (`Skin`, `Outfit`, `Headwear`, `Eyewear`).
  - Live courtyard renders three distinct custom Nigerian avatars side-by-side (**Forest Ankara + Festive Gele**, **Lagos Ochre Native Stripe + Headtie**, **Ankara Maroon Diamond + Fila Cap**) alongside the compact `11–12px` Comms HUD (`● [V] TRANSMITTING (PROX (14m))`, `Mic | PROX (14m) | Invite`, `Speaking: Chidi (4m)`).
- Still recommended for manual hardware playtesting: running two live Godot windows with a real microphone to verify 3D stereo panning & voice roll-off as two players walk closer and farther apart in Polling Unit 001.
