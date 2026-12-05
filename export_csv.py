import sqlite3
import csv
from pathlib import Path

conn = sqlite3.connect("zepto_festive.db")

queries = [
    q for q in Path("04_plan.sql").read_text(
        encoding="utf-8"
    ).split(";")
    if q.strip()
]


def export_csv(filename, query):
    cursor = conn.execute(query)

    headers = [column[0] for column in cursor.description]
    rows = cursor.fetchall()

    with open(filename, "w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(headers)
        writer.writerows(rows)

    print(f"{filename}: {len(rows)} rows, {len(headers)} columns")
    print("Columns:", ", ".join(headers))


export_csv("sku_plan.csv", queries[0])
export_csv("focus_weeks.csv", queries[2])

conn.close()
