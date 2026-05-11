# LabDB — base de dados geopolítica e referência temporal (UTC / países)

Este repositório contém um **modelo entidade-relacionamento** com **20 tabelas** em **PostgreSQL**, inspirado num esboço inicial (`base.sql`) de fusos UTC e países, mas **expandido** para cenários acadêmicos e laboratoriais: catalogação geopolítica, dimensões de tempo, diplomacy, infraestrutura urbana sintética e indicadores censitários agregados.

---

## Contexto onde o projeto se aplica

O LabDB faz sentido sempre que você precise de um **polo de dados mestre-demográficos** combinado com **referência temporal e geográfica enxuta**, sem pretender cobrir GIS completo nem fronteiras oficiais de alta precisão. Exemplos de uso:

| Cenário | Como o modelo ajuda |
|--------|----------------------|
| **Disciplinas de BD / MBA / cursos SQL** | Exercício de DDL, FK, integridade (`CHECK`), índices, volume grande (milhares de linhas geradas por `generate_series`). |
| **Protótipo de painel “país · região · cidade”** | `pais` → `regiao_administrativa` → `cidade_capital_historico` → `ponto_interesse_urbano` formam uma hierarquia legível para dashboards e joins. |
| **Simulação de relações internacionais** | `representacao_consular`, `protocolo_bilateral` e `segmento_front_est` modelam missões, acordos e trechos de fronteira entre pares de países. |
| **Séries temporais simples** | `escala_tempo_dim` concentra anos; `registro_censitario_ano` e `linha_tempo_iso_codigo` amarram país + período a indicadores ou eventos de código ISO. |
| **Integração conceitual com UTC** | `utc` mantém fusos sintéticos; `pais` referencia UTC para relatórios de “país no fuso X” ou funções derivadas (`sql/04_funcoes_labdb.sql`). |

Os dados volumétricos são **majoritariamente sintéticos** (nomes repetíveis e relações pseudo-aleatórias), pensados para **carga**, **JOIN** e **contagem**, não como fonte oficial de fronteiras, PIB ou códigos ISO reais.

---

## Requisitos e como carregar

- **SGBD:** PostgreSQL (compatível com `SERIAL`, `plpgsql`, `generate_series`).
- **Ordem de execução** (numa base vazia ou após garantir que os `DROP TABLE` são aceitáveis):

  1. `sql/01_ddl.sql`
  2. `sql/02_dml_basico.sql` (10 × **1 000** linhas nas dimensões)
  3. `sql/03_dml_principal.sql` (10 × **5 000** linhas nas tabelas de negócio)
  4. `sql/04_funcoes_labdb.sql` (opcional — funções do tema UTC / país)
  5. `sql/99_verificar_contagens.sql` (conferência das contagens)

