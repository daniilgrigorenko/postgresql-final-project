-- 1. Проверка INSERT и отката через ROLLBACK (состояние до и после)
SELECT * FROM customers WHERE email = 'test.pc@example.com';

BEGIN;
INSERT INTO customers (full_name, email, phone)
VALUES ('Тестовый Покупатель', 'test.pc@example.com', '+77001234567');
SELECT customer_id, full_name, email, phone FROM customers WHERE email = 'test.pc@example.com';
ROLLBACK;

SELECT * FROM customers WHERE email = 'test.pc@example.com';

-- 2. Проверка UPDATE и DELETE с откатом через ROLLBACK (состояние до и после)
SELECT product_id, title, price, stock_qty FROM products WHERE sku = 'GPU-ARC-B580-12G';

BEGIN;
UPDATE products
SET price = 149000.00, stock_qty = 4
WHERE sku = 'GPU-ARC-B580-12G';
SELECT product_id, title, price, stock_qty FROM products WHERE sku = 'GPU-ARC-B580-12G';
ROLLBACK;

SELECT product_id, title, price, stock_qty FROM products WHERE sku = 'GPU-ARC-B580-12G';

BEGIN;
DELETE FROM customers WHERE email = 'no.orders@example.com';
SELECT COUNT(*) AS remaining_no_orders_customers FROM customers WHERE email = 'no.orders@example.com';
ROLLBACK;

SELECT COUNT(*) AS restored_no_orders_customers FROM customers WHERE email = 'no.orders@example.com';

-- 3. Допустимое изменение тестовых данных с фиксацией через COMMIT
SELECT customer_id, full_name, phone FROM customers WHERE email = 'maria.s@example.com';

BEGIN;
UPDATE customers
SET phone = '+77015550199'
WHERE email = 'maria.s@example.com';
COMMIT;

SELECT customer_id, full_name, phone FROM customers WHERE email = 'maria.s@example.com';

-- 4. Проверка ограничений (запускать отдельно; ожидается ошибка PostgreSQL)
-- Проверка CHECK: отрицательная цена товара
-- INSERT INTO products (category_id, sku, title, price, stock_qty)
-- VALUES (1, 'GPU-BAD-01', 'Invalid GPU', -5000.00, 3);

-- Проверка FOREIGN KEY: несуществующий order_id в order_items
-- INSERT INTO order_items (order_id, product_id, quantity, unit_price)
-- VALUES (999999, 1, 1, 485000.00);
