--
-- LabDB · DDL completo (PostgreSQL)
-- Expansão do tema UTC / PAIS · 10 tabelas básicas + 10 tabelas principais
--

SET client_encoding TO 'UTF8';

-- Remoção (ordem compatível com FKs)
DROP TABLE IF EXISTS linha_tempo_iso_codigo CASCADE;
DROP TABLE IF EXISTS registro_censitario_ano CASCADE;
DROP TABLE IF EXISTS rotas_intermodais_doc CASCADE;
DROP TABLE IF EXISTS protocolo_bilateral CASCADE;
DROP TABLE IF EXISTS representacao_consular CASCADE;
DROP TABLE IF EXISTS segmento_front_est CASCADE;
DROP TABLE IF EXISTS ponto_interesse_urbano CASCADE;
DROP TABLE IF EXISTS cidade_capital_historico CASCADE;
DROP TABLE IF EXISTS regiao_administrativa CASCADE;
DROP TABLE IF EXISTS pais CASCADE;
DROP TABLE IF EXISTS modal_transporte_cat CASCADE;
DROP TABLE IF EXISTS regime_macro_econ CASCADE;
DROP TABLE IF EXISTS escala_tempo_dim CASCADE;
DROP TABLE IF EXISTS motiv_ev_internac CASCADE;
DROP TABLE IF EXISTS status_diplo_col CASCADE;
DROP TABLE IF EXISTS cat_governo CASCADE;
DROP TABLE IF EXISTS moeda CASCADE;
DROP TABLE IF EXISTS idioma CASCADE;
DROP TABLE IF EXISTS continente CASCADE;
DROP TABLE IF EXISTS utc CASCADE;

--
-- DIMENSÕES / REFERÊNCIAS · 10 tabelas básicas
--

