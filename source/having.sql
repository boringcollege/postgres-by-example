-- HAVING with one aggregate condition
SELECT customer_id, count(*) AS order_count, sum(total) AS total_spent
FROM orders_example
GROUP BY customer_id
HAVING sum(total) > 30
ORDER BY customer_id;

-- Multiple HAVING conditions
SELECT customer_id, count(*) AS order_count, sum(total) AS total_spent
FROM orders_example
GROUP BY customer_id
HAVING count(*) >= 1 AND sum(total) > 30;

-- WHERE then HAVING
SELECT customer_id, count(*) AS order_count
FROM orders_example
WHERE total > 20
GROUP BY customer_id
HAVING count(*) >= 1;

-- HAVING without an aggregate (same as WHERE; better as WHERE)
SELECT customer_id
FROM orders_example
GROUP BY customer_id
HAVING customer_id > 50;
