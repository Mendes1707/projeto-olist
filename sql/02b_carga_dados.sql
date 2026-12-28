-- ==========================================================
-- CARGA: das tabelas brutas (raw_*) para as tabelas limpas
-- Pré-requisitos: 01_tabelas_brutas.sql e 02_tabelas_limpas.sql já
-- executados, e os CSVs já importados nas tabelas raw_*.
-- Regras de conversão (decisões em docs/decisoes.md):
--   * texto vazio ('') vira NULL (NULLIF) antes de converter;
--   * datas: STR_TO_DATE com formato explícito;
--   * números: CAST; categoria vazia vira 'sem_categoria'.
-- Para refazer uma carga: TRUNCATE TABLE <tabela_limpa>; (nunca as raw_).
-- ==========================================================
USE olist;

INSERT INTO customers
    (customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state)
SELECT customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state
FROM raw_customers;

INSERT INTO orders (
    order_id, customer_id, order_status,
    order_purchase_timestamp, order_approved_at,
    order_delivered_carrier_date, order_delivered_customer_date,
    order_estimated_delivery_date
)
SELECT
    order_id, customer_id, order_status,
    STR_TO_DATE(NULLIF(TRIM(order_purchase_timestamp), ''), '%Y-%m-%d %H:%i:%s'),
    STR_TO_DATE(NULLIF(TRIM(order_approved_at), ''), '%Y-%m-%d %H:%i:%s'),
    STR_TO_DATE(NULLIF(TRIM(order_delivered_carrier_date), ''), '%Y-%m-%d %H:%i:%s'),
    STR_TO_DATE(NULLIF(TRIM(order_delivered_customer_date), ''), '%Y-%m-%d %H:%i:%s'),
    STR_TO_DATE(NULLIF(TRIM(order_estimated_delivery_date), ''), '%Y-%m-%d %H:%i:%s')
FROM raw_orders;

INSERT INTO order_items (
    order_id, order_item_id, product_id, seller_id,
    shipping_limit_date, price, freight_value
)
SELECT
    order_id,
    CAST(NULLIF(TRIM(order_item_id), '') AS UNSIGNED),
    product_id,
    seller_id,
    STR_TO_DATE(NULLIF(TRIM(shipping_limit_date), ''), '%Y-%m-%d %H:%i:%s'),
    CAST(NULLIF(TRIM(price), '') AS DECIMAL(10, 2)),
    CAST(NULLIF(TRIM(freight_value), '') AS DECIMAL(10, 2))
FROM raw_order_items;

INSERT INTO order_payments (
    order_id, payment_sequential, payment_type,
    payment_installments, payment_value
)
SELECT
    order_id,
    CAST(NULLIF(TRIM(payment_sequential), '') AS UNSIGNED),
    payment_type,
    CAST(NULLIF(TRIM(payment_installments), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(payment_value), '') AS DECIMAL(10, 2))
FROM raw_order_payments;

INSERT INTO products (
    product_id, product_category_name,
    product_name_lenght, product_description_lenght, product_photos_qty,
    product_weight_g, product_lenght_cm, product_height_cm, product_width_cm
)
SELECT
    product_id,
    COALESCE(NULLIF(TRIM(product_category_name), ''), 'sem_categoria'),
    CAST(NULLIF(TRIM(product_name_lenght), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(product_description_lenght), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(product_photos_qty), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(product_weight_g), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(product_lenght_cm), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(product_height_cm), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(product_width_cm), '') AS UNSIGNED)
FROM raw_products;

INSERT INTO category_translation (product_category_name, product_category_name_english)
SELECT
    NULLIF(TRIM(product_category_name), ''),
    NULLIF(TRIM(product_category_name_english), '')
FROM raw_category_translation;

-- ---------- Conferência de contagens (bruta = limpa em cada linha) ----------
SELECT 'customers' AS tabela, (SELECT COUNT(*) FROM raw_customers) AS bruta, (SELECT COUNT(*) FROM customers) AS limpa
UNION ALL
SELECT 'orders', (SELECT COUNT(*) FROM raw_orders), (SELECT COUNT(*) FROM orders)
UNION ALL
SELECT 'order_items', (SELECT COUNT(*) FROM raw_order_items), (SELECT COUNT(*) FROM order_items)
UNION ALL
SELECT 'order_payments', (SELECT COUNT(*) FROM raw_order_payments), (SELECT COUNT(*) FROM order_payments)
UNION ALL
SELECT 'products', (SELECT COUNT(*) FROM raw_products), (SELECT COUNT(*) FROM products);

-- ---------- Integridade referencial (todas devem retornar vazio) ----------

-- Todo customer_id de orders existe em customers?
SELECT ord.customer_id, cus.customer_id FROM orders AS ord LEFT JOIN customers AS cus
ON ord.customer_id = cus.customer_id
WHERE cus.customer_id IS NULL;

-- Todo product_id de order_items existe em products?
SELECT it.product_id, pro.product_id FROM order_items AS it LEFT JOIN products AS pro
ON it.product_id = pro.product_id
WHERE pro.product_id IS NULL;

-- Todo order_id de order_payments existe em orders?
SELECT pay.order_id, ord.order_id FROM order_payments AS pay LEFT JOIN orders AS ord
ON pay.order_id = ord.order_id
WHERE ord.order_id IS NULL;
