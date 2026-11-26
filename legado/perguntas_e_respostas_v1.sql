USE master


SELECT * 
INTO #PNAD_COVID_2020
FROM dbo.PNAD_COVID_072020
UNION ALL
SELECT * FROM dbo.PNAD_COVID_082020
UNION ALL
SELECT * FROM dbo.PNAD_COVID_092020
UNION ALL
SELECT * FROM dbo.PNAD_COVID_102020

-- Perguntas e respotas
-- 01. Caracteristicas gerais da população analisada (Estado, Sexo, Raça, Faixa etária, Escolaridade, Comorbidades, Tipo de trabalho)
SELECT
	CASE 
		WHEN UF IN ('11', '12', '13', '14', '15', '16', '17') THEN 'Norte'
		WHEN UF IN ('21', '22', '23', '24', '25', '26', '27', '28', '29') THEN 'Nordeste'
		WHEN UF IN ('31', '32', '33', '35') THEN 'Sudeste'
		WHEN UF IN ('41', '42', '43') THEN 'Sul'
		WHEN UF IN ('50', '51', '52', '53') THEN 'Centro-Oeste'
	END AS regiao,
	CASE 
		WHEN TRY_CAST(A002 AS INT) IS NULL THEN 'Idade Inválida'
		WHEN TRY_CAST(A002 AS INT) <= 12 THEN 'Criança'
		WHEN TRY_CAST(A002 AS INT) <= 18 THEN 'Adolescente'
		WHEN TRY_CAST(A002 AS INT) < 60 THEN 'Adulto'
		ELSE 'Idoso'
	END AS faixa_etaria,
	CASE A003
		WHEN '1' THEN 'Homem'
		WHEN '2' THEN 'Mulher'
	END AS sexo,
	CASE A004
		WHEN '1' THEN 'Branca'
		WHEN '2' THEN 'Preta'
		WHEN '3' THEN 'Amarela'
		WHEN '4' THEN 'Parda'
		WHEN '5' THEN 'Indígena'
		WHEN '9' THEN 'Ignorado'
	END AS raca,
	CASE A005
		WHEN '1' THEN 'Sem instrução'
		WHEN '2' THEN 'Sem instrução'
		WHEN '3' THEN 'Nível Básico'
		WHEN '4' THEN 'Nível Básico'
		WHEN '5' THEN 'Nível Médio'
		WHEN '6' THEN 'Nível Médio'
		WHEN '7' THEN 'Nível Superior'
		WHEN '8' THEN 'Nível Superior'
		ELSE 'NA'
	END AS escolaridade,
	CASE B0101
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END AS diabetes,
	CASE B0102
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END AS hipertensao,
	CASE B0103
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END AS doenca_respiratoria,
	CASE B0104
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END AS doenca_cardiaca,
	CASE B0105
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END AS depressao,
	CASE B0106
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END AS cancer,
	CASE C007
		WHEN '06' THEN 'Empregador'
		WHEN '02' THEN 'Trabalho Formal'
		WHEN '03' THEN 'Trabalho Formal'
		WHEN '04' THEN 'Trabalho Formal'
		WHEN '05' THEN 'Trabalho Formal'
		WHEN '01' THEN 'Trabalho Informal'
		WHEN '07' THEN 'Trabalho Informal'
		WHEN '08' THEN 'Trabalho Informal'
		WHEN '09' THEN 'Desempregado'
		ELSE 'NA'
	END AS situacao_trabalho,
	COUNT(*) AS entrevistados
