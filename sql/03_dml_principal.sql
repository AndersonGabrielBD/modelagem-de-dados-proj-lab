--
-- LabDB · DML · 10 tabelas principais × 5.000 registros
-- Dependências: 01_ddl.sql e 02_dml_basico.sql
--

SET client_encoding TO 'UTF8';

INSERT INTO pais (
    nome, sigla, populacao, capital_nominal,
    utc_id, continente_id, idioma_id, moeda_id,
    cat_governo_id, regime_macro_id,
    ano_independencia_est, ind_coordenacao_utc
)
SELECT
    ('País geopolítico ' || LPAD(i::TEXT, 4, '0'))::VARCHAR(120),
    ('PS' || LPAD(i::TEXT, 5, '0'))::VARCHAR(16),
    (500000 + ((i * 97787)::BIGINT % 1500000000))::BIGINT,
    ('Capital modelo ' || ((i % 9000) + 1))::VARCHAR(100),
    (((i - 1) % 1000) + 1),
    (((i + 17) % 1000) + 1),
    (((i + 43) % 1000) + 1),
    (((i + 71) % 1000) + 1),
    (((i + 113) % 1000) + 1),
    (((i + 191) % 1000) + 1),
    ((1800 + (i % 220))::SMALLINT),
    CASE WHEN i % 10 = 0 THEN 'N' ELSE 'S' END
FROM generate_series(1, 5000) AS i;

INSERT INTO regiao_administrativa (pais_id, nome, tipo_unidade, cod_oficial_interno, area_km2, densidade_demo_est)
SELECT
    (((i + 333) % 5000) + 1)::INTEGER,
    ('Região administrativa ' || LPAD(i::TEXT, 4, '0'))::VARCHAR(120),
    CASE (i % 4)
        WHEN 0 THEN 'Estado federado'
        WHEN 1 THEN 'Província'
        WHEN 2 THEN 'Região autónoma'
        ELSE 'Departamento'
    END,
    ('RA-' || LPAD(i::TEXT, 5, '0'))::VARCHAR(32),
    (500 + ((i * 127) % 150000))::NUMERIC(14, 2),
    (10 + ((i % 5000)::NUMERIC / 100))::NUMERIC(12, 4)
FROM generate_series(1, 5000) AS i;

INSERT INTO cidade_capital_historico (
    pais_id, nome, eh_capital_nacional,
    populacao_urbana, latitude, longitude, altitud_m
)
SELECT
    (((i + 9) % 5000) + 1)::INTEGER,
    ('Cidade polo ' || LPAD(i::TEXT, 4, '0'))::VARCHAR(120),
    CASE WHEN i % 200 = 0 THEN 'S' ELSE 'N' END,
    (25000 + ((i * 503)::BIGINT % 8000000))::BIGINT,
    (-55 + (((i * 7919) % 11001)::NUMERIC / 100)),
    (-135 + (((i * 5657) % 27001)::NUMERIC / 100)),
    (40 + ((i % 4500)::NUMERIC / 100))
FROM generate_series(1, 5000) AS i;

INSERT INTO ponto_interesse_urbano (cidade_id, nome, categoria_local, visitantes_est, entrada_paga)
SELECT
    (((i + 5) % 5000) + 1)::INTEGER,
    ('Ponto atrativo PU_' || LPAD(i::TEXT, 4, '0'))::VARCHAR(160),
    CASE (i % 7)
        WHEN 0 THEN 'Património UNESCO'
        WHEN 1 THEN 'Parque urbano'
        WHEN 2 THEN 'Museu'
        WHEN 3 THEN 'Centro gastronómico'
        WHEN 4 THEN 'Centro tecnológico'
        WHEN 5 THEN 'Praça histórica'
        ELSE 'Infraestrutura de transporte'
    END,
    ((i * 1337) % 12000000)::BIGINT,
    CASE WHEN i % 4 = 0 THEN 'N' ELSE 'S' END
FROM generate_series(1, 5000) AS i;

INSERT INTO segmento_front_est (pais_a_id, pais_b_id, extensao_km, tipo_terreno, posicao_geo_ord)
SELECT
    (((i % 4998) + 1)::INTEGER),
    (5000),
    (5 + ((i * 83) % 2500))::NUMERIC(14, 3),
    CASE (i % 5)
        WHEN 0 THEN 'Montanhoso'
        WHEN 1 THEN 'Floresta'
        WHEN 2 THEN 'Deserto'
        WHEN 3 THEN 'Rio'
        ELSE 'Planalto'
    END,
    (i)::SMALLINT
