/* ============================================================
   SQL: Glow & Co. | Brand Action Performance (2023-2025)
   Anotações de estudo, dias 1 a 4
   Banco: glow_co.db   Tabela principal: sales
   Colunas de sales: week_start, year, store, city, state, brand,
            category, event_type, units_sold, gross_sales_brl,
            discounts_brl, net_sales_brl, cogs_brl, new_loyalty_members
   Tabelas criadas no dia 4: stores (store, city, state)
                             brands (brand, category)
   ============================================================ */


/* ------------------------------------------------------------
   ORDEM DAS PARTES DE UMA CONSULTA (decore esta ordem)

   SELECT   o que mostrar
   FROM     de qual tabela parte
   JOIN     junta outra tabela, ligando pela coluna em comum (ON)
   WHERE    filtra LINHAS (antes de agrupar)
   GROUP BY separa em grupos
   HAVING   filtra GRUPOS (depois de agrupar)
   ORDER BY ordena o resultado
   LIMIT    quantas linhas mostrar

   Regras que mais deram erro:
   - Texto vai entre aspas simples, escrito igual à tabela: 'Glow & Co. Batel'
   - "Diferente de" é <>        (event_type <> 'None')
   - FROM pede a TABELA (sales), nunca uma coluna (store)
   - GROUP BY usa a coluna que separa os grupos, nunca o resultado de uma conta
   - A divisão acontece antes da subtração: use parênteses
   - ROUND(conta, casas) recebe DOIS valores
   - A vírgula separa uma coluna da PRÓXIMA: a última coluna não leva vírgula
   - Termine cada consulta com ponto e vírgula (;)
   - CREATE TABLE roda uma vez só. Para rodar uma consulta de cada vez,
     selecione o texto dela e use Ctrl+Enter

   DOIS TIPOS DE NOME NUMA CONSULTA
   - Nomes que existem no banco (não dá para inventar, escreva igual):
     sales, stores, brands, store, brand, category, state, net_sales_brl...
   - Nomes que VOCÊ escolhe (podem ser trocados à vontade):
     apelidos de tabela (s, st, b) e apelidos de coluna (o que vem depois
     de AS, como total_sales, net_margin, action_flag)
   ------------------------------------------------------------ */



/* ============================================================
   DIA 1: SELECT, WHERE, ORDER BY, LIMIT, DISTINCT
   ============================================================ */

-- 1.1 Primeiras 10 linhas da tabela (* = todas as colunas)
SELECT *
FROM sales
LIMIT 10;

-- 1.2 Só algumas colunas, só 2025 (WHERE filtra linhas)
SELECT week_start, store, brand, net_sales_brl
FROM sales
WHERE year = 2025
LIMIT 10;

-- 1.3 Dois filtros juntos com AND: Velvet Studio em 2025
SELECT week_start, store, brand, net_sales_brl
FROM sales
WHERE year = 2025
  AND brand = 'Velvet Studio'
LIMIT 10;

-- 1.4 As 5 maiores semanas de venda da Velvet Studio em 2025
--     (ORDER BY ... DESC = do maior para o menor)
SELECT week_start, store, brand, net_sales_brl
FROM sales
WHERE year = 2025
  AND brand = 'Velvet Studio'
ORDER BY net_sales_brl DESC
LIMIT 5;

-- 1.5 Valores diferentes, sem repetição (DISTINCT logo depois do SELECT)
SELECT DISTINCT store
FROM sales;

-- 1.6 Semanas de ação da Batel em 2025 (três filtros)
--     "Semana de ação" = event_type diferente de 'None'
SELECT week_start, store, event_type, net_sales_brl
FROM sales
WHERE year = 2025
  AND store = 'Glow & Co. Batel'
  AND event_type <> 'None'
ORDER BY net_sales_brl DESC
LIMIT 10;



/* ============================================================
   DIA 2: AGREGAÇÕES (COUNT, SUM, AVG, ROUND) E GROUP BY
   Uma agregação resume muitas linhas em um número.
   ============================================================ */

