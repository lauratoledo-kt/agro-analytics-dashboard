-- ============================================================================
-- Agro Analytics | Consultas dos 5 KPIs do dashboard
-- Banco: agro_analytics (MySQL 8.0+)
-- Pré-requisito: executar agro_analytics.sql antes.
-- ============================================================================

USE agro_analytics;


-- ----------------------------------------------------------------------------
-- KPI 1 | Receita por hectare (R$/ha) por município
-- Finalidade: comparar o retorno bruto por hectare colhido entre municípios.
-- Receita = quantidade_kg * preco_venda_kg
-- ----------------------------------------------------------------------------
SELECT
    f.municipio,
    COUNT(*)                                                 AS qtd_colheitas,
    ROUND(SUM(c.area_colhida_ha), 2)                         AS area_colhida_ha,
    ROUND(SUM(c.quantidade_kg * c.preco_venda_kg), 2)        AS receita_total_rs,
    ROUND(SUM(c.quantidade_kg * c.preco_venda_kg) / SUM(c.area_colhida_ha), 2)
                                                             AS receita_por_ha_rs
FROM colheitas AS c
JOIN fazendas  AS f ON f.id = c.fazenda_id
GROUP BY f.municipio
ORDER BY receita_por_ha_rs DESC;


-- ----------------------------------------------------------------------------
-- KPI 2 | Margem de resultado (%) por município × cultura
-- Finalidade: identificar quais combinações de local e cultura são mais
--             rentáveis. É o principal indicador para decisão de investimento.
-- Margem % = (receita - custo_total) / receita * 100
-- ----------------------------------------------------------------------------
SELECT
    f.municipio,
    cu.nome                                                  AS cultura,
    COUNT(*)                                                 AS qtd_colheitas,
    ROUND(SUM(c.quantidade_kg * c.preco_venda_kg), 2)        AS receita_total_rs,
    ROUND(SUM(c.custo_total), 2)                             AS custo_total_rs,
    ROUND((SUM(c.quantidade_kg * c.preco_venda_kg) - SUM(c.custo_total))
          / SUM(c.quantidade_kg * c.preco_venda_kg) * 100, 2) AS margem_pct
FROM colheitas AS c
JOIN fazendas  AS f  ON f.id  = c.fazenda_id
JOIN culturas  AS cu ON cu.id = c.cultura_id
GROUP BY f.municipio, cu.nome
ORDER BY margem_pct DESC;


-- ----------------------------------------------------------------------------
-- KPI 3 | Produtividade vs. referência (%) por município
-- Finalidade: medir o desempenho agronômico de cada município frente à
--             produtividade esperada para cada cultura.
--             Valores abaixo de 100% indicam colheita aquém do potencial.
-- Produtividade realizada = SUM(quantidade_kg)
-- Produtividade esperada  = SUM(area_colhida_ha * produtividade_referencia_kg_ha)
-- ----------------------------------------------------------------------------
SELECT
    f.municipio,
    ROUND(SUM(c.quantidade_kg)
          / SUM(c.area_colhida_ha * cu.produtividade_referencia_kg_ha) * 100, 2)
                                                             AS produtividade_vs_referencia_pct
FROM colheitas AS c
JOIN fazendas  AS f  ON f.id  = c.fazenda_id
JOIN culturas  AS cu ON cu.id = c.cultura_id
GROUP BY f.municipio
ORDER BY produtividade_vs_referencia_pct DESC;


-- ----------------------------------------------------------------------------
-- KPI 4 | Custo por hectare (R$/ha) por cultura
-- Finalidade: controlar a eficiência de custos de cada cultura e identificar
--             onde o custo por hectare está acima do padrão.
-- ----------------------------------------------------------------------------
SELECT
    cu.nome                                                  AS cultura,
    COUNT(*)                                                 AS qtd_colheitas,
    ROUND(SUM(c.area_colhida_ha), 2)                         AS area_colhida_ha,
    ROUND(SUM(c.custo_total), 2)                             AS custo_total_rs,
    ROUND(SUM(c.custo_total) / SUM(c.area_colhida_ha), 2)    AS custo_por_ha_rs
FROM colheitas AS c
JOIN culturas  AS cu ON cu.id = c.cultura_id
GROUP BY cu.nome
ORDER BY custo_por_ha_rs DESC;


-- ----------------------------------------------------------------------------
-- KPI 5 | Qualidade das colheitas por município
-- Finalidade: acompanhar quantas colheitas de cada município saem com
--             qualidade "Boa", "Regular" ou "Ruim".
-- Esta versão mostra a quantidade de colheitas por município e qualidade.
-- ----------------------------------------------------------------------------
SELECT
    f.municipio,
    c.qualidade,
    COUNT(*)                                                 AS qtd_colheitas
FROM colheitas AS c
JOIN fazendas  AS f ON f.id = c.fazenda_id
GROUP BY f.municipio, c.qualidade
ORDER BY f.municipio, c.qualidade;