FROM #PNAD_COVID_2020
GROUP BY
	CASE 
		WHEN UF IN ('11', '12', '13', '14', '15', '16', '17') THEN 'Norte'
		WHEN UF IN ('21', '22', '23', '24', '25', '26', '27', '28', '29') THEN 'Nordeste'
		WHEN UF IN ('31', '32', '33', '35') THEN 'Sudeste'
		WHEN UF IN ('41', '42', '43') THEN 'Sul'
		WHEN UF IN ('50', '51', '52', '53') THEN 'Centro-Oeste'
	END,
	CASE 
		WHEN TRY_CAST(A002 AS INT) IS NULL THEN 'Idade Inválida'
		WHEN TRY_CAST(A002 AS INT) <= 12 THEN 'Criança'
		WHEN TRY_CAST(A002 AS INT) <= 18 THEN 'Adolescente'
		WHEN TRY_CAST(A002 AS INT) < 60 THEN 'Adulto'
		ELSE 'Idoso'
	END,
	CASE A003
		WHEN '1' THEN 'Homem'
		WHEN '2' THEN 'Mulher'
	END,
	CASE A004
		WHEN '1' THEN 'Branca'
		WHEN '2' THEN 'Preta'
		WHEN '3' THEN 'Amarela'
		WHEN '4' THEN 'Parda'
		WHEN '5' THEN 'Indígena'
		WHEN '9' THEN 'Ignorado'
	END,
	CASE A005
		WHEN '1' THEN 'Sem instrução'
		WHEN '2' THEN 'Sem instrução'
		WHEN '3' THEN 'Nível Básico'
		WHEN '4' THEN 'Nível Básico'
		WHEN '5' THEN 'Nível Médio'
		WHEN '6' THEN 'Nível Médio'
		WHEN '7' THEN 'Nível Superior'
		WHEN '8' THEN 'Nível Superior'
		ELSE 'NA'
	END,
	CASE B0101
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END,
	CASE B0102
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END,
	CASE B0103
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END,
	CASE B0104
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END,
	CASE B0105
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END,
	CASE B0106
		WHEN '1' THEN 'Sim'
		WHEN '2' THEN 'Não'
		WHEN '9' THEN 'Ignorado'
		ELSE 'NA'
	END,
	CASE C007
		WHEN '06' THEN 'Empregador'
		WHEN '02' THEN 'Trabalho Formal'
		WHEN '03' THEN 'Trabalho Formal'
		WHEN '04' THEN 'Trabalho Formal'
		WHEN '05' THEN 'Trabalho Formal'
		WHEN '01' THEN 'Trabalho Informal'
		WHEN '07' THEN 'Trabalho Informal'
		WHEN '08' THEN 'Trabalho Informal'
		WHEN '09' THEN 'Desempregado'
		ELSE 'NA'
	END;


-- 02 Quantas pessoas realizaram ao menos um teste de covid
SELECT COUNT(*) AS total_pessoas_testadas FROM #PNAD_COVID_2020 WHERE B008 = '1'


-- 03 Quantas pessoas testaram positivo para covid?
SELECT 
  COUNT(*) AS total_positivos
FROM #PNAD_COVID_2020
WHERE 
  B009B = '1'  -- Resultado do SWAB
  OR B009D = '1'  -- Resultado do Teste Rápido
  OR B009F = '1'; -- Resultado do Exame de Sangue


-- 04 Quais os testes realizados de covid?
-- Consulta dos testes realizados, mostrando somente quem fez o teste (fez_teste = 'Sim')
WITH resultados AS (
  -- Seleciona os resultados para cada tipo de teste, apenas para quem fez o teste
  SELECT
    'SWAB' AS tipo_teste, -- Nome do teste realizado (SWAB)
    CASE 
      WHEN B009B = '1' THEN 'Positivo'    -- Resultado positivo
      WHEN B009B IS NOT NULL THEN 'Negativo' -- Resultado negativo
      ELSE 'Sem Resultado'                 -- Sem resultado disponível
    END AS resultado_teste               -- Estado do resultado do teste
  FROM #PNAD_COVID_2020
  WHERE B009A = '1' -- Filtra quem fez o SWAB

  UNION ALL

  SELECT
    'Teste Rápido' AS tipo_teste,       -- Nome do teste realizado (Teste Rápido)
    CASE 
      WHEN B009D = '1' THEN 'Positivo'  
      WHEN B009D IS NOT NULL THEN 'Negativo'
      ELSE 'Sem Resultado'
    END AS resultado_teste
  FROM #PNAD_COVID_2020
  WHERE B009C = '1' -- Filtra quem fez o Teste Rápido

  UNION ALL

  SELECT
    'Exame de Sangue' AS tipo_teste,    -- Nome do teste realizado (Exame de Sangue)
    CASE 
      WHEN B009F = '1' THEN 'Positivo'  
      WHEN B009F IS NOT NULL THEN 'Negativo'
      ELSE 'Sem Resultado'
    END AS resultado_teste
  FROM #PNAD_COVID_2020
  WHERE B009E = '1' -- Filtra quem fez o Exame de Sangue
),

