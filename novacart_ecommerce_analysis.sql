/* ============================================================================
   PROJECT:  NovaCart Gear — E-Commerce Sales, Profit & Operations Analysis
   AUTHOR:   Muhammad Faisal
   DATABASE: MySQL
   SUMMARY:  5,296 Orders | $916.73K Revenue | $352.33K Net Profit | 14.61% Return Rate
   ============================================================================ */

USE novacart_db;


-- ============================================================================
-- BASIC LEVEL: STORE OVERVIEW & CORE METRICS
-- ============================================================================

-- Q1: Overall Order Volume & Status Breakdown
-- Total orders and exact count/percentage across Delivered, Cancelled, Returned, and In Transit.
SELECT 
    orders.order_status,
    COUNT(orders.order_id) AS total_orders,
    ROUND(COUNT(orders.order_id) * 100.0 / SUM(COUNT(orders.order_id)) OVER(), 2) AS order_pct
FROM orders
GROUP BY orders.order_status
ORDER BY total_orders DESC;


-- Q2: Top International Markets
-- Order volume and gross sales across our 6 international markets.
SELECT 
    C.country,
    COUNT(DISTINCT O.order_id) AS total_orders,
    ROUND(SUM(OI.quantity * OI.unit_price), 2) AS total_sale
FROM customers AS C
INNER JOIN orders AS O 
    ON C.customer_id = O.customer_id
INNER JOIN order_items AS OI
    ON O.order_id = OI.order_id
WHERE O.order_status <> 'Cancelled'
GROUP BY C.country
ORDER BY total_sale DESC;


-- Q3: Product Category Performance
-- Units sold and total billed revenue across all 5 product categories.
SELECT 
    P.category,
    COUNT(DISTINCT O.order_id) AS total_orders,
    SUM(OI.quantity) AS total_units,
    ROUND(SUM(OI.quantity * OI.unit_price * (1 - OI.discount_pct)), 2) AS billed_revenue
FROM orders AS O
INNER JOIN order_items AS OI
    ON OI.order_id = O.order_id
INNER JOIN products AS P
    ON P.product_id = OI.product_id
WHERE O.order_status <> 'Cancelled'
GROUP BY P.category
ORDER BY billed_revenue DESC;


-- ============================================================================
-- INTERMEDIATE LEVEL: PRODUCT QUALITY, RETURNS & LOGISTICS BOTTLENECKS
-- ============================================================================

-- Q4: Top 10 Most-Returned Products (Highest Return Rates)
SELECT 
    P.product_name,
    COUNT(DISTINCT O.order_id) AS total_orders,
    COUNT(DISTINCT CASE WHEN O.order_status = 'Returned' THEN O.order_id END) AS returned_orders,
    ROUND(
        COUNT(DISTINCT CASE WHEN O.order_status = 'Returned' THEN O.order_id END) * 100.0
        / COUNT(DISTINCT O.order_id),
        2
    ) AS return_rate_pct
FROM orders AS O
INNER JOIN order_items AS OI
    ON O.order_id = OI.order_id
INNER JOIN products AS P
    ON P.product_id = OI.product_id
WHERE O.order_status IN ('Delivered', 'Returned')
GROUP BY P.product_name
ORDER BY return_rate_pct DESC
LIMIT 10;


-- Q5: Return Reasons & Financial Leakage
-- Primary return reasons and total capital lost in refunds and return processing costs.
SELECT 
    returns.return_reason,
    COUNT(returns.return_id) AS total_returns,
    ROUND(SUM(refund_amount), 2) AS total_refund_amount,
    ROUND(SUM(return_processing_cost), 2) AS total_processing_cost,
    ROUND(SUM(refund_amount + return_processing_cost), 2) AS total_financial_loss
FROM returns
GROUP BY returns.return_reason
ORDER BY total_financial_loss DESC;


-- Q6A: Carrier Performance (Average Delivery Days & Shipping Cost)
SELECT 
    orders.carrier,
    COUNT(orders.order_id) AS total_orders,
    ROUND(AVG(DATEDIFF(delivery_date, order_date)), 1) AS avg_delivery_days,
    ROUND(AVG(shipping_cost), 2) AS avg_shipping_cost
FROM orders
WHERE orders.order_status IN ('Delivered', 'Returned')
GROUP BY orders.carrier
ORDER BY avg_delivery_days DESC;


