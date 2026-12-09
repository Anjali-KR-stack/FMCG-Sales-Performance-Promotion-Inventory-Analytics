FMCG Sales Performance, Promotion & Inventory Analytics

1. Project Overview

This project analyses 190,757 daily sales records of a Fast-Moving Consumer Goods (FMCG) portfolio across 3 sales channels and 3 regions of Poland, covering 2022-01-21 to 2024-12-31.

The goal is to turn raw sales data into actionable insights for commercial and inventory-planning decisions:

Sales Performance: Understand how sales volume trends across time, product hierarchy, channels and regions.

Promotion Analysis: Evaluate how promotions influence sales volume and identify products that respond to promotional activities.

Inventory Analysis: Identify stockout patterns and understand the relationship between stock availability and sales.

Tools:

Python – Data profiling and cleaning

MySQL – Data validation and business analysis

Power BI – Interactive dashboard development

Database: MySQL

2. Business Problem

A demand-planning and commercial analytics team at an FMCG company needs to answer:

Performance: Which categories, brands, channels and regions drive sales, and how are sales trends developing over time?

Promotion: Do promotions increase sales volume, and which product categories respond most to promotions?

Availability: Where are stockouts occurring, and how does stock availability relate to sales?

3. Dataset

Source: Kaggle – https://www.kaggle.com/code/devsurakshitkapoor/fmcg-eda-business-insights

Grain: Date × SKU × Channel × Region × Pack Type

Original Rows: 190,757

Cleaned Rows: 190,754

Original Columns: 14

Date Range: 2022-01-21 to 2024-12-31

Channels: Retail, Discount, E-commerce

Regions: PL-Central, PL-North, PL-South (PL = Poland)

Pack Types: Single, Multipack, Carton

4. Data Quality Findings

Results documented in sql/02_data_quality_checks.sql.

Rows × Columns: 190,757 × 14

Date Range: 2022-01-21 to 2024-12-31

Missing Values: 0

Duplicate Business Keys: 0

Product-Hierarchy Consistency: 0 inconsistent SKUs

Negative/Invalid Values: 9 invalid cells across 3 rows

Dimensions: 30 SKUs, 14 brands, 5 categories, 3 channels, 3 regions and 3 pack types

Stockouts: 3,862 rows (approximately 2.0%), all with stock available = 0

Three data-quality observations are documented in docs/data_quality_findings.md:

Negative quantities: 3 rows contained negative quantities (rows 70491, 83503 and 123635), affecting approximately 0.002% of the original data.

Price consistency: price_unit appears synthetic, with a similar mean and identical 1.5–9.0 range across years. The same SKU and date can also have different prices across channels. Therefore, the analysis is volume-first, using units_sold, while revenue is treated as a secondary proxy.

New product analysis: No new SKUs were introduced in 2024, so new-product analysis was excluded from the project scope.

5. Analysis

Full analysis documented in sql/03_analysis_queries.sql.

Trend Analysis: Weekly sales volume and year-over-year comparison.

Seasonality: Month-of-year and day-of-week sales patterns.

Product Hierarchy: Category contribution, top-performing brands and SKU Pareto analysis.

Channel & Region: Sales volume distribution across channels and regions.

Promotion Analysis: Promotional sales uplift overall and by category.

Stockout Analysis: Stockout rates across dimensions and over time.

6. Key Insights

Sales Performance: Total sales volume is approximately 3.80 million units. After the initial product onboarding and ramp-up during 2022, weekly volume peaked at approximately 39K units in mid-2023 and settled into a 30K–35K range in 2024. Sales volume in 2024 was approximately 0.9% lower than in 2023, indicating relatively stable performance.

Seasonality: Demand is strongly seasonal by month rather than by weekday. Average units sold peak during June–July and reach their lowest levels in November–December, with an approximately 40% peak-to-trough difference. Day-of-week sales are relatively flat.

Product Contribution: Yogurt contributes 41.2% of total sales volume. 23 out of 30 SKUs contribute approximately 80% of total volume, while the remaining 7 SKUs form the low-volume tail.

Promotion Impact: Promoted records show approximately 95.3% higher sales volume than non-promoted records. Promotions account for 14.9% of records, with similar uplift across all five categories. This uniformity may indicate a synthetic promotional rule, so the magnitude should be validated using actual promotion-cost and margin data.

Inventory Availability: The overall stockout rate is approximately 2.0%, with no significant upward trend. Nearly all zero-sales records occur when stock availability is zero.

Channel & Region: Sales volume is relatively evenly distributed across the three regions and three channels, with limited differentiation in this dataset.

7. Dashboard

A 3-page Power BI report developed using a star schema consisting of fact_sales, dim_date, dim_product, dim_channel and dim_region.

Overview: KPI cards, weekly sales trend, monthly seasonality and region/channel distribution.

Product & Promotion: Category and brand contribution, SKU performance and promotional uplift.

Availability Analysis: Stockout rate trends and stockout comparison across regions and channels.

Dashboard Screenshots: dashboard_screenshots/pic/

Power BI File: powerbi/

8. Recommendations

Plan supply for the summer peak: The approximately 40% June–July seasonal swing is the dominant planning signal. Build inventory ahead of the summer peak.

Focus S&OP on core products: Concentrate planning efforts on the 23 SKUs that contribute 80% of volume, prioritising Yogurt. Review the remaining 7 low-volume SKUs for rationalisation or targeted support.

Treat promotions as a volume lever: Promotions are associated with approximately double the sales volume. Ensure sufficient stock during promotional weeks, but validate actual ROI using margin and promotion-cost data before increasing promotional frequency.

Target stockout areas: Maintain the current availability performance and focus on the specific channel and region combinations with higher stockout rates rather than increasing safety stock across the entire portfolio.

9. Limitations

Synthetic Data: Several patterns appear generator-driven. price_unit varies randomly within the 1.5–9.0 range, region and channel volumes are nearly uniform, and promotional uplift is similar across categories. Therefore, the findings are illustrative.

Partial 2022 Data: The dataset begins on 2022-01-21, and SKUs were introduced progressively. Therefore, the 2022–2023 growth comparison is affected by the initial ramp-up. The 2024 versus 2023 comparison is more representative.

No Cost or Margin Data: revenue_proxy is calculated as price_unit × units_sold. Since pricing appears synthetic, profitability and actual promotional ROI are outside the project scope.

No Holiday Calendar: No separate holiday or calendar-event table is available, so seasonal patterns are inferred from the dates themselves.

No New-Product Analysis: The dataset contains no SKUs introduced in 2024, so new-product performance analysis is excluded.

No Forecasting Model: Demand forecasting has not yet been implemented or evaluated. Forecasting recommendations are based on the observed seasonality and promotional patterns.
