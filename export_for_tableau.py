"""Write every deal (open and closed) from the `deals` view to deals_for_tableau.csv."""
import csv, sqlite3, pathlib

here = pathlib.Path(__file__).resolve().parent
con = sqlite3.connect(here / "crm.db")
cur = con.execute("""
SELECT opportunity_id, sales_rep, rep_role, manager AS team, industry, lead_source, stage_name,
       is_closed, is_won, amount, CASE WHEN is_won = 1 THEN amount ELSE 0 END AS won_amount,
       created_date, close_date, close_quarter, cycle_days,
       CASE WHEN is_closed = 0 AND close_date < '2025-12-31' THEN 1 ELSE 0 END AS is_past_due
FROM deals ORDER BY close_date, opportunity_id""")
with open(here / "deals_for_tableau.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow([d[0] for d in cur.description])
    n = 0
    for row in cur:
        w.writerow(row); n += 1
print(n, "rows")
