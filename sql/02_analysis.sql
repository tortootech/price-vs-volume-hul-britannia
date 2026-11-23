-- Price vs Volume: HUL and Britannia - analysis queries (PostgreSQL)
-- Needs 01_schema_and_load.sql first. Price/mix gap = sales growth - volume growth.
-- Author: Vartika Yadav

-- Q0a. Sanity: 18 quarters per company
SELECT company, COUNT(*) AS quarters,
       (ARRAY_AGG(quarter ORDER BY q_index))[1] AS first_quarter,
       (ARRAY_AGG(quarter ORDER BY q_index DESC))[1] AS last_quarter
FROM v_quarters GROUP BY company;

-- Q0b. Sanity: stored gap must equal sales growth minus volume growth (expect 0 rows)
SELECT company, quarter, sales_growth_pct, volume_growth_pct, price_mix_gap_pp
FROM quarterly_results
WHERE ABS((sales_growth_pct - volume_growth_pct) - price_mix_gap_pp) > 0.01;

-- Q1. Headline: volume growth when the price/mix gap is 6 pp or more vs below 6
--     (the 6 pp line was picked after looking at the data: a hypothesis, not a proven threshold)
SELECT company,
       CASE WHEN price_mix_gap_pp >= 6 THEN 'Gap 6 pp or more' ELSE 'Gap below 6 pp' END AS gap_band,
       COUNT(*) AS quarters,
       ROUND(AVG(volume_growth_pct), 2) AS avg_volume_growth_pct
FROM quarterly_results
GROUP BY company, 2
ORDER BY company, 2 DESC;

-- Q2. Same split, excluding FY27 quarters (FY27 compares against the weak GST-hit base)
SELECT company,
       CASE WHEN price_mix_gap_pp >= 6 THEN 'Gap 6 pp or more' ELSE 'Gap below 6 pp' END AS gap_band,
       COUNT(*) AS quarters,
       ROUND(AVG(volume_growth_pct), 2) AS avg_volume_growth_pct
FROM v_quarters
WHERE NOT is_fy27
GROUP BY company, 2
ORDER BY company, 2 DESC;

-- Q3. Correlation of gap and volume, FY23 to FY26 (negative = bigger gap, weaker volume)
SELECT company, COUNT(*) AS quarters,
       ROUND(CORR(price_mix_gap_pp, volume_growth_pct)::NUMERIC, 2) AS gap_volume_corr
FROM v_quarters
WHERE NOT is_fy27
GROUP BY company;

-- Q4. Two-year volume growth (this quarter's YoY + same quarter last year's) with LAG(4)
--     Removes most of the GST base effect in FY27.
SELECT company, quarter,
       volume_growth_pct AS yoy_volume,
       ROUND(volume_growth_pct + LAG(volume_growth_pct, 4) OVER w, 2) AS two_year_volume
FROM v_quarters
WINDOW w AS (PARTITION BY company ORDER BY q_index)
ORDER BY company, q_index;

-- Q5. Britannia's two price cycles: average gap and volume by period
SELECT CASE
         WHEN q_index BETWEEN 2023*4+1 AND 2024*4+1 THEN '1. Inflation hikes (Q1 FY23 - Q1 FY24)'
         WHEN q_index BETWEEN 2024*4+3 AND 2025*4+2 THEN '2. Price cuts (Q3 FY24 - Q2 FY25)'
         WHEN q_index BETWEEN 2025*4+4 AND 2026*4+2 THEN '3. Gap returns (Q4 FY25 - Q2 FY26)'
         ELSE '4. Other quarters'
       END AS period,
       COUNT(*) AS quarters,
       ROUND(AVG(price_mix_gap_pp), 2) AS avg_gap_pp,
       ROUND(AVG(volume_growth_pct), 2) AS avg_volume_pct
FROM v_quarters
WHERE company = 'Britannia'
GROUP BY 1
ORDER BY 1;

-- Q6. Data confidence: how many Britannia volume figures still need verifying
SELECT company,
       COUNT(*) FILTER (WHERE verification_status ILIKE '%verify%') AS rows_flagged_verify,
       COUNT(*) AS total_rows
FROM quarterly_results
GROUP BY company;

-- Q7. Price simulator (history lookup): quarters with a gap within +/-1.5 pp of a chosen gap
--     Change 4.0 below. This is a lookup of past outcomes, not a forecast.
SELECT company, quarter, price_mix_gap_pp, volume_growth_pct
FROM quarterly_results
WHERE ABS(price_mix_gap_pp - 4.0) <= 1.5
ORDER BY company, price_mix_gap_pp;

-- Q8. Break-even volume loss for a price rise.
--     Assumptions (yours to change, not company data): unit margin 40% of price, cost rise 4%, price rise 4%.
--     Profit stays level when volume change = -p / (m - c + p)
SELECT ROUND(100 * 4.0 / ((40 - 4.0) + 4.0), 1) AS max_volume_loss_pct_before_profit_falls;
