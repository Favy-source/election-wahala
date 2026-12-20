#!/usr/bin/env python3
"""
Election Wahala — Cloud Auth, Online Room Discovery & Single-Port WebSocket Relay Backend.

Zero external dependencies (Python 3 standard library + SQLite + asyncio).
Serves BOTH the HTTP/JSON REST API and RFC 6455 WebSocket Relay (/ws) on a single
TCP port so it deploys cleanly to Render, Fly.io, Railway, Docker, or any VPS with
zero UDP port-forwarding required for players.
"""

import asyncio
import base64
import hashlib
import hmac
import json
import os
import re
import secrets
import sqlite3
import struct
import time
from typing import Any, Dict, List, Optional, Tuple

WS_MAGIC_GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
INVITE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
MAX_PRESIDENTIAL_SLOTS = 10
SESSION_TTL_SEC = 86400 * 7
DEFAULT_GROUP_ID = "peoples_tomorrow"

USERNAME_RE = re.compile(r"^[A-Za-z0-9_]{3,20}$")
EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")


def _hash_password(salt_hex: str, password: str) -> str:
    dk = hashlib.pbkdf2_hmac(
        "sha256",
        password.encode("utf-8"),
        bytes.fromhex(salt_hex),
        120_000,
    )
    return dk.hex()


def _generate_invite_code() -> str:
    chars = "".join(secrets.choice(INVITE_ALPHABET) for _ in range(6))
    return f"WD04-{chars[:4]}-{chars[4:]}"


