"""Download nflverse Parquet files and load them into FANTASY.RAW.

Idempotent: each run replaces the rows for the seasons it loads,
inside one transaction, so reruns never duplicate data.

Usage:  python ingest/load_nflverse.py --season 2026
"""
import argparse
import pathlib
import tempfile
import urllib.request

from sf import connect

BASE = "https://github.com/nflverse/nflverse-data/releases/download"

# table name -> (release path, is it split by season?)
DATASETS = {
    "player_week":  ("stats_player/stats_player_week_{season}.parquet", True),
    "snap_counts":  ("snap_counts/snap_counts_{season}.parquet", True),
    "injuries":     ("injuries/injuries_{season}.parquet", True),
    "schedules":    ("schedules/games.parquet", False),
    "players":      ("players/players.parquet", False),
}


def download(url: str, dest: pathlib.Path) -> pathlib.Path:
    print(f"  downloading {url}")
    urllib.request.urlretrieve(url, dest)
    return dest


def load_table(cur, table: str, local_file: pathlib.Path, season: int | None):
    stage_path = f"@nflverse_stage/{table}/"
    # 1. Upload the file to the internal stage (overwrites the same name)
    cur.execute(f"REMOVE {stage_path}")
    cur.execute(
        f"PUT 'file://{local_file.as_posix()}' {stage_path} "
        "AUTO_COMPRESS = FALSE OVERWRITE = TRUE"
    )
    # 2. Create the table from the file's own schema the first time
    cur.execute(f"""
        CREATE TABLE IF NOT EXISTS {table}
        USING TEMPLATE (
          SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                   'COLUMN_NAME', UPPER(COLUMN_NAME),
                   'TYPE', TYPE, 'NULLABLE', TRUE))
                 WITHIN GROUP (ORDER BY ORDER_ID)
          FROM TABLE(INFER_SCHEMA(LOCATION => '{stage_path}',
                                  FILE_FORMAT => 'ff_parquet'))
        )
    """)
    cur.execute(f"ALTER TABLE {table} SET ENABLE_SCHEMA_EVOLUTION = TRUE")
    # 3. Replace this season's rows (or the whole table) atomically
    cur.execute("BEGIN")
    if season is None:
        cur.execute(f"DELETE FROM {table}")
    else:
        cur.execute(f"DELETE FROM {table} WHERE season = %s", (season,))
    cur.execute(f"""
        COPY INTO {table}
        FROM {stage_path}
        FILE_FORMAT = (FORMAT_NAME = 'ff_parquet')
        MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE
        FORCE = TRUE
    """)
    cur.execute("COMMIT")
    cur.execute(f"SELECT COUNT(*) FROM {table}")
    print(f"  {table}: {cur.fetchone()[0]:,} rows")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--season", type=int, nargs="+", default=[2026])
    args = parser.parse_args()

    conn = connect()
    cur = conn.cursor()
    with tempfile.TemporaryDirectory() as tmp:
        tmp = pathlib.Path(tmp)
        for table, (path, by_season) in DATASETS.items():
            seasons = args.season if by_season else [None]
            for season in seasons:
                url = f"{BASE}/{path.format(season=season)}"
                f = download(url, tmp / f"{table}_{season or 'all'}.parquet")
                load_table(cur, table, f, season)
    conn.close()


if __name__ == "__main__":
    main()
