"""Load the Kaggle Sample Sales CRM Data CSVs (data/) into crm.db and build the `deals` view."""
import csv, sqlite3, pathlib

here = pathlib.Path(__file__).resolve().parent
con = sqlite3.connect(here / "crm.db")
for t in ["opportunity", "user", "account"]:
    rows = list(csv.DictReader(open(here / "data" / f"{t}.csv", newline="")))
    cols = list(rows[0].keys())
    con.execute(f'DROP TABLE IF EXISTS "{t}"')
    con.execute(f'CREATE TABLE "{t}" ({", ".join(chr(34) + c + chr(34) for c in cols)})')
    con.executemany(f'INSERT INTO "{t}" VALUES ({",".join("?" * len(cols))})',
                    [[r[c] if r[c] != "" else None for c in cols] for r in rows])

con.executescript("""
-- Some people share a name, so number duplicates (managers and reps separately) by hire date.
DROP TABLE IF EXISTS user_label;
CREATE TABLE user_label AS
SELECT id,
       CASE WHEN COUNT(*) OVER (PARTITION BY name, role = 'Manager') > 1
            THEN name || ' (' || ROW_NUMBER() OVER (PARTITION BY name, role = 'Manager' ORDER BY hire_date, id) || ')'
            ELSE name END AS label
FROM "user";

DROP VIEW IF EXISTS deals;
CREATE VIEW deals AS
SELECT o.id AS opportunity_id, o.name AS opportunity,
       rl.label AS sales_rep, rep.role AS rep_role, rep.hire_date AS rep_hire_date,
       ml.label AS manager,
       a.industry, a.type AS account_type, a.billing_state, o.lead_source, o.stage_name,
       CASE WHEN o.stage_name LIKE 'Closed%' THEN 1 ELSE 0 END AS is_closed,
       CASE WHEN o.stage_name = 'Closed Won' THEN 1 ELSE 0 END AS is_won,
       CAST(o.amount AS INTEGER) AS amount, CAST(o.probability AS INTEGER) AS probability,
       o.created_date, o.close_date,
       strftime('%Y', o.close_date) || '-Q' || ((CAST(strftime('%m', o.close_date) AS INT) + 2) / 3) AS close_quarter,
       CAST(julianday(o.close_date) - julianday(o.created_date) AS INT) AS cycle_days
FROM opportunity o
JOIN "user" rep ON rep.id = o.owner_id
JOIN user_label rl ON rl.id = rep.id
LEFT JOIN "user" mgr ON mgr.id = rep.manager_id
LEFT JOIN user_label ml ON ml.id = mgr.id
LEFT JOIN account a ON a.id = o.account_id;
""")
con.commit()
print(con.execute("SELECT COUNT(*), SUM(is_closed), SUM(is_won) FROM deals").fetchone())
