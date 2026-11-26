-- Camada staging: os cinco meses da PNAD COVID-19 (jul. a nov./2020) empilhados,
-- só com as colunas usadas e com tipos explícitos. Nenhuma regra de negócio aqui.
-- {raw} é substituído pelo caminho de data/raw.

CREATE OR REPLACE TABLE stg_pnad AS
SELECT
    CAST(V1013 AS INTEGER)               AS mes,
    CAST(UF AS INTEGER)                  AS uf_cod,
    CAST(V1022 AS INTEGER)               AS situacao_cod,
    CAST(Estrato AS VARCHAR)             AS estrato,
    CAST(UPA AS VARCHAR)                 AS upa,
    CAST(V1008 AS INTEGER)               AS domicilio,
    CAST(A001 AS INTEGER)                AS ordem_morador,
    CAST(V1032 AS DOUBLE)                AS peso,
    CAST(A002 AS INTEGER)                AS idade,
    CAST(A003 AS INTEGER)                AS sexo_cod,
    CAST(A004 AS INTEGER)                AS cor_cod,
    CAST(A005 AS INTEGER)                AS escolaridade_cod,
    -- Sintomas na semana anterior (13 perguntas).
    B0011, B0012, B0013, B0014, B0015, B0016, B0017, B0018, B0019, B00110, B00111, B00112, B00113,
    B002, B0041, B0042, B0043, B0044, B0045, B0046, B005, B006,
    B007, B008, B009A, B009B, B009C, B009D, B009E, B009F,
    B0101, B0102, B0103, B0104, B0105, B0106,
    B011, C001, C013
FROM read_csv('{raw}/PNAD_COVID_*2020.csv', union_by_name = true, header = true, all_varchar = false,
              sample_size = -1);
