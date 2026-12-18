# Election Wahala — Vertical Slice v4 Plan (Counting Finale, Danfo Shift, Gamepad & M4 Authority Proof)

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Prerequisite:** `docs/plans/vertical_slice_v3_unique_craft_plan.md` (625/625 automated checks passing)  
**Policy:** Local worktree only; all work remains unstaged and uncommitted until owner review. Never push.  
**Status:** Implemented and verified — **677 / 677** automated checks passed across all 6 suites (`vertical_slice`: 137, `m4_authority`: 38, `dialogue`: 82, `interaction`: 53, `integration`: 315, `characters`: 52) + Iris Xe visual audit screenshots captured and verified in `docs/previews/slice_v4/`.

---

## 1. Interactive Dusk Counting & Result-Sheet Verification (Chapter 7 Taste)
- **Scene & Script:** `scenes/ui/counting_overlay.tscn` + `scripts/ui/counting_overlay.gd`, triggered from a new `CountingTableTarget` beside Mrs. Akinola during `aftermath` under the glowing dusk phone torchlights (`data/dialogue/slice_counting_table.json`).
- **Gameplay:** Compare three distinct fictional Polling Unit 001 records side by side:
  1. **Witnessed Public Count** (counted aloud under phone torchlights: `142` accredited — PT `48`, CGM `57`, FTP `31`, Invalid `6`).
  2. **Signed Polling-Unit Sheet (Fictional Form EC-001):** Matches the witnessed count (`142` total).
  3. **Viral WhatsApp Forward:** Inflates PT to `88` (total `156` > `142` accredited — clear over-voting/doctored mismatch).
- **Player Agency:**
  - Step 1: Identify what actually happened (spot the inflated viral forward vs. misread the official sheet).
  - Step 2: Choose how to act — **Photograph & Log Verified Evidence**, **Forward the Unchecked Claim**, or **Keep Quiet & Head Home Safely**.
- **Consequence:** Persisted in `ElectionGameState` (`counting_assessed`, `spotted_discrepancy`, `counting_action`), logged to Journal with strict `[FACT]` vs `[RUMOUR]` separation, and summarized in the Epilogue.

## 2. Playable 3-Stop Danfo Driving Shift (R28 — Livelihood & Transport)
- **Scene & Script:** `scenes/world/danfo_driving_shift.tscn` + `scripts/world/danfo_driving_shift.gd`.
- **Entry Points:** Accessible from the Title Screen (`Livelihood Mode: Danfo Shift`) so players and testers can experience grounded Lagos danfo driving immediately alongside the main citizen story.
- **Mechanics (Development Guide §6.6):**
  - Reusable `scenes/props/lagos_danfo.tscn` mounted on a smooth `CharacterBody3D` vehicle controller with third-person chase camera, `W/S` throttle/brake, `A/D` steering, `Space` danfo double-honk horn, `E` board/drop passengers inside highlighted stops, and `R` recover-from-stuck safety reset.
  - Three named stops along a Lagos road loop: **Unity Row Stop** (board 3 passengers) → **Market Junction Stop** (board 2 passengers) → **Ilupeju Primary School Gate** (drop off 5 passengers).
  - Grounded comfort scoring (smooth driving rewarded; bumps reduce comfort rather than encouraging reckless crashes) + idempotent fictional shift payout (`₦1,200`–`₦1,800`).

## 3. Gamepad / Controller Support & Desktop Export Polish
- Add standard **Gamepad bindings** in `project.godot` (left stick movement, `A`/`Cross` interact, `B`/`Circle` cancel, `Y`/`Triangle` journal, `Start` pause, `R1`/`L3` sprint) and smooth right-stick camera look in `player.gd` (preserving 100% existing mouse/keyboard behavior).
- Update `SliceUI` Controls help text to list both Keyboard/Mouse and Gamepad bindings.
- Verify `export_presets.cfg` covers all new scenes and `data/dialogue/*.json` cleanly for Linux x86_64 and Windows Desktop.

## 4. Milestone M4 — 2-Client Authoritative Election Room Proof
- **Module:** `scripts/network/election_room_authority.gd` (`ElectionRoomAuthority`, pure authoritative room state + RPC/ENet adapter).
- **Automated Test:** `tests/multiplayer/run_m4_authority_checks.gd` spinning up a real Godot `ENetMultiplayerPeer` localhost server + 2 connected Godot clients proving:
  1. **2-client connection & state sync** over local ENet.
  2. **Atomic First-10 Presidential Candidate Slot Reservation (R08/R09):** 10 slots reserved cleanly; 11th/12th rejected; duplicate claims by same account rejected idempotently.
  3. **Scoped Role & Team Authority:** Unauthorized self-promotion to `campaign_manager` rejected; leader approval grants role + audit entry; revocation removes permission immediately.
  4. **Secret Ballot & Idempotency:** One secret ballot per eligible voter; retry with same `idempotency_key` returns prior ACK without double-counting; second ballot rejected; campaign manager blocked from inspecting another citizen's ballot; deterministic tally matches exact accepted ballots.
  5. **Disconnect & Reconnect:** Disconnecting and reconnecting a client preserves committed slot, role, and ballot status with zero duplication.

## 5. Verification Plan
- Capture real `1280×720` Iris Xe visual audit screenshots of the **Dusk Counting Overlay** and **Playable 3D Danfo Driving Shift** into `docs/previews/slice_v4/` and inspect them directly.
- Run all **6 automated Godot test suites**: `run_vertical_slice_checks.gd`, `run_dialogue_tests.gd`, `interaction_checks.gd`, `run_integration_checks.gd`, `run_character_checks.gd`, and `run_m4_authority_checks.gd`.
