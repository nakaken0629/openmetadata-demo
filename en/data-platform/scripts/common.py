"""Common utilities for the export file generation scripts."""

import csv
from datetime import timedelta, timezone
from pathlib import Path

# Random seed. Because it is fixed, the same files are generated no matter how many times you run it
SEED = 42
SOURCES_DIR = Path(__file__).resolve().parent.parent / "sources"
JST = timezone(timedelta(hours=9))


def read_csv(path):
    with path.open(newline="") as f:
        return list(csv.DictReader(f))


def write_csv(path, fieldnames, rows):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
