# Diário de decisões: Projeto Olist

Registros das decisões do projeto. Cada item traz o que encontrei nos dados (achado) e o que decidi fazer (decisão).
As consultas correspondentes estão em `sql/01b_diagnostico.sql` e `sql/03_analises.sql`.

## 1. Dados e ferramentas

- Fonte: Brazilian E-Commerce Public Dataset by Olist (Kaggle), com cerca de 100 mil pedidos entre 2016 e 2018.
- Ferramentas: MySQL (Workbench) para importação, limpeza e análise; Excel online e Power BI para o dashboard.
- Camadas: tabelas brutas (`raw_*`, tudo como texto) e tabelas limpas (com tipos e chaves).

## 2. Limpeza e qualidade dos dados

**1. Status dos pedidos**
- Achado: além dos pedidos entregues e enviados, "cancelados" ocupa a terceira posição (625) e "indisponíveis" a seguinte (609), o que indica algum grau de indisponibilidade de produtos ou outros problemas, e um pequeno grau de desistência por parte dos clientes.
- Decisão: faturamento, categorias e pagamentos consideram apenas pedidos `delivered`. Pedidos ainda em andamento ficam de fora, o que subestima um pouco o final do período.

**2. Datas de entrega vazias**
- Achado: a importação gravou os pedidos sem data de entrega como texto vazio: 2.965 linhas vazias e nenhuma `NULL`.
- Decisão: converter texto vazio em `NULL` antes de transformar em data (`NULLIF` + `STR_TO_DATE`).

**3. Duplicidade e identificadores**
- Achado: `order_id` não tem duplicatas nem nulos, sendo candidato a chave primária.
- Achado: há 99.441 `customer_id` e 96.096 `customer_unique_id`, ou seja, alguns clientes compraram mais de uma vez.
- Decisão: contar pessoas por `customer_unique_id`, porque o `customer_id` identifica o pedido.

**4. Integridade e categorias**
- Achado: todo item de pedido aponta para um pedido existente.
- Achado: 610 produtos sem categoria.
- Decisão: preencher a categoria vazia com `sem_categoria` na carga da tabela `products`.

**5. Formas de pagamento**
- Achado: `credit_card` (76.795 linhas), `boleto` (19.784), `voucher` (5.775), `debit_card` (1.529) e `not_defined` (3). Essas contagens são de linhas de pagamento, não de pedidos.
- Decisão: manter `not_defined` na tabela tratada. Nas análises, o filtro de pedidos entregues já as deixa de fora.

**6. Pedidos `delivered` sem data de entrega**
- Achado: 8 pedidos com status `delivered` e data de entrega vazia (de 96.478).
- Decisão: ficam de fora do cálculo de atraso, registrados como inconsistência da base.

**7. Pedidos com mais de uma forma de pagamento**
- Achado: 2.961 pedidos têm mais de uma linha de pagamento.
- Decisão: na pergunta 4, o pedido conta em todas as modalidades usadas; por isso os percentuais somam mais de 100% (102,26%).

**8. Categorias sem tradução**
- Achado: duas categorias de produtos não têm tradução para o inglês: `pc_gamer` e `portateis_cozinha_e_preparadores_de_alimentos`.
- Decisão: usar os nomes em português em todo o projeto (com `_` trocado por espaço na exibição). A tabela de tradução foi mantida no esquema relacional para integridade da base original, mas não é utilizada nas consultas finais.

## 3. Análises: definições e descobertas

### Pergunta 1: evolução do faturamento mês a mês
- Definições: faturamento = soma do preço dos itens (sem frete), pedidos entregues, mês da compra. Período de 2017-01 a 2018-08; ficaram de fora set, out e dez/2016 (R$ 40.470,98, cerca de 0,31% do total).
- Novembro de 2017 foi o pico: R$ 987,8 mil e 7.289 pedidos.
- 2018 se estabilizou: de janeiro a agosto o faturamento ficou entre R$ 826 mil e R$ 978 mil por mês, sem ultrapassar o pico anterior.

### Pergunta 2: categorias que geram mais receita
- Definições: receita = soma do preço dos itens (sem frete), pedidos entregues, todo o período. O total (R$ 13.221.498,11) fecha com a pergunta 1 mais o que ficou de fora em 2016.
- Volume não é receita: `cama_mesa_banho` vende mais itens (10.953) do que qualquer outra, mas fica em 3º em receita, enquanto `relogios_presentes` vende só 5.859 itens e é 2º.
- Concentração: as 5 maiores categorias somam 39,8% da receita, e com 8 categorias passa dos 50%.

### Pergunta 3: estados com mais clientes
- Definições: clientes únicos por estado, sem filtro de status (alcance da base, não receita).
- São Paulo lidera com 40.302 clientes.
- Os três primeiros estados estão na região Sudeste (SP, RJ e MG), o que mostra a concentração da carteira de clientes nessa área.

### Pergunta 4: forma de pagamento mais usada
- Definições: pedidos entregues; pedido com mais de uma modalidade conta em todas; `valor_total_pago` é o que o cliente pagou, não a receita de produtos.
- O cartão de crédito domina: aparece em 77,02% dos pedidos entregues e movimenta R$ 12,1 milhões.
- O boleto é o segundo: 19,89% dos pedidos e R$ 2,77 milhões, distante do primeiro lugar.

### Pergunta 5: pedidos entregues com atraso
- Definições: atraso = data de entrega depois da data estimada, comparando só as datas (a estimada vem sem horário). Denominador de 96.470 pedidos entregues com data preenchida.
- 6,77% dos pedidos entregues chegaram depois da data estimada (6.534 de 96.470); os outros 89.936 chegaram no prazo ou antes.
- 8 pedidos `delivered` sem data de entrega ficaram fora do cálculo.
