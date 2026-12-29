#!/usr/bin/env python3
"""
E-Commerce Sales & Customer Analytics — SQLite runner.

Builds database.db from schema.sql + seed_data.sql, then executes every
query in queries.sql and prints formatted results to the terminal.
"""

import os
import sqlite3

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DB_PATH = os.path.join(BASE_DIR, "database.db")
SCHEMA_PATH = os.path.join(BASE_DIR, "schema.sql")
SEED_PATH = os.path.join(BASE_DIR, "seed_data.sql")
QUERIES_PATH = os.path.join(BASE_DIR, "queries.sql")


def read_file(path):
    with open(path, "r", encoding="utf-8") as f:
        return f.read()


def build_database(conn):
    """Create tables and load seed data."""
    schema_sql = read_file(SCHEMA_PATH)
    seed_sql = read_file(SEED_PATH)
    conn.executescript(schema_sql)
    conn.executescript(seed_sql)
    conn.commit()


def split_queries(sql_text):
    """Split a .sql file into individual statements, ignoring comments/blank lines."""
    statements = []
    current = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("--"):
            continue
        current.append(line)
        if stripped.rstrip().endswith(";"):
            statements.append("\n".join(current).strip())
            current = []
    if current and current[0].strip():
        leftover = "\n".join(current).strip()
        if leftover:
            statements.append(leftover)
    return statements


def print_results(title, columns, rows):
    """Print a query result set as a clean ASCII table."""
    print(f"\n{'=' * 70}")
    print(f"  {title}")
    print(f"{'=' * 70}")

    if not rows:
        print("  (no results)")
        return

    # Column widths: at least the header length, expanded to fit data
    widths = [len(str(col)) for col in columns]
    for row in rows:
        for i, val in enumerate(row):
            widths[i] = max(widths[i], len(str(val)))

    def fmt_row(values):
        return "  " + " | ".join(str(v).ljust(widths[i]) for i, v in enumerate(values))

    separator = "-+-".join("-" * w for w in widths)
    print(fmt_row(columns))
    print("  " + separator)
    for row in rows:
        print(fmt_row(row))
    print(f"  ({len(rows)} row{'s' if len(rows) != 1 else ''})")


def main():
    # Remove existing database for a clean rebuild
    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)

    conn = sqlite3.connect(DB_PATH)
    try:
        build_database(conn)
        print(f"Database built at {DB_PATH}")

        sql_text = read_file(QUERIES_PATH)
        statements = split_queries(sql_text)

        for idx, stmt in enumerate(statements, 1):
            # Extract the query title from the leading comment block, if present
            title = f"Query {idx}"
            cur = conn.cursor()
            cur.execute(stmt)
            columns = [desc[0] for desc in cur.description] if cur.description else []
            rows = cur.fetchall()
            print_results(title, columns, rows)
    finally:
        conn.close()


if __name__ == "__main__":
    main()
