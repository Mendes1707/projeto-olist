-- =====================================================================
-- PROJETO OLIST - ETAPA 2: TABELAS BRUTAS ("raw")
-- Cria o banco "olist" e 6 tabelas onde TODAS as colunas são texto.
-- Motivo: importar os CSVs "como vieram", sem o MySQL tentar converter nada.
-- Os nomes das colunas são os ORIGINAIS do dataset, inclusive os com
-- erro de grafia ("lenght").
-- =====================================================================

CREATE DATABASE IF NOT EXISTS olist
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_unicode_ci;

USE olist;

CREATE TABLE IF NOT EXISTS raw_customers (
    customer_id              VARCHAR(40),
    customer_unique_id       VARCHAR(40),
    customer_zip_code_prefix VARCHAR(10),
    customer_city            VARCHAR(80),
    customer_state           VARCHAR(5)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE IF NOT EXISTS raw_orders (
    order_id                      VARCHAR(40),
    customer_id                   VARCHAR(40),
    order_status                  VARCHAR(20),
    order_purchase_timestamp      VARCHAR(30),
    order_approved_at             VARCHAR(30),
    order_delivered_carrier_date  VARCHAR(30),
    order_delivered_customer_date VARCHAR(30),
    order_estimated_delivery_date VARCHAR(30)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE IF NOT EXISTS raw_order_items (
    order_id            VARCHAR(40),
    order_item_id       VARCHAR(10),
    product_id          VARCHAR(40),
    seller_id           VARCHAR(40),
    shipping_limit_date VARCHAR(30),
    price               VARCHAR(20),
    freight_value       VARCHAR(20)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE IF NOT EXISTS raw_order_payments (
    order_id             VARCHAR(40),
    payment_sequential   VARCHAR(10),
    payment_type         VARCHAR(30),
    payment_installments VARCHAR(10),
    payment_value        VARCHAR(20)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE IF NOT EXISTS raw_products (
    product_id                 VARCHAR(40),
    product_category_name      VARCHAR(80),
    product_name_lenght        VARCHAR(20),
    product_description_lenght VARCHAR(20),
    product_photos_qty         VARCHAR(20),
    product_weight_g           VARCHAR(20),
    product_lenght_cm          VARCHAR(20),
    product_height_cm          VARCHAR(20),
    product_width_cm           VARCHAR(20)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE IF NOT EXISTS raw_category_translation (
    product_category_name         VARCHAR(80),
    product_category_name_english VARCHAR(80)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
