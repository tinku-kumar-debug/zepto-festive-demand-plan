-- Verified Query Plans
-- Before index:
-- (2, 0, 216, 'SCAN weekly_sales')
--
-- After index:
-- (3, 0, 62, 'SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)')
--
-- sku_id is suitable for indexing because SKU-specific
-- queries can locate matching sales records without
-- scanning the entire table.
--
-- Run this script on the database before the index exists.

-- Task 8: Index Optimisation

-- Query plan before creating the index
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 13;


-- Create an index on sku_id
CREATE INDEX idx_ws_sku
ON weekly_sales(sku_id);


-- Query plan after creating the index
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 13;
