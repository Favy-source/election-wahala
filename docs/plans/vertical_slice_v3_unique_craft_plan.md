# Election Wahala — Vertical Slice v3 Unique Craft Plan

**Branch / Worktree:** `feature/vertical-slice` (`/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`)  
**Owner:** Favour Chinemerem Nwachukwu  
**Direction:** Owner requested that all four vertical-slice upgrades be crafted **uniquely** with care and depth—replacing lightweight placeholders with genuinely playable 3D scenes, distinct Nigerian character silhouettes/fabrics, reusable detailed props, and thorough Iris Xe visual verification.  
**Policy:** Local worktree only; all work remains unstaged and uncommitted until owner review. Never push.  
**Status:** Implemented and verified — **625 / 625** automated checks passed across all 5 suites (`vertical_slice`: 124, `dialogue`: 81, `interaction`: 53, `integration`: 315, `characters`: 52) + 6 close-up Iris Xe visual audit screenshots captured and inspected in `docs/previews/slice_v3/` with zero OpenGL errors.

---

## 1. Pillar 1 — Unique Character Silhouettes, Accessories & Procedural Fabrics
- Inspect `casual_civilian.glb` `Skeleton3D` bones so accessories attach accurately via `BoneAttachment3D` (zero floating or animation drift during walk/run/idle).
- Add modular 3D accessories in `scripts/characters/character_accessories.gd`:
  - **Headwear:** `none`, `gele` (sculpted layered headwrap), `fila` (traditional Nigerian cap), `cap` (everyday brimmed cap), `headtie` (simple everyday wrap).
  - **Eyewear:** `none`, `glasses` (thin dark frames), `sunglasses` (tinted shades).
  - **Body/Props:** `none`, `lanyard` (presiding officer / organiser badge), `pouch` (conductor fare crossbody bag).
- Add **procedural Nigerian fabric pattern textures** (`scripts/characters/fabric_textures.gd`) generating crisp `ImageTexture` swatches (`solid`, `ankara_diamond`, `adire_indigo`, `stripe_native`, `checked_casual`) so clothing has authentic visual texture without heavy external texture packs.
- Add **height/build presets** (`petite`, `average`, `tall`, `broad`) preserving ground foot contact cleanly.

## 2. Pillar 2 — Expressive Create Your Citizen Studio
- Upgrade `CharacterCreatorOverlay` + `CreatorCamera`:
  - Interactive **3D Turntable rotation** (`< Turn` / `Turn >`), warm portrait rim lighting, and clean background framing.
  - Full citizen customization: **Name** (plus Nigerian quick-pick suggestions), **Skin Tone** (5 presets), **Build/Height**, **Headwear**, **Eyewear**, **Outfit & Fabric Pattern**, **Origin** (*Local Resident*, *New Arrival*, *Diaspora Returnee*), and **Personal Priority** (*Family*, *Livelihood*, *Community*).
  - Every attribute persists in `ElectionGameState` (`save_version = 1`, backwards-compatible) and transfers seamlessly across scenes.

## 3. Pillar 3 — Playable 3D Unity Row Morning & Danfo Scene
- Create shared detailed reusable props:
  - `scenes/props/lagos_danfo.tscn` — multi-part iconic Lagos yellow-and-black danfo (headlights, grille, bumper, windshield, side windows, roof rack, twin black stripes, sliding door, wheel rims, route board).
  - `scenes/props/lagos_keke.tscn` — three-wheeled yellow/black Lagos Keke Napep parked beside Bisi’s shop.
- Create a dedicated **walkable 3D pre-polling scene**: `scenes/world/unity_row_morning.tscn` + `scripts/world/unity_row_morning.gd`:
  - **Player’s Compound Doorstep:** Walk over and pick up your fictional **Voter Card** (`E`) from the table.
  - **Unity Row Street:** Bisi’s tailoring shop frontage with her chilled cooler & Keke Napep; damaged **drainage crossing**; two neighbourhood youths playing **empty-road street football** with slipper goalposts & a ball; **Mr. Sanni’s Yellow Danfo** parked at the Unity Row bus stop with Chidi calling stops!
  - **Embodied Transport Choice:** Board Mr. Sanni’s Danfo (`₦500` — animated brief ride camera moving down Unity Row with danfo horn/engine audio & conductor call!), share the Keke with Bisi (`₦400`), or walk past the street football match to the **Path to Ilupeju Primary School** (`₦0`).
  - Uses a clean lightweight session handoff (`scripts/story/slice_session.gd`) so `ElectionGameState` carries seamlessly from `unity_row_morning.tscn` into `election_day_slice.tscn` (while also allowing `election_day_slice.tscn` to launch standalone cleanly for existing tests!).

## 4. Pillar 4 — Handcrafted Polling Unit 001 & Deep Iris Xe Visual Audit
- Upgrade every named NPC and queue voter in Polling Unit 001 with distinct height, headwear, eyewear, lanyard/pouch, and Ankara/Adire patterned clothing:
  - **Mrs. Akinola:** Glasses + presiding-officer lanyard + crisp dark-teal official outfit.
  - **Chidi:** Cap + conductor fare pouch + warm ochre patterned shirt.
  - **Bisi:** Headtie + vibrant Ankara diamond-patterned top + detailed cooler with visible water sachets.
  - **Tunde "Chairman":** Sunglasses + flashy cobalt striped shirt.
  - **Efe:** Organiser lanyard + forest-green polo.
  - **Uncle Segun:** Fila cap + crisp white native tunic.
  - **Aunty Toyin:** Sculptural Gele headwrap + regal purple/gold Ankara pattern.
- Upgrade **Dusk Sky & Phone Torchlights**: tween `ProceduralSkyMaterial` (`sky_top_color`, `sky_horizon_color`, `ground_horizon_color`) into a genuine golden-amber Lagos sunset at `aftermath`, making the warm phone-torchlight glows around Mrs. Akinola's table truly pop!
- Add distinct **danfo horn / morning street cues** to `SliceAudio`.
- Run a comprehensive Iris Xe `1280×720` screenshot audit across **Unity Row**, **Create Your Citizen**, **Close-up Cast Diversity**, **Morning Queue**, **Incident**, and **Sunset Dusk Torchlights**, inspect every rendered image, fix any alignment/visual issues, and verify all automated suites pass 100%.