FROM generate_series(1, 5000) AS i;

INSERT INTO representacao_consular (
    pais_origem, pais_hospedeiro, status_rel_id,
    cidade_sede, classificacao_posto, aberta_desde
)
SELECT
    (((i - 1) % 4999) + 1)::INTEGER,
    5000::INTEGER,
    (((i + 99) % 1000) + 1)::INTEGER,
    ('Sede consular ' || ((i % 7000) + 1))::VARCHAR(120),
    CASE (i % 3)
        WHEN 0 THEN 'Embaixada'
        WHEN 1 THEN 'Consulado-geral'
        ELSE 'Consulado honorário'
    END,
    (DATE '1950-01-01' + ((i % 27000) || ' days')::INTERVAL)::DATE
FROM generate_series(1, 5000) AS i;

INSERT INTO protocolo_bilateral (
    pais_signatario_1, pais_signatario_2, motiv_contexto_id,
    titulo, vigencia_inicio, nivel_implementacao
)
SELECT
    (((i - 1) % 4998) + 1)::INTEGER,
    5000::INTEGER,
    (((i + 33) % 1000) + 1)::INTEGER,
    ('Protocolo bilateral sintético ' || LPAD(i::TEXT, 4, '0'))::VARCHAR(200),
    (DATE '1990-01-01' + ((i % 12000) || ' days')::INTERVAL)::DATE,
    CASE (i % 4)
        WHEN 0 THEN 'Em vigor pleno'
        WHEN 1 THEN 'Parcial'
        WHEN 2 THEN 'Suspenso'
        ELSE 'Em negociação'
    END
FROM generate_series(1, 5000) AS i;

INSERT INTO rotas_intermodais_doc (
    cidade_origem_id, cidade_destino_id, modal_principal_id,
    freq_semanal_est, distancia_doc_km
)
SELECT
    o,
    d,
    (((i + 55) % 1000) + 1)::INTEGER,
    ((i % 120) + 1)::SMALLINT,
    (50 + ((i * 173) % 18000))::NUMERIC(14, 3)
FROM generate_series(1, 5000) AS i
CROSS JOIN LATERAL (
    SELECT
        (((i * 11) % 5000) + 1)::INTEGER AS o,
        (
            CASE
                WHEN (((i * 31 + 1) % 5000) + 1) = (((i * 11) % 5000) + 1)
                THEN ((((i * 31 + 1) % 5000) + 2) % 5000) + 1
                ELSE (((i * 31 + 1) % 5000) + 1)
            END
        )::INTEGER AS d
) AS od;

INSERT INTO registro_censitario_ano (
    pais_id, periodo_ref_seq, populacao_total, idh_proxy,
    pib_nominal_mil, esperanca_vida
)
SELECT
    ((idx / 1000) + 1)::INTEGER,
    ((idx % 1000) + 1)::INTEGER,
    (100000 + ((i * 4003) % 1400000000))::BIGINT,
    (LEAST((0.35 + (((i * 17)::NUMERIC % 650)::NUMERIC / 1000), 12.499))::NUMERIC(7, 4)),
    ((i * 907) % 9000000)::BIGINT,
    (55 + ((i % 280)::NUMERIC / 10))::NUMERIC(4, 1)
FROM generate_series(1, 5000) AS i
CROSS JOIN LATERAL (SELECT (i - 1) AS idx) AS k;

INSERT INTO linha_tempo_iso_codigo (
    pais_id, periodo_seq, cod_iso_alpha, evento_rotulo, dth_registro
)
SELECT
    (((i + 41) % 5000) + 1)::INTEGER,
    (((i * 19 + 7) % 1000) + 1)::INTEGER,
    ('I' || LPAD(((i % 900) + 10)::TEXT, 2, '0'))::VARCHAR(3),
    ('Evento ISO histórico ' || LPAD(i::TEXT, 4, '0'))::VARCHAR(200),
    (TIMESTAMP '2000-01-01' + ((i % 9000) || ' hours')::INTERVAL)
FROM generate_series(1, 5000) AS i;
