FMCG Sales Performance, Promotion & Inventory Analytics

1. Project Overview

This project analyses 190,757 daily sales records of a Fast-Moving Consumer Goods (FMCG) portfolio across 3 sales channels and 3 regions of Poland, covering 2022-01-21 to 2024-12-31.

The goal is to turn raw sales data into decisions that commercial and demand-planning teams can act on:

Sales Performance: How sales volume trends across time, product hierarchy, channel and region.

Promotion Effectiveness: Whether promotions increase sales volume, and by how much.

Inventory Analysis: Where stockouts occur and how stock availability relates to sales.

Tools:

Python (Data Profiling, Cleaning)

MySQL (Data Quality, Analysis Queries)

Power BI (Interactive Dashboard)

Database: MySQL

2. Business Problem

A demand-planning and commercial analytics team at an FMCG company needs to answer:

Performance: Which categories, brands, channels and regions drive sales, and how is the trend developing year over year?

Promotion: Do promotions increase sales volume, and which categories respond most to promotions?

Availability: Where are stockouts occurring, and how does stock availability relate to sales?

3. Dataset

Rows: 190,757

Columns: 14

Date Range: 2022-01-21 to 2024-12-31

Grain: Date × SKU × Channel × Region × Pack Type

Channels: Retail, Discount, E-commerce

Regions: PL-Central, PL-North, PL-South (PL = Poland)

Pack Types: Single, Multipack, Carton

4. Data Quality Findings

Results at sql/02_data_quality_checks.sql

Rows × Columns: 190,757 × 14

Date range: 2022-01-21 to 2024-12-31

Missing values: 0

Duplicate business keys: 0

Product-hierarchy consistency: 0 inconsistent SKUs

Negative/invalid cells: 9 cells across 3 rows

Dimensions: 30 SKUs, 14 brands, 5 categories, 3 channels, 3 regions and 3 pack types

Stockouts: 3,862 rows (2.0%), all with stock = 0

Three anomalies flagged in docs/data_quality_findings.md:

3 rows with negative quantities (rows 70491, 83503 and 123635), affecting approximately 0.002% of the data.

price_unit appears synthetic, with a similar mean and identical 1.5–9.0 range every year. The same SKU/day also varies across channels. Analysis is volume-first using units_sold; revenue is treated as a caveated proxy only.

No new SKUs in 2024, so new-product analysis was excluded.

5. Analysis

Full analysis in sql/03_analysis_queries.sql

Trend: Weekly volume and year-over-year comparison.

Seasonality: Month-of-year and day-of-week patterns.

Product Hierarchy: Category share, top brands and SKU Pareto.

Channel & Region: Sales volume distribution.

Promotion: Volume uplift overall and by category.

Stockout: Rate by dimension and over time.

6. Key Insights

Volume is flat year over year once the initial ramp-up is excluded. Total volume is approximately 3.80M units. Weekly volume peaked at approximately 39K in mid-2023 and settled into a 30–35K band in 2024. 2024 versus 2023 was approximately −0.9%.

Demand is strongly seasonal by month, not by weekday. Average units peak in June–July and reach their lowest levels in November–December, with an approximately 40% peak-to-trough difference. Day-of-week sales are relatively flat.

The portfolio is concentrated. Yogurt contributes 41.2% of volume; 23 of 30 SKUs drive 80% of volume, leaving a 7-SKU low-volume tail.

Promotions are associated with approximately 95.3% higher volume on promoted records, which account for 14.9% of records. The similar uplift across categories suggests a synthetic promotional pattern; validate the magnitude with actual promotion-cost and margin data.

Availability is healthy and stable. The stockout rate is approximately 2.0%, with no upward trend. Nearly all zero-sales records occur when stock_available = 0.

Region and channel volumes are relatively evenly balanced, so they provide limited differentiation in this dataset.

7. Dashboard

A 3-page Power BI report built on a star schema (fact_sales, dim_date, dim_product, dim_channel, dim_region):

Overview: KPI cards, weekly trend, monthly seasonality and region/channel balance.

Product & Promotion: Category and brand contribution, SKU performance and promotional uplift.

Availability: Stockout rate trends and stockout comparison across regions and channels.

Screenshots: dashboard_screenshots/pic/

Power BI File: powerbi/

8. Recommendations

Plan supply for the summer peak. The approximately 40% June–July seasonal swing is the dominant planning signal; build inventory ahead of the summer peak.

Focus S&OP on the core 23 SKUs that carry 80% of volume, prioritising Yogurt. Review the 7 tail SKUs for rationalisation or targeted support.

Treat promotions as a volume lever. Promotions are associated with roughly double the units, so ensure stock cover during promotional weeks. Validate ROI with margin and cost data before increasing promotional frequency.

Maintain availability and target the channel × region combinations with the highest stockout rates rather than adding blanket safety stock.

9. Limitations

Synthetic Data: Several patterns appear generator-driven. price_unit varies within the 1.5–9.0 range, region/channel volumes are nearly uniform, and promotional uplift is similar across categories. Treat the magnitudes as illustrative.

Partial 2022 Data: The dataset starts on 2022-01-21 and SKUs were phased in. Therefore, the 2022–2023 growth comparison is affected by the initial ramp-up.

No Cost/Margin Data: revenue_proxy = price_unit × units_sold is unreliable. Profitability and promotional ROI are outside the scope of this analysis.

No Holiday Calendar: No separate holiday/calendar table is available, so seasonality is inferred from the dates themselves.

No New-Product Analysis: The dataset has no SKUs introduced in 2024, so new-product analysis is excluded.

No Forecasting Model: Demand forecasting has not been implemented.