# Election Wahala — Vertical Slice v2 Expansion Plan

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Prerequisite:** `docs/plans/vertical_slice_v1_plan.md` (593/593 automated checks passing)  
**Policy:** All work remains local, unstaged, and uncommitted on `feature/vertical-slice`. No pushes to remote.

---

## 1. Goal
Elevate the verified **Polling Unit 001** vertical slice into a complete, visually alive, emotionally resonant Desktop demo ready for next week by delivering four integrated upgrades in sequence:

1. **Create Your Citizen (R03, R13)** — Custom Name, Skin Tone, Outfit Palette, and Origin (*Local Resident*, *New Arrival*, *Diaspora Returnee*) reflected live on the 3D player character, Journal, dialogue context, and Epilogue.
2. **Morning Arrival & Danfo Journey Intro (R28)** — Short pre-polling interactive arrival beat (Board Mr. Sanni’s Danfo for `₦500` with conductor calls, share a Keke with Bisi for `₦400`, or Trek Unity Row for `₦0`) with idempotent fare accounting and a physical Lagos yellow-and-black danfo parked on the road outside the school gate.
3. **Bring Polling Unit 001 to Life** — Background queue voters (including everyday wardrobe variety + Owanbe-attire humour), Bisi’s chilled cooler prop, Secret Ballot privacy screen, warm dusk phone-torchlight glows around the counting table, screen-projected HUD objective waypoint marker, and procedural footsteps + soft ambient courtyard soundscape.
4. **Windowed Visual Audit & Regression Verification** — Automated display-backed screenshot capture across every major screen/phase (`title`, `creator`, `morning`, `dialogue`, `incident`, `dusk`, `ballot`, `epilogue`), direct visual inspection of rendered images to fix clipping/UI/lighting issues, and expanded end-to-end automated tests.

---

## 2. Planned Technical Architecture

### Phase A — Create Your Citizen
- Extend `ElectionGameState` (`scripts/story/game_state.gd`) with backwards-compatible `save_version = 1` fields:
  - `citizen_name: String` (default `"Ada"`)
  - `origin: StringName` (`&"local_resident"`, `&"new_arrival"`, `&"diaspora_returnee"`)
  - `skin_preset: StringName`, `outfit_preset: StringName`
  - `transport_choice: StringName` (`&"danfo"`, `&"keke"`, `&"trek"`, `&""`)
- Add `scenes/ui/character_creator_overlay.tscn` + `scripts/ui/character_creator_overlay.gd`:
  - Positioned cleanly on the left/right side over a live front-facing review camera framing the animated 3D player character in the school courtyard so skin/outfit changes preview live!
  - Presets: 4 grounded Nigerian skin tones, 5 everyday outfits (Casual Teal, Ankara Maroon, Sunny Ochre, Crisp White/Navy, Office Slate), 3 Origins with authentic starting journal notes and modest starting cash differences (`Local: ₦3,000`, `New Arrival: ₦2,500`, `Diaspora Returnee: ₦4,500`).

### Phase B — Morning Arrival & Danfo Journey Intro
- Add `scenes/ui/arrival_overlay.tscn` + `scripts/ui/arrival_overlay.gd`:
  - Plays right after Create Your Citizen (on New Game) as a brisk 2-step interactive morning commute sequence:
    1. Wake up / grab your voter card (tailored to your chosen Origin — e.g., Diaspora Returnee checks flight jetlag & registered Lagos polling unit).
    2. Choose transport to Ilupeju Community Primary School:
       - **Board Mr. Sanni’s Danfo (`₦500`)**: conductor calls (*"Ilupeju! Primary School! Hold your change!"*), overhear a fellow passenger’s election banter, arrive smoothly outside the gate (`+1` Chidi).
       - **Share a Keke with Bisi (`₦400`)**: hear Bisi packing her chilled cooler for the queue (`+1` Bisi).
       - **Trek Unity Row (`₦0`)**: save cash, pass boys setting up slippers for street football and step across the worn drainage crossing.
  - Records an idempotent fare transaction (`morning_transport`) and adds a tailored arrival entry to the Journal before releasing the player into the sunlit 3D courtyard!

### Phase C — Living Polling Unit 001
- **Background Queue Crowd (5 animated citizens):** Reuses `SliceNPC` with non-blocking queue positions near the canopy; includes varied wardrobes (including one voter in crisp Saturday Owanbe wear) with short optional ambient chatter (`slice_queue_voter_a.json`, `slice_queue_voter_b.json`), scattering to the veranda during `incident_active` and forming a **Phone-Torchlight Counting Circle** around Mrs. Akinola’s table during `aftermath`!
- **World Props (`scenes/world/slice_props.tscn`):**
  - Iconic **Lagos Yellow-and-Black Danfo Bus** built from clean, lightweight Godot primitives parked on the street outside the entrance (`z = 21.5`, outside player walk path/collision safe).
  - **Bisi’s Chilled Cooler** beside Bisi.
  - **Secret Ballot Privacy Screen** (3-sided wooden booth enclosure around `BallotBoxStation`).
  - **Dusk Phone-Torchlight Rig** (3 warm low-range `OmniLight3D` nodes + small glowing phone screen quads around the registration/counting table, toggled on during `aftermath`).
- **HUD Objective Waypoint Marker:** Lightweight screen-space projected indicator in `SliceUI` showing distance in metres and direction to the current key target (Mrs. Akinola, Noticeboard, Chidi during incident, Secret Ballot Booth, or Gate), hidden automatically during overlays/dialogue.
- **Audio Upgrades (`SliceAudio`):** Soft procedural footsteps synced to player horizontal speed & grounded state + gentle low-level morning courtyard ambience (toggled cleanly by the Volume slider).

### Phase D — Windowed Visual Audit & Polish
- Created `tests/slice/capture_slice_previews.gd` to render real `1280×720` screenshots on Intel Iris Xe into `docs/previews/slice_v2/` (`01_title.png` through `08_epilogue.png`).
- Visually inspected all 8 rendered frames and fixed six defects: top-banner/objective-box overlap, distant NPC floating label stacking, close-to-camera billboard scaling (`fixed_size = true` + 8m distance visibility), off-screen HUD waypoint clipping, HUD bleeding behind `BallotOverlay`, and Epilogue card height.
- Expanded `tests/slice/run_vertical_slice_checks.gd` to 118 checks covering citizen creation, diaspora origin, danfo arrival & fare idempotency, Uncle Segun & Aunty Toyin queue banter, background queue crowd, dusk phone torchlights, and identity persistence across save/load.
- All 5 suites verified: **614 / 614 checks passed, 0 failures**.
