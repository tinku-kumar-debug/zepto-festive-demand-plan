-- Task 3: Foundational SQL Queries

-- (a) Products in Pooja & Decor
SELECT *
FROM skus
WHERE category = 'Pooja & Decor';

-- (b) List of unique categories
SELECT DISTINCT category
FROM skus;

-- (c) Three highest-priced SKUs
SELECT sku_id, sku_name, unit_price_inr
FROM skus
ORDER BY unit_price_inr DESC
LIMIT 3;

-- (d) Products from two selected categories
SELECT *
FROM skus
WHERE category IN ('Sweets & Mithai', 'Pooja & Decor');

-- (e) Products priced between 100 and 300 INR
SELECT *
FROM skus
WHERE unit_price_inr BETWEEN 100 AND 300;

-- (f) Product names containing Box
SELECT *
FROM skus
WHERE sku_name LIKE '%Box%';

-- (g) Products with no confirmed lead time
SELECT *
FROM skus
WHERE lead_time_days IS NULL;

-- (h) Calculate 18% tax amount
SELECT
    sku_name,
    unit_price_inr,
    ROUND(unit_price_inr * 0.18, 2) AS tax_amount
FROM skus;
