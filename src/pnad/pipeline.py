"""Executa o pipeline SQL em DuckDB e exporta os marts para a página de resultados.

Uso: python -m pnad.pipeline

Camadas:
  sql/00_dim_uf.sql        dimensão de UFs
  sql/01_staging.sql       microdados empilhados e tipados (stg_pnad)
  sql/02_intermediate.sql  uma linha por pessoa e mês, com indicadores (int_pessoas)
  sql/estimate.sql         estimativa ponderada + erro-padrão pelo desenho amostral
  marts (abaixo)           tabelas de resultado, exportadas em JSON para docs/data
"""

from __future__ import annotations

import json
import time
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[2]
SQL = ROOT / "sql"
RAW = ROOT / "data" / "raw"
DB = ROOT / "data" / "pnad.duckdb"
OUT = ROOT / "docs" / "data"

Z95 = 1.96
MESES = {7: "jul", 8: "ago", 9: "set", 10: "out", 11: "nov"}

INDICADORES = {
    "testou": "Já fez algum teste para COVID-19",
    "positivo": "Testou positivo (entre quem fez teste)",
    "teste_swab": "Fez teste de swab/PCR (entre quem fez teste)",
    "algum_sintoma": "Teve algum sintoma na semana anterior",
    "perda_olfato_paladar": "Perda de cheiro ou sabor na semana anterior",
    "procurou_atendimento": "Procurou estabelecimento de saúde (entre quem teve sintoma)",
    "atendimento_sus": "Foi a unidade do SUS (entre quem procurou atendimento)",
    "internado": "Ficou internado (entre quem foi a hospital)",
    "plano_saude": "Tem plano de saúde",
    "comorbidade": "Tem ao menos uma doença crônica diagnosticada",
    "grupo_risco": "Grupo de risco (60+ ou doença crônica de risco)",
    "isolamento_rigoroso": "Ficou rigorosamente em casa",
    "sem_restricao": "Não fez nenhuma restrição de contato",
    "trabalho_remoto": "Em trabalho remoto (entre quem trabalhou)",
}


def connect(read_only: bool = False) -> duckdb.DuckDBPyConnection:
    DB.parent.mkdir(parents=True, exist_ok=True)
    return duckdb.connect(str(DB), read_only=read_only)


def run_file(con, name: str) -> None:
    sql = (SQL / name).read_text(encoding="utf-8").replace("{raw}", RAW.as_posix())
    con.execute(sql)


def estimate(con, indicator: str, groups: list[str] | None = None, where: str = "TRUE"):
    """Proporção ponderada e erro-padrão de `indicator`, por mês e pelos `groups`."""
    g = ["mes"] + (groups or [])
    sql = (SQL / "estimate.sql").read_text(encoding="utf-8").format(
        indicator=indicator,
        groups=", ".join(g),
        groups_d=", ".join(f"d.{c}" for c in g),
        groups_z=", ".join(f"z.{c}" for c in g),
        where=where,
    )
    df = con.execute(sql).df()
    df["li"] = (df["r"] - Z95 * df["ep"]).clip(lower=0)
    df["ls"] = (df["r"] + Z95 * df["ep"]).clip(upper=1)
    df["cv"] = df["ep"] / df["r"].where(df["r"] > 0)
    return df


def records(df, cols) -> list[dict]:
    out = df[cols].copy()
    for c in out.select_dtypes("float").columns:
        out[c] = out[c].round(6 if c in ("r", "ep", "li", "ls", "cv") else 1)
    return json.loads(out.to_json(orient="records", force_ascii=False))