-- 2.1 Quantas linhas tem a tabela? (esperado: 4710)
SELECT COUNT(*)
FROM sales;

-- 2.2 Soma das vendas líquidas em 2025 (esperado: 15718157.82)
SELECT SUM(net_sales_brl)
FROM sales
WHERE year = 2025;

-- 2.3 Vendas líquidas por marca em 2025
--     GROUP BY cria um grupo por marca e o SUM é calculado em cada grupo.
--     Confira: a soma das 5 linhas tem que dar o total do 2.2.
SELECT brand, SUM(net_sales_brl)
FROM sales
WHERE year = 2025
GROUP BY brand;

-- 2.4 Taxa de desconto por marca em 2025, em %
--     Fórmula do Tableau: descontos / vendas brutas
SELECT brand,
       ROUND(SUM(discounts_brl) / SUM(gross_sales_brl) * 100, 1) AS discount_rate
FROM sales
WHERE year = 2025
GROUP BY brand
ORDER BY discount_rate DESC;

-- 2.5 Margem líquida por marca em 2025, em %
--     (vendas líquidas - custo) / vendas líquidas
--     Atenção aos parênteses em volta da subtração.
SELECT brand,
       ROUND((SUM(net_sales_brl) - SUM(cogs_brl)) / SUM(net_sales_brl) * 100, 1) AS net_margin
FROM sales
WHERE year = 2025
GROUP BY brand
ORDER BY net_margin DESC;

-- 2.6 HAVING: só as marcas com margem abaixo de 60%
--     WHERE filtra linhas (antes) e HAVING filtra grupos (depois).
SELECT brand,
       ROUND((SUM(net_sales_brl) - SUM(cogs_brl)) / SUM(net_sales_brl) * 100, 1) AS net_margin
FROM sales
WHERE year = 2025
GROUP BY brand
HAVING net_margin < 60
ORDER BY net_margin DESC;

-- 2.7 Vendas e margem por loja em 2025
--     Conclusão: a margem é quase igual em todas as lojas (59,7% a 59,8%),
--     então o problema da Batel é de volume de vendas, não de margem.
SELECT store,
       SUM(net_sales_brl) AS total_net_sales,
       ROUND((SUM(net_sales_brl) - SUM(cogs_brl)) / SUM(net_sales_brl) * 100, 1) AS net_margin
FROM sales
WHERE year = 2025
GROUP BY store
ORDER BY net_margin DESC;



/* ============================================================
   DIA 3: CASE WHEN E DATAS
   ============================================================ */

-- 3.1 Action Flag em SQL (o IF do Tableau)
--     Tableau: IF [event_type] <> "None" THEN "Action" ELSE "No action" END
--     CASE cria uma COLUNA NOVA, calculada linha a linha.
SELECT week_start, store, event_type,
       CASE
         WHEN event_type <> 'None' THEN 'Action'
         ELSE 'No action'
       END AS action_flag
FROM sales
LIMIT 10;

-- 3.2 Lucro bruto médio de semanas de ação contra semanas sem ação, por marca
--     Reproduz o gráfico 2 do dashboard (ex.: Maison Noir 9335 e 8271).
--     GROUP BY aceita duas colunas.
SELECT brand,
       CASE
         WHEN event_type <> 'None' THEN 'Action'
         ELSE 'No action'
       END AS action_flag,
       ROUND(AVG(net_sales_brl - cogs_brl), 0) AS avg_gross_profit
FROM sales
WHERE year = 2025
GROUP BY brand, action_flag
ORDER BY brand, action_flag;

-- 3.3 Soma contra média por mês em 2025
--     strftime('%m', data) extrai o mês de uma data em texto.
--     A soma engana: maio tem 4 segundas e junho tem 5, então a soma de junho
--     parece maior. A média semanal corrige isso. (Soma e média concordam em
--     dezembro, o mês de maior venda.)
SELECT strftime('%m', week_start) AS month,
       ROUND(SUM(net_sales_brl), 0) AS total_sales,
       ROUND(AVG(net_sales_brl), 0) AS avg_weekly_sales
