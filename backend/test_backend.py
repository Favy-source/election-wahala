#!/usr/bin/env python3
"""Automated verification suite for backend/server.py (HTTP Auth, Room Discovery, Invites & Live WS Relay)."""

import asyncio
import base64
import json
import os
import secrets
import struct
import sys
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from server import CloudElectionServer, _encode_ws_frame, _read_ws_frame

checks = 0
failures = 0


def check(cond: bool, label: str) -> None:
    global checks, failures
    checks += 1
    if not cond:
        failures += 1
        print(f"FAIL: {label}")


def http_json(url: str, method: str = "GET", payload=None, token: str = ""):
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=5) as resp:
            return resp.status, json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read().decode("utf-8"))


async def ws_connect(host: str, port: int):
    reader, writer = await asyncio.open_connection(host, port)
    key = base64.b64encode(secrets.token_bytes(16)).decode("utf-8")
    req = (
        f"GET /ws HTTP/1.1\r\n"
        f"Host: {host}:{port}\r\n"
        f"Upgrade: websocket\r\n"
        f"Connection: Upgrade\r\n"
        f"Sec-WebSocket-Key: {key}\r\n"
        f"Sec-WebSocket-Version: 13\r\n\r\n"
    ).encode("utf-8")
    writer.write(req)
    await writer.drain()
    status_line = (await reader.readline()).decode("utf-8")
    check("101" in status_line, "WebSocket handshake returns 101 Switching Protocols")
    while True:
        line = await reader.readline()
        if line in (b"\r\n", b"\n", b""):
            break
    return reader, writer


async def ws_send_masked_json(writer: asyncio.StreamWriter, obj: dict) -> None:
    payload = json.dumps(obj).encode("utf-8")
    mask = secrets.token_bytes(4)
    header = bytearray([0x81])
    length = len(payload)
    if length < 126:
        header.append(0x80 | length)
    elif length < 65536:
        header.append(0x80 | 126)
        header.extend(struct.pack("!H", length))
    else:
        header.append(0x80 | 127)
        header.extend(struct.pack("!Q", length))
    masked = bytes(b ^ mask[i % 4] for i, b in enumerate(payload))
    writer.write(bytes(header) + mask + masked)
    await writer.drain()


