# Election Wahala — Vertical Slice v8 Plan (Authentication, Friend Invites & Live Voice Chat VoIP Foundation)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Base:** v5–v7 staged (`797 / 797` checks passing across 9 suites)  
**Policy:** Local worktree only; never push to remotes.

---

## 1. Real Account Authentication (`scripts/network/auth_service.gd`)
Implements [multiplayer_auth_voice_vision.md](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/docs/plans/multiplayer_auth_voice_vision.md) — **zero pre-existing mock accounts** in multiplayer:
- **Sign Up (`sign_up(username, email, password, appearance)`):** Validates unique username (`3–20` chars) and email, generates a 16-byte cryptographic salt (`Crypto`), hashes passwords with SHA-256 (`HashingContext`), stores citizen appearance presets with the account, and persists to local auth DB (`user://election_wahala_auth_db.json`).
- **Sign In (`sign_in(identifier, password)`):** Accepts username or email, verifies salted hash, and issues a cryptographic session token (`validate_session(token)`).
- **Remote ENet Auth Handshake:** Remote clients connecting to a hosted Election Room can sign up or sign in directly over ENet (`auth_signup` / `auth_login`) to receive an authoritative `session_token` before joining the room.

## 2. Friend Invites & Room Access Control (`scripts/network/invite_manager.gd`)
- Cryptographic unambiguous invite codes (`WD04-XXXX-XX`) generated with `Crypto`.
- Supports **Invite-Only** (default) or **Open** rooms, single-use or multi-use codes, optional friend target handle, instant revocation, and redemption audit history.
- Enforces server-side admission: joining an Invite-Only room without a valid, active invite code is rejected (`invite_required` / `invite_invalid` / `invite_revoked` / `invite_exhausted`).

## 3. Live Voice Chat / VoIP Foundation (`scripts/network/voice_comms.gd`)
- Real Godot 4.7 microphone capture (`AudioStreamMicrophone` + `AudioEffectCapture` on a muted `"VoiceCapture"` bus, enabled via `audio/driver/enable_input=true` in `project.godot`).
- Compact 16-bit mono `16 kHz` PCM frame codec (`encode_pcm_frame` / `decode_pcm_frame`) with RMS noise gate and input level meter.
- Per-peer `AudioStreamGenerator` playback buffers for live remote human voices, **Push-to-Talk (`V`)** + **Open Mic** + **Self Mute** + **Per-Peer Mute**, and compact `11px–12px` active speaker indicators (`🔊 Name`).

## 4. Multiplayer Room Integration & Post-Ch. 5 Continuation
- Upgrade [multiplayer_election_room.gd](file:///home/favour-nwachukwu/Projects/election-wahala-vertical-slice/scripts/world/multiplayer_election_room.gd) with:
  - **Auth + Invite Lobby:** Sign Up / Sign In real account fields, Host (Invite-Only / Open) vs. Join (IP + Invite Code), and 1-click Copy Invite Code.
  - **Compact Comms HUD (`12px` text):** Bottom-left live chat + active voice speaker indicators + Voice Mode (`PTT [V]` / `Open Mic` / `Muted`) + Invite Code badge.
  - **Dashboard Friends & Voice Controls:** Generate new Friend Invite code, revoke active invites, and per-player voice mute toggles.
- Add **"Continue to Multiplayer World →"** button on the Chapter 5 Epilogue (`slice_ui.tscn`, `slice_ui.gd`, `morning_after_aftermath.gd`) so completing Chapter 5 transitions seamlessly into ongoing live multiplayer play rather than a dead-end screen.

## 5. Verified Results (Executed 2026-12-20)

### Automated Headless Test Suites (839 / 839 checks passing, 0 failures)
- `tests/multiplayer/run_v8_auth_invites_voip_checks.gd` — **42 / 42 passed** (zero pre-existing mock accounts in `AuthService`, salted SHA-256 hashing, duplicate/weak-password rejection, session validation & DB reload persistence; `InviteManager` `WD04-XXXX-XX` generation, invite-only admission, max-use enforcement, revocation; `VoiceComms` 16 kHz mono PCM encode/decode fidelity, PTT gating, per-peer mute filtering; real 2-client ENet authenticated Invite-Only join + live VoIP PCM packet relay + active speaker indicator; Ch. 5 Epilogue → Multiplayer World button).
- `tests/slice/run_v7_ch5_and_mp_comms_checks.gd` — **27 / 27 passed**
- `tests/slice/run_v6_campaign_and_polish_checks.gd` — **33 / 33 passed**
- `tests/slice/run_v5_chapters_and_mp_checks.gd` — **43 / 43 passed**
- `tests/slice/run_vertical_slice_checks.gd` — **137 / 137 passed**
- `tests/multiplayer/run_m4_authority_checks.gd` — **38 / 38 passed**
- `tests/dialogue/run_dialogue_tests.gd` — **99 / 99 passed**
- `tests/interaction/interaction_checks.gd` — **53 / 53 passed**
- `tests/integration/run_integration_checks.gd` — **315 / 315 passed**
- `tests/characters/run_character_checks.gd` — **52 / 52 passed**

### Intel Iris Xe `1280×720` Rendered Visual Audit (`docs/previews/slice_v8/`, gitignored)
- Inspected all 3 rendered PNGs (`01_mp_auth_and_invite_lobby.png`, `02_mp_live_voip_speakers_and_comms.png`, `03_ch5_epilogue_continue_multiplayer.png`):
  - Real Account & Friend Invite Lobby fits comfortably inside `1280×720` with zero clipping.
  - Compact `11–12px` bottom-left Comms & Live Voice HUD (`PTT [V]`, `Mic Mode`, `Copy Invite`, `Speaking: Chidi`, compact chat feed) keeps the 3D Polling Unit 001 courtyard wide open.
  - Chapter 5 Epilogue exposes `Continue Into Multiplayer World →` cleanly alongside `Play Again` and `Quit`.
- Still recommended for manual hardware playtesting: running two live Godot windows with a real microphone attached to test live spoken voice audio latency & mic comfort over localhost/LAN.
