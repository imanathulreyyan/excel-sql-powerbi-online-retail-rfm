-- Online Retail Customer Segmentation (RFM) - SQL queries
-- Author: Imanathul Reyyan | Database: SQLite | Table: sales (cleaned data)
-- Snapshot date for Recency: 2011-12-10 (the day after the last order in the data)

-- Query 1: Data overview
SELECT COUNT(*) AS rows_clean, COUNT(DISTINCT customer_id) AS customers,
       COUNT(DISTINCT invoice_no) AS invoices, COUNT(DISTINCT country) AS countries,
       ROUND(SUM(revenue), 2) AS total_revenue_gbp,
       MIN(invoice_date) AS first_order, MAX(invoice_date) AS last_order
FROM sales;

-- Query 2: Monthly revenue trend
SELECT SUBSTR(invoice_date, 1, 7) AS month, COUNT(DISTINCT invoice_no) AS orders,
       ROUND(SUM(revenue), 2) AS revenue_gbp
FROM sales GROUP BY month ORDER BY month;

-- Query 3: Top 10 countries by revenue
SELECT country, COUNT(DISTINCT customer_id) AS customers, ROUND(SUM(revenue), 2) AS revenue_gbp,
       ROUND(100.0 * SUM(revenue) / (SELECT SUM(revenue) FROM sales), 1) AS pct_of_revenue
FROM sales GROUP BY country ORDER BY revenue_gbp DESC LIMIT 10;

-- Query 4: Top 10 customers by revenue
SELECT customer_id, country, COUNT(DISTINCT invoice_no) AS orders, ROUND(SUM(revenue), 2) AS revenue_gbp
FROM sales GROUP BY customer_id ORDER BY revenue_gbp DESC LIMIT 10;

-- Query 5: Raw R, F, M for every customer (saved as a view for the next queries)
DROP VIEW IF EXISTS customer_rfm;
CREATE VIEW customer_rfm AS
SELECT customer_id,
       CAST(JULIANDAY('2011-12-10') - JULIANDAY(MAX(invoice_date)) AS INTEGER) AS recency_days,
       COUNT(DISTINCT invoice_no) AS frequency,
       ROUND(SUM(revenue), 2) AS monetary
FROM sales GROUP BY customer_id;

SELECT * FROM customer_rfm ORDER BY monetary DESC LIMIT 10;

-- Query 6: R, F, M scores from 1 to 5 using NTILE (5 = best)
DROP VIEW IF EXISTS rfm_scores;
CREATE VIEW rfm_scores AS
SELECT customer_id, recency_days, frequency, monetary,
       NTILE(5) OVER (ORDER BY recency_days DESC, customer_id) AS r_score,
       NTILE(5) OVER (ORDER BY frequency ASC, customer_id) AS f_score,
       NTILE(5) OVER (ORDER BY monetary ASC, customer_id) AS m_score
FROM customer_rfm;

SELECT * FROM rfm_scores ORDER BY monetary DESC LIMIT 10;

-- Query 7: Customer segments from R and F scores
DROP VIEW IF EXISTS rfm_segments;
CREATE VIEW rfm_segments AS
SELECT *,
       CASE
         WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
         WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
         WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customers'
         WHEN r_score = 3 AND f_score <= 2 THEN 'Potential Loyalists'
         WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
         ELSE 'Lost'
       END AS segment
FROM rfm_scores;

SELECT customer_id, recency_days, frequency, monetary, r_score, f_score, m_score, segment
FROM rfm_segments ORDER BY monetary DESC LIMIT 10;

-- Query 8: Segment summary - customers and revenue
SELECT segment, COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM rfm_segments), 1) AS pct_customers,
       ROUND(SUM(monetary), 2) AS revenue_gbp,
       ROUND(100.0 * SUM(monetary) / (SELECT SUM(monetary) FROM rfm_segments), 1) AS pct_revenue,
       ROUND(AVG(monetary), 2) AS avg_revenue_per_customer
FROM rfm_segments GROUP BY segment ORDER BY revenue_gbp DESC;

-- Query 9: Segment profile - average recency, orders and spend
SELECT segment, ROUND(AVG(recency_days), 0) AS avg_recency_days,
       ROUND(AVG(frequency), 1) AS avg_orders, ROUND(AVG(monetary), 2) AS avg_spend_gbp
FROM rfm_segments GROUP BY segment ORDER BY avg_spend_gbp DESC;

-- Query 10: How much revenue do the top 20% of customers bring?
WITH ranked AS (
  SELECT customer_id, monetary,
         NTILE(5) OVER (ORDER BY monetary DESC) AS spend_group
  FROM customer_rfm)
SELECT spend_group AS spend_fifth, COUNT(*) AS customers, ROUND(SUM(monetary), 2) AS revenue_gbp,
       ROUND(100.0 * SUM(monetary) / (SELECT SUM(monetary) FROM customer_rfm), 1) AS pct_revenue
FROM ranked GROUP BY spend_group ORDER BY spend_group;

-- Query 11: Revenue and customers by segment for the top 3 countries
SELECT s.country, g.segment, COUNT(DISTINCT s.customer_id) AS customers, ROUND(SUM(s.revenue), 2) AS revenue_gbp
FROM sales s JOIN rfm_segments g ON g.customer_id = s.customer_id
WHERE s.country IN ('United Kingdom', 'Germany', 'France')
GROUP BY s.country, g.segment ORDER BY s.country, revenue_gbp DESC;

-- Query 12: Final table for Power BI - one row per customer with country and segment
SELECT g.customer_id, c.country, g.recency_days, g.frequency, g.monetary,
       g.r_score, g.f_score, g.m_score, g.segment
FROM rfm_segments g
JOIN (SELECT customer_id, MIN(country) AS country FROM sales GROUP BY customer_id) c
  ON c.customer_id = g.customer_id
ORDER BY g.monetary DESC;
