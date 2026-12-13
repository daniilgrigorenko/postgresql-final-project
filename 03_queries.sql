-- 1. Вывести 5 самых дорогих товаров в наличии в диапазоне цен от 65 000 до 300 000 (WHERE, BETWEEN, ORDER BY, LIMIT)
SELECT product_id,
       sku,
       title AS product_title,
       price,
       stock_qty
FROM products
WHERE is_available = TRUE
  AND price BETWEEN 65000.00 AND 300000.00
ORDER BY price DESC, product_id ASC
LIMIT 5;

-- 2. Найти уникальные товары, содержащие «RTX» или «NVMe» в названии, из категорий Видеокарты, Процессоры или Накопители SSD (ILIKE, IN, DISTINCT)
SELECT DISTINCT p.product_id,
       p.sku,
       p.title AS product_title,
       c.name AS category_name,
       p.price
FROM products p
INNER JOIN categories c ON c.category_id = p.category_id
WHERE (p.title ILIKE '%RTX%' OR p.title ILIKE '%NVMe%')
  AND c.name IN ('Видеокарты', 'Процессоры', 'Накопители SSD')
ORDER BY p.product_id;

-- 3. Показать всех покупателей и обозначить статус заполнения контактного телефона (IS NULL, CASE)
SELECT customer_id,
       full_name,
       email,
       phone,
       CASE
           WHEN phone IS NULL THEN 'Телефон не указан'
           ELSE 'Телефон заполнен'
       END AS phone_status
FROM customers
ORDER BY customer_id;

-- 4. Показать оплаченные и доставленные заказы с ФИО покупателя, категорией, названием товара и суммой позиции (INNER JOIN 4 таблиц)
SELECT o.order_id,
       c.full_name AS customer_name,
       cat.name AS category_name,
       p.title AS product_title,
       oi.quantity,
       oi.unit_price,
       (oi.quantity * oi.unit_price) AS line_total,
       o.ordered_at
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON oi.order_id = o.order_id
INNER JOIN products p ON p.product_id = oi.product_id
INNER JOIN categories cat ON cat.category_id = p.category_id
WHERE o.status IN ('paid', 'shipped', 'delivered')
ORDER BY o.ordered_at, o.order_id, oi.order_item_id;

-- 5. Найти зарегистрированных покупателей, у которых нет ни одного заказа (LEFT JOIN)
SELECT c.customer_id,
       c.full_name,
       c.email,
       c.registered_at
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- 6. По каждому покупателю посчитать число активных (не отменённых) заказов, общую сумму и средний чек заказа (GROUP BY, COUNT, SUM, AVG)
WITH order_totals AS (
    SELECT o.order_id,
           o.customer_id,
           SUM(oi.quantity * oi.unit_price) AS order_sum
    FROM orders o
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status <> 'cancelled'
    GROUP BY o.order_id, o.customer_id
)
SELECT c.customer_id,
       c.full_name,
       COUNT(ot.order_id) AS orders_count,
       SUM(ot.order_sum) AS total_spent,
       ROUND(AVG(ot.order_sum), 2) AS avg_order_check
FROM customers c
INNER JOIN order_totals ot ON ot.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC, c.customer_id;

-- 7. Вывести покупателей, у которых оформлено 2 и более заказов (GROUP BY, HAVING)
SELECT c.customer_id,
       c.full_name,
       COUNT(o.order_id) AS total_orders_count
FROM customers c
INNER JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) >= 2
ORDER BY total_orders_count DESC, c.customer_id;

-- 8. Найти товары, цена которых выше средней цены по каталогу (подзапрос)
SELECT product_id,
       sku,
       title AS product_title,
       price,
       stock_qty
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
)
ORDER BY price DESC, product_id;

-- 9. Рассчитать выручку по категориям комплектующих (без отменённых заказов) и выбрать категории-лидеры с выручкой выше средней (CTE WITH)
WITH category_revenue AS (
    SELECT cat.category_id,
           cat.name AS category_name,
           SUM(oi.quantity) AS units_sold,
           SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM categories cat
    INNER JOIN products p ON p.category_id = cat.category_id
    INNER JOIN order_items oi ON oi.product_id = p.product_id
    INNER JOIN orders o ON o.order_id = oi.order_id
    WHERE o.status <> 'cancelled'
    GROUP BY cat.category_id, cat.name
)
SELECT category_id,
       category_name,
       units_sold,
       total_revenue
FROM category_revenue
WHERE total_revenue > (SELECT AVG(total_revenue) FROM category_revenue)
ORDER BY total_revenue DESC;

-- 10. Пронумеровать товары по убыванию цены внутри каждой категории с помощью оконной функции (ROW_NUMBER, OVER, PARTITION BY)
SELECT p.product_id,
       c.name AS category_name,
       p.sku,
       p.title AS product_title,
       p.price,
       ROW_NUMBER() OVER (
           PARTITION BY p.category_id
           ORDER BY p.price DESC, p.product_id ASC
       ) AS price_rank_in_category
FROM products p
INNER JOIN categories c ON c.category_id = p.category_id
ORDER BY c.name, price_rank_in_category;
