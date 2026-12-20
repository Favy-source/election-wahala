#!/usr/bin/env python3
"""Automated test for v36 National 37-State Collation inside backend/server.py."""

import asyncio
import json
import os
import sys
import tempfile
import urllib.request

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "backend")))
from server import CloudStore, CloudElectionServer  # noqa: E402


async def run_tests() -> None:
    with tempfile.TemporaryDirectory() as td:
        db_path = os.path.join(td, "collation_test.db")
        store = CloudStore(db_path)

        # 1. Verify store-level anonymous multi-state collation & invalid candidate rejection
        store.record_national_ballot("lagos", "cand_pt")
        store.record_national_ballot("lagos", "cand_pt")
        store.record_national_ballot("lagos", "cand_cgm")
        store.record_national_ballot("fct_abuja", "cand_pt")
        store.record_national_ballot("kano", "cand_cgm")
        store.record_national_ballot("yobe", "cand_ftp")
        store.record_national_ballot("yobe", "invalid_cand")  # must be ignored

        c = store.get_national_collation()
        assert c["reporting_regions"] == 4, f"Expected 4 regions, got {c['reporting_regions']}"
        assert c["grand_total_votes"] == 6, f"Expected 6 votes, got {c['grand_total_votes']}"
        assert c["state_tallies"]["lagos"] == {"cand_pt": 2, "cand_cgm": 1, "cand_ftp": 0}
        assert c["state_tallies"]["yobe"] == {"cand_pt": 0, "cand_cgm": 0, "cand_ftp": 1}
        assert c["party_totals"] == {"cand_pt": 3, "cand_cgm": 2, "cand_ftp": 1}
        store.close()

        # 2. Verify live HTTP endpoint GET /api/v1/collation/national + ballot secrecy
        srv = CloudElectionServer("127.0.0.1", 18793, db_path)
        await srv.start()
        try:
            def _get():
                with urllib.request.urlopen("http://127.0.0.1:18793/api/v1/collation/national", timeout=4) as resp:
                    return json.loads(resp.read().decode("utf-8"))

            payload = await asyncio.to_thread(_get)
            assert payload["ok"] is True
            assert payload["reporting_regions"] == 4
            assert payload["grand_total_votes"] == 6
            assert "account_id" not in json.dumps(payload), "Ballot secrecy violated: account_id leaked!"
            assert "username" not in json.dumps(payload), "Ballot secrecy violated: username leaked!"
        finally:
            await srv.stop()

    print("v36 Cloud Backend National Collation tests: all 8 assertions passed, 0 failures.")


if __name__ == "__main__":
    asyncio.run(run_tests())
