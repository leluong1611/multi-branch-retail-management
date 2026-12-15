INSERT INTO sales_order(
customer_id,
employee_id,
order_date,
total_amount
)
SELECT
floor(random()*1000)+1,
floor(random()*50)+1,
CURRENT_TIMESTAMP,
floor(random()*1000000)
FROM generate_series(1,10000);
