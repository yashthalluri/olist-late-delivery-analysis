-- Q1: Do customers whose first order arrived late come back less often?
-- Late = delivered after the estimated delivery date. Came back = same customer_unique_id placed 2+ orders.
WITH ranked AS (
  SELECT c.customer_unique_id,
         o.order_delivered_customer_date,
         o.order_estimated_delivery_date,
         ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS order_rank,
         COUNT(*) OVER (PARTITION BY c.customer_unique_id) AS total_orders
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
),
first_orders AS (
  SELECT customer_unique_id,
         CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END AS is_late,
         total_orders
  FROM ranked
  WHERE order_rank = 1
    AND order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS first_order,
       COUNT(*) AS customers,
       SUM(total_orders > 1) AS came_back,
       ROUND(100 * AVG(total_orders > 1), 2) AS came_back_pct
FROM first_orders
GROUP BY is_late;
