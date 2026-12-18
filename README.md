# Sales team performance: who wins deals and earns revenue, quarter by quarter

**Tools:** SQL (SQLite), Python, Tableau Public

![Dashboard](images/dashboard.png)

- **Interactive dashboard:** [Sales Team Performance on Tableau Public](https://public.tableau.com/app/profile/naman.sunil.chaumal/viz/SalesTeamPerformanceDashboard_17975649851570/SalesTeamPerformance)
- **Project write-up:** [this project on Maven Analytics](https://mavenshowcase.com/project/58546), part of [my Maven portfolio](https://mavenshowcase.com/profile/4861c310-8021-70ab-99db-ea1581886915)

## Why I built this
In four years of B2B sales I sat through a lot of quarterly reviews. The questions were always the same: which team is pulling its weight, why, and which reps need help. My [first project](https://github.com/naman-chaumal/sales-pipeline-analysis) looked at where deals stall. This one looks at the people side: how each team and rep wins deals and earns revenue, quarter by quarter, and what a sales manager should actually look at.

## The questions
1. How do the company and each team perform on win rate and won revenue, quarter by quarter?
2. When one team earns more than another, is it because they close better or because of how the team is built?
3. Which teams and reps are falling behind in a way that is real, and not just a bad quarter?

## Data
- **Source:** Kaggle, "Sample Sales CRM Data" by Sushi Cat (CC0). A synthetic, Salesforce-style CRM export.
- I used three of its nine tables: `opportunity` (16,000 deals), `user` (275 people) and `account` (10,000 accounts). They're in the `data/` folder.
- One Director of Sales, 28 Sales Managers, and 246 reps (98 Account Executives, 74 SDRs, 74 BDRs). Each manager's reps make up one team.
- 6,604 closed deals (4,589 won, 2,015 lost) closing from January 2022 to June 2026, plus 9,396 open deals.
- For trends I use the 12 full quarters from 2023-Q1 to 2025-Q4. 2022 is the ramp-up year and 2026 only holds the tail of deals created in 2025.
- Some people share a name (two managers are both called Amina Smith), so I numbered duplicates by hire date to keep teams and reps apart.

## Key findings
1. **The company is steady. Teams are not.** Won revenue sat between $32.8M and $39.7M every quarter from 2023 to 2025, with win rate between 67% and 72%. Company revenue moved a median 3% from one quarter to the next, but a typical team's moved 34%, because a team only wins about 10 deals a quarter at an average of $130K each. One deal can swing a team's quarter by 10%.
2. **Team revenue follows the number of AEs.** Teams with five Account Executives won about $21M each over 2023 to 2025, and teams with two won about $10M (correlation 0.89). Revenue per AE stays in a fairly narrow band, $3.5M to $5.8M.
3. **Team win rate hides how well the closers close.** AEs win 74% of their deals. SDRs and BDRs own 20% of opportunities and win only 42% and 32%. So Alex Gonzalez's team shows a 64.5% win rate, but its AEs win 76.7%, above the company average. The team is simply heavier on SDRs and BDRs.
4. **One team is behind every year.** Malik Lewis's AEs won 61.7% of their deals, the lowest of all 28 teams, and they were below 65% in each of 2023, 2024 and 2025. Gabriel Perez, on that team, won 50% of 46 deals, the lowest of any AE with 20 or more closed deals.
5. **The open pipeline needs cleaning.** 93% of open deals (8,779 deals worth $1.13B) have a close date that had already passed by the end of 2025, so the pipeline overstates what is really coming.

## What I'd recommend
- Judge teams on AE win rate and revenue per AE, and show SDR and BDR results on their own, so a team isn't marked down for how it is staffed.
- Look at a rolling four quarters before acting on one team's bad quarter. Most single-quarter swings are a handful of deals.
- Start deal reviews on Malik Lewis's team, beginning with Gabriel Perez's recent losses, since that gap has held for three years.
- Ask reps to update or close every open deal with a past close date before the next forecast.

## Limits
- The data is synthetic and AI-generated. Deal amounts are spread evenly between $5K and $250K, so deal size doesn't separate teams the way it would in real life.
- About 40% of deals close before the owning rep's hire date in this data, so I don't analyse tenure or ramp time.
- There are no quotas, so I compare teams with each other rather than with a target.
- The data has no team names, so each team is named after its manager.

## How to run it
You need Python 3. The SQL runs on SQLite, which comes with Python, and you can also open the database in a tool like [DB Browser for SQLite](https://sqlitebrowser.org/).

```bash
# 1. Load the CSVs into crm.db and build the `deals` view
python build_db.py

# 2. Run the eight analysis queries
sqlite3 crm.db < analysis.sql

# 3. Export one row per deal for Tableau (recreates deals_for_tableau.csv)
python export_for_tableau.py
```

`crm.db` isn't in the repo, because step 1 rebuilds it in a few seconds.

## Files
| File | What it does |
|---|---|
| `data/` | The three CSVs I used from the Kaggle download |
| `build_db.py` | Loads the CSVs into `crm.db`, labels people who share a name, and builds the `deals` view |
| `analysis.sql` | The eight analysis queries |
| `export_for_tableau.py` | Writes `deals_for_tableau.csv`, the data source behind the Tableau dashboard |
| `deals_for_tableau.csv` | One row per deal (16,000 rows) with rep, role, team, quarter and past-due flag |
| `images/dashboard.png` | The dashboard |

## About me
I'm Naman Chaumal, based in Vancouver. After four years in B2B sales, I'm moving into data analysis, starting with the sales data I know best. You can find me on [LinkedIn](https://www.linkedin.com/in/namanchaumal).