FROM sales
WHERE year = 2025
GROUP BY month
ORDER BY month;



/* ============================================================
   DIA 4: CRIAR TABELAS E JOIN
   Ideia: a cidade e o estado de cada loja se repetiam em centenas de linhas
   de sales. Num banco organizado, isso fica numa tabela só de lojas, e o
   JOIN junta as tabelas na hora da consulta, pela coluna em comum.
   ============================================================ */

-- 4.1 Criar a tabela stores: uma linha por loja
--     CREATE TABLE nome AS SELECT ... transforma o resultado de uma consulta
--     em uma tabela nova. Depois de criar, clique em Write Changes (Ctrl+S).
--     IF NOT EXISTS evita o erro "table already exists" se rodar de novo.
CREATE TABLE IF NOT EXISTS stores AS
SELECT DISTINCT store, city, state
FROM sales;

-- 4.2 Criar a tabela brands: uma linha por marca
CREATE TABLE IF NOT EXISTS brands AS
SELECT DISTINCT brand, category
FROM sales;

-- 4.3 Conferir as tabelas criadas (esperado: 6 lojas e 5 marcas)
SELECT * FROM stores;
SELECT * FROM brands;

-- 4.4 Primeiro JOIN: vendas de 2025 por categoria
--     A categoria não existe em sales, só em brands. Por isso o JOIN.
--       FROM sales AS s            parte de sales, apelidada de s (escolha nossa)
--       JOIN brands AS b           traz brands, apelidada de b (escolha nossa)
--       ON s.brand = b.brand       liga as tabelas pela coluna em comum: a marca
--     Cada coluna leva o apelido na frente (s.net_sales_brl, b.category) para
--     deixar claro de qual tabela ela vem.
--     Confira: a soma das 4 categorias dá o total de 2025 (15718157.82).
SELECT b.category, SUM(s.net_sales_brl) AS total_sales
FROM sales AS s
JOIN brands AS b ON s.brand = b.brand
WHERE s.year = 2025
GROUP BY b.category
ORDER BY total_sales DESC;

-- 4.5 JOIN com stores: vendas de 2025 por estado (5 estados, SP tem 2 lojas)
SELECT st.state, SUM(s.net_sales_brl) AS total_sales
FROM sales AS s
JOIN stores AS st ON s.store = st.store
WHERE s.year = 2025
GROUP BY st.state
ORDER BY total_sales DESC;

-- 4.6 Dois JOINs na mesma consulta: vendas de 2025 por estado e categoria
--     Cada JOIN traz uma tabela e tem o seu próprio ON.
--     Esperado: 20 linhas (5 estados x 4 categorias), a Skincare vem primeiro
--     em cada estado, e a soma das 20 linhas dá cerca de 15,7 milhões.
SELECT st.state, b.category, ROUND(SUM(s.net_sales_brl), 0) AS total_sales
FROM sales AS s
JOIN stores AS st ON s.store = st.store
JOIN brands AS b ON s.brand = b.brand
WHERE s.year = 2025
GROUP BY st.state, b.category
ORDER BY st.state, total_sales DESC;



/* ============================================================
   DIA 5: SUBQUERIES E CTEs
   Muitas perguntas precisam de DOIS passos: calcular uma coisa e depois
   usar o resultado dela. Subquery = consulta dentro de outra, entre
   parenteses. CTE (WITH) = da um nome a um passo, para ler de cima para baixo.
   ============================================================ */

-- 5.1 Subquery no WHERE: linhas de 2025 acima da media das linhas
--     O que esta entre parenteses roda primeiro e devolve UM numero (10075.74).
SELECT week_start, store, brand, net_sales_brl
FROM sales
WHERE year = 2025
  AND net_sales_brl > (SELECT AVG(net_sales_brl) FROM sales WHERE year = 2025)
LIMIT 10;

