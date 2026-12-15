INSERT INTO inventory(
warehouse_id,
product_id,
quantity
)
SELECT
floor(random()*20)+1,
floor(random()*500)+1,
floor(random()*1000)
FROM generate_series(1,100000);
