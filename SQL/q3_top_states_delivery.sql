-- Q3: Which top-revenue states have the slowest deliveries?
-- Revenue = sum of item price. Delivery days = purchase date to delivered date. Delivered orders only.
-- Step 1 rolls items up to one row per order, so an order with many items isn't counted many times in the average.
WITH order_level AS (
  SELECT o.order_id,
         c.customer_state,
         SUM(oi.price) AS order_revenue,
         DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS delivery_days
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
  GROUP BY o.order_id, c.customer_state, o.order_delivered_customer_date, o.order_purchase_timestamp
)
SELECT customer_state,
       COUNT(*) AS orders,
       ROUND(SUM(order_revenue), 0) AS revenue,
       ROUND(AVG(delivery_days), 1) AS avg_delivery_days
FROM order_level
GROUP BY customer_state
ORDER BY revenue DESC
LIMIT 10;
