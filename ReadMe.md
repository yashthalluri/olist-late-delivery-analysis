# Olist Late Delivery Analysis

## Summary

Late deliveries hurt Olist mainly through angry reviews, not lost repeat customers. Late orders get 1 or 2 star reviews about 6 times as often as on-time orders (54.0% vs 9.2%), while repeat buying barely changes (2.56% vs 3.13%) because about 97% of customers buy only once. The fix with the biggest payoff is courier handoffs, which cause about 86% of the extra wait on late orders, starting in Rio de Janeiro (RJ), the #2 state by revenue, where deliveries take 15.2 days on average.

## Situation

Olist is a Brazilian e-commerce marketplace. About 97% of its customers buy once and never return, and about 8% of delivered orders arrive after the estimated date.

## Task

**Big question: Do late deliveries hurt Olist, and where should it fix them first?**

## Action

I answered the big question through a chain of smaller questions, each answer leading to the next:

1. Do customers whose first order arrived late come back less often? (Q1)
2. Do late orders get more unhappy reviews? (Q2)
3. Which top-revenue states have the slowest deliveries? (Q3)
4. Are late deliveries caused more by slow sellers or slow couriers? (Q4)

Q1 and Q2 ask whether late deliveries hurt; Q3 and Q4 ask where and what to fix.

Each question has its SQL in SQL/ and its result in outputs/.

## Result

**Q1. Late first deliveries cut repeat buying a little, but they are not the main reason customers don't return.**

| First order | Customers | Came back | Came back % |
|---|---|---|---|
| On time | 85,660 | 2,681 | 3.13% |
| Late | 7,592 | 194 | 2.56% |

- Customers whose first order arrived late came back about 18% less often than on-time customers (2.56% vs 3.13%).
- But even on-time customers almost never return: about 97% buy only once. Delivery is not the main driver of low repeat buying.
- Follow-up: check repeat rate by product category, since many Olist products (like furniture) are one-time purchases.

Source query: SQL/q1_late_first_order.sql

**Q2. Late orders get 1 or 2 star reviews about 6 times as often as on-time orders (54.0% vs 9.2%).**

| Delivery | Orders | % unhappy (1-2 stars) | % five-star | Avg score |
|---|---|---|---|---|
| On time | 88,163 | 9.2 | 62.4 | 4.29 |
| Late | 7,661 | 54.0 | 22.2 | 2.57 |

- The average (4.29 vs 2.57) understates the damage: more than half of late orders leave an unhappy review.
- With Q1: late deliveries barely change repeat buying, because almost nobody repeats anyway. The bigger cost is likely public bad reviews that new shoppers see. This suggests a link; the data can't prove who read the reviews.

Source query: SQL/q2_late_vs_reviews.sql

**Q3. Rio de Janeiro (RJ) is the delivery fix with the biggest payoff.**

- RJ is the #2 state by revenue (12,350 delivered orders, about R$1,759,651 in item revenue), yet its customers wait 15.2 days on average, about 75% longer than São Paulo's (SP) 8.7 days.
- Bahia (BA) is the slowest of the top 10 revenue states at 19.3 days, but it ranks only 7th in revenue, so fixing it reaches fewer customers.
- SP's speed is likely because many sellers are based in SP, so shipments travel shorter distances. Fast delivery there doesn't by itself explain its higher order volume.

| State | Orders | Revenue (R$) | Avg delivery days |
|---|---|---|---|
| SP | 40,494 | 5,066,563 | 8.7 |
| RJ | 12,350 | 1,759,651 | 15.2 |
| MG | 11,354 | 1,552,482 | 11.9 |
| RS | 5,344 | 728,718 | 15.2 |
| PR | 4,923 | 666,064 | 11.9 |
| SC | 3,546 | 507,012 | 14.9 |
| BA | 3,256 | 493,584 | 19.3 |
| DF | 2,080 | 296,498 | 12.9 |
| GO | 1,957 | 282,837 | 15.5 |
| ES | 1,995 | 268,643 | 15.7 |

Source query: SQL/q3_top_states_delivery.sql

**Q4. When an order is late, about 86% of the extra wait is courier time. Fixing courier handoffs is where delivery gets faster.**

| Delivery | Orders | Seller days | Courier days | Total days |
|---|---|---|---|---|
| On time | 88,644 | 3.0 | 7.8 | 10.8 |
| Late | 7,825 | 5.8 | 25.7 | 31.5 |

- Late orders take 20.7 extra days: 2.8 with the seller, 17.9 with the courier.
- Seller days = purchase to handoff to carrier. Courier days = handoff to delivery. Delivered orders only.

Source query: SQL/q4_seller_vs_courier.sql

## Recommendations

1. **Start in Rio de Janeiro (RJ).** It is the #2 market by revenue, and its orders take about 75% longer to arrive than São Paulo's (15.2 vs 8.7 days).
2. **Focus on courier handoffs.** About 86% of the extra wait on late orders happens after the seller hands the order to the courier, so that is where delays and their causes (process, tracking, routes) should be investigated first.
3. **Run a pilot and measure it.** Fix courier handoffs in RJ first, and track two numbers before and after: the late-delivery rate and the share of 1 or 2 star reviews.

## Limits

- **Q1:** "Came back" counts any second order, including cancelled ones, so the repeat rate may be slightly overstated.
- **Q2:** The link from bad reviews to lost new customers is a reasonable inference, not proven. The data does not show which shoppers read reviews before buying.
- **Q4:** 165 delivered orders (under 0.2% of about 96,000) have a courier pickup date earlier than the purchase date, which gives negative seller days. They were not filtered out; at this size they barely move the seller and courier averages.

## How I did it

1. Loaded the Olist dataset into MySQL and checked table and column names before writing queries.
2. Defined the key terms up front: an order is late when it is delivered after Olist's estimated delivery date; a customer came back when the same customer_unique_id placed a second order.
3. Wrote one SQL query per question (SQL/ folder), using CTEs, window functions (ROW_NUMBER, COUNT OVER) and CASE WHEN flags.
4. Rolled data up to one row per order before averaging, so orders with several items or several reviews were not counted more than once.
5. Looked beyond averages: compared the share of 1 or 2 star reviews, checked group sizes, and split delivery time into seller and courier parts.
6. Saved every result as a CSV in outputs/ so each number in this README can be traced back.

## Tools

- MySQL and MySQL Workbench (SQL: CTEs, window functions, joins, CASE WHEN)
- VS Code and Markdown
- Git and GitHub

## Data source

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), published on Kaggle.
