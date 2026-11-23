-- Price vs Volume: HUL and Britannia (Apr 2022 - Sep 2026)
-- PostgreSQL. Run in pgAdmin Query Tool, or: psql -f 01_schema_and_load.sql
-- Author: Vartika Yadav

DROP TABLE IF EXISTS quarterly_results;
CREATE TABLE quarterly_results (
    company                     TEXT    NOT NULL,
    quarter                     TEXT    NOT NULL,   -- fiscal quarter, e.g. 'Q1 FY23' (FY ends in March)
    period_end                  TEXT    NOT NULL,
    sales_growth_pct            NUMERIC NOT NULL,   -- YoY
    volume_growth_pct           NUMERIC NOT NULL,   -- YoY
    price_mix_gap_pp            NUMERIC NOT NULL,   -- sales growth minus volume growth
    what_happened_plain_english TEXT,
    verification_status         TEXT,
    source_url                  TEXT,
    PRIMARY KEY (company, quarter)
);

-- Load the CSV. Use whichever fits your setup:
--   psql:    \copy quarterly_results FROM 'data/hul_britannia_quarterly.csv' CSV HEADER
--   pgAdmin: right-click the table > Import/Export Data > select the CSV, Header = on

-- Sort key so quarters order correctly across fiscal years (FY23 Q1 = 2023*4+1)
CREATE OR REPLACE VIEW v_quarters AS
SELECT *,
       (2000 + SUBSTRING(quarter FROM 'FY(\d+)')::INT) * 4 + SUBSTRING(quarter FROM 'Q(\d)')::INT AS q_index,
       quarter LIKE '%FY27' AS is_fy27
FROM quarterly_results;
