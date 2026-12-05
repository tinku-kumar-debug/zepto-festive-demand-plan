-- Task 5: Ranking and Window Functions

-- (a) Focus List: Top 2 festive-selling SKUs per category
WITH festive_totals AS (
    SELECT
        s.sku_id,
        s.sku_name,
        s.category,
        SUM(ws.units_sold) AS total_units
    FROM weekly_sales AS ws
    INNER JOIN skus AS s
        ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.sku_name, s.category
),
ranked_skus AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY total_units DESC, sku_id
        ) AS sku_rank
    FROM festive_totals
)
SELECT *
FROM ranked_skus
WHERE sku_rank <= 2
ORDER BY category, sku_rank;


-- (b) Running total for Sweets & Mithai
WITH weekly_totals AS (
    SELECT
        ws.week_no,
        SUM(ws.units_sold) AS units
    FROM weekly_sales AS ws
    INNER JOIN skus AS s
        ON ws.sku_id = s.sku_id
    WHERE s.category = 'Sweets & Mithai'
        AND ws.week_no BETWEEN 33 AND 40
    GROUP BY ws.week_no
)
SELECT
    week_no,
    units,
    SUM(units) OVER (
        ORDER BY week_no
    ) AS running_units
FROM weekly_totals
ORDER BY week_no;