def build_marts(con) -> dict:
    keep = ["mes", "indicador", "r", "ep", "li", "ls", "cv", "n", "x_total", "y_total"]

    # 1. Série mensal nacional de todos os indicadores.
    mensal = []
    for ind in INDICADORES:
        mensal += records(estimate(con, ind), keep)

    # 2. Por UF, em novembro (testagem acumulada até novembro e acesso a saúde).
    por_uf = []
    for ind in ["testou", "positivo", "plano_saude", "grupo_risco", "isolamento_rigoroso"]:
        por_uf += records(estimate(con, ind, ["uf_sigla"], "mes = 11"), ["uf_sigla"] + keep)

    # 3. Perfis em novembro: quem consegue se testar?
    perfis = []
    for dim in ["escolaridade", "cor_raca", "faixa_etaria", "plano_saude", "regiao", "situacao"]:
        for ind in ["testou", "positivo"]:
            df = estimate(con, ind, [dim], f"mes = 11 AND {dim} IS NOT NULL")
            df = df.rename(columns={dim: "categoria"})
            df["dimensao"] = dim
            perfis += records(df, ["dimensao", "categoria"] + keep)

    # 4. Cruzamento para planejamento: grupo de risco sem plano de saúde, por UF (nov.).
    risco_sus = records(
        estimate(con, "1 - plano_saude", ["uf_sigla"], "mes = 11 AND grupo_risco = 1"),
        ["uf_sigla"] + keep,
    )

    # 5. Atendimento por faixa etária, jul. a nov. (quem teve sintoma procurou ajuda?).
    atendimento = []
    for ind in ["procurou_atendimento", "atendimento_sus"]:
        atendimento += records(estimate(con, ind, ["faixa_etaria"]), ["faixa_etaria"] + keep)

    # 6. Por que ponderar: amostra x população (nov.) e efeito em um indicador.
    regiao = con.execute("""
        SELECT regiao,
               COUNT(*) / SUM(COUNT(*)) OVER () AS pct_amostra,
               SUM(peso) / SUM(SUM(peso)) OVER () AS pct_populacao
        FROM int_pessoas WHERE mes = 11 GROUP BY regiao ORDER BY regiao
    """).df()
    risco = con.execute("""
        SELECT AVG(grupo_risco) AS sem_peso,
               SUM(peso * grupo_risco) / SUM(CASE WHEN grupo_risco IS NOT NULL THEN peso END) AS ponderado,
               SUM(CASE WHEN grupo_risco IS NOT NULL THEN peso END) AS populacao
        FROM int_pessoas WHERE mes = 11
    """).df()
    ponderacao = {
        "regiao": json.loads(regiao.round(4).to_json(orient="records", force_ascii=False)),
        "grupo_risco": json.loads(risco.round(4).to_json(orient="records"))[0],
    }

    ufs = json.loads(con.execute("SELECT * FROM dim_uf ORDER BY uf_cod").df().to_json(orient="records", force_ascii=False))
    resumo = con.execute("""
        SELECT mes, COUNT(*) AS entrevistas, COUNT(DISTINCT upa) AS upas,
               ROUND(SUM(peso)) AS populacao
        FROM int_pessoas GROUP BY mes ORDER BY mes
    """).df()
    return {
        "meta": {
            "fonte": "IBGE, PNAD COVID-19, microdados de julho a novembro de 2020",
            "indicadores": INDICADORES,
            "meses": MESES,
            "confianca": 0.95,
            "resumo": json.loads(resumo.to_json(orient="records")),
        },
        "ufs": ufs,
        "mensal": mensal,
        "por_uf": por_uf,
        "perfis": perfis,
        "risco_sem_plano": risco_sus,
        "atendimento_idade": atendimento,
        "ponderacao": ponderacao,
        # Números publicados pelo IBGE, usados para validar o pipeline (ver tests/).
        "validacao_ibge": {
            "fonte": "https://agenciadenoticias.ibge.gov.br/agencia-noticias/29771-28-6-milhoes-de-pessoas-fizeram-algum-teste-para-a-covid-19-ate-novembro.html",
            "testados_nov_milhoes": 28.6,
            "testados_nov_pct": 13.5,
            "positivos_nov_milhoes": 6.5,
            "positivos_nov_pct_testados": 22.7,
            "testados_out_milhoes": 25.7,
        },
    }


def main() -> None:
    t0 = time.time()
    con = connect()
    for f in ["00_dim_uf.sql", "01_staging.sql", "02_intermediate.sql"]:
        print(f"  {f}")
        run_file(con, f)
    marts = build_marts(con)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "pnad.json").write_text(json.dumps(marts, ensure_ascii=False, separators=(",", ":")) + "\n",
                                   encoding="utf-8", newline="\n")
    print(f"Marts exportados para {OUT / 'pnad.json'} em {time.time() - t0:.0f} s")


if __name__ == "__main__":
    main()
