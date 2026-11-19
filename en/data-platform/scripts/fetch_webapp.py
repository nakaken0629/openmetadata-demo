"""Prepares the export files of the web app.

Saves the seeds of dbt-labs/jaffle_shop (Apache License 2.0) to sources/webapp/ with the file names changed.
The source commit is fixed, so the same files are always fetched. Files that already exist are not fetched again.

    python scripts/fetch_webapp.py
"""

import urllib.request

from common import SOURCES_DIR

JAFFLE_SHOP_COMMIT = "fd7bfacae4f497ff044a6a0275268676bf1b64c3"
BASE_URL = f"https://raw.githubusercontent.com/dbt-labs/jaffle_shop/{JAFFLE_SHOP_COMMIT}/seeds"

# jaffle_shop seed file name -> export file name
FILES = {
    "raw_customers.csv": "customers.csv",
    "raw_orders.csv": "orders.csv",
    "raw_payments.csv": "payments.csv",
}


def main():
    webapp_dir = SOURCES_DIR / "webapp"
    webapp_dir.mkdir(parents=True, exist_ok=True)
    for seed, export in FILES.items():
        path = webapp_dir / export
        if path.exists():
            continue
        with urllib.request.urlopen(f"{BASE_URL}/{seed}") as response:
            path.write_bytes(response.read())


if __name__ == "__main__":
    main()
