-- Camada intermediate: uma linha por pessoa entrevistada e mês, com rótulos e
-- indicadores 0/1. Um indicador é NULL quando a pessoa não pertence ao seu
-- universo (por exemplo, "positivo" só existe para quem fez teste). Assim, a
-- média ponderada de cada coluna já é a estimativa da proporção no universo certo.

CREATE OR REPLACE TABLE int_pessoas AS
WITH base AS (
    SELECT
        s.*,
        u.uf_sigla,
        u.uf_nome,
        u.regiao
    FROM stg_pnad s
    JOIN dim_uf u USING (uf_cod)
)
SELECT
    mes,
    estrato,
    upa,
    peso,
    uf_cod,
    uf_sigla,
    uf_nome,
    regiao,
    CASE situacao_cod WHEN 1 THEN 'Urbana' WHEN 2 THEN 'Rural' END              AS situacao,
    idade,
    CASE
        WHEN idade < 18 THEN '0 a 17'
        WHEN idade < 30 THEN '18 a 29'
        WHEN idade < 40 THEN '30 a 39'
        WHEN idade < 50 THEN '40 a 49'
        WHEN idade < 60 THEN '50 a 59'
        WHEN idade < 70 THEN '60 a 69'
        ELSE '70 ou mais'
    END                                                                       AS faixa_etaria,
    CASE sexo_cod WHEN 1 THEN 'Homens' WHEN 2 THEN 'Mulheres' END             AS sexo,
    CASE cor_cod
        WHEN 1 THEN 'Branca' WHEN 2 THEN 'Preta' WHEN 3 THEN 'Amarela'
        WHEN 4 THEN 'Parda' WHEN 5 THEN 'Indígena'
    END                                                                       AS cor_raca,
    -- Escolaridade só para 25 anos ou mais (escolaridade concluída).
    CASE WHEN idade >= 25 THEN
        CASE
            WHEN escolaridade_cod IN (1, 2) THEN '1. Sem instrução ou fundamental incompleto'
            WHEN escolaridade_cod IN (3, 4) THEN '2. Fundamental completo'
            WHEN escolaridade_cod IN (5, 6) THEN '3. Médio completo'
            WHEN escolaridade_cod IN (7, 8) THEN '4. Superior completo'
        END
    END                                                                       AS escolaridade,

    -- Saúde e acesso
    CASE B007 WHEN 1 THEN 1 WHEN 2 THEN 0 END                                 AS plano_saude,
    CASE WHEN B0101 = 1 OR B0102 = 1 OR B0103 = 1 OR B0104 = 1 OR B0105 = 1 OR B0106 = 1 THEN 1
         WHEN B0101 = 2 AND B0102 = 2 AND B0103 = 2 AND B0104 = 2 AND B0105 = 2 AND B0106 = 2 THEN 0
    END                                                                       AS comorbidade,
    -- Grupo de risco: 60 anos ou mais, ou diabetes, hipertensão, doença respiratória,
    -- cardíaca ou câncer (depressão fica de fora desta definição).
    CASE WHEN idade >= 60 OR B0101 = 1 OR B0102 = 1 OR B0103 = 1 OR B0104 = 1 OR B0106 = 1 THEN 1
         WHEN B0101 = 2 AND B0102 = 2 AND B0103 = 2 AND B0104 = 2 AND B0106 = 2 THEN 0
    END                                                                       AS grupo_risco,

    -- Sintomas na semana anterior
    CASE WHEN B0011 = 1 OR B0012 = 1 OR B0013 = 1 OR B0014 = 1 OR B0015 = 1 OR B0016 = 1
           OR B0017 = 1 OR B0018 = 1 OR B0019 = 1 OR B00110 = 1 OR B00111 = 1 OR B00112 = 1 OR B00113 = 1
         THEN 1 ELSE 0 END                                                    AS algum_sintoma,
    CASE B00111 WHEN 1 THEN 1 ELSE 0 END                                      AS perda_olfato_paladar,
    -- Entre quem teve sintoma: procurou estabelecimento de saúde?
    CASE WHEN algum_sintoma = 1 THEN CASE B002 WHEN 1 THEN 1 WHEN 2 THEN 0 END END
                                                                              AS procurou_atendimento,
    -- Entre quem procurou: foi a alguma unidade do SUS?
    CASE WHEN procurou_atendimento = 1 THEN
        CASE WHEN B0041 = 1 OR B0042 = 1 OR B0043 = 1 THEN 1 ELSE 0 END END   AS atendimento_sus,
    -- Entre quem foi a hospital (SUS ou privado): ficou internado?
    CASE WHEN procurou_atendimento = 1 AND (B0043 = 1 OR B0046 = 1) THEN
        CASE B005 WHEN 1 THEN 1 WHEN 2 THEN 0 END END                         AS internado,

    -- Testagem (pergunta: já fez algum teste?) e resultado
    CASE B008 WHEN 1 THEN 1 WHEN 2 THEN 0 END                                 AS testou,
    CASE WHEN B008 = 1 THEN
        CASE WHEN B009B = 1 OR B009D = 1 OR B009F = 1 THEN 1 ELSE 0 END END   AS positivo,
    CASE WHEN B008 = 1 THEN CASE B009A WHEN 1 THEN 1 WHEN 2 THEN 0 END END    AS teste_swab,

    -- Comportamento
    CASE WHEN B011 IN (1, 2, 3, 4) THEN CASE WHEN B011 = 4 THEN 1 ELSE 0 END END
                                                                              AS isolamento_rigoroso,
    CASE WHEN B011 IN (1, 2, 3, 4) THEN CASE WHEN B011 = 1 THEN 1 ELSE 0 END END
                                                                              AS sem_restricao,
    -- Universo: quem trabalhou na semana (C001 = 1). A C013 só é perguntada a parte
    -- desse grupo; resposta em branco conta como "não estava em trabalho remoto",
    -- como na divulgação do IBGE (ocupados não afastados).
    CASE WHEN C001 = 1 THEN CASE WHEN C013 = 1 THEN 1 ELSE 0 END END          AS trabalho_remoto
FROM base;
