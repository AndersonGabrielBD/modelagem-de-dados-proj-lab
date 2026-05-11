--
-- LabDB · DML · 10 tabelas básicas × 1.000 registros
-- Executar após 01_ddl.sql
--

SET client_encoding TO 'UTF8';

INSERT INTO utc (nom_utc, valor_utc, dsc_paises_utc, longitude_pais_referencia_utc, latitude_pais_referencia_utc, ind_status)
SELECT
    ('UTC sintético zona ' || LPAD(g::TEXT, 4, '0'))::VARCHAR(32),
    ((g % 25) - 12),
    ('Regiões sintéticas associadas ao fuso #' || g)::VARCHAR(255),
    ((-180 + ((g * 37) % 361))::NUMERIC / 100)::TEXT,
    ((-60 + ((g * 19) % 121))::NUMERIC / 10)::TEXT,
    CASE WHEN g % 15 = 0 THEN 'I' ELSE 'A' END
FROM generate_series(1, 1000) AS g;

INSERT INTO continente (nome, prefijo_cod, area_km2_aprox, hemisferio_predominante)
SELECT
    ('Continente modelo ' || LPAD(g::TEXT, 4, '0'))::VARCHAR(80),
    ('C' || LPAD(((g % 899) + 100)::TEXT, 3, '0'))::VARCHAR(8),
    (1000000 + ((g * 13709) % 400000000))::BIGINT,
    CASE (g % 4)
        WHEN 0 THEN 'Sul/Norte misto'
        WHEN 1 THEN 'Norte'
        WHEN 2 THEN 'Sul'
        ELSE 'Índico/Pacífico'
    END
FROM generate_series(1, 1000) AS g;

INSERT INTO idioma (nome, cod_iso639, falantes_mundiais_est, familia_linguistica)
SELECT
    ('Idioma Lab_' || LPAD(g::TEXT, 4, '0'))::VARCHAR(100),
    ('l' || LPAD(g::TEXT, 3, '0'))::VARCHAR(12),
    (50000 + ((g * 99991) % 2000000000))::BIGINT,
    CASE (g % 5)
        WHEN 0 THEN 'Indo-europeia'
        WHEN 1 THEN 'Afroasiática'
        WHEN 2 THEN 'Niger Congo'
        WHEN 3 THEN 'Sino-tibetana'
        ELSE 'Outras'
    END
FROM generate_series(1, 1000) AS g;

INSERT INTO moeda (cod_iso4217, nome, casas_decimais, simbolo)
SELECT
    ('M' || LPAD(g::TEXT, 4, '0'))::VARCHAR(8),
    ('Moeda corrente modelo ' || g)::VARCHAR(80),
    CASE WHEN g % 3 = 0 THEN 0 ELSE 2 END,
    chr(91 + ((g % 32)))
FROM generate_series(1, 1000) AS g;

INSERT INTO cat_governo (nome, dsc, ind_ativo)
SELECT
    ('Tipo governo série ' || g)::VARCHAR(100),
    ('Classificação administrativa sintética ' || LPAD(g::TEXT, 4, '0'))::TEXT,
    CASE WHEN g % 20 = 0 THEN 'I' ELSE 'A' END
FROM generate_series(1, 1000) AS g;

INSERT INTO status_diplo_col (cod, descricao, ordem_prioridade)
SELECT
    ('DIP-' || LPAD(g::TEXT, 4, '0'))::VARCHAR(40),
    ('Status bilateral consolidado nível ' || ((g % 9) + 1))::VARCHAR(200),
    ((g % 50) + 1)::SMALLINT
FROM generate_series(1, 1000) AS g;

INSERT INTO motiv_ev_internac (rotulo, severidade, dsc_curta)
SELECT
    ('Motivo geopolítico ' || LPAD(g::TEXT, 4, '0'))::VARCHAR(160),
    ((g % 5) + 1)::SMALLINT,
    ('Descrição curta sintética do contexto #' || g)::VARCHAR(255)
FROM generate_series(1, 1000) AS g;

INSERT INTO escala_tempo_dim (ano, decada, rotulo)
SELECT
    ((1800 + g)::SMALLINT),
    ((((1800 + g) / 10) * 10)::SMALLINT),
    ('Ano modelo ' || (1800 + g))::VARCHAR(40)
FROM generate_series(1, 1000) AS g;

INSERT INTO regime_macro_econ (nome, dsc, grupo_oecd_compat)
SELECT
    ('Regime econômico ' || LPAD(g::TEXT, 4, '0'))::VARCHAR(100),
    ('Características macro modelo ' || g)::TEXT,
    CASE (g % 4)
        WHEN 0 THEN 'Convergência'
        WHEN 1 THEN 'Emergente alto'
        WHEN 2 THEN 'Emergente baixo'
        ELSE 'Órfão'
    END
FROM generate_series(1, 1000) AS g;

INSERT INTO modal_transporte_cat (nome, icone_cod, emissao_co2_ordem)
SELECT
    ('Modal ' || LPAD(g::TEXT, 4, '0'))::VARCHAR(80),
    ('icn_' || g)::VARCHAR(32),
    ((g % 7) + 1)::SMALLINT
FROM generate_series(1, 1000) AS g;