totais_por_teste AS (
  -- Calcula o total de testes com resultado positivo ou negativo para cada tipo de teste
  SELECT
    tipo_teste,                         -- Tipo do teste
    COUNT(*) AS total_testes            -- Quantidade total de testes com resultado válido (positivo ou negativo)
  FROM resultados
  WHERE resultado_teste IN ('Positivo', 'Negativo') -- Considera apenas testes com resultado válido
  GROUP BY tipo_teste
),

contagem_resultados AS (
  -- Conta a quantidade de resultados positivos e negativos para cada tipo de teste
  SELECT
    tipo_teste,                         -- Tipo do teste
    resultado_teste,                    -- Resultado do teste (Positivo ou Negativo)
    COUNT(*) AS total_resultados        -- Quantidade de ocorrências do resultado por tipo de teste
  FROM resultados
  WHERE resultado_teste IN ('Positivo', 'Negativo') -- Apenas resultados válidos
  GROUP BY tipo_teste, resultado_teste
)

-- Consulta final que junta os totais e calcula o percentual de cada resultado por tipo de teste
SELECT
  c.tipo_teste,                         -- Tipo do teste (SWAB, Teste Rápido, Exame de Sangue)
  c.resultado_teste,                    -- Resultado do teste (Positivo ou Negativo)
  c.total_resultados,                   -- Quantidade de casos para este resultado
  t.total_testes,                      -- Total de testes (positivo + negativo) para este tipo de teste
  CAST(100.0 * c.total_resultados / t.total_testes AS DECIMAL(10,4)) AS percentual -- Percentual do resultado em relação ao total do teste, com 4 casas decimais
FROM contagem_resultados c
JOIN totais_por_teste t ON c.tipo_teste = t.tipo_teste
ORDER BY c.tipo_teste, c.resultado_teste;


-- 05. Quais os principais sintomas de quem testou positivo para COVID19?
-- CTE (Common Table Expression) que calcula a contagem de entrevistados por sintoma e se tiveram ou não o sintoma
WITH SintomasContagem AS (
  SELECT
    v.sintoma,  -- Nome do sintoma (ex: Febre, Tosse, etc.)
    CASE WHEN v.teve = '1' THEN 'Sim' ELSE 'Não' END AS teve_sintoma,  -- Indica se o entrevistado teve o sintoma ('Sim' ou 'Não')
    COUNT(*) AS total_entrevistados  -- Quantidade de entrevistados nessa condição (teve ou não o sintoma)
  FROM #PNAD_COVID_2020 AS p  -- Tabela temporária com os dados consolidados da PNAD COVID-19
  CROSS APPLY (VALUES  -- Transforma colunas de sintomas em linhas, para facilitar análise
    ('Febre', B0011),
    ('Tosse', B0012),
    ('Dor de garganta', B0013),
    ('Dificuldade para respirar', B0014),
    ('Dor de cabeça', B0015),
    ('Dor no peito', B0016),
    ('Náusea', B0017),
    ('Nariz entupido ou escorrendo', B0018),
    ('Fadiga', B0019),
    ('Dor nos olhos', B00110),
    ('Perda de olfato ou paladar', B00111),
    ('Dor muscular', B00112),
    ('Diarreia', B00113)
  ) AS v(sintoma, teve)
  WHERE B009B = '1' OR B009D = '1' OR B009F = '1'  -- Filtra apenas quem testou positivo para COVID em algum dos testes
  GROUP BY v.sintoma, CASE WHEN v.teve = '1' THEN 'Sim' ELSE 'Não' END  -- Agrupa pela combinação sintoma e se teve ou não o sintoma
)

