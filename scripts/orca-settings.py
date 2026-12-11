#!/usr/bin/env python3
"""Merge dotfiles Orca settings JSON into Orca's profile-state.db."""

from __future__ import annotations

import hashlib
import json
import sqlite3
import subprocess
import sys
import time
from pathlib import Path
from typing import Any

ORCA_APP_SUPPORT = Path.home() / "Library" / "Application Support" / "orca"


def resolve_db_path() -> Path:
    profile_id = "local-default"
    index_path = ORCA_APP_SUPPORT / "orca-profile-index.json"
    if index_path.is_file():
        try:
            active = json.loads(index_path.read_text(encoding="utf-8")).get("activeProfileId")
            if isinstance(active, str) and active:
                profile_id = active
        except (OSError, json.JSONDecodeError):
            pass
    return ORCA_APP_SUPPORT / "profiles" / profile_id / "profile-state.db"


def deep_merge(base: dict[str, Any], patch: dict[str, Any]) -> dict[str, Any]:
    merged = dict(base)
    for key, value in patch.items():
        if isinstance(value, dict) and isinstance(merged.get(key), dict):
            merged[key] = deep_merge(merged[key], value)
        else:
            merged[key] = value
    return merged


def is_orca_running() -> bool:
    return subprocess.run(["pgrep", "-x", "Orca"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0


def main() -> int:
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <settings.json>", file=sys.stderr)
        return 1

    settings_path = Path(sys.argv[1])
    db_path = resolve_db_path()
    if not db_path.is_file():
        print(f"Orca profile DB not found ({db_path}); skipping.", file=sys.stderr)
        return 0

    desired: dict[str, dict[str, Any]] = json.loads(settings_path.read_text(encoding="utf-8"))
    pending: dict[str, tuple[dict[str, Any], int]] = {}

    con = sqlite3.connect(f"file:{db_path}?mode=ro", uri=True)
    try:
        for domain, patch in desired.items():
            row = con.execute(
                "SELECT payload, revision FROM profile_state_documents WHERE domain = ?",
                (domain,),
            ).fetchone()
            if row is None:
                continue
            current = json.loads(row[0])
            merged = deep_merge(current, patch)
            if merged != current:
                pending[domain] = (merged, row[1])
    finally:
        con.close()

    if not pending:
        print(f"Orca settings already up to date ({db_path}).")
        return 0

    if is_orca_running():
        print("Orca is running; quit Orca and re-run 'make deploy-orca'.", file=sys.stderr)
        return 0

    now_ms = int(time.time() * 1000)
    with sqlite3.connect(str(db_path)) as con:
        for domain, (merged, rev) in pending.items():
            payload = json.dumps(merged, separators=(",", ":"), ensure_ascii=False)
            content_hash = hashlib.sha256(payload.encode("utf-8")).hexdigest()
            con.execute(
                "UPDATE profile_state_documents "
                "SET payload = ?, revision = ?, updated_at = ?, content_hash = ? "
                "WHERE domain = ?",
                (payload, rev + 1, now_ms, content_hash, domain),
            )

    domains = ", ".join(sorted(pending))
    print(f"Merged {settings_path} -> {db_path} ({domains})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
