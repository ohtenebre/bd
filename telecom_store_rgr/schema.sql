CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    description TEXT
); -- Telecom-equipment categories

CREATE TABLE manufacturers (
    manufacturer_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    country VARCHAR(60)
); -- Equipment manufacturers

CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    contact_phone VARCHAR(30),
    email VARCHAR(100)
); -- Equipment suppliers

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    category_id INT REFERENCES categories(category_id),
    manufacturer_id INT REFERENCES manufacturers(manufacturer_id),
    supplier_id INT REFERENCES suppliers(supplier_id),
    name VARCHAR(100),
    sku VARCHAR(50), -- Stock Keeping Unit
    price NUMERIC(10, 2),
    stock_qty INT -- Quantity
); -- Product catalog and stock levels

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150),
    customer_type VARCHAR(30),
    phone VARCHAR(30),
    email VARCHAR(100)
); -- Buyers (private and corporate)

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE,
    status VARCHAR(30)
); -- Customer orders

CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    unit_price NUMERIC(10, 2),
    sale_date TIMESTAMP,
    payment_method VARCHAR(30)
); -- Sales completed against orders

ALTER TABLE categories
    ALTER COLUMN name SET NOT NULL,
    ADD CONSTRAINT uq_categories_name UNIQUE (name);

ALTER TABLE manufacturers
    ALTER COLUMN name SET NOT NULL,
    ALTER COLUMN country SET NOT NULL,
    ADD CONSTRAINT uq_manufacturers_name UNIQUE (name);

ALTER TABLE suppliers
    ALTER COLUMN name SET NOT NULL,
    ALTER COLUMN contact_phone SET NOT NULL,
    ADD CONSTRAINT uq_suppliers_name UNIQUE (name),
    ADD CONSTRAINT uq_suppliers_phone UNIQUE (contact_phone),
    ADD CONSTRAINT uq_suppliers_email UNIQUE (email);

ALTER TABLE products
    ALTER COLUMN category_id SET NOT NULL,
    ALTER COLUMN manufacturer_id SET NOT NULL,
    ALTER COLUMN supplier_id SET NOT NULL,
    ALTER COLUMN name SET NOT NULL,
    ALTER COLUMN sku SET NOT NULL,
    ALTER COLUMN price SET NOT NULL,
    ALTER COLUMN stock_qty SET NOT NULL,
    ADD CONSTRAINT uq_products_sku UNIQUE (sku),
    ADD CONSTRAINT chk_products_price CHECK (price > 0),
    ADD CONSTRAINT chk_products_stock_qty CHECK (stock_qty >= 0);

ALTER TABLE customers
    ALTER COLUMN full_name SET NOT NULL,
    ALTER COLUMN customer_type SET NOT NULL,
    ALTER COLUMN phone SET NOT NULL,
    ADD CONSTRAINT uq_customers_phone UNIQUE (phone),
    ADD CONSTRAINT uq_customers_email UNIQUE (email),
    ADD CONSTRAINT chk_customers_type CHECK (customer_type IN ('Физлицо', 'Юрлицо'));

ALTER TABLE orders
    ALTER COLUMN customer_id SET NOT NULL,
    ALTER COLUMN order_date SET NOT NULL,
    ALTER COLUMN status SET NOT NULL,
    ADD CONSTRAINT chk_orders_status CHECK (status IN ('В обработке', 'Оплачен', 'Выполнен', 'Отменён'));

ALTER TABLE sales
    ALTER COLUMN order_id SET NOT NULL,
    ALTER COLUMN product_id SET NOT NULL,
    ALTER COLUMN quantity SET NOT NULL,
    ALTER COLUMN unit_price SET NOT NULL,
    ALTER COLUMN sale_date SET NOT NULL,
    ALTER COLUMN payment_method SET NOT NULL,
    ADD CONSTRAINT chk_sales_quantity CHECK (quantity > 0),
    ADD CONSTRAINT chk_sales_unit_price CHECK (unit_price > 0),
    ADD CONSTRAINT chk_sales_payment_method CHECK (payment_method IN ('Безналичный расчёт', 'Карта', 'СБП', 'Наличные'));

CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_sales_product_id ON sales(product_id);