-- Consulta principal que calcula percentual de entrevistados positivos para cada sintoma
SELECT
  total_sim.sintoma,  -- Nome do sintoma
  total_sim.total_entrevistados AS total_positivo_com_sintoma,  -- Quantidade que teve o sintoma entre positivos
  total_geral.total_entrevistados AS total_testado_com_sintoma,  -- Total que responderam sobre esse sintoma (Sim + Não)
  ROUND(  -- Arredonda o percentual com duas casas decimais
    (CAST(total_sim.total_entrevistados AS FLOAT) / total_geral.total_entrevistados) * 100,
    2
  ) AS percentual_positivo  -- Percentual de quem teve o sintoma entre todos que responderam sobre ele
FROM
  (SELECT sintoma, total_entrevistados FROM SintomasContagem WHERE teve_sintoma = 'Sim') AS total_sim  -- Subconsulta com total "Sim"
INNER JOIN
  (SELECT sintoma, SUM(total_entrevistados) AS total_entrevistados FROM SintomasContagem GROUP BY sintoma) AS total_geral  -- Subconsulta com total geral (Sim + Não)
ON total_sim.sintoma = total_geral.sintoma  -- Une os dados pelo sintoma
ORDER BY percentual_positivo DESC;  -- Ordena do sintoma com maior percentual para o menor


-- 06. Quais as ações tomadas para recuperar dos sintomas de quem testou positivo para COVID19?
-- CTE que calcula o total de pessoas positivas que realizaram cada ação
WITH AcoesContagem AS (
  SELECT
    v.acao,                  -- Nome da ação (ex: 'Ficou em casa', 'Ligou para um profissional', etc.)
    COUNT(*) AS total_acao   -- Conta quantos testados positivos realizaram essa ação
  FROM #PNAD_COVID_2020 AS p
  CROSS APPLY (VALUES
    ('Ficou em casa', B0031),                -- Coluna B0031 indica se a pessoa ficou em casa
    ('Ligou para um profissional', B0032),  -- Coluna B0032 indica se a pessoa ligou para um profissional de saúde
    ('Tomou remédio por conta própria', B0033), -- Coluna B0033 indica se a pessoa tomou remédio por conta própria
    ('Tomou remédio por orientação médica', B0034), -- Coluna B0034 indica se a pessoa tomou remédio por orientação médica
    ('Recebeu visita do SUS', B0035),       -- Coluna B0035 indica se recebeu visita de profissional do SUS
    ('Recebeu visita particular', B0036),   -- Coluna B0036 indica se recebeu visita particular
    ('Outra providência', B0037)              -- Coluna B0037 indica se tomou outra providência
  ) AS v(acao, fez)
  WHERE 
    (B009B = '1' OR B009D = '1' OR B009F = '1')  -- Filtra apenas entrevistados que testaram positivo em algum teste
    AND v.fez = '1'                              -- Filtra quem realizou (marcou 'Sim') a ação específica
  GROUP BY v.acao                                -- Agrupa por nome da ação para contar total por ação
),

-- CTE que calcula o total geral de todas as ações tomadas somadas
TotalAcoes AS (
  SELECT 
    SUM(total_acao) AS total_acoes_tomadas     -- Soma o total de ações realizadas por todos os testados positivos
  FROM AcoesContagem
)

