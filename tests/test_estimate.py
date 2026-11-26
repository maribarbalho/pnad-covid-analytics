"""O estimador em SQL confere com uma implementação independente em NumPy."""

import duckdb
import numpy as np
import pandas as pd
import pytest

from pnad.pipeline import estimate


def reference(df: pd.DataFrame) -> tuple[float, float]:
    """Razão ponderada e erro-padrão por linearização (UPAs com reposição no estrato)."""
    d = df[df["ind"].notna()]
    w, y = d["peso"].to_numpy(), d["ind"].to_numpy(float)
    X = w.sum()
    r = (w * y).sum() / X
    d = d.assign(z=w * (y - r) / X)
    z_upa = d.groupby(["estrato", "upa"])["z"].sum()
    n_h = df.groupby("estrato")["upa"].nunique()
    v = 0.0
    for h, zh in z_upa.groupby(level=0):
        n = n_h[h]
        if n > 1:
            vals = np.concatenate([zh.to_numpy(), np.zeros(n - len(zh))])
            v += n / (n - 1) * ((vals - vals.mean()) ** 2).sum()
    return r, np.sqrt(v)


@pytest.fixture
def con():
    rng = np.random.default_rng(7)
    rows = []
    for h in range(6):
        for u in range(rng.integers(2, 6)):
            for _ in range(rng.integers(3, 30)):
                ind = rng.random() < 0.3 + 0.05 * h
                rows.append({"mes": 11, "estrato": f"E{h}", "upa": f"E{h}U{u}",
                             "peso": float(rng.uniform(50, 400)),
                             # ~10% fora do universo do indicador
                             "ind": None if rng.random() < 0.1 else int(ind),
                             "grupo": "A" if rng.random() < 0.5 else "B"})
    df = pd.DataFrame(rows)
    c = duckdb.connect()
    c.register("df", df)
    c.execute("CREATE TABLE int_pessoas AS SELECT * FROM df")
    return c, df


def test_ratio_and_standard_error_match_reference(con):
    c, df = con
    got = estimate(c, "ind").iloc[0]
    r, ep = reference(df)
    assert got["r"] == pytest.approx(r, rel=1e-9)
    assert got["ep"] == pytest.approx(ep, rel=1e-9)


def test_domain_estimates_include_empty_psus(con):
    c, df = con
    got = estimate(c, "ind", ["grupo"]).set_index("grupo")
    for g in ["A", "B"]:
        sub = df.copy()
        sub.loc[sub["grupo"] != g, "ind"] = None  # fora do domínio, mas UPAs continuam no desenho
        r, ep = reference(sub)
        assert got.loc[g, "r"] == pytest.approx(r, rel=1e-9)
        assert got.loc[g, "ep"] == pytest.approx(ep, rel=1e-9)


def test_confidence_interval_bounds(con):
    got = estimate(con[0], "ind").iloc[0]
    assert 0 <= got["li"] <= got["r"] <= got["ls"] <= 1