-- Q6B: Delivery SLA Delays (> 6 Days Late vs. On-Time) & Return Impact
SELECT
    CASE 
        WHEN DATEDIFF(delivery_date, order_date) > 6 THEN 'Late' 
        ELSE 'On-Time' 
    END AS delivery_status,
    COUNT(orders.order_id) AS total_orders,
    SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) AS returned_orders
FROM orders
WHERE order_status IN ('Delivered', 'Returned')
GROUP BY delivery_status;


-- Q7: Monthly Revenue & Order Growth Trend (Jan 2025 – Oct 2026)
SELECT 
    DATE_FORMAT(orders.order_date, '%Y-%m') AS order_month,
    COUNT(DISTINCT orders.order_id) AS total_orders,
    ROUND(SUM(order_items.quantity * order_items.unit_price * (1 - order_items.discount_pct)), 2) AS monthly_revenue
FROM orders 
INNER JOIN order_items
    ON orders.order_id = order_items.order_id
WHERE orders.order_status <> 'Cancelled' 
GROUP BY order_month
ORDER BY order_month ASC;


-- ============================================================================
-- ADVANCED LEVEL: TRUE PROFITABILITY, ACQUISITION CHANNELS & VIP CUSTOMERS
-- ============================================================================

-- Q8: True Net Profit Calculation
-- Total Orders, Billed Revenue, Total Cost (COGS + Shipping + Returns), and Net Profit.
WITH order_summary AS (
    SELECT 
        O.order_id,
        ROUND(SUM(OI.quantity * OI.unit_price * (1 - OI.discount_pct)), 2) AS billed_revenue,
        SUM(CASE WHEN O.order_status IN ('Delivered', 'In Transit') THEN OI.quantity * P.unit_cost ELSE 0 END) AS product_cost,
        O.shipping_cost,
        COALESCE(R.refund_amount, 0) + COALESCE(R.return_processing_cost, 0) AS return_loss
    FROM orders AS O
    INNER JOIN order_items AS OI
        ON O.order_id = OI.order_id
    INNER JOIN products AS P
        ON OI.product_id = P.product_id
    LEFT JOIN returns AS R
        ON R.order_id = O.order_id
    WHERE O.order_status <> 'Cancelled'
    GROUP BY O.order_id, O.order_status, O.shipping_cost, R.refund_amount, R.return_processing_cost
)
SELECT 
    COUNT(order_id) AS total_orders,
    ROUND(SUM(billed_revenue), 2) AS total_revenue,
    ROUND(SUM(product_cost + shipping_cost + return_loss), 2) AS total_cost,
    ROUND(SUM(billed_revenue - product_cost - shipping_cost - return_loss), 2) AS net_profit
FROM order_summary;


-- Q9: Acquisition Channel Performance
-- Total customers, order volume, and billed revenue across marketing acquisition channels.
SELECT 
    C.acquisition_channel, 
    COUNT(DISTINCT C.customer_id) AS total_customers,
    COUNT(DISTINCT O.order_id) AS total_orders,
    ROUND(SUM(OI.quantity * OI.unit_price * (1 - OI.discount_pct)), 2) AS billed_revenue
FROM customers AS C
INNER JOIN orders AS O
    ON O.customer_id = C.customer_id
INNER JOIN order_items AS OI 
    ON O.order_id = OI.order_id
WHERE O.order_status <> 'Cancelled'
GROUP BY C.acquisition_channel
ORDER BY billed_revenue DESC;


-- Q10: Top 10 VIP Customers by Total Spend
-- Highest-spending customers ranked by total billed revenue, order count, and loyalty tier.
SELECT 
    C.customer_id, 
    C.customer_name, 
    C.country, 
    C.loyalty_tier,
    COUNT(DISTINCT O.order_id) AS total_orders,
    ROUND(SUM(OI.quantity * OI.unit_price * (1 - OI.discount_pct)), 2) AS total_spent
FROM customers AS C 
INNER JOIN orders AS O
    ON O.customer_id = C.customer_id
INNER JOIN order_items AS OI 
    ON OI.order_id = O.order_id
WHERE O.order_status <> 'Cancelled'
GROUP BY C.customer_id, C.customer_name, C.country, C.loyalty_tier
ORDER BY total_spent DESC
LIMIT 10;