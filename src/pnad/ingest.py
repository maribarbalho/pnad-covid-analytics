"""Baixa os microdados oficiais da PNAD COVID-19 (IBGE), de julho a novembro de 2020.

Uso: python -m pnad.ingest

Os arquivos vão para data/raw/ (fora do Git). Downloads já existentes são
reaproveitados. O SHA-256 de cada arquivo fica em data/raw/manifest.json para
conferência.
"""

from __future__ import annotations

import hashlib
import json
import sys
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "data" / "raw"
BASE = "https://ftp.ibge.gov.br/Trabalho_e_Rendimento/Pesquisa_Nacional_por_Amostra_de_Domicilios_PNAD_COVID19/Microdados"

# Julho é o primeiro mês com perguntas de comorbidade e de testagem; novembro é o último da pesquisa.
MONTHS = ["072020", "082020", "092020", "102020", "112020"]
FILES = [f"Dados/PNAD_COVID_{m}.zip" for m in MONTHS] + [
    "Documentacao/Dicionario_PNAD_COVID_112020_20220621.xls",
    "Documentacao/Deflatores.zip",
]


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def download(rel: str) -> Path:
    dest = RAW / Path(rel).name
    if dest.exists() and dest.stat().st_size > 0:
        print(f"  já existe: {dest.name}")
        return dest
    url = f"{BASE}/{rel}"
    print(f"  baixando {url}")
    tmp = dest.with_suffix(dest.suffix + ".part")
    req = urllib.request.Request(url, headers={"User-Agent": "pnad-covid-analytics"})
    with urllib.request.urlopen(req, timeout=120) as r, tmp.open("wb") as f:
        while chunk := r.read(1 << 20):
            f.write(chunk)
    tmp.replace(dest)
    return dest


def extract(zpath: Path) -> list[str]:
    out = []
    with zipfile.ZipFile(zpath) as z:
        for name in z.namelist():
            # Só arquivos de dados conhecidos, sem caminhos (proteção contra zip slip).
            if Path(name).name != name or not name.lower().endswith((".csv", ".xls", ".xlsx")):
                continue
            target = RAW / name
            if not target.exists():
                z.extract(name, RAW)
            out.append(name)
    return out


def main() -> None:
    RAW.mkdir(parents=True, exist_ok=True)
    manifest = {}
    for rel in FILES:
        p = download(rel)
        manifest[p.name] = {"url": f"{BASE}/{rel}", "bytes": p.stat().st_size, "sha256": sha256(p)}
        if p.suffix == ".zip":
            manifest[p.name]["conteudo"] = extract(p)
    (RAW / "manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n",
                                       encoding="utf-8", newline="\n")
    print(f"Pronto: {len(manifest)} arquivos em {RAW}")


if __name__ == "__main__":
    sys.exit(main())
