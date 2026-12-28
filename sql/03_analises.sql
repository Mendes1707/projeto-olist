-- ==========================================================
-- ANÁLISES: as 5 perguntas de negócio do projeto
-- Banco: olist (tabelas limpas). Decisões gerais em docs/decisoes.md
-- ==========================================================
USE olist;

-- ==========================================================
-- PERGUNTA 1: como evoluiu o faturamento mês a mês?
-- Cada linha do resultado: um mês, com nº de pedidos, faturamento
--   e variação percentual sobre o mês anterior.
-- Definições:
--   * Faturamento = soma de order_items.price (produtos, sem frete)
--   * Apenas pedidos com status 'delivered'
--   * Mês de referência: data da compra (order_purchase_timestamp)
-- Período: 2017-01 a 2018-08. Ficaram de fora set, out e dez/2016
--   (1 a 265 pedidos por mês; R$ 40.470,98, cerca de 0,31% do total),
--   porque as variações percentuais seriam enganosas.
-- Validação: soma do faturamento no período = 13.181.027,13
--   (total geral 13.221.498,11 menos o que ficou de fora).
-- Exportar para: resultados/01_faturamento_mensal.csv
-- ==========================================================
WITH faturamento_mensal AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS mes,
           COUNT(DISTINCT o.order_id) AS qtd_pedidos,
           SUM(oi.price) AS faturamento
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
    GROUP BY mes
),
com_anterior AS (
    SELECT mes, qtd_pedidos, faturamento,
           LAG(faturamento) OVER (ORDER BY mes) AS faturamento_anterior
    FROM faturamento_mensal
)
SELECT mes,
       qtd_pedidos,
       ROUND(faturamento, 2) AS faturamento,
       ROUND(faturamento_anterior, 2) AS faturamento_anterior,
       ROUND((faturamento - faturamento_anterior)
             / NULLIF(faturamento_anterior, 0) * 100, 2) AS variacao_pct
FROM com_anterior
ORDER BY mes;

-- ==========================================================
-- PERGUNTA 2: quais categorias geram mais receita?
-- Cada linha do resultado: uma categoria, nº de pedidos, nº de itens,
--   receita total, participação (%) e acumulado (R$ e %).
-- Definições:
--   * Receita = soma de order_items.price (produtos, sem frete)
--   * Apenas pedidos com status 'delivered'
--   * Produtos sem categoria aparecem como 'sem_categoria' (tratado
--     na carga da tabela products)
--   * qtd_pedidos NÃO soma o total de pedidos: um pedido pode ter
--     itens de várias categorias
-- Período: todo o conjunto de dados (sem corte de datas).
-- Destaque: o acumulado até a 5ª posição mostra quanto as 5 maiores
--   categorias somam juntas (valor e % sobre o total entregue).
-- Validação: último receita_acumulada = 13.221.498,11 (= total de
--   order_items de pedidos entregues); acumulado final = 100%;
--   74 categorias. Pergunta 1 (13.181.027,13) + 2016 (40.470,98)
--   = 13.221.498,11.
-- Exportar para: resultados/02_receita_categorias.csv
-- ==========================================================
WITH receita_por_categoria AS (
    SELECT
        p.product_category_name AS categoria,
        COUNT(DISTINCT o.order_id) AS qtd_pedidos,
        COUNT(*) AS qtd_itens,
        SUM(oi.price) AS receita
    FROM order_items AS oi
    JOIN orders AS o
        ON o.order_id = oi.order_id
    JOIN products AS p
        ON p.product_id = oi.product_id
    WHERE o.order_status = 'delivered'
    GROUP BY p.product_category_name
),
metricas AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY receita DESC) AS ranking,
        REPLACE(categoria, '_', ' ') AS categoria_exibicao,
        qtd_pedidos,
        qtd_itens,
        ROUND(receita, 2) AS receita_categoria,
        ROUND((receita / SUM(receita) OVER ()) * 100, 2) AS participacao_pct,
        ROUND(
            SUM(receita) OVER (
                ORDER BY receita DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ),
            2
        ) AS receita_acumulada,
        ROUND(
            (
                SUM(receita) OVER (
                    ORDER BY receita DESC
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                ) / SUM(receita) OVER ()
            ) * 100,
            2
        ) AS participacao_acumulada_pct
    FROM receita_por_categoria
)
SELECT *
FROM metricas
ORDER BY ranking;

