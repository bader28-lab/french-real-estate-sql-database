"""Build the SQLite database from the five CSV tables in data/.

Usage:
    python scripts/build_database.py

Rows are inserted one table at a time, parents first. A row that breaks a constraint
(foreign key, CHECK, primary key) goes to LIGNE_REJETEE with the database error as the
reason, so the load never fails silently and never loses a row.
"""

import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
DB_PATH = ROOT / "dataimmo.db"

TABLES = [
    ("REGION", "region.csv", "reg_code"),
    ("DEPARTEMENT", "departement.csv", "dep_code"),
    ("COMMUNE", "commune.csv", "id_codedep_codecommune"),
    ("BIEN", "bien.csv", "id_bien"),
    ("VENTE", "vente.csv", "id_vente"),
]
TEXT_COLUMNS = {"reg_code": str, "dep_code": str, "id_codedep_codecommune": str, "code_postal": str}


def load_table(con, table, frame, key):
    """Insert every row; keep the refused ones with the reason. Returns the number of rejects."""
    columns = list(frame.columns)
    insert = f"INSERT INTO {table} ({', '.join(columns)}) VALUES ({', '.join('?' * len(columns))})"
    rejects = []
    for row in frame.astype(object).where(frame.notna(), None).itertuples(index=False):
        try:
            con.execute(insert, tuple(row))
        except sqlite3.IntegrityError as error:
            rejects.append((table, str(getattr(row, key)), str(error)))
    con.executemany("INSERT INTO LIGNE_REJETEE VALUES (?, ?, ?)", rejects)
    return len(rejects)


def main():
    DB_PATH.unlink(missing_ok=True)
    with sqlite3.connect(DB_PATH) as con:
        con.executescript((ROOT / "sql" / "01_schema.sql").read_text())
        con.execute("PRAGMA foreign_keys = ON")
        for table, file_name, key in TABLES:
            frame = pd.read_csv(DATA / file_name, dtype=TEXT_COLUMNS)
            for column in frame.select_dtypes("float").columns:
                if column != "valeur_fonciere":
                    frame[column] = frame[column].astype("Int64")
            rejected = load_table(con, table, frame, key)
            loaded = con.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
            assert loaded + rejected == len(frame), f"{table}: rows lost during the load"
            print(f"{table:<12} {len(frame):>7,} rows in the file, {loaded:>7,} loaded, {rejected:>3} rejected")
        assert not con.execute("PRAGMA foreign_key_check").fetchall()

    print(f"Database written to {DB_PATH.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
