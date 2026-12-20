-- Q2: Do late orders get more unhappy reviews?
-- Unhappy = review score 1 or 2. Late = delivered after estimated date (same rule as Q1).
-- Some orders have more than one review, so step 1 rolls reviews up to one row per order.
WITH order_review AS (
  SELECT order_id, AVG(review_score) AS review_score
  FROM order_reviews
  GROUP BY order_id
)
SELECT
  CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late' ELSE 'On time' END AS delivery,
  COUNT(*) AS orders,
  ROUND(100 * AVG(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END), 1) AS pct_unhappy,
  ROUND(100 * AVG(CASE WHEN r.review_score = 5 THEN 1 ELSE 0 END), 1) AS pct_five_star,
  ROUND(AVG(r.review_score), 2) AS avg_score
FROM orders o
JOIN order_review r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;