-- Consulta final que calcula o percentual que cada ação representa do total de ações tomadas
SELECT
  a.acao,                                      -- Nome da ação
  a.total_acao,                                -- Quantidade de pessoas positivas que fizeram essa ação
  t.total_acoes_tomadas,                       -- Total geral de ações tomadas (soma de todas)
  ROUND( (CAST(a.total_acao AS FLOAT) / t.total_acoes_tomadas) * 100, 2) AS percentual_das_acoes  -- Percentual da ação sobre o total
FROM AcoesContagem a
CROSS JOIN TotalAcoes t                         -- Junta o total geral para cálculo do percentual
ORDER BY percentual_das_acoes DESC;             


--07. Qual o percentual de positivos nos testes de COVID por quantidade de sintomas?
WITH sintomas_contados AS (
  SELECT 
    *,
    (
      CASE WHEN B0011 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B0012 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B0013 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B0014 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B0015 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B0016 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B0017 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B0018 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B0019 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B00110 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B00111 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B00112 = '1' THEN 1 ELSE 0 END +
      CASE WHEN B00113 = '1' THEN 1 ELSE 0 END
    ) AS total_sintomas
  FROM #PNAD_COVID_2020
  WHERE B008 = '1'
),

classificacao_sintomas AS (
  SELECT
    CASE
      WHEN total_sintomas = 0 THEN 'Sem sintomas'
      WHEN total_sintomas = 1 THEN '1 sintoma'
      WHEN total_sintomas = 2 THEN '2 sintomas'
      WHEN total_sintomas = 3 THEN '3 sintomas'
      ELSE 'Mais de 4 sintomas'
    END AS grupo_sintomas,
    CASE 
      WHEN B009B = '1' OR B009D = '1' OR B009F = '1' THEN 'Positivo'
      ELSE 'Negativo'
    END AS resultado_teste
  FROM sintomas_contados
),

contagem_resultados AS (
  SELECT
    grupo_sintomas,
    resultado_teste,
    COUNT(*) AS total
  FROM classificacao_sintomas
  GROUP BY grupo_sintomas, resultado_teste
),

totais_por_grupo AS (
  SELECT
    grupo_sintomas,
    SUM(total) AS total_grupo
  FROM contagem_resultados
  GROUP BY grupo_sintomas
)

SELECT
  c.grupo_sintomas,
  CASE WHEN c.resultado_teste = 'Positivo' THEN c.total ELSE 0 END AS resultado_teste_positivo,
  t.total_grupo,
  CAST(100.0 * CASE WHEN c.resultado_teste = 'Positivo' THEN c.total ELSE 0 END / t.total_grupo AS DECIMAL(10,2)) AS percentual
FROM contagem_resultados c
JOIN totais_por_grupo t
  ON c.grupo_sintomas = t.grupo_sintomas
WHERE c.resultado_teste = 'Positivo'
ORDER BY 
  CASE c.grupo_sintomas
    WHEN 'Sem sintomas' THEN 0
    WHEN '1 sintoma' THEN 1
    WHEN '2 sintomas' THEN 2
    WHEN '3 sintomas' THEN 3
    ELSE 4
  END;


-- 08. Quantos procuraram um hospital, foram internados e ou entubados?
 SELECT 
  v.acao,                      -- Nome da ação analisada (ex: Procurou estabelecimento de saúde, etc.)
  COUNT(*) AS total_entrevistados  -- Contagem do total de entrevistados que testaram positivo e realizaram a ação
FROM #PNAD_COVID_2020 p       
CROSS APPLY (VALUES             -- Cria uma "tabela inline" com pares ação e coluna correspondente
  ('Procurou estabelecimento de saúde', B002),  -- Ação 1 e coluna que indica se realizou (1 = sim)
  ('Precisou ser internado', B005),              -- Ação 2 e coluna correspondente
  ('Precisou ser entubado', B006)                 -- Ação 3 e coluna correspondente
) AS v(acao, valor)            -- Define alias para os campos gerados: acao e valor
WHERE (p.B009B = '1' OR p.B009D = '1' OR p.B009F = '1')  -- Filtra só quem testou positivo para COVID em algum teste
  AND v.valor = '1'            -- Filtra só quem marcou '1' (Sim) para a ação atual
