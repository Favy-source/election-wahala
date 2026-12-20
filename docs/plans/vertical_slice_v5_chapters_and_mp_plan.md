# Election Wahala — Vertical Slice v5 Plan (Ch. 1 Everyday Life, Ch. 2 PVC Centre, Live Multiplayer Room & Environment Art Polish)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Base:** `fd26ccf` (677/677 checks passing across 6 test suites)  
**Policy:** Local worktree only; all work remains uncommitted and unpushed until owner review.

---

## 1. Procedural Nigerian Environment Art Library (`scripts/world/environment_textures.gd`)
- Generate lightweight cached `64×64` procedural `ImageTexture` swatches mapped cleanly with triplanar UVs (`uv1_triplanar = true`) for Intel Iris Xe performance:
  - **Weathered Lagos Plaster** (warm painted walls with subtle plaster grain and lower-wall wear).
  - **Aggregate Asphalt** (matte road grain with faint tire-wear variation).
  - **Sandy Courtyard Soil** (organic mottled earth rather than flat colour).
  - **Corrugated Zinc Roof** (rhythmic galvanized ridges).
  - **Wooden Shutters / Louvres** (grounded timber grain).
- Applied across Home Room, PVC Collection Centre, Unity Row, and Danfo Driving Shift, alongside readable fictional neighbourhood/campaign posters.

## 2. Chapter 1: Everyday Life Hub — "Before the Posters" (`scenes/world/home_and_errand.tscn`)
- Playable modest Lagos apartment & compound veranda:
  - **Phone & Desk (`E`):** Read incoming family message from **Dara** (origin-aware, including Diaspora Returnee expectations) and check personal objectives.
  - **Wardrobe (`E`):** Re-open appearance preview/outfit adjustment anytime.
  - **Bed / Rest Spot (`E`):** Local save checkpoint.
  - **Paid Livelihood Errand ("Collect What You Are Owed" — Guide §6.3):** Meet **Mariam** at her phone-accessories/printing counter outside your compound to collect `₦1,200` owed from a completed job (idempotent payout, optional campaign flyer completely declinable without blocking completion).
  - **Door / Gate to Chapter 2:** Transitions seamlessly via `SliceSession` to the **PVC Registration & Collection Centre** (or directly to Election Morning if player already holds a card).

## 3. Chapter 2: PVC Registration & Collection Centre (`scenes/world/pvc_collection_centre.tscn`)
- Separate 3D civic-service location (distinct from Ilupeju Primary School, per Guide §7.2 & §9):
  - **Fictional Civic Portal Lookup Kiosk (`E`):** Simulates checking registration status (`Pre-Registration Verified — Card Ready at Desk 1`; never asks for real personal/PVC numbers).
  - **Ordered Moving Queue System:** 4 animated citizens stand in ordered slots (`Slot 0..3`) and physically walk forward slot-by-slot as Mrs. Akinola serves the front of the line—compressed into purposeful social beats rather than tedious waiting.
  - **Unofficial Shortcut Dilemma (`I Can Help You`):** Tunde offers a `₦1,500` queue jump. Refusing or reporting preserves a clean legitimate path; paying risks losing `₦1,500` when Mrs. Akinola rejects queue-jumping.
  - **Card Collection & Continuation:** Collect fictional PVC (`pvc_status = &"card_collected"`) at Mrs. Akinola’s desk (or defer cleanly), then travel via `SliceSession` into **Unity Row Election Morning**.

## 4. Playable 2-Client Multiplayer Election Room (`scenes/world/multiplayer_election_room.tscn`)
- Wraps verified `ElectionRoomAuthority` (`scripts/network/election_room_authority.gd`) in a live playable 3D Godot `ENetMultiplayerPeer` experience:
  - **Host / Join LAN Lobby UI:** Enter citizen name, Host on localhost/LAN (`49740`), or Join an existing room IP.
  - **Live 3D Synced Avatars:** Connected players walk/run around Polling Unit 001 with 20 Hz transform synchronization across clients.
  - **Live Election Room Dashboard (`M`):** Claim one of the **10 presidential candidate slots** atomically, create/join a fictional political group, apply for/approve/revoke **Campaign Manager**, complete a shared team task (`+₦500` idempotent), cast a **secret ballot** (unreadable by leaders), and view live deterministic room tallies.

## 5. Verified Results (Executed 2026-12-18)

### Automated Headless Test Suites (728 / 728 checks passing, 0 failures)
- `tests/slice/run_v5_chapters_and_mp_checks.gd` — **43 / 43 passed** (`EnvironmentTextures`, Ch. 1 Home & idempotent `₦1,200` Mariam errand + save/load round-trip, Ch. 2 PVC Lookup Kiosk + moving queue + Tunde report/bribe + Mrs. Akinola PVC issuance, polished Unity Row & Danfo Shift + Title Screen hub, and live 2-client ENet `MultiplayerElectionRoom` with remote 3D avatar sync, atomic presidential slots, leader-only role approval, shared task payout, secret ballot tally, and ballot secrecy denial).
- `tests/slice/run_vertical_slice_checks.gd` — **137 / 137 passed**
- `tests/multiplayer/run_m4_authority_checks.gd` — **38 / 38 passed**
- `tests/dialogue/run_dialogue_tests.gd` — **90 / 90 passed** (includes all 8 new Ch. 1 & Ch. 2 JSON dialogues validated under Contract v1)
- `tests/interaction/interaction_checks.gd` — **53 / 53 passed**
- `tests/integration/run_integration_checks.gd` — **315 / 315 passed**
- `tests/characters/run_character_checks.gd` — **52 / 52 passed**

### Intel Iris Xe `1280×720` Rendered Visual Audit (`docs/previews/slice_v5/`, gitignored)
- Inspected all 5 rendered PNGs (`01_ch1_home_and_mariam.png`, `02_ch2_pvc_collection_centre.png`, `03_unity_row_textured_posters.png`, `04_danfo_shift_textured.png`, `05_multiplayer_election_room.png`).
- Caught and fixed during audit:
  1. Replaced non-integer-period sine tiling in `EnvironmentTextures` (`soil`, `plaster`, `asphalt`, `wood`) with exact `TAU / SIZE` seamless periodic cycles — eliminating visible square seams across ground and walls.
  2. Toned sunlit cream plaster albedo down slightly so walls retain warm texture and shadows instead of clipping bright white.
  3. Repositioned the blue Unity Row `"COMMON GROUND"` poster clear of Bisi's shop window and raised the Chapter 2 Civic Hall sign clear of the zinc veranda edge.
  4. Hid the Multiplayer Election Room top HUD bar while the Dashboard overlay is open so it never peeks behind the modal frame.
- Still recommended for manual playtesting: walking full Chapter 1 → Chapter 2 → Unity Row → Polling Unit 001 with mouse/gamepad feel, and opening two Godot windows simultaneously to walk around Polling Unit 001 together in LAN/localhost multiplayer.
