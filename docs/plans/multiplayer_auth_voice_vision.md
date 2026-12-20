# Election Wahala — Multiplayer Architecture Vision (Real Players, Auth, Invites, Voice & Compact Comms)

**Owner:** Favour Chinemerem Nwachukwu  
**Captured:** 2026-12-20  
**Status:** Guiding Product Architecture for Multiplayer Phases

---

## 1. Real Human Players Only (Zero Mock Players in Live Multiplayer)
- Single-player story chapters (`Ch. 1–5`) use authored narrative characters to tell *The People's Story*.
- **Live Multiplayer Election Rooms** are strictly populated by **real signed-up human players** — no pre-existing mock citizens or fake accounts in live multiplayer sessions.
- **Character Customization** remains central: every player creates and customizes their own citizen avatar (name, skin tone, Ankara/Adire clothing, headwear, eyewear, build) tied to their real account profile.

## 2. Authentication & Friend Invites
- **Account Signup & Sign-In:** Real authentication service (email/handle + secure session token) so persistent identity, citizen appearance, room history, and role permissions belong to real player accounts rather than mock IDs.
- **Room Invites:** Players can create a room and share a **Room Invite Code / Link** (e.g., `WARD04-7K2P`) to invite friends directly into the same election room.
- **Server Authority:** All atomic actions (first-10 presidential slots, group leadership/role approvals, revocations, shared-task rewards, and strictly secret ballots) stay server-authoritative (`ElectionRoomAuthority` contract).

## 3. Live Voice Communication & Compact On-Screen Comms UI
- **Voice Chat:** Built-in player-to-player audio communication (Push-to-Talk `V`, Open Mic option, per-player Mute, and channel scopes such as Proximity / Group / Room) so players can debate, organize campaigns, and coordinate live.
- **Compact Competitive-Game Comms Typography (CoD / PUBG / League of Legends style):**
  - On-screen multiplayer communication text (live chat feed, voice speaker badge, invite toast, event log) uses a **smaller, crisp font size (`12px–13px`)** anchored cleanly in a corner with low-opacity backing.
  - Keeps the 3D world open and readable during active movement, campaigning, and town-hall conversations without bulky dialog panels blocking the viewport.
