#!/usr/bin/env python3
"""Run db/analysis.sql locally on the data in ../data, with no Supabase account.

    python3 db/run_analysis.py

Loads trains, stations and runs into an in-memory SQLite database, runs every
query and writes db/RESULTS.md. Standard library only."""
import json
import re
import sqlite3
from pathlib import Path

DB = Path(__file__).resolve().parent
DATA = DB.parent / "data"
RUN_COLS = ["train_no", "run_date", "station_seq", "delay_min", "prev_station_delay_min",
            "day_of_week", "month", "section_congestion_idx", "preceding_train_delay_min",
            "weather_flag", "speed_restriction_km", "sched_arr_epoch", "actual_arr_epoch"]
STATION_COLS = ["seq", "code", "name", "km", "sched_arr", "sched_dep", "halt_min"]


def rows():
    """Return (trains, stations, runs) as lists of tuples."""
    raw = json.loads((DATA / "trains.json").read_text())
    trains = [(no, t["name"], t["type"]) for no, t in raw.items()]
    stations = [(no, *(s.get(c) for c in STATION_COLS)) for no, t in raw.items() for s in t["stations"]]
    runs = [tuple(r.get(c) for c in RUN_COLS) for r in json.loads((DATA / "runs.json").read_text())]
    return trains, stations, runs


def queries():
    text = (DB / "analysis.sql").read_text()
    return [q.strip() for q in re.split(r"(?=^-- Q\d+\.)", text, flags=re.M)[1:]]


def main():
    con = sqlite3.connect(":memory:")
    con.executescript(f"""
        CREATE TABLE trains (train_no TEXT PRIMARY KEY, name TEXT, type TEXT);
        CREATE TABLE stations (train_no TEXT, seq INTEGER, code TEXT, name TEXT, km INTEGER,
                               sched_arr TEXT, sched_dep TEXT, halt_min INTEGER,
                               PRIMARY KEY (train_no, seq));
        CREATE TABLE runs (id INTEGER PRIMARY KEY, {', '.join(RUN_COLS)});
        CREATE INDEX runs_idx ON runs (train_no, run_date, station_seq);""")
    trains, stations, runs = rows()
    con.executemany("INSERT INTO trains VALUES (?,?,?)", trains)
    con.executemany("INSERT INTO stations VALUES (?,?,?,?,?,?,?,?)", stations)
    con.executemany(f"INSERT INTO runs ({', '.join(RUN_COLS)}) VALUES ({','.join('?' * len(RUN_COLS))})", runs)

    out = ["# SQL analysis results\n", "Simulated data: these figures do not describe real trains.\n"]
    for q in queries():
        cur = con.execute(q)
        found = cur.fetchall()
        table = [[c[0] for c in cur.description], ["---"] * len(cur.description), *found]
        body = "\n".join("| " + " | ".join("" if v is None else str(v) for v in r) + " |" for r in table)
        out.append(f"## {q.splitlines()[0][3:]}\n\n{body if found else 'No rows.'}\n")
    (DB / "RESULTS.md").write_text("\n".join(out))
    print("\n".join(out))


if __name__ == "__main__":
    main()
