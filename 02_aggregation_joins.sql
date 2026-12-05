-- Task 4: Aggregation and Joins

-- (a) Category-wise sales and stockout days
SELECT
    s.category,
    SUM(ws.units_sold) AS total_units,
    SUM(ws.stockout_days) AS total_stockout_days
FROM weekly_sales AS ws
INNER JOIN skus AS s
    ON ws.sku_id = s.sku_id
GROUP BY s.category
HAVING SUM(ws.units_sold) > 300000
ORDER BY total_units DESC;


-- (b) Sales history coverage for every SKU
SELECT
    s.sku_id,
    s.sku_name,
    COUNT(ws.week_no) AS sku_weeks
FROM skus AS s
LEFT JOIN weekly_sales AS ws
    ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name
ORDER BY sku_weeks ASC, s.sku_id ASC;


-- (c) Stockout incidence by season
WITH total_weeks AS (
    SELECT
        cw.season,
        COUNT(*) AS total
    FROM weekly_sales AS ws
    JOIN calendar_weeks AS cw
        ON ws.week_no = cw.week_no
    GROUP BY cw.season
),
affected_weeks AS (
    SELECT
        cw.season,
        COUNT(*) AS affected
    FROM weekly_sales AS ws
    JOIN calendar_weeks AS cw
        ON ws.week_no = cw.week_no
    WHERE ws.stockout_days > 0
    GROUP BY cw.season
)
SELECT
    t.season,
    t.total,
    COALESCE(a.affected, 0) AS affected,
    ROUND(COALESCE(a.affected, 0) * 100.0 / t.total, 2)
        AS incidence_pct
FROM total_weeks AS t
LEFT JOIN affected_weeks AS a
    ON t.season = a.season
ORDER BY t.season;