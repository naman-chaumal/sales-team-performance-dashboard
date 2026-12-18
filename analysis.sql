-- Sales Team Performance: quarterly wins and revenue by team and rep
-- Data: Kaggle "Sample Sales CRM Data" (synthetic, CC0). Tables: opportunity, user, account.
-- The `deals` view (built in build_db.py) joins each opportunity to its rep, the rep's manager (= team) and the account.
-- Trend window: the 12 full quarters 2023-Q1 to 2025-Q4. 2022 is the ramp-up year and 2026 only has the tail of deals.

-- 1. Company by quarter: closed deals, win rate, won revenue
SELECT close_quarter,
       SUM(is_closed)                              AS closed_deals,
       SUM(is_won)                                 AS won_deals,
       ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1) AS win_rate_pct,
       SUM(amount * is_won)                        AS won_revenue
FROM deals
WHERE is_closed = 1
GROUP BY close_quarter
ORDER BY close_quarter;

-- 2. Win rate by rep role (AEs vs SDRs and BDRs)
SELECT rep_role,
       SUM(is_closed) AS closed_deals,
       ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1) AS win_rate_pct,
       SUM(amount * is_won) AS won_revenue
FROM deals
WHERE is_closed = 1
GROUP BY rep_role;

-- 3. Team scorecard, 2023-2025: headcount, AEs, win rate, AE win rate, revenue per AE
WITH t AS (
  SELECT manager AS team,
         COUNT(DISTINCT sales_rep) AS reps,
         COUNT(DISTINCT CASE WHEN rep_role = 'AE' THEN sales_rep END) AS aes,
         SUM(is_closed) AS closed_deals,
         ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1) AS team_win_rate,
         ROUND(100.0 * SUM(CASE WHEN rep_role = 'AE' THEN is_won END)
                     / SUM(CASE WHEN rep_role = 'AE' THEN 1 END), 1) AS ae_win_rate,
         ROUND(100.0 * SUM(rep_role <> 'AE') / COUNT(*), 1) AS pct_deals_owned_by_sdr_bdr,
         SUM(amount * is_won) AS won_revenue
  FROM deals
  WHERE is_closed = 1 AND close_date BETWEEN '2023-01-01' AND '2025-12-31'
  GROUP BY manager
)
SELECT *, ROUND(1.0 * won_revenue / aes) AS revenue_per_ae
FROM t
ORDER BY won_revenue DESC;

-- 4. Team by quarter with quarter-over-quarter change
WITH tq AS (
  SELECT manager AS team, close_quarter,
         SUM(is_won) AS won_deals,
         ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1) AS win_rate_pct,
         SUM(amount * is_won) AS won_revenue
  FROM deals
  WHERE is_closed = 1 AND close_date BETWEEN '2023-01-01' AND '2025-12-31'
  GROUP BY manager, close_quarter
)
SELECT *,
       ROUND(100.0 * won_revenue / LAG(won_revenue) OVER (PARTITION BY team ORDER BY close_quarter) - 100, 1) AS revenue_qoq_pct
FROM tq
ORDER BY team, close_quarter;

-- 5. 2025 first half vs second half, by team
SELECT manager AS team,
       SUM(CASE WHEN close_date <  '2025-07-01' THEN amount * is_won END) AS h1_revenue,
       SUM(CASE WHEN close_date >= '2025-07-01' THEN amount * is_won END) AS h2_revenue,
       ROUND(100.0 * SUM(CASE WHEN close_date >= '2025-07-01' THEN amount * is_won END)
                   / SUM(CASE WHEN close_date <  '2025-07-01' THEN amount * is_won END) - 100, 1) AS change_pct
FROM deals
WHERE is_closed = 1 AND close_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY manager
ORDER BY change_pct;

-- 6. AE scorecard, 2023-2025 (20+ closed deals): win rate, revenue, rank inside the team
SELECT sales_rep, manager AS team,
       COUNT(*) AS closed_deals,
       ROUND(100.0 * SUM(is_won) / COUNT(*), 1) AS win_rate_pct,
       SUM(amount * is_won) AS won_revenue,
       ROUND(100.0 * SUM(amount * is_won) / SUM(SUM(amount * is_won)) OVER (PARTITION BY manager), 1) AS pct_of_team_ae_revenue,
       RANK() OVER (PARTITION BY manager ORDER BY SUM(amount * is_won) DESC) AS rank_in_team
FROM deals
WHERE is_closed = 1 AND rep_role = 'AE' AND close_date BETWEEN '2023-01-01' AND '2025-12-31'
GROUP BY sales_rep, manager
HAVING COUNT(*) >= 20
ORDER BY win_rate_pct;

-- 7. AE win rate by team and year (is a low team consistently low?)
SELECT manager AS team, SUBSTR(close_quarter, 1, 4) AS year,
       COUNT(*) AS closed_deals,
       ROUND(100.0 * SUM(is_won) / COUNT(*), 1) AS ae_win_rate
FROM deals
WHERE is_closed = 1 AND rep_role = 'AE' AND close_date BETWEEN '2023-01-01' AND '2025-12-31'
GROUP BY manager, year
ORDER BY team, year;

-- 8. Open pipeline: how much still has a close date that has already passed (data runs to end of 2025)
SELECT COUNT(*) AS open_deals,
       SUM(close_date < '2025-12-31') AS past_due_deals,
       ROUND(100.0 * SUM(close_date < '2025-12-31') / COUNT(*), 1) AS pct_past_due,
       SUM(amount) AS open_value,
       SUM(CASE WHEN close_date < '2025-12-31' THEN amount END) AS past_due_value
FROM deals
WHERE is_closed = 0;
