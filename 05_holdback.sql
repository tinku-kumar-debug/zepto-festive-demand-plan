-- Task 7: Hold-back Check

WITH baseline AS (
    SELECT
        sku_id,
        AVG(units_sold) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 73 AND 84
        AND stockout_days = 0
    GROUP BY sku_id
),
actual AS (
    SELECT
        sku_id,
        AVG(units_sold) AS actual_units
    FROM weekly_sales
    WHERE week_no BETWEEN 85 AND 88
    GROUP BY sku_id
)
SELECT
    s.category,
    COUNT(*) AS sku_count,
    ROUND(
        AVG(
            (a.actual_units - b.baseline_units)
            * 100.0 / b.baseline_units
        ), 2
    ) AS avg_gap_pct
FROM baseline AS b
INNER JOIN actual AS a
    ON b.sku_id = a.sku_id
INNER JOIN skus AS s
    ON b.sku_id = s.sku_id
GROUP BY s.category
ORDER BY s.category;
