-- 1. Weekly volume trend
SELECT
    DATE_SUB(`date`, INTERVAL WEEKDAY(`date`) DAY) AS week_start,
    SUM(units_sold) AS units
FROM fmcg_sales
WHERE units_sold >= 0
  AND stock_available >= 0
  AND delivered_qty >= 0
GROUP BY week_start
ORDER BY week_start;

-- 2. Year-over-year (YoY) volume and growth
WITH yr AS
(
    SELECT
        YEAR(`date`) AS yr,
        SUM(units_sold) AS units
    FROM fmcg_sales
    WHERE units_sold >= 0
    GROUP BY YEAR(`date`)
)
SELECT
    yr,
    units,
    ROUND(
        100 * (units - LAG(units) OVER (ORDER BY yr))
        / NULLIF(LAG(units) OVER (ORDER BY yr), 0),
        1
    ) AS yoy_growth_pct
FROM yr
ORDER BY yr;

-- 3. Seasonality – Month
SELECT
    MONTH(`date`) AS month,
    ROUND(AVG(units_sold), 2) AS avg_units
FROM fmcg_sales
WHERE units_sold >= 0
GROUP BY MONTH(`date`)
ORDER BY month;

-- 4. Seasonality – Day of week
SELECT
    DAYNAME(`date`) AS day_name,
    WEEKDAY(`date`) + 1 AS dow,
    ROUND(AVG(units_sold), 2) AS avg_units
FROM fmcg_sales
WHERE units_sold >= 0
GROUP BY
    DAYNAME(`date`),
    WEEKDAY(`date`) + 1
ORDER BY dow;

-- 5. Category contribution
SELECT
    category,
    SUM(units_sold) AS units,
    ROUND(
        100 * SUM(units_sold) / SUM(SUM(units_sold)) OVER(),
        1
    ) AS pct_of_total
FROM fmcg_sales
WHERE units_sold >= 0
GROUP BY category
ORDER BY units DESC;

-- 6. Pareto SKU analysis
SELECT
    sku,
    units,
    ROUND(100 * cum_units / tot, 1) AS cum_pct
FROM
(
    SELECT
        sku,
        SUM(units_sold) AS units,
        SUM(SUM(units_sold)) OVER (
            ORDER BY SUM(units_sold) DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cum_units,
        SUM(SUM(units_sold)) OVER () AS tot
    FROM fmcg_sales
    WHERE units_sold >= 0
    GROUP BY sku
) AS t
ORDER BY units DESC;

-- 7. Channel and region mix
SELECT
    channel,
    region,
    SUM(units_sold) AS units,
    ROUND(
        100 * SUM(units_sold) / SUM(SUM(units_sold)) OVER(),
        1
    ) AS pct_of_total
FROM fmcg_sales
WHERE units_sold >= 0
GROUP BY channel, region
ORDER BY units DESC; 

-- 8. Promotion uplift
WITH g AS
(
    SELECT
        category,
        promotion_flag,
        AVG(units_sold) AS avg_units
    FROM fmcg_sales
    WHERE units_sold >= 0
    GROUP BY category, promotion_flag
)
SELECT
    category,
    MAX(CASE WHEN promotion_flag = 0 THEN avg_units END) AS avg_base,
    MAX(CASE WHEN promotion_flag = 1 THEN avg_units END) AS avg_promo,
    ROUND(
        100 * (
            MAX(CASE WHEN promotion_flag = 1 THEN avg_units END)
            - MAX(CASE WHEN promotion_flag = 0 THEN avg_units END)
        ) /
        NULLIF(MAX(CASE WHEN promotion_flag = 0 THEN avg_units END), 0),
        1
    ) AS uplift_pct
FROM g
GROUP BY category
ORDER BY uplift_pct DESC;

-- 9. Overall promotion share
SELECT
    ROUND(100 * AVG(promotion_flag), 1) AS pct_rows_on_promo
FROM fmcg_sales
WHERE units_sold >= 0;

-- 10. Stock-out analysis
SELECT
    ROUND(
        100 * AVG(CASE WHEN stock_available = 0 THEN 1.0 ELSE 0 END),
        1
    ) AS stockout_rate_pct,
    SUM(CASE WHEN stock_available = 0 THEN 1 ELSE 0 END) AS stockout_rows
FROM fmcg_sales
WHERE units_sold >= 0;

-- 11. Stock-out by channel and region
SELECT
    channel,
    region,
    ROUND(
        100 * AVG(CASE WHEN stock_available = 0 THEN 1 ELSE 0 END),
        1
    ) AS stockout_rate_pct
FROM fmcg_sales
WHERE units_sold >= 0
GROUP BY channel, region
ORDER BY stockout_rate_pct DESC;

-- 12. Monthly stock-out trend
SELECT
    CAST(DATE_FORMAT(`date`, '%Y-%m-01') AS DATE) AS month,
    ROUND(
        100 * AVG(CASE WHEN stock_available = 0 THEN 1 ELSE 0 END),
        1
    ) AS stockout_rate_pct
FROM fmcg_sales
WHERE units_sold >= 0
GROUP BY CAST(DATE_FORMAT(`date`, '%Y-%m-01') AS DATE)
ORDER BY month;

-- 13. Top 10 SKUs
SELECT sku, brand, category, SUM(units_sold) AS units FROM fmcg_sales
WHERE units_sold >= 0
GROUP BY sku, brand, category
ORDER BY units DESC
LIMIT 10;
