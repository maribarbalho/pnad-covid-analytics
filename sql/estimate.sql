-- Estimativa ponderada de uma proporção, com erro-padrão pelo desenho amostral.
--
-- Estimador de razão R = Σ w·y / Σ w·x, em que x = 1 se a pessoa está no universo
-- do indicador (valor não nulo) e y = valor do indicador (0/1).
-- Variância por linearização de Taylor, com UPAs tratadas como selecionadas com
-- reposição dentro de cada estrato (aproximação usual para a PNAD):
--     z_k  = w_k (y_k - R x_k) / X
--     V(R) = Σ_h n_h/(n_h - 1) · [ Σ_i z_hi² - (Σ_i z_hi)² / n_h ]
-- em que z_hi soma z_k na UPA i do estrato h e n_h é o número de UPAs do estrato
-- naquele mês (inclusive UPAs sem ninguém no domínio, que contribuem com zero).
-- A calibração pelos pós-estratos não entra no cálculo, então o erro-padrão é
-- levemente conservador.
--
-- Parâmetros: {indicator} coluna 0/1 de int_pessoas; {groups} colunas de agrupamento
-- (sempre começando por mes); {where} filtro adicional.

WITH d AS (
    SELECT {groups}, estrato, upa, peso AS w,
           CAST({indicator} AS DOUBLE) AS y
    FROM int_pessoas
    WHERE {indicator} IS NOT NULL AND ({where})
),
totais AS (
    SELECT {groups}, SUM(w * y) / SUM(w) AS r, SUM(w) AS x_total, SUM(w * y) AS y_total, COUNT(*) AS n
    FROM d GROUP BY {groups}
),
z_upa AS (
    SELECT {groups_d}, d.estrato, d.upa, SUM(d.w * (d.y - t.r) / t.x_total) AS z
    FROM d JOIN totais t USING ({groups})
    GROUP BY {groups_d}, d.estrato, d.upa
),
n_estrato AS (
    SELECT mes, estrato, COUNT(DISTINCT upa) AS n_h FROM int_pessoas GROUP BY mes, estrato
),
var_estrato AS (
    SELECT {groups_z}, z.estrato,
           CASE WHEN n.n_h > 1
                THEN n.n_h / (n.n_h - 1.0) * (SUM(z.z * z.z) - SUM(z.z) * SUM(z.z) / n.n_h)
                ELSE 0 END AS v
    FROM z_upa z JOIN n_estrato n ON z.mes = n.mes AND z.estrato = n.estrato
    GROUP BY {groups_z}, z.estrato, n.n_h
)
SELECT t.*, '{indicator}' AS indicador, SQRT(GREATEST(SUM(v.v), 0)) AS ep
FROM totais t JOIN var_estrato v USING ({groups})
GROUP BY ALL
ORDER BY {groups}
