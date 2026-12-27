-- Q1: How many delivered orders are there after cleaning (all 16 weeks)?
SELECT COUNT(*) AS answer FROM orders;

-- Q2: What is the net GMV (GMV minus refunds) by city since launch? Rank the cities.
SELECT city, ROUND(SUM(net_gmv), 2) AS net_gmv_since_launch FROM orders WHERE since_launch = 1 GROUP BY city ORDER BY net_gmv_since_launch DESC;

-- Q3: What share of orders since launch are night orders (%).
SELECT ROUND(100 * SUM(band = 'night') / COUNT(*), 2) AS night_share_pct FROM orders WHERE since_launch = 1;

-- Q4: What is the average order value (GMV) of night orders and of day orders since launch?
SELECT band, ROUND(AVG(gmv), 2) AS avg_order_value FROM orders WHERE since_launch = 1 GROUP BY band ORDER BY band;

-- Q5: What is the on-time % (delivered within promised minutes) for night and day orders since launch?
SELECT band, ROUND(100 * AVG(on_time), 2) AS on_time_pct FROM orders WHERE since_launch = 1 GROUP BY band ORDER BY band;

-- Q6: What is the contribution margin per order for night and day orders since launch?
SELECT band, ROUND(AVG(cm), 2) AS contribution_margin_per_order FROM orders WHERE since_launch = 1 GROUP BY band ORDER BY band;

-- Q7: Which city has the most negative contribution margin per night order?
SELECT city, ROUND(AVG(cm), 2) AS cm_per_night_order FROM orders WHERE since_launch = 1 AND band = 'night' GROUP BY city ORDER BY cm_per_night_order ASC;

-- Q8: What is the night repeat rate: of customers with at least one night order since launch, what % placed 2 or more?
WITH night_orders AS ( SELECT customer_id, COUNT(*) AS n FROM orders WHERE since_launch = 1 AND band = 'night' GROUP BY customer_id ) SELECT ROUND(100 * SUM(n >= 2) / COUNT(*), 2) AS night_repeat_rate_pct FROM night_orders;

-- Q9: What is the refund rate (refunded GMV as % of GMV) for night and day orders since launch?
SELECT band, ROUND(100 * SUM(-refund_gmv) / SUM(gmv), 2) AS refund_rate_pct FROM orders WHERE since_launch = 1 GROUP BY band ORDER BY band;

-- Q10: How many duplicate order rows did you remove?
SELECT duplicate_rows_removed AS answer FROM audit;

-- Q11: How many raw rows have timestamps stamped in UTC?
SELECT utc_raw_rows AS answer FROM audit;

-- Q12: Experiment: night orders per assigned user for free-delivery and control since launch, and % lift.
WITH night_orders AS ( SELECT customer_id, COUNT(*) AS n FROM orders WHERE since_launch = 1 AND band = 'night' GROUP BY customer_id ), grp AS ( SELECT a.experiment_group, COUNT(*) AS assigned_users, SUM(COALESCE(n.n, 0)) AS night_orders, ROUND(AVG(COALESCE(n.n, 0)), 4) AS night_orders_per_user FROM experiment_assignment a LEFT JOIN night_orders n ON n.customer_id = a.customer_id GROUP BY a.experiment_group ) SELECT g.experiment_group, g.assigned_users, g.night_orders, g.night_orders_per_user, ROUND(100 * (g.night_orders_per_user / (SELECT night_orders_per_user FROM grp WHERE experiment_group = 'control') - 1), 2) AS lift_vs_control_pct FROM grp g ORDER BY g.experiment_group;