-- ==========================================================
-- PERGUNTA 3: quais estados contêm mais clientes?
-- Cada linha do resultado: UF do cliente e total de clientes únicos.
-- Definições:
--   * Contagem por COUNT(DISTINCT customer_unique_id), pois cada
--     pedido gera um novo customer_id na base.
--   * Sem filtro de status (leitura direta de customers) para medir
--     alcance geográfico total da base captada, e não receita realizada.
-- Validação: a soma da coluna clientes é 96.136, e o total de clientes únicos é 96.096.
-- Exportar para: resultados/03_clientes_estado.csv
-- ==========================================================
SELECT
    customer_state AS clientes_estado,
    COUNT(DISTINCT customer_unique_id) AS clientes
FROM customers
GROUP BY customer_state
ORDER BY clientes DESC;

-- Auditoria (pergunta 3): pessoas que aparecem em mais de um estado
SELECT COUNT(*) AS pessoas_em_mais_de_um_estado
FROM (
    SELECT customer_unique_id
    FROM customers
    GROUP BY customer_unique_id
    HAVING COUNT(DISTINCT customer_state) > 1
) AS t;

-- ==========================================================
-- PERGUNTA 4: qual a forma de pagamento mais usada?
-- Cada linha do resultado: modalidade, nº de pedidos distintos,
--   valor total pago e percentual sobre o total de pedidos únicos.
-- Definições:
--   * Apenas pedidos com status 'delivered'.
--   * Um pedido pago com mais de uma modalidade (ex.: cartão + voucher)
--     conta em todas elas; por isso os percentuais somam mais de 100%
--     (102,26% neste resultado).
--   * valor_total_pago = soma de payment_value (o que o cliente pagou);
--     não é a mesma medida da receita de produtos das perguntas 1 e 2.
--     A soma é 15.422.461,77, contra 13.221.498,11 de produtos.
--     (diferença de 2.200.963,66: frete entregue = 2.198.275,64,
--     mais 2.688,02 de diferença residual entre tabelas/pagamentos).
--   * Registros 'not_defined': não aparecem no resultado entregue;
--     auditoria anterior confirmou 3 linhas com payment_value = 0.00
--     em pedidos 'canceled'.
-- Exportar para: resultados/04_formas_pagamento.csv
-- ==========================================================
WITH pagamentos AS (
    SELECT
        op.order_id,
        op.payment_type,
        op.payment_value
    FROM order_payments AS op
    JOIN orders AS o
        ON o.order_id = op.order_id
    WHERE o.order_status = 'delivered'
)
SELECT
    payment_type AS forma_pagamento,
    COUNT(DISTINCT order_id) AS pedidos,
    ROUND(SUM(payment_value), 2) AS valor_total_pago,
    ROUND(
        COUNT(DISTINCT order_id)
        / (SELECT COUNT(DISTINCT order_id) FROM pagamentos) * 100,
        2
    ) AS pct_pedidos
FROM pagamentos
GROUP BY payment_type
ORDER BY pedidos DESC;

-- Auditoria (pergunta 4): as linhas 'not_defined'
SELECT
    op.*,
    o.order_status,
    o.order_purchase_timestamp
FROM order_payments AS op
LEFT JOIN orders AS o
    ON o.order_id = op.order_id
WHERE op.payment_type = 'not_defined';

-- ==========================================================
-- PERGUNTA 5: qual a porcentagem dos pedidos entregues com atraso?
-- Resultado: total de entregues válidos, atrasados, no prazo e % de atraso.
-- Definições:
--   * Atraso = DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date).
--     A comparação usa apenas a data (ignorando horas), pois a data estimada
--     vem zerada em 00:00:00; entregas no próprio dia prometido contam no prazo.
--   * Denominador = 96.470 pedidos 'delivered' com data de entrega preenchida.
--   * Exceção: 8 pedidos 'delivered' sem data (NULL) foram excluídos do cálculo.
-- Validação: atrasados (6.534) + no prazo (89.936) = 96.470 pedidos
--   válidos; 8 pedidos 'delivered' sem data de entrega (de 96.478)
--   ficaram de fora do cálculo. Atraso = 6,77%.
-- Exportar para: resultados/05_atraso_entregas.csv
-- ==========================================================
SELECT
    COUNT(*) AS total_entregues_validos,
    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END
    ) AS pedidos_atrasados,
    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date) <= DATE(order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END
    ) AS pedidos_no_prazo,
    ROUND(
        (
            SUM(
                CASE
                    WHEN DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)
                    THEN 1
                    ELSE 0
                END
            ) / COUNT(*)
        ) * 100,
        2
    ) AS pct_atraso
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

-- Auditoria (pergunta 5): pedidos 'delivered' sem data de entrega
SELECT
    COUNT(*) AS total_status_delivered,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS entregues_sem_data
FROM orders
WHERE order_status = 'delivered';
