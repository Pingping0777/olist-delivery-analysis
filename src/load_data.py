# src/load_data.py
# Read the Olist CSV files in data/raw and store them as tables in data/olist.duckdb
from pathlib import Path
import duckdb

ROOT = Path(__file__).resolve().parents[1]   # project folder (one level above src/)
RAW = ROOT / "data" / "raw"                  # where the CSV files are
DB = ROOT / "data" / "olist.duckdb"          # database file to create

files = {
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "products": "olist_products_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
    "order_payments": "olist_order_payments_dataset.csv",
}

con = duckdb.connect(str(DB))

for table, file in files.items():
    path = (RAW / file).as_posix()
    con.execute(f"""
        CREATE OR REPLACE TABLE {table} AS
        SELECT * FROM read_csv_auto('{path}')
    """)
    n = con.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    print(f"{table:22s} {n:>8,} rows")

con.close()
print("done")