- **Diagrama ER (gráfico em Mermaid):** ver [`diagrama_er.md`](diagrama_er.md) (abrir no [mermaid.live](https://mermaid.live) ou com extensão Mermaid no editor).

- **Legado:** [`base.sql`](base.sql) é o **esboço original** (poucas linhas, tabelas em maiúsculas). **Não** execute `base.sql` na mesma base depois de `01_ddl.sql` — escolha um fluxo ou outro.

---

## Visão geral das relações

O **núcleo** é a tabela **`pais`**, que agrega identidade do país e aponta para várias **dimensões básicas** (UTC, continente, idioma, moeda, tipo de governo, regime macroeconômico).

A partir de `pais` derivam:

- **Hierarquia territorial interna:** regiões administrativas e cidades.
- **Economia / urbano:** pontos de interesse ligados a cidades; rotas entre cidades com modal de transporte.
- **Relações entre estados:** fronteiras (par ordenado de países), representações consulares/diplomáticas, protocolos bilaterais.
- **Tempo e indicadores:** censos anuais por país e ano; linha do tempo de códigos ISO por país e período.

Fluxo resumido (setas indicam FK “muitos-para-um”):

```
utc, continente, idioma, moeda, cat_governo, regime_macro_econ
         └──► pais
                ├──► regiao_administrativa
                ├──► cidade_capital_historico ──► ponto_interesse_urbano
                │         └──► rotas_intermodais_doc ◄── modal_transporte_cat
                ├──► segmento_front_est (com outro pais)
                ├──► representacao_consular ──► status_diplo_col
                ├──► protocolo_bilateral ──► motiv_ev_internac (opcional)
                ├──► registro_censitario_ano ──► escala_tempo_dim
                └──► linha_tempo_iso_codigo ──► escala_tempo_dim
```

---

## Tabelas básicas (dimensões) — cada uma com **1 000** registros na carga exemplo

Essas tabelas **não** dependem de `pais`. Servem como **catálogo** para FKs das tabelas principais.

| Tabela | O que armazena | Ligações principais |
|--------|----------------|---------------------|
| **`utc`** | Fusos / referências de UTC sintéticas: nome, valor numérico do offset, status, texto associado a países, latitude/longitude de referência (`pais.utc_id`). | Referenciada por **`pais`** |
| **`continente`** | Continentes modelados (nome, prefixo opcional, área aproximada, hemisfério). | Referenciada por **`pais`** |
| **`idioma`** | Idiomas (nome, código estilo ISO-639 aproximado, estimativa de falantes, família linguística). | Referenciada por **`pais`** |
| **`moeda`** | Moedas (código tipo ISO 4217, nome, casas decimais, símbolo). | Referenciada por **`pais`** |
| **`cat_governo`** | Tipos/classificações de governo (nome, descrição, flag de atividade). | Referenciada por **`pais`** |
| **`status_diplo_col`** | Status diplomaticamente “consolidado” para postos (código único, descrição, prioridade). | Referenciada por **`representacao_consular`** |
| **`motiv_ev_internac`** | Motivos/contextos para eventos internacionais / severidade. | Opcionalmente referenciada por **`protocolo_bilateral`** |
| **`escala_tempo_dim`** | Dimensão temporal: ano civil único por linha, década associada e rótulo. | Referenciada por **`registro_censitario_ano`** e **`linha_tempo_iso_codigo`** |
| **`regime_macro_econ`** | Regimes econômicos agregados (nome, texto, grupo de convergência / compatível OCDE). | Referenciada por **`pais`** |
| **`modal_transporte_cat`** | Categorias de modal de transporte (nome, ícone lógico, ordem para emissões). | Referenciada por **`rotas_intermodais_doc`** |

---

## Tabelas principais — cada uma com **5 000** registros na carga exemplo

São as tabelas de **negócio** ou fatos sintéticos, em geral com FK para `pais` e/ou para cidades/períodos.

| Tabela | O que armazena | Como se relaciona |
|--------|----------------|-------------------|
| **`pais`** | País sintético: nome, sigla única, população, capital nominal (texto); FKs para **UTC, continente, idioma, moeda, tipo de governo, regime econômico**; ano de independência estimado e preferência de coordenação com UTC. | **Hub central** para quase todas as demais linhas principais. |
| **`regiao_administrativa`** | Subdivisão dentro de um país (estado/província etc.): tipo, código interno, área e densidade estimada. | `pais_id` → **`pais`** |
| **`cidade_capital_historico`** | Cidades com flag de capital nacional, coordenadas aproximadas, altitude, população urbana estimada. | `pais_id` → **`pais`** |
| **`ponto_interesse_urbano`** | Pontos turísticos / interesse na cidade (categoria, fluxo estimado de visitantes, entrada paga). | `cidade_id` → **`cidade_capital_historico`** |
| **`segmento_front_est`** | Trecho de fronteira terrestre entre **dois** países (par **ordenado** `pais_a_id < pais_b_id`), extensão, tipo de terreno, ordem no perfil da fronteira. | `pais_a_id`, `pais_b_id` → **`pais`** |
| **`representacao_consular`** | Missão consular/embaixo de um país originário em país hospedeiro: sede textual, classe do posto, data de abertura, vínculo a status diplomático consolidado. | `pais_origem`, `pais_hospedeiro` → **`pais`**; `status_rel_id` → **`status_diplo_col`** |
| **`protocolo_bilateral`** | Acordo entre dois países (assinantes **ordenados** numericamente pelo `CHECK`), vínculo opcional a um motivo internacional; título, data de vigência, nível de implementação. | `pais_signatario_1`, `pais_signatario_2` → **`pais`**; `motiv_contexto_id` → **`motiv_ev_internac`** |
| **`rotas_intermodais_doc`** | Rota entre duas **cidades** distintas: frequência estimada por semana, distância “documentada”, modal principal do transporte. | `cidade_origem_id`, `cidade_destino_id` → **`cidade_capital_historico`**; `modal_principal_id` → **`modal_transporte_cat`** |
| **`registro_censitario_ano`** | Painel censo por **país e período**: população, proxy de IDH, PIB nominal em milhões, esperança de vida. **`UNIQUE`** em (`pais_id`, `periodo_ref_seq`). | `pais_id` → **`pais`**; `periodo_ref_seq` → **`escala_tempo_dim`** |
| **`linha_tempo_iso_codigo`** | Evento histórico sintético de código ISO alfanumérico associado ao país ao longo do tempo (`dth_registro` + ano na dimensão). | `pais_id` → **`pais`**; `periodo_seq` → **`escala_tempo_dim`** |

---

## Funções e verificação

- **`sql/04_funcoes_labdb.sql`** — Mantém utilitários inspirados em `base.sql`: diferença entre UTC por identificadores, listagem de países ligados a um UTC (com nome do continente), geração de link de mapas a partir de coordenadas de referência na tabela **`utc`**.
- **`sql/99_verificar_contagens.sql`** — Retorna contagens esperadas (**1 000** nas básicas, **5 000** nas principais) após a carga.

---

## Ficheiros de referência rápida

| Ficheiro | Função |
|----------|--------|
| `sql/01_ddl.sql` | Esquema completo + índices |
| `sql/02_dml_basico.sql` | Dados dimensão (10 × 1 000) |
| `sql/03_dml_principal.sql` | Dados negócio (10 × 5 000) |
| `diagrama_er.md` | DER desenhável em Mermaid |
| `base.sql` | Histórico do tema (executar só isoladamente) |

Em conjunto, o LabDB oferece **contexto aplicável** a formação em modelagem SQL, relatórios de país/região/cidade e **simulações** de diplomacia e fronteira, sempre com dados gerados por script para garantir repetibilidade e volume controlado.
