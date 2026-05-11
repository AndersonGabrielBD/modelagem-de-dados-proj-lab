
/*
 | LabDB · extensão do projeto na pasta `sql/`
 |
 | Artefatos: diagrama_er.md + sql/01_ddl.sql … sql/04_funcoes_labdb.sql
 | Ordem recomendada: 01 → 02 → 03 → (opcional 04); validar em sql/99_verificar_contagens.sql
 |
 | Esta folha preserva o esboço original (UTC / PAIS em maiúsculas e poucas linhas).
 | Não a misture com o pacote novo (01_ddl) na mesma base — escolha um dos dois fluxos.
 */

CREATE TABLE UTC (
    seq_utc SERIAL PRIMARY KEY,
    nom_utc VARCHAR(10) NOT NULL,
    valor_utc INTEGER NOT NULL,
    ind_status CHAR(1) DEFAULT 'A',
    dsc_paises_utc VARCHAR(255),
    longitude_pais_referencia_utc VARCHAR(50),
    latitude_pais_referencia_utc VARCHAR(50),
    dth_inclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE PAIS (
    id_pais SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    sigla CHAR(3),
    continente VARCHAR(50),
    populacao BIGINT,
    idioma_oficial VARCHAR(100),
    moeda VARCHAR(50),
    capital VARCHAR(100),
    utc_id INTEGER REFERENCES UTC(seq_utc)
);



INSERT INTO UTC (nom_utc, valor_utc, dsc_paises_utc, longitude_pais_referencia_utc, latitude_pais_referencia_utc)
VALUES
('UTC-5', -5, 'EUA, Colômbia', '-74.0060', '40.7128'),
('UTC-3', -3, 'Brasil, Argentina', '-47.9292', '-15.7801'),
('UTC+0', 0, 'Reino Unido, Portugal', '-0.1276', '51.5074'),
('UTC+1', 1, 'França, Alemanha', '2.3522', '48.8566'),
('UTC+3', 3, 'Rússia, Arábia Saudita', '37.6173', '55.7558'),
('UTC+5:30', 5, 'Índia', '77.1025', '28.7041');

INSERT INTO PAIS (nome, sigla, continente, populacao, idioma_oficial, moeda, capital, utc_id)
VALUES
('Brasil', 'BRA', 'América do Sul', 214000000, 'Português', 'Real', 'Brasília', 2),
('Estados Unidos', 'USA', 'América do Norte', 331000000, 'Inglês', 'Dólar', 'Washington', 1),
('Reino Unido', 'GBR', 'Europa', 67000000, 'Inglês', 'Libra', 'Londres', 3),
('França', 'FRA', 'Europa', 65000000, 'Francês', 'Euro', 'Paris', 4),
('Índia', 'IND', 'Ásia', 1400000000, 'Hindi/Inglês', 'Rúpia', 'Nova Delhi', 6);

CREATE OR REPLACE FUNCTION diferenca_utc(local1 INT, local2 INT)
RETURNS TABLE(
    utc1 VARCHAR,
    utc2 VARCHAR,
    diferenca INTEGER
)
AS $$
BEGIN
    RETURN QUERY
    SELECT u1.nom_utc, u2.nom_utc, (u1.valor_utc - u2.valor_utc)
    FROM UTC u1, UTC u2
    WHERE u1.seq_utc = local1 AND u2.seq_utc = local2;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION utc_local()
RETURNS TABLE(
    timezone_atual TEXT,
    horario TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        current_setting('TIMEZONE'),
        (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')::timestamp;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION paises_por_utc(idutc INT)
RETURNS TABLE(
    pais VARCHAR,
    capital VARCHAR,
    continente VARCHAR
)
AS $$
BEGIN
    RETURN QUERY
    SELECT p.nome, p.capital, p.continente
    FROM PAIS p
    WHERE p.utc_id = idutc;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION coordenadas_utc()
RETURNS TABLE(
    utc VARCHAR,
    latitude VARCHAR,
    longitude VARCHAR,
    paises VARCHAR
)
AS $$
BEGIN
    RETURN QUERY
    SELECT nom_utc, latitude_pais_referencia_utc, longitude_pais_referencia_utc, dsc_paises_utc
    FROM UTC;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION gerar_link_mapa(idutc INT)
RETURNS TEXT
AS $$
DECLARE
    lat TEXT;
    lon TEXT;
BEGIN
    SELECT latitude_pais_referencia_utc, longitude_pais_referencia_utc
    INTO lat, lon
    FROM UTC
    WHERE seq_utc = idutc;

    RETURN 'https://www.google.com/maps?q=' || lat || ',' || lon;
END;
$$ LANGUAGE plpgsql;

SHOW TIMEZONE;


select * from utc

SELECT diferenca_utc(2,1);

SELECT utc_local();

SELECT paises_por_utc(1);

SELECT gerar_link_mapa(2);


SELECT * FROM coordenadas_utc();
