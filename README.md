# Agro Analytics: painel gerencial de colheitas

Trabalho da disciplina **Banco de Dados II · Data Analytics Challenge**.

Painel gerencial com cinco indicadores (KPIs) calculados em SQL a partir da base `agro_analytics`. O objetivo é mostrar a uma empresa agrícola onde a produção rende mais, onde perde dinheiro e onde vale investir.

**🔗 Abrir o painel:** https://lauratoledo-kt.github.io/agro-analytics-dashboard/dashboard_agro.html

> Os dados da base são fictícios.

---

## Sumário

1. [Contexto do negócio](#1-contexto-do-negócio)
2. [Base de dados](#2-base-de-dados)
3. [Os cinco KPIs](#3-os-cinco-kpis)
4. [Consultas SQL](#4-consultas-sql)
5. [O dashboard](#5-o-dashboard)
6. [Principais resultados](#6-principais-resultados)
7. [Decisões sugeridas](#7-decisões-sugeridas)
8. [Limitações](#8-limitações)
9. [Como abrir e reproduzir](#9-como-abrir-e-reproduzir)
10. [Arquivos do projeto](#10-arquivos-do-projeto)

---

## 1. Contexto do negócio

Uma empresa agrícola com 12 fazendas em 4 municípios (Castro, Guarapuava, Palmeira e Ponta Grossa) cultiva 5 culturas: soja, milho, trigo, feijão e aveia. Ela quer analisar produção, produtividade, custos, qualidade e desempenho financeiro para decidir onde investir.

O painel responde a cinco perguntas:

| Pergunta | KPI |
|---|---|
| Em qual município cada hectare gera mais receita? | 1. Receita por hectare |
| Quais combinações de município e cultura dão mais lucro? | 2. Margem de resultado |
| Cada município colhe o que deveria colher? | 3. Produtividade vs. referência |
| Quanto custa colher um hectare de cada cultura? | 4. Custo por hectare |
| Onde a qualidade do produto está melhor ou pior? | 5. Qualidade das colheitas |

## 2. Base de dados

Banco `agro_analytics` (MySQL 8.0+), no modelo de **1 tabela fato e 2 dimensões**.

| Tabela | Tipo | Registros | Conteúdo |
|---|---|---|---|
| `colheitas` | Fato | 360 | Data, fazenda, cultura, área colhida (ha), quantidade (kg), preço de venda (R$/kg), custo total (R$) e qualidade (Boa, Regular, Ruim) |
| `fazendas` | Dimensão | 12 | Nome, município e área total (ha) |
| `culturas` | Dimensão | 5 | Nome, produtividade de referência (kg/ha) e preço de referência (R$/kg) |

Relacionamentos:

- `colheitas.fazenda_id` → `fazendas.id` (N:1)
- `colheitas.cultura_id` → `culturas.id` (N:1)

As colheitas vão de 01/01/2026 a 31/10/2026.

## 3. Os cinco KPIs

A **receita** de uma colheita é `quantidade_kg × preco_venda_kg`, já que a base não tem uma coluna de receita.

### KPI 1 · Receita por hectare (R$/ha), por município

- **Finalidade:** comparar o retorno bruto por hectare entre municípios. Dividir pela área permite comparar municípios de tamanhos diferentes.
- **Fórmula:** `SUM(quantidade_kg × preco_venda_kg) ÷ SUM(area_colhida_ha)`
- **Decisão que apoia:** onde abrir ou ampliar áreas de plantio.

### KPI 2 · Margem de resultado (%), por município e cultura

- **Finalidade:** mostrar quanto sobra de cada R$ 100 vendidos depois do custo da colheita. É o principal indicador para decidir onde investir.
- **Fórmula:** `(SUM(receita) − SUM(custo_total)) ÷ SUM(receita) × 100`
- **Decisão que apoia:** quais culturas manter, ampliar ou trocar em cada município.

### KPI 3 · Produtividade vs. referência (%), por município

- **Finalidade:** comparar a quantidade colhida com o esperado para cada cultura. 100% significa colher exatamente o esperado.
- **Fórmula:** `SUM(quantidade_kg) ÷ SUM(area_colhida_ha × produtividade_referencia_kg_ha) × 100`
- **Decisão que apoia:** onde investir em manejo, insumos e assistência técnica.

### KPI 4 · Custo por hectare (R$/ha), por cultura

- **Finalidade:** mostrar quanto capital cada cultura exige por hectare.
- **Fórmula:** `SUM(custo_total) ÷ SUM(area_colhida_ha)`
- **Decisão que apoia:** onde revisar custos de insumos e operações.

### KPI 5 · Qualidade das colheitas, por município

- **Finalidade:** acompanhar a parcela de colheitas Boa, Regular e Ruim. Produto ruim vende mais barato e pode perder mercado.
- **Fórmula:** `COUNT(*)` agrupado por município e qualidade. O percentual é `quantidade de cada qualidade ÷ total do município × 100`.
- **Decisão que apoia:** onde investigar colheita, armazenagem e manuseio.

## 4. Consultas SQL

As cinco consultas estão em [`kpis_agro_analytics.sql`](kpis_agro_analytics.sql) e também no final de [`agro_analytics.sql`](agro_analytics.sql), junto com a criação da base. Cada uma tem um cabeçalho com o número do KPI, a finalidade e a fórmula.

As consultas usam apenas `SELECT`, `JOIN`, `GROUP BY`, `ORDER BY`, `COUNT`, `SUM`, `ROUND` e operações aritméticas.

Exemplo, KPI 2:

```sql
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
```

Os valores gerais da empresa, mostrados nos cartões de resumo do painel, são as mesmas consultas sem o `GROUP BY`.

## 5. O dashboard

O painel é o arquivo [`dashboard_agro.html`](dashboard_agro.html): uma página HTML única, com os resultados das consultas já incluídos. Ele não precisa de servidor nem de banco de dados para abrir.

### Estrutura

| Área | O que mostra |
|---|---|
| Cabeçalho | Título, contexto do negócio e tamanho da base |
| Resumo da empresa | 5 cartões com o valor geral de cada KPI, o melhor e o pior caso |
| Legenda de cores | Verde: bom resultado · Âmbar: atenção · Vermelho: crítico · Linha tracejada: média ou meta |
| Seções dos KPIs 1 a 5 | Pergunta, o que mede, fórmula, leitura, decisão sugerida e gráfico |
| O que fazer | Quatro decisões a partir dos cinco indicadores juntos |
| Fonte e método | Origem dos dados e das fórmulas |

### Gráficos

| KPI | Visualização | Por que |
|---|---|---|
| 1 | Barras horizontais por município, com a média da empresa | Compara poucos valores lado a lado e mostra quem está acima ou abaixo da média |
| 2 | Mapa de calor município × cultura, com totais | Mostra 20 combinações de uma vez; a cor indica onde está o lucro |
| 3 | Barras contra a meta de 100% | Mostra quanto falta para o esperado em cada município |
| 4 | Barras horizontais por cultura, com a média | Compara o custo de cada cultura com o da empresa |
| 5 | Barras empilhadas Boa / Regular / Ruim | Mostra a composição da qualidade em cada município |

## 6. Principais resultados

### Valores gerais da empresa

| KPI | Resultado |
|---|---|
| Receita por hectare | **R$ 6.147,23** |
| Margem de resultado | **28,44%** |
| Produtividade vs. referência | **94,87%** |
| Custo por hectare | **R$ 4.398,79** |
| Colheitas com qualidade Boa | **64,2%** (231 de 360) |

### KPI 1 · Receita por hectare

| Município | Colheitas | Área colhida (ha) | Receita (R$) | Receita por ha (R$) |
|---|---:|---:|---:|---:|
| Ponta Grossa | 64 | 641,94 | 4.180.400,10 | **6.512,14** |
| Guarapuava | 82 | 785,12 | 4.877.868,81 | 6.212,90 |
| Castro | 130 | 1.283,74 | 7.772.622,28 | 6.054,67 |
| Palmeira | 84 | 808,46 | 4.802.820,18 | 5.940,70 |

### KPI 2 · Margem de resultado (%)

| Município | Aveia | Feijão | Milho | Soja | Trigo |
|---|---:|---:|---:|---:|---:|
| Castro | 32,4 | 31,8 | 31,1 | 27,7 | 22,8 |
| Guarapuava | **40,8** | 14,4 | 33,7 | 27,3 | 32,5 |
| Palmeira | 26,0 | 27,4 | 15,8 | 33,7 | 26,9 |
| Ponta Grossa | 10,6 | 24,9 | 33,3 | 32,6 | **43,8** |

### KPI 3 · Produtividade vs. referência

| Município | % da referência |
|---|---:|
| Guarapuava | 98,05 |
| Ponta Grossa | 96,75 |
| Palmeira | 94,59 |
| Castro | 91,73 |

### KPI 4 · Custo por hectare

| Cultura | Colheitas | Área colhida (ha) | Custo total (R$) | Custo por ha (R$) |
|---|---:|---:|---:|---:|
| Feijão | 82 | 828,88 | 5.181.084,87 | **6.250,71** |
| Milho | 69 | 698,53 | 3.731.746,48 | 5.342,29 |
| Soja | 69 | 659,66 | 3.448.315,85 | 5.227,41 |
| Trigo | 78 | 732,56 | 2.125.862,51 | 2.901,96 |
| Aveia | 62 | 599,63 | 993.477,14 | 1.656,82 |

### KPI 5 · Qualidade das colheitas

| Município | Boa | Regular | Ruim | Total | % Boa | % Ruim |
|---|---:|---:|---:|---:|---:|---:|
| Castro | 85 | 36 | 9 | 130 | 65,4 | 6,9 |
| Guarapuava | 57 | 16 | 9 | 82 | **69,5** | 11,0 |
| Palmeira | 49 | 25 | 10 | 84 | 58,3 | **11,9** |
| Ponta Grossa | 40 | 21 | 3 | 64 | 62,5 | 4,7 |

## 7. Decisões sugeridas

1. **Investir em trigo em Ponta Grossa e aveia em Guarapuava.** São as combinações com maior margem (43,8% e 40,8%).
2. **Rever aveia em Ponta Grossa, feijão em Guarapuava e milho em Palmeira.** Têm as menores margens da base (10,6%, 14,4% e 15,8%). Vale renegociar custos ou trocar a cultura.
3. **Plano de ação para Palmeira.** Tem a menor receita por hectare, a menor margem (25,5%) e a maior taxa de colheitas Ruim (11,9%).
4. **Assistência técnica em Castro.** É o município com mais colheitas (130), mas colhe só 91,7% do esperado.

## 8. Limitações

- **Amostra pequena por combinação:** cada par município × cultura tem entre 10 e 32 colheitas. Diferenças de poucos pontos percentuais podem não ser significativas.
- **Margem de contribuição:** a margem considera apenas o custo total registrado em cada colheita. Não inclui custo da terra, depreciação nem impostos.
- **Dados fixos:** o painel mostra os resultados das consultas no momento em que foi gerado. Se a base mudar, os valores no HTML precisam ser atualizados.
- **Sem UF:** a base só tem o município de cada fazenda, então a análise por localidade é feita por município.

## 9. Como abrir e reproduzir

### Abrir o painel

- **Online:** https://lauratoledo-kt.github.io/agro-analytics-dashboard/dashboard_agro.html
- **No computador:** baixe ou clone o repositório e abra `dashboard_agro.html` em qualquer navegador (Chrome, Edge, Firefox).

### Reproduzir os números

1. Execute [`agro_analytics.sql`](agro_analytics.sql) no MySQL 8.0+. Ele cria o banco, as três tabelas, insere os dados e, no final, roda as cinco consultas dos KPIs.
2. Se quiser rodar só as consultas, execute [`kpis_agro_analytics.sql`](kpis_agro_analytics.sql) depois que a base já existir. Cada consulta devolve a tabela de um KPI.
3. Compare os resultados com a seção [Principais resultados](#6-principais-resultados).

## 10. Arquivos do projeto

| Arquivo | Conteúdo |
|---|---|
| `README.md` | Esta documentação |
| `agro_analytics.sql` | Script completo: cria a base, insere os dados e roda as cinco consultas dos KPIs |
| `kpis_agro_analytics.sql` | Só as cinco consultas SQL dos KPIs |
| `dashboard_agro.html` | O painel gerencial |

Tecnologias: MySQL 8.0 para as consultas; HTML, CSS e JavaScript puro para o painel, sem bibliotecas externas.
