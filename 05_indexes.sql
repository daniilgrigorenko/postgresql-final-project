\set ON_ERROR_STOP on

DROP INDEX IF EXISTS idx_order_items_product_id;
DROP INDEX IF EXISTS idx_orders_customer_id;

INSERT INTO customers (full_name, email, phone)
SELECT 'Test Customer ' || g,
       'bench' || g || '@example.com',
       '+7700' || LPAD(g::TEXT, 7, '0')
FROM generate_series(1, 2000) AS g;

INSERT INTO orders (customer_id, ordered_at, status, delivery_address)
SELECT c.customer_id,
       TIMESTAMP '2026-11-01 10:00:00' + (((ROW_NUMBER() OVER (ORDER BY c.customer_id)) % 40) || ' days')::INTERVAL,
       CASE ((ROW_NUMBER() OVER (ORDER BY c.customer_id)) % 4)
           WHEN 0 THEN 'delivered'
           WHEN 1 THEN 'paid'
           WHEN 2 THEN 'shipped'
           ELSE 'new'
       END,
       'г. Алматы, ул. Тестовая, д. ' || ((ROW_NUMBER() OVER (ORDER BY c.customer_id)) % 250 + 1)
FROM customers c
WHERE c.email LIKE 'bench%';

WITH bench_orders AS (
    SELECT order_id,
           ROW_NUMBER() OVER (ORDER BY order_id) AS rn,
           COUNT(*) OVER () AS cnt
    FROM orders
    WHERE customer_id IN (SELECT customer_id FROM customers WHERE email LIKE 'bench%')
),
prod_list AS (
    SELECT product_id,
           price,
           ROW_NUMBER() OVER (ORDER BY product_id) AS rn,
           COUNT(*) OVER () AS cnt
    FROM products
)
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT bo.order_id,
       pl.product_id,
       ((g - 1) % 3) + 1 AS quantity,
       pl.price
FROM generate_series(1, 15000) AS g
JOIN bench_orders bo ON bo.rn = ((g - 1) % bo.cnt) + 1
JOIN prod_list pl ON pl.rn = ((g - 1) % pl.cnt) + 1
ON CONFLICT (order_id, product_id) DO UPDATE
SET quantity = order_items.quantity + EXCLUDED.quantity;

SELECT COUNT(*) AS order_items_total FROM order_items;
SELECT COUNT(*) AS bench_customers_total FROM customers WHERE email LIKE 'bench%';

ANALYZE order_items;
ANALYZE orders;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_item_id, order_id, quantity, unit_price
FROM order_items
WHERE product_id = 1;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_item_id, order_id, quantity, unit_price
FROM order_items
WHERE product_id = 1;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_item_id, order_id, quantity, unit_price
FROM order_items
WHERE product_id = 1;

CREATE INDEX idx_order_items_product_id ON order_items USING btree (product_id);
CREATE INDEX idx_orders_customer_id     ON orders USING btree (customer_id);

ANALYZE order_items;
ANALYZE orders;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_item_id, order_id, quantity, unit_price
FROM order_items
WHERE product_id = 1;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_item_id, order_id, quantity, unit_price
FROM order_items
WHERE product_id = 1;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_item_id, order_id, quantity, unit_price
FROM order_items
WHERE product_id = 1;

SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public' AND indexname LIKE 'idx_%'
ORDER BY tablename, indexname;
