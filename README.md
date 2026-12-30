# Projeto Olist: análise de vendas de e-commerce

Análise de dados de um e-commerce brasileiro (Olist) com SQL (MySQL), Excel e Power BI. O projeto responde a cinco perguntas de negócio sobre receita, categorias, clientes por estado, formas de pagamento e atrasos de entrega.

![Dashboard Projeto Olist](dashboard/olist_dashboard.png)

Versão em PDF: [dashboard/olist_dashboard.pdf](dashboard/olist_dashboard.pdf)

## Perguntas de negócio

1. Como evoluiu o faturamento mensal ao longo do período analisado?
2. Quais categorias de produtos concentram a maior parte da receita?
3. Como se distribui a base de clientes por estado?
4. Quais formas de pagamento aparecem com maior frequência nos pedidos entregues?
5. Qual é o volume e o percentual de pedidos entregues com atraso?

## Dados

- **Fonte:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Conteúdo:** pedidos feitos entre 2016 e 2018, em 9 arquivos CSV. Usei 6: clientes, pedidos, itens, pagamentos, produtos e tradução de categorias.
- **Licença:** CC BY-NC-SA 4.0.
- **Período analisado:** a evolução mensal usa jan/2017 a ago/2018 (os meses de 2016 têm pouquíssimos pedidos e deixariam as variações enganosas). As demais perguntas usam todo o período.

## Como foi feito

1. **Importação** dos CSVs para o MySQL em tabelas brutas, todas como texto (`sql/01_tabelas_brutas.sql`).
2. **Diagnóstico** dos dados: campos vazios, duplicidade, integridade, categorias sem nome (`sql/01b_diagnostico.sql`).
3. **Limpeza e conversão** para tabelas com tipos e chaves (`sql/02_tabelas_limpas.sql` e `sql/02b_carga_dados.sql`).
4. **Análises em SQL** (`sql/03_analises.sql`): cada consulta traz a pergunta, as definições e a validação no cabeçalho. Os resultados foram exportados para `resultados/`.
5. **Visualização básica em Excel** 
6. **Dashboard** no Power BI Desktop, construído a partir dos CSVs de `resultados/`.

As decisões tomadas em cada etapa estão registradas em [docs/decisoes.md](docs/decisoes.md).

## Principais descobertas

- **Faturamento:** cresceu de R$ 111,8 mil (jan/2017) para R$ 838,6 mil (ago/2018). O pico foi em nov/2017, com R$ 987,8 mil (+52,4% sobre outubro); em 2018 ficou estável.
- **Categorias:** as 5 maiores concentram 39,8% da receita, lideradas por beleza e saúde (R$ 1,23 mi) e relógios e presentes (R$ 1,17 mi).
- **Clientes:** São Paulo tem a maior base, com 40.302 clientes, bem à frente de Rio de Janeiro (12.384) e Minas Gerais (11.259).
- **Pagamento:** o cartão de crédito aparece em 77,0% dos pedidos entregues e o boleto em 19,9%. Como um pedido pode usar mais de uma forma, a soma passa de 100% (102,26%).
- **Entregas:** 6.534 pedidos chegaram com atraso, ou 6,77% dos pedidos entregues com data de entrega.

## Decisões e limitações

- **Escopo:** pedidos com status "entregue". Faturamento = soma do preço dos itens, sem frete.
- **Clientes por estado:** conta todos os clientes da base (sem filtro de status), pelo identificador único da pessoa.
- **Pagamentos:** um pedido pago com mais de uma forma conta em todas elas.
- **Atraso:** compara apenas as datas, porque a data estimada vem sem horário. 8 pedidos "entregues" sem data de entrega ficaram fora do cálculo.
- **Limitações:** são dados históricos (2016 a 2018); não há custos nem os motivos dos atrasos; as análises descrevem o que aconteceu, sem provar causas.


## Autor

Arthur Mendes do Nascimento, estudante de Análise e Desenvolvimento de Sistemas, para a área de dados.
