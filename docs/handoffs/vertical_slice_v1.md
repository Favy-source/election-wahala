# Vertical Slice v1 Handoff — Election Day at Polling Unit 001

**Worktree:** `/home/favour-nwachukwu/Projects/election-wahala-vertical-slice`  
**Branch:** `feature/vertical-slice`  
**Base:** `main` (`736127e`) + approved local merges of `integration/interaction-dialogue` (`af8a956`), `feature/dialogue-layout` (`45651cf`), and `feature/human-characters` (`10864d9`)  
**Related Plan:** `docs/plans/vertical_slice_v1_plan.md`  
**Commit / Push Status:** Approved branch merges committed locally on `feature/vertical-slice`; all new vertical-slice implementation and documentation changes remain **unstaged and uncommitted** for owner review. No push or remote operation performed. `main` and all 5 existing worktrees are untouched.

---

## Changed & Added Files

### Modified Existing Files
- `project.godot`: Reverted `"device":16` input-event churn from merged branches back to clean key bindings; added `toggle_journal` (`J`); set `run/main_scene="res://scenes/world/election_day_slice.tscn"`.
- `player.gd`: Added `@export var respawn_marker_path`, `@export var respawn_position` (defaults to `(0, 1, 0)` for backwards compatibility with existing tests), and `@export var mouse_sensitivity`.
- `scripts/interaction/interaction_controller.gd`: Moved continuous `direct_space_state.intersect_ray` scanning from `_process` into `_physics_process`; added `@export var facing_bias` (defaults to `0.0` for full backwards compatibility; set to `0.25` in the vertical-slice scene).
- `scripts/dialogue/dialogue_library.gd`: Tightened `schema_version` float validation (`data.schema_version != float(SCHEMA_VERSION)`).

### Added Vertical-Slice Files
- **Core Story & State:** `scripts/story/game_state.gd`, `scripts/story/story_director.gd`, `scripts/story/incident_director.gd`
- **Audio & Subtitles:** `scripts/audio/slice_audio.gd`
- **NPCs:** `scripts/characters/slice_npc.gd`, `scenes/characters/slice_npc.tscn`
- **UI:** `scripts/ui/ballot_overlay.gd`, `scenes/ui/ballot_overlay.tscn`, `scripts/ui/slice_ui.gd`, `scenes/ui/slice_ui.tscn`
- **Main Playable Scene:** `scripts/world/election_day_slice.gd`, `scenes/world/election_day_slice.tscn`
- **Provisional Dialogue Data (`content_status: "proposed"`):** 24 files `data/dialogue/slice_*.json`
- **Export Configuration:** `export_presets.cfg` (Linux Desktop & Windows Desktop presets including `data/dialogue/*.json` and excluding `tests/*,docs/*`)
- **Automated Regression Suite:** `tests/slice/run_vertical_slice_checks.gd`
- **Documentation:** `docs/plans/vertical_slice_v1_plan.md`, `docs/handoffs/vertical_slice_v1.md`, `docs/research/relatable_election_stories.md`

---

## Public Contracts & Boundaries
- `DialoguePanel` Contract v1 (`open_conversation`, `close_conversation`, `is_conversation_open`, `conversation_opened`, `response_selected`, `conversation_closed`) is **unchanged**.
- `ElectionGameState` owns local story state and atomic versioned saves (`user://election_wahala_save_v1.json`, `save_version = 1`).
- `BallotOverlay` emits only `ballot_completed(did_vote: bool)` or `ballot_cancelled` — candidate selection is never stored or exposed.

---

## Automated Verification (Godot `4.7.2.stable.official.ed1daf0bf`, Headless)

| Check | Command | Result |
|---|---|---|
| Headless editor import | `--headless --editor --quit` | Passed (0 errors) |
| Main scene startup | `--headless --quit-after 30` | Passed (0 errors/warnings) |
| Vertical-slice E2E suite | `--headless --script res://tests/slice/run_vertical_slice_checks.gd` | **99 checks, 0 failures** |
| Dialogue suite (all 25 JSON files + fixtures) | `--headless --script res://tests/dialogue/run_dialogue_tests.gd` | **74 checks, 0 failures** |
| Interaction suite | `--headless --script res://tests/interaction/interaction_checks.gd` | **53 checks, 0 failures** |
| Combined integration suite | `--headless --script res://tests/integration/run_integration_checks.gd` | **315 checks, 0 failures** |
| Human character suite | `--headless --script res://tests/characters/run_character_checks.gd` | **52 checks, 0 failures** |

**Total automated checks passed: 593 / 593 (0 failures).**

---

## Known Limitations & Manual Checks Needed
1. **Windowed playtest required:** Headless checks cannot verify mouse-capture comfort, Iris Xe frame rate, UI spacing/readability, NPC placement around furniture, or procedural audio volume comfort.
2. **Cultural & narrative review required:** All 24 `slice_*.json` dialogue files are marked `content_status: "proposed"` and need owner review for authentic Nigerian English/Pidgin cadence and tone.
3. **Desktop export templates:** `~/.local/share/godot/export_templates/` is currently empty. Install Godot 4.7.2 export templates via **Editor → Manage Export Templates** before exporting `Linux Desktop` or `Windows Desktop` from `export_presets.cfg`.

### Suggested Owner Review & Commit Commands
```bash
cd /home/favour-nwachukwu/Projects/election-wahala-vertical-slice
git status
git diff
# Suggested commit message when ready:
# "feat: Implement playable Election Day vertical slice at Polling Unit 001"
```
