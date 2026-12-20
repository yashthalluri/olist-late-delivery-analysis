-- Q4: Are late deliveries caused more by slow sellers or slow couriers?
-- Seller part = purchase -> handed to carrier. Courier part = carrier -> delivered to customer.
-- Late = delivered after Olist's estimated delivery date (same rule as Q1).
SELECT
  CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'Late' ELSE 'On time' END AS delivery,
  COUNT(*) AS orders,
  ROUND(AVG(DATEDIFF(order_delivered_carrier_date, order_purchase_timestamp)), 1) AS seller_days,
  ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_delivered_carrier_date)), 1) AS courier_days,
  ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 1) AS total_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
GROUP BY delivery;