-- 5.2 Subquery no FROM: media dos totais por loja (esperado: 2619692.97)
--     A "media das lojas" nao e a media das linhas: primeiro o total de cada
--     loja (6 numeros), depois a media desses 6.
SELECT AVG(total_sales)
FROM (SELECT store, SUM(net_sales_brl) AS total_sales
      FROM sales
      WHERE year = 2025
      GROUP BY store);

-- 5.3 Subquery no HAVING: lojas acima da media das lojas
--     Esperado: Barra, Morumbi e Paulista.
SELECT store, ROUND(SUM(net_sales_brl), 0) AS total_sales
FROM sales
WHERE year = 2025
GROUP BY store
HAVING SUM(net_sales_brl) > (
    SELECT AVG(total_sales)
    FROM (SELECT store, SUM(net_sales_brl) AS total_sales
          FROM sales
          WHERE year = 2025
          GROUP BY store)
);

-- 5.4 Mesma resposta com CTE (WITH)
--     store_totals e um nome ESCOLHIDO por mim. Existe so durante esta consulta
--     (nao e uma tabela permanente, nao precisa de Write Changes).
WITH store_totals AS (
  SELECT store, SUM(net_sales_brl) AS total_sales
  FROM sales
  WHERE year = 2025
  GROUP BY store
)
SELECT store, ROUND(total_sales, 0) AS total_sales
FROM store_totals
WHERE total_sales > (SELECT AVG(total_sales) FROM store_totals);

-- 5.5 CTE + JOIN dela com ela mesma: crescimento ano contra ano (YoY)
--     cur = ano atual, prev = ano anterior (ano + 1). Esperado: 10 linhas.
--     Atencao: aqui entram TODAS as semanas, nao so as de acao.
--     Velvet Studio 2025 = -1.3
WITH yearly AS (
  SELECT brand, year, AVG(net_sales_brl) AS avg_weekly
  FROM sales
  GROUP BY brand, year
)
SELECT cur.brand, cur.year,
       ROUND((cur.avg_weekly - prev.avg_weekly) / prev.avg_weekly * 100, 1) AS yoy_growth
FROM yearly AS cur
JOIN yearly AS prev ON cur.brand = prev.brand AND cur.year = prev.year + 1
ORDER BY cur.brand, cur.year;



/* ============================================================
   DIA 6: WINDOW FUNCTIONS (LAG e RANK)
   Window function olha para outras linhas SEM juntar em grupos.
   OVER (PARTITION BY ... ORDER BY ...):
     PARTITION BY = separa os grupos de comparacao (reinicia a cada marca)
     ORDER BY     = a ordem das linhas dentro de cada grupo
   ============================================================ */

-- 6.1 LAG: traz o valor do ano anterior ao lado (2023 fica NULL: nao ha anterior)
WITH yearly AS (
  SELECT brand, year, AVG(net_sales_brl) AS avg_weekly
  FROM sales
  GROUP BY brand, year
)
SELECT brand, year, avg_weekly,
       LAG(avg_weekly) OVER (PARTITION BY brand ORDER BY year) AS prev_avg
FROM yearly
ORDER BY brand, year;

-- 6.2 O mesmo YoY da 5.5, mas sem JOIN (LAG no lugar do prev.avg_weekly)
--     Resultado igual ao da 5.5, mais as linhas de 2023 com NULL (15 linhas).
WITH yearly AS (
  SELECT brand, year, AVG(net_sales_brl) AS avg_weekly
  FROM sales
  GROUP BY brand, year
)
SELECT brand, year,
       ROUND((avg_weekly - LAG(avg_weekly) OVER (PARTITION BY brand ORDER BY year))
             / LAG(avg_weekly) OVER (PARTITION BY brand ORDER BY year) * 100, 1) AS yoy_growth
FROM yearly
ORDER BY brand, year;

-- 6.3 RANK: ranking das lojas por vendas em 2025 (1 = vende mais)
SELECT store, ROUND(SUM(net_sales_brl), 0) AS total_sales,
       RANK() OVER (ORDER BY SUM(net_sales_brl) DESC) AS sales_rank
