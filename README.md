# NovaCart Gear — E-Commerce Sales, Profit & Operations Analytics (MySQL & Power BI)

> **Dataset Note:** Sample e-commerce dataset analyzed end-to-end using MySQL and Power BI.

## Business Problem
Management needed clear visibility into monthly revenue trends, net profit, order status breakdowns, return rates, and shipping carrier performance to identify where revenue was leaking and which product lines drove real profit.

## Tools & Technical Approach
- **MySQL (Data Extraction & Analysis):** Wrote structured SQL queries using multi-table `JOIN`s, `CTE`s, conditional aggregations, and window functions (`DENSE_RANK`, `LAG`) to compute month-over-month revenue growth, product rankings, return rates, and carrier delivery performance.
- **Power Query & Data Modeling:** Cleaned raw tables, standardized date and category fields, and built a star-schema model in Power BI.
- **Power BI & DAX:** Created custom DAX measures for Total Revenue, Net Profit, Total Orders, Return Rate %, and MoM % growth across a 2-page interactive dashboard.

## Key Business Insights
- **Revenue & Net Profit:** Tracked **$916.73K** in total sales and **$352.33K** in net profit across **5,296** orders.
- **Order Status & Return Rate:** Analyzed order fulfillment vs. cancellations and returns (**14.61%** overall return rate) to pinpoint high-return categories.
- **Carrier & Shipping Performance:** Compared shipping carriers by order volume, delivery delays, and shipping cost impact on net profit.

## Dashboard Preview
![NovaCart Executive Overview](novacart-overview.png)
![NovaCart Operations & Shipping](novacart-operations.png)
