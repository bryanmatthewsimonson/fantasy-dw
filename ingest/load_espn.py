"""Snapshot your ESPN league into FANTASY.RAW.ESPN_LEAGUE_SNAPSHOT.

Each run appends one row per ESPN "view" as raw JSON (VARIANT), so
you keep a full history of rosters, lineups and matchups over time.

Usage:  python ingest/load_espn.py
"""
import json
import os

import requests

from sf import connect

SEASON = 2026
LEAGUE_ID = os.environ["ESPN_LEAGUE_ID"]
URL = (
    "https://lm-api-reads.fantasy.espn.com/apis/v3/games/ffl"
    f"/seasons/{SEASON}/segments/0/leagues/{LEAGUE_ID}"
)
VIEWS = ["mSettings", "mTeam", "mRoster", "mMatchupScore"]


def fetch(view: str) -> dict:
    cookies = {"espn_s2": os.environ["ESPN_S2"], "SWID": os.environ["ESPN_SWID"]}
    r = requests.get(URL, params={"view": view}, cookies=cookies, timeout=30)
    r.raise_for_status()
    if not r.headers.get("content-type", "").startswith("application/json"):
        raise RuntimeError("ESPN returned HTML: refresh espn_s2 and SWID cookies")
    return r.json()


def main():
    conn = connect()
    cur = conn.cursor()
    cur.execute("""
        CREATE TABLE IF NOT EXISTS espn_league_snapshot (
            loaded_at      TIMESTAMP_TZ DEFAULT CURRENT_TIMESTAMP(),
            season         INTEGER,
            scoring_period INTEGER,
            view_name      STRING,
            payload        VARIANT
        )
    """)
    for view in VIEWS:
        data = fetch(view)
        cur.execute(
            "INSERT INTO espn_league_snapshot (season, scoring_period, view_name, payload) "
            "SELECT %s, %s, %s, PARSE_JSON(%s)",
            (SEASON, data.get("scoringPeriodId"), view, json.dumps(data)),
        )
        print(f"  {view}: scoring period {data.get('scoringPeriodId')}")
    conn.close()


if __name__ == "__main__":
    main()
