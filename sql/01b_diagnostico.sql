-- ==========================================================
-- DIAGNÓSTICO DOS DADOS BRUTOS (antes da conversão/limpeza)
-- Objetivo: entender o que existe nas tabelas raw_* antes de converter.
-- Os achados e as decisões de cada item estão em docs/decisoes.md
-- ==========================================================
USE olist;

-- 1. Quantos pedidos há em cada status?
SELECT order_status, COUNT(order_status) AS quantidade FROM raw_orders
GROUP BY order_status
ORDER BY quantidade DESC;

-- 2. Datas de entrega: vazias ('') ou NULL?
SELECT
    SUM(CASE WHEN order_delivered_customer_date = '' THEN 1 ELSE 0 END) AS linhas_vazias,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS linhas_nulas
FROM raw_orders;

-- 3a. Há duplicidade em order_id?
SELECT COUNT(*) AS total, COUNT(DISTINCT order_id) AS ids FROM raw_orders;

-- 3b. customer_id (um por pedido) contra customer_unique_id (um por pessoa)
SELECT COUNT(DISTINCT customer_id), COUNT(DISTINCT customer_unique_id) FROM raw_customers;

-- 4a. Algum item aponta para um pedido que não existe?
SELECT it.order_id, ord.order_id FROM raw_order_items AS it LEFT JOIN raw_orders AS ord
ON it.order_id = ord.order_id
WHERE ord.order_id IS NULL;

-- 4b. Produtos sem categoria
SELECT product_id, product_category_name FROM raw_products
WHERE product_category_name IS NULL OR TRIM(product_category_name) = '';

-- 5. Formas de pagamento (nº de linhas, não de pedidos)
SELECT payment_type, COUNT(*) AS quantidade FROM raw_order_payments
GROUP BY payment_type
ORDER BY quantidade DESC;

-- ---------- Checagens adicionais ----------

-- A. Pedidos 'delivered' com data de entrega vazia
SELECT order_status, COUNT(*) AS entrega_vazia FROM raw_orders
WHERE order_status = 'delivered' AND TRIM(order_delivered_customer_date) = ''
GROUP BY order_status;

-- B. Quantos pedidos têm mais de uma linha de pagamento?
WITH pedidos AS (
    SELECT order_id, COUNT(payment_type) AS qtd_pagamento FROM raw_order_payments
    GROUP BY order_id
    HAVING qtd_pagamento > 1
)
SELECT COUNT(*) AS pedidos_filtrados FROM pedidos;

-- C. Categorias de produtos sem tradução
SELECT DISTINCT pro.product_category_name
FROM raw_products AS pro
LEFT JOIN raw_category_translation AS tr
       ON pro.product_category_name = tr.product_category_name
WHERE tr.product_category_name IS NULL OR tr.product_category_name_english = '';