CREATE TABLE utc (
    seq_utc SERIAL PRIMARY KEY,
    nom_utc VARCHAR(32) NOT NULL,
    valor_utc INTEGER NOT NULL,
    ind_status CHAR(1) DEFAULT 'A',
    dsc_paises_utc VARCHAR(255),
    longitude_pais_referencia_utc VARCHAR(50),
    latitude_pais_referencia_utc VARCHAR(50),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE continente (
    id_continente SERIAL PRIMARY KEY,
    nome VARCHAR(80) NOT NULL,
    prefijo_cod VARCHAR(8),
    area_km2_aprox BIGINT,
    hemisferio_predominante VARCHAR(20),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE idioma (
    id_idioma SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cod_iso639 VARCHAR(12),
    falantes_mundiais_est BIGINT,
    familia_linguistica VARCHAR(80),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE moeda (
    id_moeda SERIAL PRIMARY KEY,
    cod_iso4217 VARCHAR(8) NOT NULL UNIQUE,
    nome VARCHAR(80) NOT NULL,
    casas_decimais SMALLINT DEFAULT 2,
    simbolo VARCHAR(8),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cat_governo (
    id_cat_governo SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    dsc TEXT,
    ind_ativo CHAR(1) DEFAULT 'A',
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE status_diplo_col (
    id_stat_dipl SERIAL PRIMARY KEY,
    cod VARCHAR(40) NOT NULL UNIQUE,
    descricao VARCHAR(200) NOT NULL,
    ordem_prioridade SMALLINT,
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE motiv_ev_internac (
    id_mot_evt SERIAL PRIMARY KEY,
    rotulo VARCHAR(160) NOT NULL,
    severidade SMALLINT CHECK (severidade BETWEEN 1 AND 5),
    dsc_curta VARCHAR(255),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE escala_tempo_dim (
    seq_periodo SERIAL PRIMARY KEY,
    ano SMALLINT NOT NULL UNIQUE,
    decada SMALLINT NOT NULL,
    rotulo VARCHAR(40),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE regime_macro_econ (
    id_regime_macro SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    dsc TEXT,
    grupo_oecd_compat VARCHAR(50),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE modal_transporte_cat (
    id_modal SERIAL PRIMARY KEY,
    nome VARCHAR(80) NOT NULL,
    icone_cod VARCHAR(32),
    emissao_co2_ordem SMALLINT,
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

--
-- TABELAS PRINCIPAIS · 10
--

CREATE TABLE pais (
    id_pais SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    sigla VARCHAR(16) NOT NULL UNIQUE,
    populacao BIGINT,
    capital_nominal VARCHAR(100),
    utc_id INTEGER NOT NULL REFERENCES utc(seq_utc),
    continente_id INTEGER NOT NULL REFERENCES continente(id_continente),
    idioma_id INTEGER NOT NULL REFERENCES idioma(id_idioma),
    moeda_id INTEGER NOT NULL REFERENCES moeda(id_moeda),
    cat_governo_id INTEGER NOT NULL REFERENCES cat_governo(id_cat_governo),
    regime_macro_id INTEGER NOT NULL REFERENCES regime_macro_econ(id_regime_macro),
    ano_independencia_est SMALLINT,
    ind_coordenacao_utc CHAR(1) DEFAULT 'S',
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE regiao_administrativa (
    id_regiao SERIAL PRIMARY KEY,
    pais_id INTEGER NOT NULL REFERENCES pais(id_pais),
    nome VARCHAR(120) NOT NULL,
    tipo_unidade VARCHAR(60),
    cod_oficial_interno VARCHAR(32),
    area_km2 NUMERIC(14, 2),
    densidade_demo_est NUMERIC(12, 4),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cidade_capital_historico (
    id_cidade SERIAL PRIMARY KEY,
    pais_id INTEGER NOT NULL REFERENCES pais(id_pais),
    nome VARCHAR(120) NOT NULL,
    eh_capital_nacional CHAR(1) DEFAULT 'N',
    populacao_urbana BIGINT,
    latitude NUMERIC(10, 6),
    longitude NUMERIC(11, 6),
    altitud_m DECIMAL(8, 2),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE ponto_interesse_urbano (
    id_ponto SERIAL PRIMARY KEY,
    cidade_id INTEGER NOT NULL REFERENCES cidade_capital_historico(id_cidade),
    nome VARCHAR(160) NOT NULL,
    categoria_local VARCHAR(80),
    visitantes_est BIGINT,
    entrada_paga CHAR(1) DEFAULT 'S',
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE segmento_front_est (
    id_seg_front SERIAL PRIMARY KEY,
    pais_a_id INTEGER NOT NULL REFERENCES pais(id_pais),
    pais_b_id INTEGER NOT NULL REFERENCES pais(id_pais),
    extensao_km NUMERIC(14, 3),
    tipo_terreno VARCHAR(60),
    posicao_geo_ord SMALLINT DEFAULT 1,
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_front_dois_paises_distintos CHECK (pais_a_id <> pais_b_id),
    CONSTRAINT ck_front_par_ordenado CHECK (pais_a_id < pais_b_id),
    UNIQUE (pais_a_id, pais_b_id, posicao_geo_ord)
);

CREATE TABLE representacao_consular (
    id_missao SERIAL PRIMARY KEY,
    pais_origem INTEGER NOT NULL REFERENCES pais(id_pais),
    pais_hospedeiro INTEGER NOT NULL REFERENCES pais(id_pais),
    status_rel_id INTEGER NOT NULL REFERENCES status_diplo_col(id_stat_dipl),
    cidade_sede VARCHAR(120),
    classificacao_posto VARCHAR(40),
    aberta_desde DATE,
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_missao_paises_distintos CHECK (pais_origem <> pais_hospedeiro)
);

CREATE TABLE protocolo_bilateral (
    id_prot SERIAL PRIMARY KEY,
    pais_signatario_1 INTEGER NOT NULL REFERENCES pais(id_pais),
    pais_signatario_2 INTEGER NOT NULL REFERENCES pais(id_pais),
    motiv_contexto_id INTEGER REFERENCES motiv_ev_internac(id_mot_evt),
    titulo VARCHAR(200) NOT NULL,
    vigencia_inicio DATE,
    nivel_implementacao VARCHAR(40),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_prot_par_ordenado CHECK (pais_signatario_1 < pais_signatario_2)
);

CREATE TABLE rotas_intermodais_doc (
    id_rota SERIAL PRIMARY KEY,
    cidade_origem_id INTEGER NOT NULL REFERENCES cidade_capital_historico(id_cidade),
    cidade_destino_id INTEGER NOT NULL REFERENCES cidade_capital_historico(id_cidade),
    modal_principal_id INTEGER NOT NULL REFERENCES modal_transporte_cat(id_modal),
    freq_semanal_est SMALLINT,
    distancia_doc_km NUMERIC(14, 3),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_rota_cdades_distintas CHECK (cidade_origem_id <> cidade_destino_id)
);

CREATE TABLE registro_censitario_ano (
    id_censo SERIAL PRIMARY KEY,
    pais_id INTEGER NOT NULL REFERENCES pais(id_pais),
    periodo_ref_seq INTEGER NOT NULL REFERENCES escala_tempo_dim(seq_periodo),
    populacao_total BIGINT,
    idh_proxy NUMERIC(7, 4),
    pib_nominal_mil BIGINT,
    esperanca_vida NUMERIC(4, 1),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (pais_id, periodo_ref_seq)
);

CREATE TABLE linha_tempo_iso_codigo (
    id_iso_hist SERIAL PRIMARY KEY,
    pais_id INTEGER NOT NULL REFERENCES pais(id_pais),
    periodo_seq INTEGER NOT NULL REFERENCES escala_tempo_dim(seq_periodo),
    cod_iso_alpha VARCHAR(3) NOT NULL,
    evento_rotulo VARCHAR(200),
    dth_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

--
-- Índices auxiliares (consultas por FK / filtros)
--

CREATE INDEX idx_pais_utc ON pais(utc_id);
CREATE INDEX idx_pais_continente ON pais(continente_id);
CREATE INDEX idx_regiao_pais ON regiao_administrativa(pais_id);
CREATE INDEX idx_cidade_pais ON cidade_capital_historico(pais_id);
CREATE INDEX idx_ponto_cidade ON ponto_interesse_urbano(cidade_id);
CREATE INDEX idx_front_a ON segmento_front_est(pais_a_id);
CREATE INDEX idx_front_b ON segmento_front_est(pais_b_id);
CREATE INDEX idx_con_rep_origem ON representacao_consular(pais_origem);
CREATE INDEX idx_con_rep_hosp ON representacao_consular(pais_hospedeiro);
CREATE INDEX idx_prot_p1 ON protocolo_bilateral(pais_signatario_1);
CREATE INDEX idx_rota_modal ON rotas_intermodais_doc(modal_principal_id);
CREATE INDEX idx_censo_pais ON registro_censitario_ano(pais_id);
CREATE INDEX idx_iso_hist_pais ON linha_tempo_iso_codigo(pais_id);

