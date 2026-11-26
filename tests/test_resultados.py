"""Os marts publicados batem com os números divulgados pelo IBGE."""

import json
from pathlib import Path

import pytest

MARTS = Path(__file__).resolve().parents[1] / "docs" / "data" / "pnad.json"


@pytest.fixture(scope="module")
def m():
    if not MARTS.exists():
        pytest.skip("Rode python -m pnad.pipeline antes.")
    return json.loads(MARTS.read_text(encoding="utf-8"))


def serie(m, ind, mes):
    return next(r for r in m["mensal"] if r["indicador"] == ind and r["mes"] == mes)


def test_testagem_bate_com_ibge(m):
    v = m["validacao_ibge"]
    nov, out = serie(m, "testou", 11), serie(m, "testou", 10)
    assert round(nov["y_total"] / 1e6, 1) == v["testados_nov_milhoes"]
    assert round(nov["r"] * 100, 1) == v["testados_nov_pct"]
    assert round(out["y_total"] / 1e6, 1) == v["testados_out_milhoes"]


def test_positividade_bate_com_ibge(m):
    v = m["validacao_ibge"]
    pos = serie(m, "positivo", 11)
    assert round(pos["y_total"] / 1e6, 1) == v["positivos_nov_milhoes"]
    assert round(pos["r"] * 100, 1) == v["positivos_nov_pct_testados"]


def test_populacao_e_cobertura(m):
    resumo = m["meta"]["resumo"]
    assert [r["mes"] for r in resumo] == [7, 8, 9, 10, 11]
    for r in resumo:
        assert 210e6 < r["populacao"] < 213e6
    assert len(m["ufs"]) == 27
    assert {r["uf_sigla"] for r in m["risco_sem_plano"]} == {u["uf_sigla"] for u in m["ufs"]}


def test_estimativas_sao_proporcoes_validas(m):
    for r in m["mensal"] + m["por_uf"] + m["perfis"]:
        assert 0 <= r["li"] <= r["r"] <= r["ls"] <= 1
