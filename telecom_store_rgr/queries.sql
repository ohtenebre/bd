-- 1. Полный каталог товаров с категорией, производителем и поставщиком
SELECT
    p.name AS product_name,
    p.sku,
    c.name AS category,
    m.name AS manufacturer,
    s.name AS supplier,
    p.price,
    p.stock_qty
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN manufacturers m ON p.manufacturer_id = m.manufacturer_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
ORDER BY p.price DESC;

-- 2. GROUP BY и HAVING: категории с выручкой больше 150 000
SELECT
    c.name AS category_name,
    SUM(s.quantity) AS total_sold_qty,
    SUM(s.quantity * s.unit_price) AS total_revenue
FROM categories c
JOIN products p ON p.category_id = c.category_id
JOIN sales s ON s.product_id = p.product_id
GROUP BY c.category_id, c.name
HAVING SUM(s.quantity * s.unit_price) > 150000.00
ORDER BY total_revenue DESC;

-- 3. Выполненные заказы с сортировкой по дате и ID
SELECT
    o.order_id,
    o.order_date,
    c.full_name,
    p.name AS product_name,
    (s.quantity * s.unit_price) AS position_total
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN sales s ON o.order_id = s.order_id
JOIN products p ON s.product_id = p.product_id
WHERE o.status = 'Выполнен'
ORDER BY o.order_date DESC, o.order_id DESC;

-- 4. Товары Cisco и Huawei с остатком меньше 10
SELECT
    p.name AS product_name,
    p.sku,
    m.name AS manufacturer,
    p.price,
    p.stock_qty
FROM products p
JOIN manufacturers m ON p.manufacturer_id = m.manufacturer_id
WHERE p.stock_qty < 10
  AND m.name IN ('Cisco', 'Huawei')
ORDER BY p.stock_qty ASC, p.price DESC;

-- 5. Продажи и выручка по способам оплаты
SELECT
    s.payment_method,
    COUNT(*) AS sales_lines_count,
    SUM(s.quantity) AS total_units_sold,
    SUM(s.quantity * s.unit_price) AS total_revenue
FROM sales s
GROUP BY s.payment_method
ORDER BY total_revenue DESC;

-- 6. Остатки и их стоимость по поставщикам (LEFT JOIN + COALESCE)
SELECT
    sup.name AS supplier_name,
    sup.contact_phone,
    COUNT(p.product_id) AS products_count,
    COALESCE(SUM(p.stock_qty), 0) AS total_stock_units,
    COALESCE(SUM(p.price * p.stock_qty), 0.00) AS stock_value
FROM suppliers sup
LEFT JOIN products p ON sup.supplier_id = p.supplier_id
GROUP BY sup.supplier_id, sup.name, sup.contact_phone
ORDER BY stock_value DESC;

-- 7. Подзапрос: товары дороже средней цены по каталогу
SELECT
    name AS product_name,
    sku,
    price,
    (SELECT ROUND(AVG(price), 2) FROM products) AS avg_catalog_price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- 8. ORDER BY + LIMIT: топ-3 самых дорогих товара
SELECT
    p.name AS product_name,
    p.sku,
    m.name AS manufacturer,
    p.price
FROM products p
JOIN manufacturers m ON p.manufacturer_id = m.manufacturer_id
ORDER BY p.price DESC
LIMIT 3;

-- 9. WITH (CTE): сумма покупок по клиентам
WITH buy_sum_cte AS (
    SELECT
        c.customer_id,
        c.full_name,
        COALESCE(SUM(s.quantity * s.unit_price), 0.00) AS total_spent
    FROM customers c
    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
       AND o.status = 'Выполнен'
    LEFT JOIN sales s
        ON o.order_id = s.order_id
    GROUP BY c.customer_id, c.full_name
)
SELECT
    full_name,
    total_spent
FROM buy_sum_cte
ORDER BY total_spent DESC;

-- 10. UPDATE: списание остатка товара со склада
BEGIN;

UPDATE products
SET stock_qty = stock_qty - 2
WHERE product_id = 1
  AND stock_qty >= 2;

SELECT product_id, name, stock_qty
FROM products
WHERE product_id = 1;

ROLLBACK;

-- 11. DELETE: удаление отменённых заказов без продаж
BEGIN;

DELETE FROM orders o
WHERE o.status = 'Отменён'
  AND NOT EXISTS (
      SELECT 1
      FROM sales s
      WHERE s.order_id = o.order_id
  );

SELECT * FROM orders ORDER BY order_id;

ROLLBACK;
