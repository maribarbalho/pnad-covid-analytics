# PNAD COVID-19 · Quem conseguiu se testar?

**[Ver a análise interativa ↗](https://maribarbalho.github.io/pnad-covid-analytics/)**

Análise dos microdados da PNAD COVID-19 (IBGE, julho a novembro de 2020) para apoiar o planejamento de um hospital diante de um novo surto: quem adoece, quem procura atendimento, quem depende do SUS e quem ficou sem diagnóstico.

O projeto é a versão revisada do Tech Challenge da Fase 3 (pós-graduação em Data Analytics, FIAP). A primeira versão contava entrevistas em SQL Server. Esta refaz o pipeline em camadas SQL (DuckDB), aplica o **peso amostral** e calcula o **erro-padrão pelo desenho da amostra**, também em SQL. Os resultados batem com os números publicados pelo IBGE.

## Principais resultados

Estimativas para a população, com intervalo de 95% de confiança na página.

| | |
|---|---|
| Pessoas que já tinham feito algum teste até nov./2020 | **28,6 milhões (13,5%)**, contra 6,3% em julho |
| Positivos entre quem fez teste (nov.) | **22,7%**, estável entre 20,4% e 22,7% desde julho |
| Já fez teste: superior completo × até fundamental incompleto (25+ anos) | **28,2% × 10,0%** |
| Já fez teste: com plano × sem plano de saúde | **22,2% × 10,2%** |
| Já fez teste: 70 anos ou mais × 30 a 39 anos | **10,9% × 19,5%** |
| Pessoas em grupo de risco sem plano de saúde (soma das UFs) | **39,2 milhões** |
| Atendimentos por sintomas feitos no SUS | **72% a 77%**, conforme o mês |
| Ficou rigorosamente em casa | **23,4% em julho → 11,1% em novembro** |

**Leitura para o hospital:** a testagem chegou primeiro a quem tinha escolaridade, plano e morava na cidade. O grupo de maior risco, os idosos, se testou menos e, com sintomas, procurou menos atendimento. Com o isolamento em queda, um novo surto encontraria a população menos protegida, e a demanda cairia sobretudo no SUS. As recomendações estão na página.

## O que mudou em relação à primeira versão

| Primeira versão | Esta versão |
|---|---|
| `COUNT(*)` de entrevistas, sem peso amostral | Estimativas ponderadas por `V1032`, que representam a população |
| Quatro meses empilhados e somados: como a pesquisa reentrevista os mesmos domicílios, a mesma pessoa entrava até quatro vezes | Estimativa por mês, sem dupla contagem |
| Sem medida de incerteza | Erro-padrão por linearização de Taylor (estrato e UPA), calculado em SQL e testado contra uma implementação independente |
| Consultas soltas exportadas para CSV à mão | Pipeline em camadas (staging → intermediate → marts) que roda com um comando, a partir dos arquivos oficiais do IBGE |
| Notebook com gráficos estáticos | Página interativa publicada no GitHub Pages |

O efeito de não ponderar não é pequeno. A amostra tem 29% das entrevistas no Sudeste, que concentra 42% da população, e super-representa os idosos. Sem peso, o grupo de risco sairia com 30,1% da população; ponderado, fica em 26,9%, uma diferença de cerca de 6,7 milhões de pessoas.

O SQL original está em [`legado/perguntas_e_respostas_v1.sql`](legado/perguntas_e_respostas_v1.sql) para comparação.

## Validação

| Indicador (nov./2020) | Este pipeline | [IBGE](https://agenciadenoticias.ibge.gov.br/agencia-noticias/29771-28-6-milhoes-de-pessoas-fizeram-algum-teste-para-a-covid-19-ate-novembro.html) |
|---|---|---|
| Pessoas que fizeram teste | 28,6 mi | 28,6 mi |
| % da população testada | 13,5% | 13,5% |
| Positivos | 6,5 mi | 6,5 mi |
| % positivo entre testados | 22,7% | 22,7% |
| Pessoas que fizeram teste até outubro | 25,7 mi | 25,7 mi |

Esses valores são verificados em `tests/test_resultados.py`.

## Arquitetura

```
IBGE (FTP oficial)
   │  src/pnad/ingest.py      baixa 5 meses de microdados e registra o SHA-256
   ▼
data/raw/*.csv  ───────────────────────────────────────────────  (fora do Git)
   │  sql/00_dim_uf.sql       dimensão de UFs (com posição no mapa em grade)
   │  sql/01_staging.sql      stg_pnad: 1,9 milhão de entrevistas, tipadas
   │  sql/02_intermediate.sql int_pessoas: rótulos e indicadores 0/1 com universo correto
   │  sql/estimate.sql        razão ponderada + erro-padrão pelo desenho amostral
   ▼
DuckDB (data/pnad.duckdb)
   │  src/pnad/pipeline.py    marts: série mensal, UFs, perfis, cruzamentos
   ▼
docs/data/pnad.json (66 KB) ──►  docs/index.html (Observable Plot, GitHub Pages)
```

Cada indicador em `int_pessoas` é `NULL` fora do seu universo (por exemplo, "positivo" só existe para quem fez teste). Assim, uma única consulta de estimação serve para todos os indicadores e recortes.

## Como reproduzir

Requer Python 3.11 ou superior e cerca de 700 MB livres (os microdados descompactados).

```powershell
git clone https://github.com/maribarbalho/pnad-covid-analytics.git
cd pnad-covid-analytics
python -m venv .venv
.venv\Scripts\activate            # Linux/Mac: source .venv/bin/activate
pip install -r requirements.txt

$env:PYTHONPATH = "src"           # Linux/Mac: export PYTHONPATH=src
python -m pnad.ingest             # ~62 MB do FTP do IBGE
python -m pnad.pipeline           # cerca de 30 segundos
pytest
python -m http.server 8000 --directory docs   # abre a página em http://localhost:8000
```

## Limitações

- A PNAD COVID-19 é autodeclarada: "já fez teste" e "testou positivo" dependem da memória e da informação de cada morador.
- O erro-padrão não considera a calibração por pós-estratos, então é levemente conservador (intervalos um pouco mais largos que os do IBGE).
- "Grupo de risco" é uma definição operacional (60 anos ou mais, ou diabetes, hipertensão, doença respiratória crônica, doença do coração ou câncer).
- Internações e ventilação mecânica têm poucas entrevistas por mês. Os números aparecem na série mensal, mas com coeficiente de variação perto de 10%.
- As associações descritas não são relações de causa.

## Próximos passos

- Portar as camadas SQL para o BigQuery (sandbox gratuito), usando a mesma modelagem.
- Rendimento domiciliar per capita como recorte de desigualdade.

**Ferramentas:** SQL (DuckDB), Python, Pandas, Observable Plot, pytest, GitHub Pages.
**Dados:** [IBGE, PNAD COVID-19](https://www.ibge.gov.br/estatisticas/sociais/saude/27947-divulgacao-mensal-pnadcovid2.html), microdados públicos.

---

**Mariana Barbalho** · [Portfólio](https://maribarbalho.github.io/) · [LinkedIn](https://www.linkedin.com/in/mariana-barbalho-619254202)