GROUP BY v.acao                -- Agrupa o resultado por tipo de ação
ORDER BY COUNT(*) DESC;        -- Ordena do maior para o menor número de entrevistados para cada ação


-- 09. O número de pessoas com plano de saúde sofreu alteração?
SELECT
  CAST(
    CONCAT(
      '2020-',
      RIGHT('00' + CAST(V1013 AS VARCHAR), 2),  -- Mês com dois dígitos
      '-',
      RIGHT('00' + CAST(V1012 * 7 AS VARCHAR), 2)  -- Dia estimado como semana × 7
    ) AS DATE
  ) AS data,
  COUNT(*) AS total_com_plano
FROM #PNAD_COVID_2020
WHERE B007 = '1'  -- Apenas quem declarou ter plano de saúde
GROUP BY V1012, V1013
ORDER BY data;


-- 10. A média salarial sofreu alteração?
SELECT
  DATEFROMPARTS(2020, CAST(V1013 AS INT), CAST(V1012 AS INT) * 7) AS data, -- Criando uma coluna do tipo data para facilitar a construção do gráfico
  AVG(CAST(C011A12 AS FLOAT)) AS media_salarial
FROM #PNAD_COVID_2020
WHERE C011A1 = '1'  -- Considera só respostas válidas
  AND C011A12 IS NOT NULL -- Ignora valores nulos para média
GROUP BY DATEFROMPARTS(2020, CAST(V1013 AS INT), CAST(V1012 AS INT) * 7)
ORDER BY data;


-- 11. O numero de pessoas trabalhando sofreu alteração?
SELECT
  CAST(
    CONCAT(
      '2020-',
      RIGHT('00' + CAST(V1013 AS VARCHAR), 2),  -- Mês com dois dígitos
      '-',
      RIGHT('00' + CAST(V1012 * 7 AS VARCHAR), 2)  -- Dia estimado como semana × 7
    ) AS DATE
  ) AS data,
  COUNT(*) AS trabalhou
FROM #PNAD_COVID_2020
WHERE C001 = '1'  -- Apenas quem declarou ter feito algum tipo de atividade remunerada
GROUP BY V1012, V1013
ORDER BY data;


-- 12. Qual o comportamento da população ao longo do tempo
SELECT
  DATEFROMPARTS(2020, CAST(V1013 AS INT), CAST(V1012 AS INT) * 7) AS data,
  CASE 
    WHEN B011 = 1 THEN 'Não fez restrição'
    WHEN B011 = 2 THEN 'Reduziu o contato com as pessoas, mas continuou saindo de casa'
    WHEN B011 = 3 THEN 'Só saiu de casa em caso de necessidade básica'
    WHEN B011 = 4 THEN 'Ficou rigorosamente em casa'
  END AS restricao_covid,
  COUNT(*) AS total_entrevistados
FROM #PNAD_COVID_2020
WHERE B011 IN (1, 2, 3, 4)  -- exclui os ignorados
GROUP BY
  DATEFROMPARTS(2020, CAST(V1013 AS INT), CAST(V1012 AS INT) * 7),
  CASE 
    WHEN B011 = 1 THEN 'Não fez restrição'
    WHEN B011 = 2 THEN 'Reduziu o contato com as pessoas, mas continuou saindo de casa'
    WHEN B011 = 3 THEN 'Só saiu de casa em caso de necessidade básica'
    WHEN B011 = 4 THEN 'Ficou rigorosamente em casa'
  END
ORDER BY data, restricao_covid;
