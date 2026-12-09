-- 1. FACT_SALES view
CREATE OR REPLACE VIEW fact_sales AS
SELECT `date`, sku, channel, region, pack_type, promotion_flag, price_unit, units_sold, delivered_qty, stock_available,
    ROUND(price_unit * units_sold, 2) AS revenue_proxy,
    CASE WHEN stock_available = 0 THEN 1 ELSE 0
    END AS is_stockout
FROM fmcg_sales
WHERE units_sold >= 0
  AND delivered_qty >= 0
  AND stock_available >= 0;
  
-- 2. DIM_PRODUCT view
CREATE OR REPLACE VIEW dim_product AS
SELECT sku, MAX(brand) AS brand, MAX(segment) AS segment, MAX(category) AS category
FROM fmcg_sales
GROUP BY sku;

-- 3. DIM_CHANNEL view
CREATE OR REPLACE VIEW dim_channel AS
SELECT DISTINCT
    channel
FROM fmcg_sales;

-- 4. DIM_REGION view
CREATE OR REPLACE VIEW dim_region AS
SELECT DISTINCT
    region
FROM fmcg_sales;

-- 5. DIM_DATE table
DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_date
(
    `date` DATE PRIMARY KEY,
    year INT,
    quarter INT,
    month INT,
    month_name VARCHAR(50),
    iso_week INT,
    dow INT,
    is_weekend TINYINT
);


INSERT INTO dim_date
( `date`, year, quarter, month, month_name, iso_week, dow, is_weekend)
WITH RECURSIVE DateSeries AS
( SELECT CAST('2022-01-01' AS DATE) AS `date` UNION ALL
SELECT DATE_ADD(`date`, INTERVAL 1 DAY) FROM DateSeries WHERE `date` < '2025-03-31' )
SELECT `date`, YEAR(`date`), QUARTER(`date`), MONTH(`date`), MONTHNAME(`date`), WEEK(`date`, 3), WEEKDAY(`date`) + 1,
    CASE WHEN DAYOFWEEK(`date`) IN (1, 7) THEN 1 ELSE 0
    END FROM DateSeries;


