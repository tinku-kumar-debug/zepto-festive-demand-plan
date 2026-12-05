-- Database Verification Results
-- SQLite version: 3.50.4
-- skus: 21 rows
-- calendar_weeks: 92 rows
-- weekly_sales: 1760 rows
-- committed_orders: 20 rows
-- Festive weeks: 8
-- Regular weeks: 84
-- All row counts match the expected values.

-- Task 2: Database Verification

-- 1. Total products
SELECT COUNT(*) AS total_skus
FROM skus;

-- 2. Total calendar weeks
SELECT COUNT(*) AS total_weeks
FROM calendar_weeks;

-- 3. Total historical sales records
SELECT COUNT(*) AS total_sales_rows
FROM weekly_sales;

-- 4. Total purchase commitments
SELECT COUNT(*) AS total_committed_orders
FROM committed_orders;

-- 5. Number of weeks by season
SELECT season, COUNT(*) AS total_weeks
FROM calendar_weeks
GROUP BY season;
