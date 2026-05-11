# Diagrama entidade-relacionamento — LabDB (geopolítico / UTC-País)

Visualização textual (cole em [mermaid.live](https://mermaid.live) ou use extensão Mermaid no VS Code/Cursor).

```mermaid
erDiagram

    UTC ||--o{ PAIS : "utc_id FK"
    CONTINENTE ||--o{ PAIS : "continente_id FK"
    IDIOMA ||--o{ PAIS : "idioma_id FK"
    MOEDA ||--o{ PAIS : "moeda_id FK"

    CAT_GOVERNO ||--o{ PAIS : "cat_governo_id FK"

    PAIS ||--o{ REGIAO_ADMINISTRATIVA : "pais_id FK"
    PAIS ||--o{ CIDADE_CAPITAL_HISTORICO : "pais_id FK"
    PAIS ||--o{ REGISTRO_CENSITARIO_ANO : "pais_id FK"
    PAIS ||--o{ LINHA_TEMPO_ISO_CODIGO : "pais_id FK"

    PAIS ||--o{ SEGMENTO_FRONT_EST : "pais_a_id FK"
    PAIS ||--o{ SEGMENTO_FRONT_EST : "pais_b_id FK"

    PAIS ||--o{ REPRESENTACAO_CONSULAR : "pais_origem FK"
    PAIS ||--o{ REPRESENTACAO_CONSULAR : "pais_hospedeiro FK"

    PAIS ||--o{ PROTOCOLO_BILATERAL : "pais_signatario_1 FK"
    PAIS ||--o{ PROTOCOLO_BILATERAL : "pais_signatario_2 FK"

    CIDADE_CAPITAL_HISTORICO ||--o{ PONTO_INTERESSE_UBANO : "cidade_id FK"
    CIDADE_CAPITAL_HISTORICO ||--o{ ROTAS_INTERMODAIS_DOC : "cidade_origem_id FK"
    CIDADE_CAPITAL_HISTORICO ||--o{ ROTAS_INTERMODAIS_DOC : "cidade_destino_id FK"

    STATUS_DIPLO_COL ||--o{ REPRESENTACAO_CONSULAR : "status_rel_id FK"
    ESCALA_TEMPO_DIM ||--o{ REGISTRO_CENSITARIO_ANO : "periodo_ref_seq FK"
    ESCALA_TEMPO_DIM ||--o{ LINHA_TEMPO_ISO_CODIGO : "periodo_seq FK"
    MOTIV_EV_INTERNAC ||--o{ PROTOCOLO_BILATERAL : "motiv_contexto_id FK"
    REGIME_MACRO_ECON ||--o{ PAIS : "regime_macro_id FK"
    MODAL_TRANSPORTE_CAT ||--o{ ROTAS_INTERMODAIS_DOC : "modal_principal_id FK"

    CAT_GOVERNO {
        SERIAL id_cat_governo PK
        nome VARCHAR
        dsc TEXT
        ind_ativo CHAR
        dth_inclusao TIMESTAMP
    }

    STATUS_DIPLO_COL {
        SERIAL id_stat_dipl PK
        cod VARCHAR UK
        descricao VARCHAR
        dth_inclusao TIMESTAMP
    }

    MOTIV_EV_INTERNAC {
        SERIAL id_mot_evt PK
        rotulo VARCHAR
        severidade SMALLINT
        dth_inclusao TIMESTAMP
    }

    ESCALA_TEMPO_DIM {
        SERIAL seq_periodo PK
        ano SMALLINT UK
        decada SMALLINT
        rotulo VARCHAR
        dth_inclusao TIMESTAMP
    }

    REGIME_MACRO_ECON {
        SERIAL id_regime_macro PK
        nome VARCHAR
        dsc TEXT
        dth_inclusao TIMESTAMP
    }

    MODAL_TRANSPORTE_CAT {
        SERIAL id_modal PK
        nome VARCHAR
        icone_cod VARCHAR
        emissao_co2_ordem SMALLINT
        dth_inclusao TIMESTAMP
    }

    PAIS {
        SERIAL id_pais PK
        nome VARCHAR
        sigla VARCHAR UK
        populacao BIGINT
        capital_nominal VARCHAR
        utc_id INT FK
        continente_id INT FK
        idioma_id INT FK
        moeda_id INT FK
        cat_governo_id INT FK
        regime_macro_id INT FK
    }

    REGIAO_ADMINISTRATIVA {
        SERIAL id_regiao PK
        pais_id INT FK
        nome VARCHAR
        tipo_unidade VARCHAR
        area_km2 NUMERIC
        dth_inclusao TIMESTAMP
    }

    CIDADE_CAPITAL_HISTORICO {
        SERIAL id_cidade PK
        pais_id INT FK
        nome VARCHAR
        eh_capital_nacional CHAR
        populacao_urbana BIGINT
        latitude NUMERIC
        longitude NUMERIC
        dth_inclusao TIMESTAMP
    }

    PONTO_INTERESSE_UBANO {
        SERIAL id_ponto PK
        cidade_id INT FK
        nome VARCHAR
        categoria_local VARCHAR
        visitantes_est BIGINT
        dth_inclusao TIMESTAMP
    }

    SEGMENTO_FRONT_EST {
        SERIAL id_seg_front PK
        pais_a_id INT FK
        pais_b_id INT FK
        extensao_km NUMERIC
        tipo_terreno VARCHAR
        posicao_geo_ord SMALLINT
        dth_inclusao TIMESTAMP
    }

    REPRESENTACAO_CONSULAR {
        SERIAL id_missao PK
        pais_origem INT FK
        pais_hospedeiro INT FK
        status_rel_id INT FK
        cidade_sede VARCHAR
        classificacao_posto VARCHAR
        dth_inclusao TIMESTAMP
    }

    PROTOCOLO_BILATERAL {
        SERIAL id_prot PK
        pais_signatario_1 INT FK
        pais_signatario_2 INT FK
        motiv_contexto_id INT FK
        titulo VARCHAR
        vigencia_inicio DATE
        nivel_implementacao VARCHAR
        dth_inclusao TIMESTAMP
    }

    ROTAS_INTERMODAIS_DOC {
        SERIAL id_rota PK
        cidade_origem_id INT FK
        cidade_destino_id INT FK
        modal_principal_id INT FK
        freq_semanal_est SMALLINT
        distancia_doc_km NUMERIC
        dth_inclusao TIMESTAMP
    }

    REGISTRO_CENSITARIO_ANO {
        SERIAL id_censo PK
        pais_id INT FK
        periodo_ref_seq INT FK
        populacao_total BIGINT
        idh_proxy NUMERIC
        pib_nominal_mil BIGINT
        esperanca_vida NUMERIC
        dth_inclusao TIMESTAMP
    }

    LINHA_TEMPO_ISO_CODIGO {
        SERIAL id_iso_hist PK
        pais_id INT FK
        periodo_seq INT FK
        cod_iso_alpha VARCHAR
        evento_rotulo VARCHAR
        dth_registro TIMESTAMP
        dth_inclusao TIMESTAMP
    }

    CONTINENTE {
        SERIAL id_continente PK
        nome VARCHAR
        prefijo_cod VARCHAR
        dth_inclusao TIMESTAMP
    }

    UTC {
        SERIAL seq_utc PK
        nom_utc VARCHAR
        valor_utc INT
        ind_status CHAR
        dsc_paises_utc VARCHAR
        longitude VARCHAR
        latitude VARCHAR
        dth_inclusao TIMESTAMP
    }

    IDIOMA {
        SERIAL id_idioma PK
        nome VARCHAR
        cod_iso639 VARCHAR
        dth_inclusao TIMESTAMP
    }

    MOEDA {
        SERIAL id_moeda PK
        cod_iso4217 VARCHAR
        nome VARCHAR
        dth_inclusao TIMESTAMP
    }
```

Legenda rápida: **PK** chave primária, **FK** chave estrangeira, **UK** único onde indicado.

## Contagem por requisito

| Tipo | Quantidade | Registros cada |
|------|-------------|----------------|
| Básicas (dimensões + referência) | 10 | 1.000 |
| Principais (operacional / geopolítico) | 10 | 5.000 |

## Arquivos SQL do projeto

- `sql/01_ddl.sql` — criação de tabelas, chaves e índices auxiliares
- `sql/02_dml_basico.sql` — 10 × 1.000 registros
- `sql/04_funcoes_labdb.sql` — funções herdadas do tema UTC / país (adaptadas ao esquema novo)
- `sql/99_verificar_contagens.sql` — conferência 10 × 1.000 e 10 × 5.000

Ordem sugerida: `01_ddl.sql` → `02_dml_basico.sql` → `03_dml_principal.sql` → `04_funcoes_labdb.sql` → `99_verificar_contagens.sql`.
