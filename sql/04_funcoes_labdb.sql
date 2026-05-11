--
-- Funções do tema UTC / país (PostgreSQL · tabelas em minúsculas)
--

CREATE OR REPLACE FUNCTION diferenca_utc(local1 INT, local2 INT)
RETURNS TABLE(
    utc1 VARCHAR,
    utc2 VARCHAR,
    diferenca INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT u1.nom_utc, u2.nom_utc, (u1.valor_utc - u2.valor_utc)
    FROM utc u1, utc u2
    WHERE u1.seq_utc = local1 AND u2.seq_utc = local2;
END;
$$;

CREATE OR REPLACE FUNCTION utc_local()
RETURNS TABLE(
    timezone_atual TEXT,
    horario TIMESTAMP
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        current_setting('TIMEZONE'),
        (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')::TIMESTAMP;
END;
$$;

CREATE OR REPLACE FUNCTION paises_por_utc(idutc INT)
RETURNS TABLE(
    pais VARCHAR,
    capital VARCHAR,
    continente VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT p.nome, p.capital_nominal, c.nome
    FROM pais p
    JOIN continente c ON c.id_continente = p.continente_id
    WHERE p.utc_id = idutc;
END;
$$;

CREATE OR REPLACE FUNCTION coordenadas_utc(idutc_limite INT DEFAULT NULL)
RETURNS TABLE(
    utc_ref VARCHAR,
    latitude VARCHAR,
    longitude VARCHAR,
    paises_associados VARCHAR,
    exemplo_pais VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        u.nom_utc,
        u.latitude_pais_referencia_utc,
        u.longitude_pais_referencia_utc,
        u.dsc_paises_utc,
        (SELECT nome FROM pais p WHERE p.utc_id = u.seq_utc ORDER BY id_pais LIMIT 1)::VARCHAR
    FROM utc u
    WHERE idutc_limite IS NULL OR u.seq_utc = idutc_limite;
END;
$$;

CREATE OR REPLACE FUNCTION gerar_link_mapa(idutc INT)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
DECLARE
    lat TEXT;
    lon TEXT;
BEGIN
    SELECT u.latitude_pais_referencia_utc, u.longitude_pais_referencia_utc
    INTO lat, lon
    FROM utc u
    WHERE u.seq_utc = idutc;

    RETURN 'https://www.google.com/maps?q=' || COALESCE(lat, '0') || ',' || COALESCE(lon, '0');
END;
$$;
