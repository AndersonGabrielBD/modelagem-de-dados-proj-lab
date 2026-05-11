SELECT 'utc' AS tabela, COUNT(*)::BIGINT AS qtd FROM utc
UNION ALL SELECT 'continente', COUNT(*) FROM continente
UNION ALL SELECT 'idioma', COUNT(*) FROM idioma
UNION ALL SELECT 'moeda', COUNT(*) FROM moeda
UNION ALL SELECT 'cat_governo', COUNT(*) FROM cat_governo
UNION ALL SELECT 'status_diplo_col', COUNT(*) FROM status_diplo_col
UNION ALL SELECT 'motiv_ev_internac', COUNT(*) FROM motiv_ev_internac
UNION ALL SELECT 'escala_tempo_dim', COUNT(*) FROM escala_tempo_dim
UNION ALL SELECT 'regime_macro_econ', COUNT(*) FROM regime_macro_econ
UNION ALL SELECT 'modal_transporte_cat', COUNT(*) FROM modal_transporte_cat
UNION ALL SELECT 'pais', COUNT(*) FROM pais
UNION ALL SELECT 'regiao_administrativa', COUNT(*) FROM regiao_administrativa
UNION ALL SELECT 'cidade_capital_historico', COUNT(*) FROM cidade_capital_historico
UNION ALL SELECT 'ponto_interesse_urbano', COUNT(*) FROM ponto_interesse_urbano
UNION ALL SELECT 'segmento_front_est', COUNT(*) FROM segmento_front_est
UNION ALL SELECT 'representacao_consular', COUNT(*) FROM representacao_consular
UNION ALL SELECT 'protocolo_bilateral', COUNT(*) FROM protocolo_bilateral
UNION ALL SELECT 'rotas_intermodais_doc', COUNT(*) FROM rotas_intermodais_doc
UNION ALL SELECT 'registro_censitario_ano', COUNT(*) FROM registro_censitario_ano
UNION ALL SELECT 'linha_tempo_iso_codigo', COUNT(*) FROM linha_tempo_iso_codigo
ORDER BY qtd DESC, tabela;