FROM sales
WHERE year = 2025
GROUP BY store
ORDER BY sales_rank;



/* ============================================================
   DIA 7: AS 3 PERGUNTAS DA DIRETORA, RESPONDIDAS EM SQL
   Todas usam so semanas de acao (event_type <> 'None'), como o dashboard
   do Tableau. Os numeros batem com ele.
   ============================================================ */

-- 7.1 PERGUNTA 1: quais marcas bateram +20% em 2024 e 2025?
--     Crescimento da media semanal de vendas liquidas, so semanas de acao.
--     Resposta: so a Pure Lab bateu a meta em 2024 (22.6). Em 2025 nenhuma.
--     Velvet Studio 2025 = -17.7
WITH yearly AS (
  SELECT brand, year, AVG(net_sales_brl) AS avg_weekly
  FROM sales
  WHERE event_type <> 'None'
  GROUP BY brand, year
)
SELECT brand, year,
       ROUND((avg_weekly - LAG(avg_weekly) OVER (PARTITION BY brand ORDER BY year))
             / LAG(avg_weekly) OVER (PARTITION BY brand ORDER BY year) * 100, 1) AS yoy_growth
FROM yearly
ORDER BY brand, year;

-- 7.2 PERGUNTA 1 (lojas): mesma conta por loja
--     Em 2024 so a Savassi bateu +20% (21.8). A Batel ficou em 19.95, quase la
--     (aparece 20.0 por causa do ROUND). Em 2025 nenhuma loja bateu +20%.
WITH yearly AS (
  SELECT store, year, AVG(net_sales_brl) AS avg_weekly
  FROM sales
  WHERE event_type <> 'None'
  GROUP BY store, year
)
SELECT store, year,
       ROUND((avg_weekly - LAG(avg_weekly) OVER (PARTITION BY store ORDER BY year))
             / LAG(avg_weekly) OVER (PARTITION BY store ORDER BY year) * 100, 1) AS yoy_growth
FROM yearly
ORDER BY store, year;

-- 7.3 PERGUNTA 2: as acoes trazem lucro de verdade?
--     Lucro bruto medio por semana (vendas liquidas - custo), em 2025,
--     com taxa de desconto e margem: acao contra sem acao, por marca.
--     Em 4 de 5 marcas a acao ganha mais lucro bruto. A excecao e a
--     Velvet Studio (3774 em acao contra 4423 sem acao), que tambem da
--     o maior desconto.
SELECT brand,
       CASE WHEN event_type <> 'None' THEN 'Action' ELSE 'No action' END AS action_flag,
       ROUND(AVG(net_sales_brl - cogs_brl), 0) AS avg_gross_profit,
       ROUND(SUM(discounts_brl) / SUM(gross_sales_brl) * 100, 1) AS discount_rate,
       ROUND((SUM(net_sales_brl) - SUM(cogs_brl)) / SUM(net_sales_brl) * 100, 1) AS net_margin
FROM sales
WHERE year = 2025
GROUP BY brand, action_flag
ORDER BY brand, action_flag;

-- 7.4 PERGUNTA 3: onde agir primeiro? Ranking das lojas pelo crescimento
--     em 2025 (semanas de acao). RANK 1 = pior crescimento = agir primeiro.
--     Resposta: Batel e a unica loja que caiu (-2.3).
WITH yearly AS (
  SELECT store, year, AVG(net_sales_brl) AS avg_weekly
  FROM sales
  WHERE event_type <> 'None'
  GROUP BY store, year
),
growth AS (
  SELECT store, year,
         ROUND((avg_weekly - LAG(avg_weekly) OVER (PARTITION BY store ORDER BY year))
               / LAG(avg_weekly) OVER (PARTITION BY store ORDER BY year) * 100, 1) AS yoy_growth
  FROM yearly
)
SELECT store, yoy_growth,
       RANK() OVER (ORDER BY yoy_growth ASC) AS priority_rank
FROM growth
WHERE year = 2025
ORDER BY priority_rank;
