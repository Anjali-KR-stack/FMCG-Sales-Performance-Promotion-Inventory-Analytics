CREATE DATABASE fmcg_analytics;

USE fmcg_analytics;

CREATE TABLE IF NOT EXISTS fmcg_sales
(
    `date` DATE NOT NULL,
    sku VARCHAR(50) NOT NULL,
    brand VARCHAR(100) NOT NULL,
    segment VARCHAR(50) NOT NULL,
    category VARCHAR(50) NOT NULL,
    channel VARCHAR(50) NOT NULL,
    region VARCHAR(50) NOT NULL,
    pack_type VARCHAR(50) NOT NULL,
    price_unit DECIMAL(18, 2) NOT NULL,
    promotion_flag INT NOT NULL,
    delivery_days INT NULL,
    stock_available INT NULL,
    delivered_qty INT NULL,
    units_sold INT NULL,

    CONSTRAINT PK_fmcg_sales
        PRIMARY KEY
        (`date`,
         sku,
         channel,
         region,
         pack_type
        )
);

ALTER TABLE fmcg_sales
ADD COLUMN `year` INT,
ADD COLUMN `month` INT,
ADD COLUMN `week` INT,
ADD COLUMN `year_week` VARCHAR(10),
ADD COLUMN `dow` INT,
ADD COLUMN `is_weekend` TINYINT,
ADD COLUMN `quarter` INT,
ADD COLUMN `revenue_proxy` DECIMAL(18,2),
ADD COLUMN `is_stockout` TINYINT,
ADD COLUMN `is_zero_sales` TINYINT,
ADD COLUMN `sell_through` DECIMAL(10,2);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE
'C:/Users/ADMIN/OneDrive/Documents/Resumes/projects/FMCG/dataset/data/processed.csv'
INTO TABLE fmcg_sales
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    @date,
    sku,
    brand,
    segment,
    category,
    channel,
    region,
    pack_type,
    price_unit,
    promotion_flag,
    delivery_days,
    stock_available,
    delivered_qty,
    units_sold,
    year,
    month,
    `week`,
    year_week,
    dow,
    is_weekend,
    quarter,
    revenue_proxy,
    is_stockout,
    is_zero_sales,
    sell_through
)
SET `date` = STR_TO_DATE(@date, '%d-%m-%Y');



SELECT COUNT(*) FROM fmcg_sales;
SELECT MIN(`date`), MAX(`date`)
FROM fmcg_sales;