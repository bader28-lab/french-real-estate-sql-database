"""Run every query of the sql/ files and write the results as Markdown in results/.

Usage:
    python scripts/run_queries.py
"""

import re
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "dataimmo.db"
QUERY_FILES = ["02_business_questions.sql", "03_data_quality_checks.sql", "04_going_further.sql"]
MAX_ROWS = 20


def split_queries(sql):
    """Yield (title, statement) pairs. A query starts at a comment like '/* Q1.' or '/* GF2.'."""
    blocks = re.split(r"\n(?=/\* (?:Q|DQ|GF)\d+\.)", sql)
    for block in blocks:
        match = re.match(r"/\* ((?:Q|DQ|GF)\d+\.[^\n]*?)(?: \*/)?\n", block)
        if match:
            yield match.group(1).strip(), block


def to_markdown(columns, rows):
    def fmt(value):
        if value is None:
            return ""
        if isinstance(value, float):
            return f"{value:,.2f}".rstrip("0").rstrip(".")
        return str(value)

    lines = ["| " + " | ".join(columns) + " |", "|" + "---|" * len(columns)]
    lines += ["| " + " | ".join(fmt(v) for v in row) + " |" for row in rows[:MAX_ROWS]]
    if len(rows) > MAX_ROWS:
        lines.append(f"\n*{len(rows)} rows, first {MAX_ROWS} shown.*")
    if not rows:
        lines.append("\n*No rows: the check passes.*")
    return "\n".join(lines)


def main():
    (ROOT / "results").mkdir(exist_ok=True)
    with sqlite3.connect(DB_PATH) as con:
        for name in QUERY_FILES:
            sections = [f"# Results of `sql/{name}`\n", "Computed on the DVF extract of the first half of 2020 provided by OpenClassrooms.\n"]
            for title, statement in split_queries((ROOT / "sql" / name).read_text()):
                cursor = con.execute(statement)
                columns = [d[0] for d in cursor.description]
                sections.append(f"## {title}\n\n{to_markdown(columns, cursor.fetchall())}\n")
            out = ROOT / "results" / name.replace(".sql", ".md")
            out.write_text("\n".join(sections))
            print(f"{out.relative_to(ROOT)}: {len(sections) - 2} queries")


if __name__ == "__main__":
    main()
