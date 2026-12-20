# Vertical Slice v37 — Release Packaging, Cloud Deploy Blueprints, Desktop Export & Full Branch Reconciliation

## Goal
Reconcile all feature branches cleanly into `main`, push unified `main` to GitHub (`origin/main`), prepare 1-click Cloud Backend deployment configs (`render.yaml`, `fly.toml`, `backend/Dockerfile`), and export standalone Linux & Windows desktop executables of **Election Wahala: The People's Story** (Chapters 1–5 + All 36 States + FCT Abuja `37 / 37` Playgrounds + Cloud/LAN Multiplayer + Interactive World Activities + National 37-State Results Collation Board).

## Execution Steps
1. **Cloud Deploy Blueprints & Export Hygiene:**
   - Added `render.yaml` (1-click Render Blueprint with `/health` check) and `fly.toml` (Fly.io persistent-volume config) targeting `backend/Dockerfile`.
   - Updated `.gitignore` to ignore `builds/` and `__pycache__/`, and updated `export_presets.cfg` to exclude `backend/*` and `builds/*` from desktop builds.
2. **Pre-Merge Release Verification:**
   - Run `python3 backend/test_backend.py` and `python3 tests/multiplayer/test_backend_national_collation.py`.
   - Run Godot test suites (`run_v35_all_37_nigeria_complete_checks.gd`, `run_v36_national_collation_checks.gd`, `run_v18_world_activities_checks.gd`, `run_dialogue_tests.gd`).
3. **Branch Reconciliation & GitHub Push:**
   - Verified 0 unmerged commits & 0 dirty files across all 6 other worktrees/branches (`main`, `feature/dialogue`, `feature/interaction`, `integration/interaction-dialogue`, `feature/dialogue-layout`, `feature/human-characters`).
   - Commit `v5–v37` on `feature/vertical-slice`, fast-forward merge into `main` in `/home/favour-nwachukwu/Projects/election-wahala`, remove merged feature worktrees & delete merged local feature branches, and push `main` to `origin/main`.
4. **Standalone Desktop Export (Linux & Windows):**
   - Install Godot `4.7.2.stable` export templates and export `builds/linux/ElectionWahala.x86_64` and `builds/windows/ElectionWahala.exe` from unified `main`.

## Verification Log
- `python3 backend/test_backend.py`: **26 / 26 passed, 0 failures**.
- `python3 tests/multiplayer/test_backend_national_collation.py`: **8 / 8 passed, 0 failures**.
- `tests/slice/run_v35_all_37_nigeria_complete_checks.gd`: **73 / 73 passed, 0 failures** (`37 / 37` live across all 6 zones).
- `tests/multiplayer/run_v36_national_collation_checks.gd`: **19 / 19 passed, 0 failures**.
- `tests/multiplayer/run_v18_world_activities_checks.gd`: **23 / 23 passed, 0 failures**.
- `tests/multiplayer/run_all_live_states_wiring_audit.gd`: **716 / 716 passed, 0 failures** across all 37 live states.
- `tests/dialogue/run_dialogue_tests.gd`: **210 / 210 passed, 0 failures**.
- All 6 feature branches verified to have 0 unmerged commits & clean worktrees prior to fast-forward merge into `main`.