class CloudStore:
    """SQLite-backed real player accounts, sessions, rooms, and friend invites (zero mock users)."""

    def __init__(self, db_path: str) -> None:
        self.db_path = db_path
        if db_path != ":memory:":
            parent = os.path.dirname(os.path.abspath(db_path))
            if parent:
                os.makedirs(parent, exist_ok=True)
        self.conn = sqlite3.connect(db_path, check_same_thread=False)
        self.conn.row_factory = sqlite3.Row
        self._init_schema()

    def _init_schema(self) -> None:
        self.conn.executescript(
            """
            CREATE TABLE IF NOT EXISTS accounts (
                account_id TEXT PRIMARY KEY,
                username TEXT NOT NULL,
                username_lower TEXT NOT NULL UNIQUE,
                email TEXT NOT NULL,
                email_lower TEXT NOT NULL UNIQUE,
                salt TEXT NOT NULL,
                password_hash TEXT NOT NULL,
                appearance_json TEXT NOT NULL DEFAULT '{}',
                created_at INTEGER NOT NULL
            );
            CREATE TABLE IF NOT EXISTS sessions (
                token TEXT PRIMARY KEY,
                account_id TEXT NOT NULL,
                issued_at INTEGER NOT NULL,
                expires_at INTEGER NOT NULL
            );
            CREATE TABLE IF NOT EXISTS rooms (
                room_id TEXT PRIMARY KEY,
                room_name TEXT NOT NULL,
                state_id TEXT NOT NULL DEFAULT 'lagos',
                host_account_id TEXT NOT NULL,
                host_username TEXT NOT NULL,
                invite_only INTEGER NOT NULL DEFAULT 1,
                max_players INTEGER NOT NULL DEFAULT 16,
                primary_invite_code TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                active INTEGER NOT NULL DEFAULT 1
            );
            CREATE TABLE IF NOT EXISTS invites (
                code TEXT PRIMARY KEY,
                room_id TEXT NOT NULL,
                created_by TEXT NOT NULL,
                target_handle TEXT NOT NULL DEFAULT '',
                max_uses INTEGER NOT NULL DEFAULT 8,
                uses INTEGER NOT NULL DEFAULT 0,
                redeemed_json TEXT NOT NULL DEFAULT '[]',
                revoked INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL
            );
            CREATE TABLE IF NOT EXISTS national_tallies (
                state_id TEXT NOT NULL,
                candidate_id TEXT NOT NULL,
                votes INTEGER NOT NULL DEFAULT 0,
                PRIMARY KEY (state_id, candidate_id)
            );
            """
        )
        # Safe additive migration for pre-v17 SQLite databases missing rooms.state_id
        cols = [r["name"] for r in self.conn.execute("PRAGMA table_info(rooms)").fetchall()]
        if "state_id" not in cols:
            self.conn.execute("ALTER TABLE rooms ADD COLUMN state_id TEXT NOT NULL DEFAULT 'lagos'")
        self.conn.commit()

    def close(self) -> None:
        self.conn.close()

    def record_national_ballot(self, state_id: str, candidate_id: str) -> None:
        """Atomically record an anonymous aggregated ballot into the 37-State National Collation."""
        clean_state = re.sub(r"[^a-z0-9_]", "", (state_id or "lagos").strip().lower()) or "lagos"
        clean_cand = candidate_id.strip()
        if clean_cand not in ("cand_pt", "cand_cgm", "cand_ftp"):
            return
        self.conn.execute(
            """
            INSERT INTO national_tallies (state_id, candidate_id, votes)
            VALUES (?, ?, 1)
            ON CONFLICT(state_id, candidate_id) DO UPDATE SET votes = votes + 1
            """,
            (clean_state, clean_cand),
        )
        self.conn.commit()

    def get_national_collation(self) -> Dict[str, Any]:
        """Return strictly anonymous per-state tallies across all reporting Nigerian states + FCT."""
        rows = self.conn.execute("SELECT state_id, candidate_id, votes FROM national_tallies").fetchall()
        state_tallies: Dict[str, Dict[str, int]] = {}
        party_totals: Dict[str, int] = {"cand_pt": 0, "cand_cgm": 0, "cand_ftp": 0}
        grand_total = 0
        for row in rows:
            sid = str(row["state_id"])
            cid = str(row["candidate_id"])
            votes = max(0, int(row["votes"]))
            if sid not in state_tallies:
                state_tallies[sid] = {"cand_pt": 0, "cand_cgm": 0, "cand_ftp": 0}
            if cid in state_tallies[sid]:
                state_tallies[sid][cid] += votes
                party_totals[cid] += votes
                grand_total += votes
        reporting_regions = sum(1 for st in state_tallies.values() if sum(st.values()) > 0)
        return {
            "state_tallies": state_tallies,
            "party_totals": party_totals,
            "grand_total_votes": grand_total,
            "reporting_regions": reporting_regions,
        }

    def sign_up(self, username: str, email: str, password: str, appearance: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
        u = username.strip()
        e = email.strip().lower()
        if not USERNAME_RE.match(u):
            return {"ok": False, "reason": "invalid_username", "message": "Username must be 3-20 letters, numbers, or underscores."}
        if not EMAIL_RE.match(e):
            return {"ok": False, "reason": "invalid_email", "message": "Please enter a valid email address."}
        if len(password) < 6:
            return {"ok": False, "reason": "weak_password", "message": "Password must be at least 6 characters."}

        cur = self.conn.cursor()
        if cur.execute("SELECT 1 FROM accounts WHERE username_lower = ?", (u.lower(),)).fetchone():
            return {"ok": False, "reason": "username_taken", "message": "That username is already registered."}
        if cur.execute("SELECT 1 FROM accounts WHERE email_lower = ?", (e,)).fetchone():
            return {"ok": False, "reason": "email_taken", "message": "That email is already registered."}

        account_id = f"usr_{secrets.token_hex(8)}"
        salt = secrets.token_hex(16)
        pw_hash = _hash_password(salt, password)
        app_dict = appearance if isinstance(appearance, dict) else {}
        now = int(time.time())
        cur.execute(
            """
            INSERT INTO accounts (account_id, username, username_lower, email, email_lower, salt, password_hash, appearance_json, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (account_id, u, u.lower(), e, e, salt, pw_hash, json.dumps(app_dict), now),
        )
        self.conn.commit()
        token = self._issue_session(account_id)
        return {
            "ok": True,
            "account_id": account_id,
            "username": u,
            "session_token": token,
            "appearance": app_dict,
        }

    def sign_in(self, identifier: str, password: str) -> Dict[str, Any]:
        ident = identifier.strip().lower()
        if not ident or not password:
            return {"ok": False, "reason": "missing_credentials", "message": "Enter username/email and password."}
        row = self.conn.execute(
            "SELECT * FROM accounts WHERE username_lower = ? OR email_lower = ?",
            (ident, ident),
        ).fetchone()
        if not row:
            return {"ok": False, "reason": "invalid_credentials", "message": "Invalid username/email or password."}
        candidate = _hash_password(row["salt"], password)
        if not hmac.compare_digest(row["password_hash"], candidate):
            return {"ok": False, "reason": "invalid_credentials", "message": "Invalid username/email or password."}
        token = self._issue_session(row["account_id"])
        return {
            "ok": True,
            "account_id": row["account_id"],
            "username": row["username"],
            "session_token": token,
            "appearance": json.loads(row["appearance_json"] or "{}"),
        }

    def validate_session(self, token: str) -> Dict[str, Any]:
        if not token:
            return {"ok": False, "reason": "invalid_session"}
        row = self.conn.execute(
            """
            SELECT s.expires_at, a.account_id, a.username, a.appearance_json
            FROM sessions s JOIN accounts a ON s.account_id = a.account_id
            WHERE s.token = ?
            """,
            (token,),
        ).fetchone()
        if not row:
            return {"ok": False, "reason": "invalid_session"}
        if int(time.time()) > int(row["expires_at"]):
            self.conn.execute("DELETE FROM sessions WHERE token = ?", (token,))
            self.conn.commit()
            return {"ok": False, "reason": "session_expired"}
        return {
            "ok": True,
            "account_id": row["account_id"],
            "username": row["username"],
            "appearance": json.loads(row["appearance_json"] or "{}"),
        }

    def update_appearance(self, account_id: str, appearance: Dict[str, Any]) -> Dict[str, Any]:
        self.conn.execute(
            "UPDATE accounts SET appearance_json = ? WHERE account_id = ?",
            (json.dumps(appearance), account_id),
        )
        self.conn.commit()
        return {"ok": True, "appearance": appearance}

    def create_room(self, host_account_id: str, host_username: str, room_name: str, invite_only: bool = True, max_players: int = 16, state_id: str = "lagos") -> Dict[str, Any]:
        room_id = f"room_{secrets.token_hex(4)}"
        clean_state = re.sub(r"[^a-z0-9_]", "", (state_id or "lagos").strip().lower()) or "lagos"
        clean_name = (room_name.strip() or f"{host_username}'s {clean_state.upper()} Room")[:48]
        code = _generate_invite_code()
        now = int(time.time())
        self.conn.execute(
            """
            INSERT INTO rooms (room_id, room_name, state_id, host_account_id, host_username, invite_only, max_players, primary_invite_code, created_at, active)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
            """,
            (room_id, clean_name, clean_state, host_account_id, host_username, 1 if invite_only else 0, max(2, min(32, max_players)), code, now),
        )
        self.conn.execute(
            """
            INSERT INTO invites (code, room_id, created_by, target_handle, max_uses, uses, redeemed_json, revoked, created_at)
            VALUES (?, ?, ?, '', 16, 0, '[]', 0, ?)
            """,
            (code, room_id, host_account_id, now),
        )
        self.conn.commit()
        return {
            "ok": True,
            "room_id": room_id,
            "room_name": clean_name,
            "state_id": clean_state,
            "host_username": host_username,
            "invite_only": invite_only,
            "max_players": max(2, min(32, max_players)),
            "invite_code": code,
        }

    def create_invite(self, room_id: str, creator_account_id: str, max_uses: int = 4, target_handle: str = "") -> Dict[str, Any]:
        room = self.conn.execute("SELECT * FROM rooms WHERE room_id = ? AND active = 1", (room_id,)).fetchone()
        if not room:
            return {"ok": False, "reason": "room_not_found"}
        code = _generate_invite_code()
        now = int(time.time())
        self.conn.execute(
            """
            INSERT INTO invites (code, room_id, created_by, target_handle, max_uses, uses, redeemed_json, revoked, created_at)
            VALUES (?, ?, ?, ?, ?, 0, '[]', 0, ?)
            """,
            (code, room_id, creator_account_id, target_handle.strip(), max(1, max_uses), now),
        )
        self.conn.commit()
        return {"ok": True, "code": code, "room_id": room_id, "max_uses": max(1, max_uses)}

    def revoke_invite(self, room_id: str, requester_account_id: str, code: str) -> Dict[str, Any]:
        clean = code.strip().upper()
        inv = self.conn.execute("SELECT * FROM invites WHERE code = ? AND room_id = ?", (clean, room_id)).fetchone()
        if not inv:
            return {"ok": False, "reason": "invite_invalid"}
        room = self.conn.execute("SELECT host_account_id FROM rooms WHERE room_id = ?", (room_id,)).fetchone()
        if not room or (requester_account_id != room["host_account_id"] and requester_account_id != inv["created_by"]):
            return {"ok": False, "reason": "unauthorized"}
        self.conn.execute("UPDATE invites SET revoked = 1 WHERE code = ?", (clean,))
        self.conn.commit()
        return {"ok": True, "code": clean}

    def list_public_rooms(self) -> List[Dict[str, Any]]:
        rows = self.conn.execute(
            "SELECT * FROM rooms WHERE active = 1 AND invite_only = 0 ORDER BY created_at DESC LIMIT 30"
        ).fetchall()
        return [
            {
                "room_id": r["room_id"],
                "room_name": r["room_name"],
                "state_id": r["state_id"] or "lagos",
                "host_username": r["host_username"],
                "invite_only": False,
                "max_players": r["max_players"],
                "invite_code": r["primary_invite_code"],
            }
            for r in rows
        ]

    def resolve_and_validate_admission(self, room_id: str, invite_code: str, joiner_account_id: str, joiner_username: str) -> Dict[str, Any]:
        clean_code = invite_code.strip().upper()
        room = None
        inv = None
        if clean_code:
            inv = self.conn.execute("SELECT * FROM invites WHERE code = ?", (clean_code,)).fetchone()
            if inv:
                room = self.conn.execute("SELECT * FROM rooms WHERE room_id = ? AND active = 1", (inv["room_id"],)).fetchone()
        if room is None and room_id:
            room = self.conn.execute("SELECT * FROM rooms WHERE room_id = ? AND active = 1", (room_id,)).fetchone()
        if room is None:
            return {"ok": False, "reason": "invite_invalid", "message": "Room or invite code not found."}

        room_state = room["state_id"] or "lagos"
        if joiner_account_id == room["host_account_id"]:
            return {"ok": True, "room_id": room["room_id"], "room_name": room["room_name"], "state_id": room_state, "invite_only": bool(room["invite_only"]), "invite_code": room["primary_invite_code"]}

        if not bool(room["invite_only"]):
            return {"ok": True, "room_id": room["room_id"], "room_name": room["room_name"], "state_id": room_state, "invite_only": False, "invite_code": room["primary_invite_code"]}

        if inv is None or inv["room_id"] != room["room_id"]:
            return {"ok": False, "reason": "invite_required", "message": "This room is invite-only. Enter a valid friend invite code."}
        if bool(inv["revoked"]):
            return {"ok": False, "reason": "invite_revoked", "message": "That invite code has been revoked."}
        redeemed: List[str] = json.loads(inv["redeemed_json"] or "[]")
        if joiner_account_id not in redeemed:
            if int(inv["uses"]) >= int(inv["max_uses"]):
                return {"ok": False, "reason": "invite_exhausted", "message": "That invite code has reached its max uses."}
            target = (inv["target_handle"] or "").strip().lower()
            if target and joiner_username.strip().lower() != target:
                return {"ok": False, "reason": "invite_target_mismatch", "message": "This invite was issued for another friend."}
            redeemed.append(joiner_account_id)
            self.conn.execute(
                "UPDATE invites SET uses = ?, redeemed_json = ? WHERE code = ?",
                (int(inv["uses"]) + 1, json.dumps(redeemed), inv["code"]),
            )
            self.conn.commit()
        return {
            "ok": True,
            "room_id": room["room_id"],
            "room_name": room["room_name"],
            "state_id": room_state,
            "invite_only": True,
            "invite_code": inv["code"],
        }

    def _issue_session(self, account_id: str) -> str:
        token = f"ses_{secrets.token_hex(24)}"
        now = int(time.time())
        self.conn.execute(
            "INSERT INTO sessions (token, account_id, issued_at, expires_at) VALUES (?, ?, ?, ?)",
            (token, account_id, now, now + SESSION_TTL_SEC),
        )
        self.conn.commit()
        return token


class OnlineRoomAuthority:
    """Authoritative server-side room model matching ElectionRoomAuthority contract."""

    def __init__(self, room_id: str, room_name: str, invite_only: bool, invite_code: str, state_id: str = "lagos") -> None:
        self.room_id = room_id
        self.room_name = room_name
        self.state_id = state_id or "lagos"
        self.invite_only = invite_only
        self.invite_code = invite_code
        self.accounts: Dict[str, Dict[str, Any]] = {}
        self.presidential_slots: List[str] = []
        self.groups: Dict[str, Dict[str, Any]] = {}
        self.applications: Dict[str, Dict[str, Any]] = {}
        self.audit_log: List[Dict[str, Any]] = []
        self.voted_accounts: Dict[str, bool] = {}
        self.ballot_idempotency: Dict[str, Dict[str, Any]] = {}
        self.ballot_tallies: Dict[str, int] = {}
        self.task_idempotency: Dict[str, bool] = {}
        self.next_app_seq = 1
        self.positions: Dict[str, Dict[str, Any]] = {}
        self.appearances: Dict[str, Dict[str, Any]] = {}
        self.vehicle_state: Dict[str, Any] = {
            "pos": [24.0, 0.0, 4.0],
            "yaw": -1.5707963,
            "driver_id": "",
            "driver_name": "",
            "passengers": [],
        }

    def register_or_reconnect(self, account_id: str, display_name: str, appearance: Dict[str, Any]) -> Dict[str, Any]:
        reconnected = account_id in self.accounts
        if not reconnected:
            self.accounts[account_id] = {
                "account_id": account_id,
                "display_name": display_name,
                "connected": True,
                "cash_naira": 3000,
                "completed_tasks": [],
            }
        else:
            self.accounts[account_id]["display_name"] = display_name
            self.accounts[account_id]["connected"] = True
        if appearance:
            self.appearances[account_id] = dict(appearance)
        return {"ok": True, "reconnected": reconnected}

    def handle_command(self, account_id: str, cmd: Dict[str, Any]) -> Dict[str, Any]:
        action = str(cmd.get("cmd", ""))
        if action == "reserve_slot":
            if account_id not in self.accounts:
                return {"ok": False, "reason": "unknown_account"}
            if account_id in self.presidential_slots:
                return {"ok": False, "reason": "already_reserved", "slot_number": self.presidential_slots.index(account_id) + 1}
            if len(self.presidential_slots) >= MAX_PRESIDENTIAL_SLOTS:
                return {"ok": False, "reason": "slots_full", "claimed": len(self.presidential_slots)}
            self.presidential_slots.append(account_id)
            slot_num = len(self.presidential_slots)
            self._audit(account_id, account_id, "reserve_presidential_slot", f"slot_{slot_num}")
            return {"ok": True, "slot_number": slot_num, "claimed": slot_num}

        if action == "create_group":
            gid = str(cmd.get("group_id", DEFAULT_GROUP_ID))
            if gid in self.groups:
                return {"ok": False, "reason": "group_exists"}
            self.groups[gid] = {"leader_id": account_id, "members": {account_id: "leader"}}
            self._audit(account_id, gid, "create_group", "leader")
            return {"ok": True, "group_id": gid}

        if action == "apply_role":
            gid = str(cmd.get("group_id", DEFAULT_GROUP_ID))
            role = str(cmd.get("role", "campaign_manager"))
            if gid not in self.groups:
                return {"ok": False, "reason": "invalid_target"}
            app_id = f"app_{self.next_app_seq}"
            self.next_app_seq += 1
            self.applications[app_id] = {"id": app_id, "account_id": account_id, "group_id": gid, "role": role, "status": "submitted"}
            return {"ok": True, "application_id": app_id}

        if action == "review_role":
            app_id = str(cmd.get("application_id", ""))
            approve = bool(cmd.get("approve", False))
            app = self.applications.get(app_id)
            if not app:
                return {"ok": False, "reason": "unknown_application"}
            grp = self.groups.get(app["group_id"])
            if not grp or grp["leader_id"] != account_id:
                self._audit(account_id, app["account_id"], "unauthorized_role_review_denied", app["role"])
                return {"ok": False, "reason": "unauthorized"}
            if app["status"] != "submitted":
                return {"ok": False, "reason": "already_reviewed"}
            app["status"] = "accepted" if approve else "declined"
            if approve:
                grp["members"][app["account_id"]] = app["role"]
                self._audit(account_id, app["account_id"], "role_assigned", f"{app['group_id']}:{app['role']}")
            else:
                self._audit(account_id, app["account_id"], "role_declined", f"{app['group_id']}:{app['role']}")
            return {"ok": True, "status": app["status"]}

        if action == "revoke_role":
            gid = str(cmd.get("group_id", DEFAULT_GROUP_ID))
            target = str(cmd.get("target_account_id", ""))
            grp = self.groups.get(gid)
            if not grp or grp["leader_id"] != account_id:
                return {"ok": False, "reason": "unauthorized"}
            if target == account_id:
                return {"ok": False, "reason": "cannot_revoke_self_leader"}
            old = grp["members"].pop(target, "")
            if not old:
                return {"ok": False, "reason": "not_a_member"}
            self._audit(account_id, target, "role_revoked", f"{gid}:{old}")
            return {"ok": True, "revoked_role": old}

        if action == "complete_task":
            gid = str(cmd.get("group_id", DEFAULT_GROUP_ID))
            tid = str(cmd.get("task_id", "town_hall"))
            idem = str(cmd.get("idempotency_key", ""))
            grp = self.groups.get(gid)
            if not grp or account_id not in grp["members"]:
                return {"ok": False, "reason": "not_a_member"}
            if idem in self.task_idempotency:
                return {"ok": True, "duplicate": True, "cash_naira": self.accounts[account_id]["cash_naira"]}
            self.task_idempotency[idem] = True
            self.accounts[account_id]["cash_naira"] += 500
            self.accounts[account_id]["completed_tasks"].append(tid)
            self._audit(account_id, gid, "shared_task_completed", f"{tid}:+500")
            return {"ok": True, "duplicate": False, "cash_naira": self.accounts[account_id]["cash_naira"]}

        if action == "submit_ballot":
            cid = str(cmd.get("candidate_id", "")).strip()
            idem = str(cmd.get("idempotency_key", "")).strip()
            if not cid or not idem:
                return {"ok": False, "reason": "invalid_request"}
            if idem in self.ballot_idempotency:
                prior = dict(self.ballot_idempotency[idem])
                prior["replayed_ack"] = True
                return prior
            if account_id in self.voted_accounts:
                return {"ok": False, "reason": "already_voted"}
            self.voted_accounts[account_id] = True
            self.ballot_tallies[cid] = self.ballot_tallies.get(cid, 0) + 1
            ack = {"ok": True, "replayed_ack": False, "receipt": "ballot_accepted_unit_001"}
            self.ballot_idempotency[idem] = ack
            return ack

        if action == "inspect_ballot":
            return {"ok": False, "reason": "ballot_secrecy_enforced"}

        return {"ok": False, "reason": "unknown_cmd"}

    def public_snapshot(self) -> Dict[str, Any]:
        accounts_pub = []
        for aid, acc in self.accounts.items():
            roles = {gid: g["members"][aid] for gid, g in self.groups.items() if aid in g["members"]}
            accounts_pub.append(
                {
                    "account_id": aid,
                    "display_name": acc["display_name"],
                    "cash_naira": acc["cash_naira"],
                    "has_presidential_slot": aid in self.presidential_slots,
                    "presidential_slots_claimed": len(self.presidential_slots),
                    "presidential_slots_max": MAX_PRESIDENTIAL_SLOTS,
                    "has_voted": aid in self.voted_accounts,
                    "roles": roles,
                }
            )
        pending_apps = []
        for app in self.applications.values():
            if app["status"] == "submitted":
                disp = self.accounts.get(app["account_id"], {}).get("display_name", app["account_id"])
                pending_apps.append(
                    {
                        "id": app["id"],
                        "account_id": app["account_id"],
                        "display_name": disp,
                        "group_id": app["group_id"],
                        "role": app["role"],
                    }
                )
        grp_info: Dict[str, Any] = {"exists": False}
        if DEFAULT_GROUP_ID in self.groups:
            g = self.groups[DEFAULT_GROUP_ID]
            grp_info = {
                "exists": True,
                "group_id": DEFAULT_GROUP_ID,
                "leader_id": g["leader_id"],
                "leader_name": self.accounts.get(g["leader_id"], {}).get("display_name", "Leader"),
                "members": dict(g["members"]),
            }
        return {
            "room_id": self.room_id,
            "room_name": self.room_name,
            "state_id": self.state_id,
            "invite_code": self.invite_code,
            "invite_only": self.invite_only,
            "accounts": accounts_pub,
            "presidential_slots": list(self.presidential_slots),
            "presidential_slots_max": MAX_PRESIDENTIAL_SLOTS,
            "group": grp_info,
            "pending_applications": pending_apps,
            "tally": dict(self.ballot_tallies),
            "audit_log": list(self.audit_log[-8:]),
        }

    def _audit(self, actor: str, target: str, action: str, detail: str) -> None:
        self.audit_log.append({"actor": actor, "target": target, "action": action, "detail": detail})


# ------------------------------------------------------------------------------
# Minimal RFC 6455 WebSocket Frame Framing (Text Frames for JSON Relay)
# ------------------------------------------------------------------------------

def _encode_ws_frame(opcode: int, payload: bytes) -> bytes:
    header = bytearray([0x80 | opcode])
    length = len(payload)
    if length < 126:
        header.append(length)
    elif length < 65536:
        header.append(126)
        header.extend(struct.pack("!H", length))
    else:
        header.append(127)
        header.extend(struct.pack("!Q", length))
    return bytes(header) + payload


async def _read_ws_frame(reader: asyncio.StreamReader) -> Optional[Tuple[int, bytes]]:
    try:
        hdr = await reader.readexactly(2)
    except (asyncio.IncompleteReadError, ConnectionError):
        return None
    b1, b2 = hdr[0], hdr[1]
    opcode = b1 & 0x0F
    masked = bool(b2 & 0x80)
    length = b2 & 0x7F
    try:
        if length == 126:
            length = struct.unpack("!H", await reader.readexactly(2))[0]
        elif length == 127:
            length = struct.unpack("!Q", await reader.readexactly(8))[0]
        if length > 2_000_000:
            return None
        mask_key = await reader.readexactly(4) if masked else b""
        data = await reader.readexactly(length)
    except (asyncio.IncompleteReadError, ConnectionError):
        return None
    if masked:
        data = bytes(b ^ mask_key[i % 4] for i, b in enumerate(data))
    return opcode, data


class CloudElectionServer:
    """Single-port HTTP/JSON + RFC 6455 WebSocket Relay server."""

    def __init__(self, host: str = "0.0.0.0", port: int = 8780, db_path: str = "backend/election_wahala_cloud.db") -> None:
        self.host = host
        self.port = port
        self.store = CloudStore(db_path)
        self.rooms: Dict[str, OnlineRoomAuthority] = {}
        self.ws_clients: Dict[str, Dict[str, asyncio.StreamWriter]] = {}  # room_id -> { account_id -> writer }
        self._server: Optional[asyncio.AbstractServer] = None

    async def start(self) -> None:
        self._server = await asyncio.start_server(self._handle_connection, self.host, self.port)

    async def stop(self) -> None:
        if self._server is not None:
            self._server.close()
            await self._server.wait_closed()
        for room_clients in list(self.ws_clients.values()):
            for writer in list(room_clients.values()):
                writer.close()
        self.ws_clients.clear()
        self.store.close()

    def _get_or_create_room_authority(self, room_id: str, room_name: str, invite_only: bool, invite_code: str, state_id: str = "lagos") -> OnlineRoomAuthority:
        if room_id not in self.rooms:
            self.rooms[room_id] = OnlineRoomAuthority(room_id, room_name, invite_only, invite_code, state_id)
            self.ws_clients[room_id] = {}
        return self.rooms[room_id]

    async def _handle_connection(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
        try:
            req_line_raw = await asyncio.wait_for(reader.readline(), timeout=15.0)
            if not req_line_raw:
                writer.close()
                return
            req_line = req_line_raw.decode("utf-8", errors="replace").strip()
            parts = req_line.split(" ")
            if len(parts) < 2:
                writer.close()
                return
            method, path = parts[0].upper(), parts[1]

            headers: Dict[str, str] = {}
            while True:
                line_raw = await reader.readline()
                if not line_raw or line_raw in (b"\r\n", b"\n"):
                    break
                line = line_raw.decode("utf-8", errors="replace").strip()
                if ":" in line:
                    k, v = line.split(":", 1)
                    headers[k.strip().lower()] = v.strip()

            # Check for RFC 6455 WebSocket upgrade on /ws
            if headers.get("upgrade", "").lower() == "websocket" and path.startswith("/ws"):
                await self._handle_websocket(reader, writer, headers)
                return

            content_len = int(headers.get("content-length", "0") or "0")
            body_bytes = await reader.readexactly(content_len) if content_len > 0 else b""
            status, payload = self._route_http(method, path, headers, body_bytes)
            await self._send_http_json(writer, status, payload)
        except Exception:
            try:
                await self._send_http_json(writer, 500, {"ok": False, "reason": "server_error"})
            except Exception:
                pass
        finally:
            try:
                if not writer.is_closing():
                    writer.close()
            except Exception:
                pass

    def _route_http(self, method: str, path: str, headers: Dict[str, str], body_bytes: bytes) -> Tuple[int, Dict[str, Any]]:
        if method == "OPTIONS":
            return 200, {"ok": True}

        clean_path = path.split("?", 1)[0]
        body: Dict[str, Any] = {}
        if body_bytes:
            try:
                parsed = json.loads(body_bytes.decode("utf-8"))
                if isinstance(parsed, dict):
                    body = parsed
            except json.JSONDecodeError:
                return 400, {"ok": False, "reason": "invalid_json"}

        host_hdr = headers.get("host", f"127.0.0.1:{self.port}")
        ws_scheme = "wss" if headers.get("x-forwarded-proto", "").lower() == "https" else "ws"
        relay_ws_url = f"{ws_scheme}://{host_hdr}/ws"

        auth_hdr = headers.get("authorization", "")
        bearer = auth_hdr[7:].strip() if auth_hdr.lower().startswith("bearer ") else ""

        if method == "GET" and clean_path == "/health":
            return 200, {
                "ok": True,
                "service": "election-wahala-cloud",
                "active_rooms": len(self.rooms),
                "online_players": sum(len(c) for c in self.ws_clients.values()),
            }

        if method == "POST" and clean_path == "/api/v1/auth/signup":
            res = self.store.sign_up(
                str(body.get("username", "")),
                str(body.get("email", "")),
                str(body.get("password", "")),
                body.get("appearance") if isinstance(body.get("appearance"), dict) else {},
            )
            return (200 if res.get("ok") else 400), res

        if method == "POST" and clean_path == "/api/v1/auth/login":
            res = self.store.sign_in(
                str(body.get("identifier", body.get("username", ""))),
                str(body.get("password", "")),
            )
            return (200 if res.get("ok") else 401), res

        if method == "GET" and clean_path == "/api/v1/auth/me":
            sess = self.store.validate_session(bearer)
            return (200 if sess.get("ok") else 401), sess

        if method == "PATCH" and clean_path == "/api/v1/auth/appearance":
            sess = self.store.validate_session(bearer)
            if not sess.get("ok"):
                return 401, sess
            app = body.get("appearance") if isinstance(body.get("appearance"), dict) else {}
            return 200, self.store.update_appearance(sess["account_id"], app)

        if method == "GET" and clean_path == "/api/v1/collation/national":
            coll = self.store.get_national_collation()
            coll["ok"] = True
            coll["active_rooms"] = len(self.rooms)
            return 200, coll

        if method == "GET" and clean_path == "/api/v1/rooms":
            rooms = self.store.list_public_rooms()
            for r in rooms:
                rid = r["room_id"]
                r["online_players"] = len(self.ws_clients.get(rid, {}))
                r["relay_ws_url"] = relay_ws_url
            return 200, {"ok": True, "rooms": rooms}

        if method == "POST" and clean_path == "/api/v1/rooms":
            sess = self.store.validate_session(bearer)
            if not sess.get("ok"):
                return 401, sess
            res = self.store.create_room(
                sess["account_id"],
                sess["username"],
                str(body.get("room_name", "")),
                bool(body.get("invite_only", True)),
                int(body.get("max_players", 16)),
                str(body.get("state_id", "lagos")),
            )
            if res.get("ok"):
                self._get_or_create_room_authority(res["room_id"], res["room_name"], res["invite_only"], res["invite_code"], res.get("state_id", "lagos"))
                res["relay_ws_url"] = relay_ws_url
            return (200 if res.get("ok") else 400), res

        if method == "POST" and clean_path == "/api/v1/rooms/resolve":
            sess = self.store.validate_session(bearer)
            if not sess.get("ok"):
                return 401, sess
            res = self.store.resolve_and_validate_admission(
                str(body.get("room_id", "")),
                str(body.get("invite_code", "")),
                sess["account_id"],
                sess["username"],
            )
            if res.get("ok"):
                self._get_or_create_room_authority(res["room_id"], res["room_name"], res["invite_only"], res["invite_code"], res.get("state_id", "lagos"))
                res["relay_ws_url"] = relay_ws_url
            return (200 if res.get("ok") else 403), res

        m_inv = re.match(r"^/api/v1/rooms/([^/]+)/invites$", clean_path)
        if method == "POST" and m_inv:
            sess = self.store.validate_session(bearer)
            if not sess.get("ok"):
                return 401, sess
            res = self.store.create_invite(
                m_inv.group(1),
                sess["account_id"],
                int(body.get("max_uses", 4)),
                str(body.get("target_handle", "")),
            )
            return (200 if res.get("ok") else 400), res

        m_rev = re.match(r"^/api/v1/rooms/([^/]+)/invites/([^/]+)$", clean_path)
        if method == "DELETE" and m_rev:
            sess = self.store.validate_session(bearer)
            if not sess.get("ok"):
                return 401, sess
            res = self.store.revoke_invite(m_rev.group(1), sess["account_id"], m_rev.group(2))
            return (200 if res.get("ok") else 403), res

        return 404, {"ok": False, "reason": "not_found"}

    async def _send_http_json(self, writer: asyncio.StreamWriter, status: int, data: Dict[str, Any]) -> None:
        raw = json.dumps(data).encode("utf-8")
        reason = {200: "OK", 400: "Bad Request", 401: "Unauthorized", 403: "Forbidden", 404: "Not Found", 500: "Server Error"}.get(status, "OK")
        resp = (
            f"HTTP/1.1 {status} {reason}\r\n"
            f"Content-Type: application/json\r\n"
            f"Content-Length: {len(raw)}\r\n"
            f"Access-Control-Allow-Origin: *\r\n"
            f"Access-Control-Allow-Headers: Content-Type, Authorization\r\n"
            f"Access-Control-Allow-Methods: GET, POST, PATCH, DELETE, OPTIONS\r\n"
            f"Connection: close\r\n\r\n"
        ).encode("utf-8") + raw
        writer.write(resp)
        await writer.drain()

    async def _handle_websocket(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter, headers: Dict[str, str]) -> None:
        ws_key = headers.get("sec-websocket-key", "")
        if not ws_key:
            writer.close()
            return
        accept = base64.b64encode(hashlib.sha1((ws_key + WS_MAGIC_GUID).encode("utf-8")).digest()).decode("utf-8")
        handshake = (
            "HTTP/1.1 101 Switching Protocols\r\n"
            "Upgrade: websocket\r\n"
            "Connection: Upgrade\r\n"
            f"Sec-WebSocket-Accept: {accept}\r\n\r\n"
        ).encode("utf-8")
        writer.write(handshake)
        await writer.drain()

        joined_room_id: Optional[str] = None
        joined_aid: Optional[str] = None
        joined_name: str = "Citizen"

        try:
            while True:
                frame = await _read_ws_frame(reader)
                if frame is None:
                    break
                opcode, payload = frame
                if opcode == 0x8:  # Close
                    break
                if opcode == 0x9:  # Ping -> Pong
                    writer.write(_encode_ws_frame(0xA, payload))
                    await writer.drain()
                    continue
                if opcode != 0x1:  # Text JSON frame
                    continue

                try:
                    msg = json.loads(payload.decode("utf-8"))
                except Exception:
                    continue
                if not isinstance(msg, dict):
                    continue

                action = str(msg.get("cmd", ""))
                if action == "ws_join":
                    sess = self.store.validate_session(str(msg.get("session_token", "")))
                    if not sess.get("ok"):
                        await self._ws_send(writer, {"type": "auth_join_result", "ok": False, "reason": "invalid_session", "message": "Sign in to join an online room."})
                        break
                    adm = self.store.resolve_and_validate_admission(
                        str(msg.get("room_id", "")),
                        str(msg.get("invite_code", "")),
                        sess["account_id"],
                        sess["username"],
                    )
                    if not adm.get("ok"):
                        await self._ws_send(writer, {"type": "auth_join_result", "ok": False, "reason": adm.get("reason", "denied"), "message": adm.get("message", "Access denied.")})
                        break
                    joined_room_id = adm["room_id"]
                    joined_aid = sess["account_id"]
                    joined_name = sess["username"]
                    app = msg.get("appearance") if isinstance(msg.get("appearance"), dict) and msg.get("appearance") else sess.get("appearance", {})
                    if app:
                        self.store.update_appearance(joined_aid, app)
                    room = self._get_or_create_room_authority(joined_room_id, adm["room_name"], adm["invite_only"], adm["invite_code"], adm.get("state_id", "lagos"))
                    room.register_or_reconnect(joined_aid, joined_name, app)
                    pos = msg.get("pos", [0.0, 1.0, 24.0])
                    yaw = float(msg.get("yaw", 0.0))
                    room.positions[joined_aid] = {"pos": pos, "yaw": yaw}
                    self.ws_clients.setdefault(joined_room_id, {})[joined_aid] = writer

                    await self._ws_send(
                        writer,
                        {
                            "type": "auth_join_result",
                            "ok": True,
                            "account_id": joined_aid,
                            "username": joined_name,
                            "room_id": joined_room_id,
                            "state_id": room.state_id,
                            "invite_code": adm["invite_code"],
                            "appearance": app,
                        },
                    )
                    # Share existing players' avatars + appearances with newcomer
                    for other_aid, other_acc in room.accounts.items():
                        if other_aid == joined_aid or other_aid not in self.ws_clients.get(joined_room_id, {}):
                            continue
                        pinfo = room.positions.get(other_aid, {"pos": [0.0, 1.0, 9.5], "yaw": 0.0})
                        await self._ws_send(
                            writer,
                            {
                                "type": "avatar_update",
                                "account_id": other_aid,
                                "display_name": other_acc["display_name"],
                                "pos": pinfo["pos"],
                                "yaw": pinfo["yaw"],
                                "appearance": room.appearances.get(other_aid, {}),
                            },
                        )
                    # Notify other players of newcomer's avatar + appearance
                    await self._ws_broadcast(
                        joined_room_id,
                        {
                            "type": "avatar_update",
                            "account_id": joined_aid,
                            "display_name": joined_name,
                            "pos": pos,
                            "yaw": yaw,
                            "appearance": app,
                        },
                        exclude_aid=joined_aid,
                    )
                    await self._ws_broadcast(joined_room_id, {"type": "room_state", "state": room.public_snapshot()})
                    await self._ws_send(writer, {"type": "vehicle_state", "vehicle": room.vehicle_state})
                    continue

                if not joined_room_id or not joined_aid:
                    continue
                room = self.rooms.get(joined_room_id)
                if room is None:
                    continue

                if action == "avatar":
                    pos = msg.get("pos", [0.0, 1.0, 9.5])
                    yaw = float(msg.get("yaw", 0.0))
                    room.positions[joined_aid] = {"pos": pos, "yaw": yaw}
                    await self._ws_broadcast(
                        joined_room_id,
                        {"type": "avatar_update", "account_id": joined_aid, "display_name": joined_name, "pos": pos, "yaw": yaw},
                        exclude_aid=joined_aid,
                    )
                elif action == "appearance":
                    app = msg.get("appearance") if isinstance(msg.get("appearance"), dict) else {}
                    room.appearances[joined_aid] = dict(app)
                    self.store.update_appearance(joined_aid, app)
                    await self._ws_broadcast(
                        joined_room_id,
                        {"type": "appearance_update", "account_id": joined_aid, "appearance": app},
                        exclude_aid=joined_aid,
                    )
                elif action == "chat":
                    text = str(msg.get("text", "")).strip()[:140]
                    if text:
                        await self._ws_broadcast(joined_room_id, {"type": "chat_msg", "sender": joined_name, "text": text})
                elif action == "world_rally":
                    speech = str(msg.get("speech", "")).strip()[:140] or "Stand together for a peaceful, transparent election!"
                    await self._ws_broadcast(
                        joined_room_id,
                        {
                            "type": "world_rally",
                            "account_id": joined_aid,
                            "sender": joined_name,
                            "speech": speech,
                            "state_id": room.state_id,
                        },
                    )
                elif action == "vehicle_enter":
                    role = "passenger"
                    if not room.vehicle_state["driver_id"] or room.vehicle_state["driver_id"] == joined_aid:
                        room.vehicle_state["driver_id"] = joined_aid
                        room.vehicle_state["driver_name"] = joined_name
                        role = "driver"
                    else:
                        if joined_aid not in room.vehicle_state["passengers"]:
                            room.vehicle_state["passengers"].append(joined_aid)
                    await self._ws_broadcast(joined_room_id, {"type": "vehicle_state", "vehicle": room.vehicle_state, "actor": joined_aid, "role": role})
                elif action == "vehicle_exit":
                    if room.vehicle_state["driver_id"] == joined_aid:
                        room.vehicle_state["driver_id"] = ""
                        room.vehicle_state["driver_name"] = ""
                    if joined_aid in room.vehicle_state["passengers"]:
                        room.vehicle_state["passengers"].remove(joined_aid)
                    await self._ws_broadcast(joined_room_id, {"type": "vehicle_state", "vehicle": room.vehicle_state, "actor": joined_aid})
                elif action == "vehicle_update":
                    if room.vehicle_state["driver_id"] == joined_aid:
                        pos = msg.get("pos")
                        if isinstance(pos, list) and len(pos) >= 3:
                            room.vehicle_state["pos"] = pos
                        room.vehicle_state["yaw"] = float(msg.get("yaw", room.vehicle_state["yaw"]))
                        await self._ws_broadcast(joined_room_id, {"type": "vehicle_state", "vehicle": room.vehicle_state}, exclude_aid=joined_aid)
                elif action == "vehicle_horn":
                    await self._ws_broadcast(joined_room_id, {"type": "vehicle_horn", "sender": joined_name})
                elif action == "voice":
                    pcm_b64 = str(msg.get("pcm_b64", ""))
                    if pcm_b64:
                        await self._ws_broadcast(
                            joined_room_id,
                            {
                                "type": "voice_frame",
                                "account_id": joined_aid,
                                "sender": joined_name,
                                "pcm_b64": pcm_b64,
                                "channel": int(msg.get("channel", 0)),
                                "pos": msg.get("pos", [0.0, 1.0, 9.5]),
                            },
                            exclude_aid=joined_aid,
                        )
                else:
                    res = room.handle_command(joined_aid, msg)
                    if action == "submit_ballot" and res.get("ok") and not res.get("replayed_ack"):
                        self.store.record_national_ballot(room.state_id, str(msg.get("candidate_id", "")))
                    await self._ws_send(writer, {"type": "action_result", "cmd": action, "result": res})
                    await self._ws_broadcast(joined_room_id, {"type": "room_state", "state": room.public_snapshot()})
        finally:
            if joined_room_id and joined_aid:
                peers = self.ws_clients.get(joined_room_id, {})
                if peers.get(joined_aid) is writer:
                    peers.pop(joined_aid, None)
                room_ref = self.rooms.get(joined_room_id)
                if room_ref is not None:
                    if room_ref.vehicle_state.get("driver_id") == joined_aid:
                        room_ref.vehicle_state["driver_id"] = ""
                        room_ref.vehicle_state["driver_name"] = ""
                    if joined_aid in room_ref.vehicle_state.get("passengers", []):
                        room_ref.vehicle_state["passengers"].remove(joined_aid)

    async def _ws_send(self, writer: asyncio.StreamWriter, data: Dict[str, Any]) -> None:
        if writer.is_closing():
            return
        frame = _encode_ws_frame(0x1, json.dumps(data).encode("utf-8"))
        writer.write(frame)
        await writer.drain()

    async def _ws_broadcast(self, room_id: str, data: Dict[str, Any], exclude_aid: Optional[str] = None) -> None:
        peers = self.ws_clients.get(room_id, {})
        frame = _encode_ws_frame(0x1, json.dumps(data).encode("utf-8"))
        for aid, w in list(peers.items()):
            if aid == exclude_aid or w.is_closing():
                continue
            try:
                w.write(frame)
                await w.drain()
            except Exception:
                peers.pop(aid, None)


async def _main() -> None:
    host = os.environ.get("EW_HOST", "0.0.0.0")
    port = int(os.environ.get("PORT", os.environ.get("EW_PORT", "8780")))
    db_path = os.environ.get("EW_DB_PATH", "backend/election_wahala_cloud.db")
    srv = CloudElectionServer(host=host, port=port, db_path=db_path)
    await srv.start()
    print(f"Election Wahala Cloud Backend listening on http://{host}:{port} (WebSocket relay: ws://{host}:{port}/ws)", flush=True)
    try:
        while True:
            await asyncio.sleep(3600)
    except (KeyboardInterrupt, asyncio.CancelledError):
        pass
    finally:
        await srv.stop()


if __name__ == "__main__":
    asyncio.run(_main())
