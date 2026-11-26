-- Dimensão de Unidades da Federação (códigos do IBGE), com posição no mapa em grade
-- (coluna, linha) usado na página de resultados.
CREATE OR REPLACE TABLE dim_uf AS
SELECT * FROM (VALUES
    (11, 'RO', 'Rondônia',            'Norte',        2, 3),
    (12, 'AC', 'Acre',                'Norte',        1, 3),
    (13, 'AM', 'Amazonas',            'Norte',        2, 2),
    (14, 'RR', 'Roraima',             'Norte',        2, 1),
    (15, 'PA', 'Pará',                'Norte',        3, 2),
    (16, 'AP', 'Amapá',               'Norte',        4, 1),
    (17, 'TO', 'Tocantins',           'Norte',        4, 3),
    (21, 'MA', 'Maranhão',            'Nordeste',     5, 2),
    (22, 'PI', 'Piauí',               'Nordeste',     5, 3),
    (23, 'CE', 'Ceará',               'Nordeste',     6, 2),
    (24, 'RN', 'Rio Grande do Norte', 'Nordeste',     7, 2),
    (25, 'PB', 'Paraíba',             'Nordeste',     7, 3),
    (26, 'PE', 'Pernambuco',          'Nordeste',     6, 3),
    (27, 'AL', 'Alagoas',             'Nordeste',     7, 4),
    (28, 'SE', 'Sergipe',             'Nordeste',     7, 5),
    (29, 'BA', 'Bahia',               'Nordeste',     6, 4),
    (31, 'MG', 'Minas Gerais',        'Sudeste',      5, 5),
    (32, 'ES', 'Espírito Santo',      'Sudeste',      6, 5),
    (33, 'RJ', 'Rio de Janeiro',      'Sudeste',      5, 6),
    (35, 'SP', 'São Paulo',           'Sudeste',      4, 5),
    (41, 'PR', 'Paraná',              'Sul',          4, 6),
    (42, 'SC', 'Santa Catarina',      'Sul',          4, 7),
    (43, 'RS', 'Rio Grande do Sul',   'Sul',          4, 8),
    (50, 'MS', 'Mato Grosso do Sul',  'Centro-Oeste', 3, 4),
    (51, 'MT', 'Mato Grosso',         'Centro-Oeste', 3, 3),
    (52, 'GO', 'Goiás',               'Centro-Oeste', 4, 4),
    (53, 'DF', 'Distrito Federal',    'Centro-Oeste', 5, 4)
) AS t(uf_cod, uf_sigla, uf_nome, regiao, grid_col, grid_row);
