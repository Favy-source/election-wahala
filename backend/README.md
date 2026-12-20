# Election Wahala — Cloud Auth, Room Discovery, 37-State Collation & WebSocket Relay Backend

Zero-dependency Python 3 + SQLite + single-port HTTP/JSON + RFC 6455 WebSocket Relay service so friends across completely different home or mobile networks can sign up, create Invite-Only or Public rooms in any of Nigeria's **36 States + FCT Abuja**, play live together with 3D avatars + proximity VoIP, and collate anonymous secret ballots into the live **National 37-State Collation Board** (`GET /api/v1/collation/national`).

## Run Locally
```bash
python3 backend/server.py
```
Default URL: `http://127.0.0.1:8780` (Health: `/health`, National Collation: `/api/v1/collation/national`, WebSocket relay: `ws://127.0.0.1:8780/ws`).

## Deploy to the Cloud (1-Click Options)
- **Render (Blueprint Ready):** Go to `https://dashboard.render.com/blueprints`, connect `Favy-source/election-wahala`, and Render automatically reads [render.yaml](../render.yaml) + [Dockerfile](Dockerfile).
- **Railway:** Connect `Favy-source/election-wahala` on `https://railway.app` and set Dockerfile path to `backend/Dockerfile` (exposes `$PORT`, health check `/health`).
- **Fly.io:** Run `fly launch --copy-config && fly deploy` using [fly.toml](../fly.toml) (includes persistent `/data` volume for SQLite).

Once live, paste your HTTPS URL (e.g. `https://election-wahala-cloud.onrender.com`) into the **Cloud Server URL** field in the Multiplayer Election World lobby.

## Run Backend Automated Tests
```bash
python3 backend/test_backend.py
python3 tests/multiplayer/test_backend_national_collation.py
```
