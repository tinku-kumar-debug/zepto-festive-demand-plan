-- Verified Category Uplift Comparison
-- Category                 Clean weeks  All weeks
-- Dry Fruits & Gifting     2.0771       2.0073
-- Pooja & Decor            3.0651       2.8552
-- Snacks & Beverages       1.4270       1.3723
-- Sweets & Mithai          2.4028       2.2939
--
-- All-weeks uplifts are lower because stockout-affected
-- weeks understate demand through reduced recorded sales.
-- Stockouts are more frequent during festive weeks.
-- Clean-week averages reduce this downward bias.
--
-- Task 6: Festive Demand Plan and Exports

-- (a) SKU-level festive demand plan

WITH pre_festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
        AND stockout_days = 0
    GROUP BY sku_id
),
festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
        AND stockout_days = 0
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT
        s.sku_id,
        s.category,
        f.festive_avg / p.pre_avg AS uplift
    FROM pre_festive AS p
    INNER JOIN festive AS f
        ON p.sku_id = f.sku_id
    INNER JOIN skus AS s
        ON p.sku_id = s.sku_id
),
category_uplifts AS (
    SELECT
        category,
        AVG(uplift) AS category_uplift
    FROM sku_uplift
    GROUP BY category
),
current_baseline AS (
    SELECT
        sku_id,
        COUNT(*) AS clean_weeks,
        AVG(units_sold) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
        AND stockout_days = 0
    GROUP BY sku_id
)
SELECT
    s.sku_id,
    s.sku_name,
    s.category,
    b.clean_weeks,
    ROUND(b.baseline_units, 2) AS baseline_units,
    ROUND(u.category_uplift, 4) AS category_uplift,
    ROUND(b.baseline_units * u.category_uplift, 0)
        AS planned_weekly_units,
    c.committed_weekly_units
FROM current_baseline AS b
INNER JOIN skus AS s
    ON b.sku_id = s.sku_id
INNER JOIN category_uplifts AS u
    ON s.category = u.category
INNER JOIN committed_orders AS c
    ON s.sku_id = c.sku_id
ORDER BY s.sku_id;


-- (c) Category uplift using all weeks

WITH pre_festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT
        s.category,
        f.festive_avg / p.pre_avg AS uplift
    FROM pre_festive AS p
    INNER JOIN festive AS f
        ON p.sku_id = f.sku_id
    INNER JOIN skus AS s
        ON p.sku_id = s.sku_id
)
SELECT
    category,
    ROUND(AVG(uplift), 4) AS category_uplift_all_weeks
FROM sku_uplift
GROUP BY category
ORDER BY category;


-- (b) Clean historical weeks for Focus List SKUs

WITH festive_totals AS (
    SELECT
        s.sku_id,
        s.category,
        SUM(ws.units_sold) AS total_units
    FROM weekly_sales AS ws
    INNER JOIN skus AS s
        ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.category
),
ranked_skus AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY total_units DESC, sku_id
        ) AS sku_rank
    FROM festive_totals
)
SELECT
    ws.week_no,
    s.sku_id,
    s.sku_name,
    s.category,
    ws.units_sold
FROM weekly_sales AS ws
INNER JOIN skus AS s
    ON ws.sku_id = s.sku_id
INNER JOIN ranked_skus AS r
    ON ws.sku_id = r.sku_id
WHERE r.sku_rank <= 2
    AND ws.week_no BETWEEN 77 AND 88
    AND ws.stockout_days = 0
ORDER BY s.sku_id, ws.week_no;