async def run_tests() -> None:
    port = 18785
    srv = CloudElectionServer(host="127.0.0.1", port=port, db_path=":memory:")
    await srv.start()
    base = f"http://127.0.0.1:{port}"

    try:
        # 1. Health & zero mock accounts
        st, body = await asyncio.to_thread(http_json, f"{base}/health")
        check(st == 200 and body.get("ok"), "Cloud backend /health returns 200 OK")

        # 2. Real Signup & Login (PBKDF2-HMAC-SHA256)
        st, reg1 = await asyncio.to_thread(
            http_json,
            f"{base}/api/v1/auth/signup",
            "POST",
            {"username": "favour_cloud", "email": "favour@lagos.org", "password": "StrongPass1!", "appearance": {"outfit": "green_heritage", "headwear": "gele"}},
        )
        check(st == 200 and reg1.get("ok"), "Host cloud signup succeeds")
        tok1 = reg1["session_token"]

        st, dup = await asyncio.to_thread(
            http_json,
            f"{base}/api/v1/auth/signup",
            "POST",
            {"username": "FAVOUR_CLOUD", "email": "other@lagos.org", "password": "StrongPass1!"},
        )
        check(st == 400 and dup.get("reason") == "username_taken", "Duplicate cloud username rejected")

        st, reg2 = await asyncio.to_thread(
            http_json,
            f"{base}/api/v1/auth/signup",
            "POST",
            {"username": "chidi_cloud", "email": "chidi@lagos.org", "password": "FriendPass1!", "appearance": {"outfit": "ankara_maroon", "headwear": "fila"}},
        )
        check(st == 200 and reg2.get("ok"), "Friend cloud signup succeeds")
        tok2 = reg2["session_token"]

        # 3. Create Public Room -> Discoverable via GET /api/v1/rooms
        st, pub_room = await asyncio.to_thread(
            http_json,
            f"{base}/api/v1/rooms",
            "POST",
            {"room_name": "Lagos Open Civic Square", "invite_only": False},
            tok1,
        )
        check(st == 200 and pub_room.get("ok"), "Create public discoverable room succeeds")
        st, listing = await asyncio.to_thread(http_json, f"{base}/api/v1/rooms")
        check(st == 200 and len(listing.get("rooms", [])) == 1, "Public room appears in /api/v1/rooms discovery")

        # 4. Create Invite-Only Room -> Hidden from public list, resolved via Invite Code
        st, priv_room = await asyncio.to_thread(
            http_json,
            f"{base}/api/v1/rooms",
            "POST",
            {"room_name": "Ward 04 Friends Only", "invite_only": True},
            tok1,
        )
        check(st == 200 and priv_room.get("invite_code", "").startswith("WD04-"), "Invite-only room returns WD04 invite code")
        priv_code = priv_room["invite_code"]
        priv_id = priv_room["room_id"]

        st, listing2 = await asyncio.to_thread(http_json, f"{base}/api/v1/rooms")
        check(len(listing2.get("rooms", [])) == 1, "Invite-only room stays hidden from public discovery")

        st, bad_res = await asyncio.to_thread(
            http_json, f"{base}/api/v1/rooms/resolve", "POST", {"room_id": priv_id, "invite_code": ""}, tok2
        )
        check(st == 403 and bad_res.get("reason") == "invite_required", "Friend blocked from Invite-Only room without code")

        st, ok_res = await asyncio.to_thread(
            http_json, f"{base}/api/v1/rooms/resolve", "POST", {"invite_code": priv_code}, tok2
        )
        check(st == 200 and ok_res.get("room_id") == priv_id and "/ws" in ok_res.get("relay_ws_url", ""), "Valid invite code resolves room & WebSocket relay URL")

        # 5. Live 2-Client RFC 6455 WebSocket Relay: Join, Avatar Sync, Chat, Proximity Voice, Slot Claim & Secret Ballot!
        r1, w1 = await ws_connect("127.0.0.1", port)
        r2, w2 = await ws_connect("127.0.0.1", port)

        await ws_send_masked_json(w1, {"cmd": "ws_join", "session_token": tok1, "room_id": priv_id, "invite_code": priv_code, "pos": [0, 1, 9]})
        _, f1 = await _read_ws_frame(r1)
        j1 = json.loads(f1.decode("utf-8"))
        check(j1.get("type") == "auth_join_result" and j1.get("ok"), "Host joins room over WebSocket relay")
        await _read_ws_frame(r1)  # initial room_state
        await _read_ws_frame(r1)  # initial vehicle_state

        await ws_send_masked_json(w2, {"cmd": "ws_join", "session_token": tok2, "invite_code": priv_code, "pos": [3, 1, 9]})
        _, f2 = await _read_ws_frame(r2)
        j2 = json.loads(f2.decode("utf-8"))
        check(j2.get("type") == "auth_join_result" and j2.get("ok"), "Friend joins room over WebSocket relay via Invite Code")

        # Drain newcomer avatar + room_state + initial vehicle_state on guest
        got_host_avatar_on_guest = False
        for _ in range(3):
            _, pkt_raw = await _read_ws_frame(r2)
            pkt = json.loads(pkt_raw.decode("utf-8"))
            if pkt.get("type") == "avatar_update" and pkt.get("appearance", {}).get("headwear") == "gele":
                got_host_avatar_on_guest = True
        check(got_host_avatar_on_guest, "Guest receives Host custom avatar appearance over WebSocket relay")

        for _ in range(2):
            await _read_ws_frame(r1)

        # Chat + Voice PCM relay across WebSocket
        await ws_send_masked_json(w2, {"cmd": "chat", "text": "Connected from Abuja over cloud relay!"})
        _, c_raw = await _read_ws_frame(r1)
        c_msg = json.loads(c_raw.decode("utf-8"))
        check(c_msg.get("type") == "chat_msg" and "Abuja" in c_msg.get("text", ""), "Live cloud chat relays between real players")
        await _read_ws_frame(r2)

        await ws_send_masked_json(w2, {"cmd": "voice", "pcm_b64": base64.b64encode(b"\x01\x02\x03\x04").decode("ascii"), "channel": 0, "pos": [3, 1, 9]})
        _, v_raw = await _read_ws_frame(r1)
        v_msg = json.loads(v_raw.decode("utf-8"))
        check(v_msg.get("type") == "voice_frame" and v_msg.get("sender") == "chidi_cloud", "Live proximity VoIP PCM frame relays across WebSocket")

        # Secret ballot secrecy enforced on Cloud Server
        await ws_send_masked_json(w1, {"cmd": "submit_ballot", "candidate_id": "cand_pt", "idempotency_key": "cloud_bal_1"})
        _, b_raw = await _read_ws_frame(r1)
        b_msg = json.loads(b_raw.decode("utf-8"))
        check(b_msg.get("result", {}).get("ok") and "candidate_id" not in b_msg.get("result", {}), "Cloud secret ballot returns generic receipt")
        await _read_ws_frame(r1)  # room_state broadcast
        await _read_ws_frame(r2)  # room_state broadcast

        await ws_send_masked_json(w1, {"cmd": "inspect_ballot", "target_account_id": reg2["account_id"]})
        _, s_raw = await _read_ws_frame(r1)
        s_msg = json.loads(s_raw.decode("utf-8"))
        check(s_msg.get("result", {}).get("reason") == "ballot_secrecy_enforced", "Cloud server enforces ballot secrecy")
        await _read_ws_frame(r1)  # room_state broadcast
        await _read_ws_frame(r2)  # room_state broadcast

        # v18 Interactive World Activities over Cloud WebSocket (Civic Rally + Shared Drivable Bus!)
        await ws_send_masked_json(w2, {"cmd": "world_rally", "speech": "Unite for a peaceful Abuja election!"})
        _, r_raw = await _read_ws_frame(r1)
        r_msg = json.loads(r_raw.decode("utf-8"))
        check(r_msg.get("type") == "world_rally" and "Abuja" in r_msg.get("speech", ""), "Cloud WS relays live Civic Square Rally speeches")
        await _read_ws_frame(r2)

        await ws_send_masked_json(w1, {"cmd": "vehicle_enter"})
        _, ve1_raw = await _read_ws_frame(r1)
        ve1 = json.loads(ve1_raw.decode("utf-8"))
        check(ve1.get("type") == "vehicle_state" and ve1.get("vehicle", {}).get("driver_id") == reg1["account_id"], "Cloud WS assigns first player as shared bus Driver")
        await _read_ws_frame(r2)

        await ws_send_masked_json(w2, {"cmd": "vehicle_enter"})
        _, ve2_raw = await _read_ws_frame(r2)
        ve2 = json.loads(ve2_raw.decode("utf-8"))
        check(reg2["account_id"] in ve2.get("vehicle", {}).get("passengers", []), "Cloud WS boards second friend as shared bus Passenger")
        await _read_ws_frame(r1)

        await ws_send_masked_json(w1, {"cmd": "vehicle_update", "pos": [10.0, 0.0, 5.0], "yaw": 0.4})
        _, vu_raw = await _read_ws_frame(r2)
        vu = json.loads(vu_raw.decode("utf-8"))
        check(vu.get("type") == "vehicle_state" and vu.get("vehicle", {}).get("pos") == [10.0, 0.0, 5.0], "Cloud WS syncs shared bus transform to passengers & peers")

        await ws_send_masked_json(w1, {"cmd": "vehicle_horn"})
        _, vh_raw = await _read_ws_frame(r2)
        vh = json.loads(vh_raw.decode("utf-8"))
        check(vh.get("type") == "vehicle_horn" and vh.get("sender") == "favour_cloud", "Cloud WS relays shared bus horn to friends")
        await _read_ws_frame(r1)

        # Multi-State Arena Room Creation & Discovery (v17)
        st_k, kano_room = await asyncio.to_thread(
            http_json,
            f"{base}/api/v1/rooms",
            "POST",
            {"room_name": "Kano Kurmi Live", "invite_only": False, "state_id": "kano"},
            tok1,
        )
        check(st_k == 200 and kano_room.get("state_id") == "kano", "Cloud room creation persists custom state_id (kano)")
        st_l2, pub2 = await asyncio.to_thread(http_json, f"{base}/api/v1/rooms")
        check(st_l2 == 200 and any(r.get("room_id") == kano_room["room_id"] and r.get("state_id") == "kano" for r in pub2.get("rooms", [])), "Public room discovery reports each room's state_id")

        w1.close()
        w2.close()
    finally:
        await srv.stop()

    print(f"Cloud backend checks: {checks} checks, {failures} failures.")
    sys.exit(0 if failures == 0 else 1)


if __name__ == "__main__":
    asyncio.run(run_tests())
