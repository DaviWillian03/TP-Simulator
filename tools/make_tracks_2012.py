#!/usr/bin/env python3
"""Versões de 2012 das pistas que mudaram de traçado depois daquele ano (2026-12-18; decisão do usuário: pista que aparece
em mais de uma temporada tem o traçado de cada ano).

Origem: o próprio bacinger/f1-circuits (MIT), em versões ANTIGAS do arquivo, tiradas do histórico do git do repositório
(precisa de um clone completo: `git fetch --unshallow`). Cada uma é gravada em tools/track_variants/<id>.geojson com o
commit de origem e depois vira data/circuits/<id>.json por add_extra_circuits.build (chave `variant`).

  - Yas Marina 2009–2020 (5.554 m): chicane antes do grampo, chicane das curvas 11–14 (no lugar do grampo inclinado
    de 2021) e a seção do hotel mais travada. Commit 87f827b (2020-11-22).
  - Marina Bay antes de 2023 (5.073 m em 2012): a volta pela baía embaixo da arquibancada (curvas 16–19), tirada em 2023.
    Commit 086f5fb (2020-11-22), traçado de 2015–2022; a curva Singapore Sling (chicane da curva 10, tirada em 2013) tem
    poucos metros e não aparece na escala do jogo.
  - Albert Park antes de 2021 (5.303 m): chicane das curvas 9–10 e a curva 1 mais fechada. Commit 1d45fce (2020-11-09).

Barcelona não precisa de versão: o arquivo do jogo já tem a chicane antes da última curva (2007–2022).

Uso (na raiz): python3 tools/make_tracks_2012.py <pasta do bacinger/f1-circuits> [ids...]
Depois: tools/make_landuse.py <ids>, tools/osm_pit_lanes.py (box) e a arte (tools/make_track_art.sh).
"""
import json
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from add_extra_circuits import build, OUT, VARIANTS_DIR  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
SEASON = ROOT / "game/data/seasons/2012"

# id da versão: pista-base, arquivo e commit do bacinger, comprimento, voltas e tempo-base de 2012.
# base_lap_time_s: o da pista atual + a diferença que a mudança de traçado deu nas poles reais (ESTIMATIVA):
# Yas 2020 1:35,2 -> 2021 1:22,1; Albert Park 2019 1:20,5 -> 2022 1:17,9; Singapura 2019 1:36,2 -> 2023 1:31,0.
VERSIONS = {
    "yasmarina_2012": dict(base_id="yasmarina", geo="ae-2009", commit="87f827b", length=5554, laps=55, base_add=12.5,
                           note="traçado 2009–2020 (chicanes das curvas 5–6 e 11–14, hotel antigo)"),
    "singapore_2012": dict(base_id="singapore", geo="sg-2008", commit="086f5fb", length=5073, laps=59, base_add=5.0,
                           note="traçado anterior a 2023 (volta pela baía, curvas 16–19); a Singapore Sling (até 2012) "
                                "tem poucos metros e não aparece na escala do jogo"),
    "albertpark_2012": dict(base_id="albertpark", geo="au-1953", commit="1d45fce", length=5303, laps=58, base_add=3.5,
                            note="traçado anterior a 2021 (chicane das curvas 9–10, curva 1 mais fechada)"),
}
CALENDAR_IDS = {v["base_id"]: k for k, v in VERSIONS.items()}


def save_variant(src: pathlib.Path, vid: str, v: dict) -> None:
    raw = subprocess.run(["git", "-C", str(src), "show", f"{v['commit']}:circuits/{v['geo']}.geojson"],
                         check=True, capture_output=True, text=True).stdout
    g = json.loads(raw)
    props = g["features"][0]["properties"]
    props["source"] = (f"bacinger/f1-circuits (MIT) circuits/{v['geo']}.geojson no commit {v['commit']} "
                       f"(versão antiga do arquivo, comprimento original {props.get('length')} m)")
    props["id"] = vid
    VARIANTS_DIR.mkdir(parents=True, exist_ok=True)
    (VARIANTS_DIR / f"{vid}.geojson").write_text(json.dumps(g, ensure_ascii=False), encoding="utf-8")


def remap_season() -> None:
    """Calendário e forma real de 2012 passam a apontar para as versões (albertpark -> albertpark_2012)."""
    p = SEASON / "calendar.json"
    cal = json.loads(p.read_text(encoding="utf-8"))
    for r in cal["rounds"]:
        r["id"] = CALENDAR_IDS.get(r["id"], r["id"])
    cal["_notas"] = cal["_notas"].replace(
        "Abu Dhabi, Barcelona, Albert Park e Singapura usavam traçados antigos em 2012 (pendente).",
        "Abu Dhabi, Albert Park e Singapura usam a versão de 2012 (tools/make_tracks_2012.py); Barcelona já tem a chicane.")
    p.write_text(json.dumps(cal, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    p = SEASON / "real_form.json"
    rf = json.loads(p.read_text(encoding="utf-8"))
    rf["rounds"] = {CALENDAR_IDS.get(k, k): x for k, x in rf["rounds"].items()}
    p.write_text(json.dumps(rf, ensure_ascii=False, indent=1), encoding="utf-8")


def main():
    src = pathlib.Path(sys.argv[1])
    only = {a for a in sys.argv[2:] if not a.startswith("--")}
    for vid, v in VERSIONS.items():
        if only and vid not in only:
            continue
        save_variant(src, vid, v)
        b = json.loads((OUT / f"{v['base_id']}.json").read_text(encoding="utf-8"))
        rnd = next(r for r in json.loads((SEASON / "calendar.json").read_text(encoding="utf-8"))["rounds"]
                   if r["id"] in (v["base_id"], vid))
        t = dict(id=vid, variant=vid, gp=b["grand_prix"], name=b["name"], short=b["short_name"], country=b["country"],
                 cc=b["country_code"], city=b["city"], rnd=rnd["round"], date=rnd["date"], laps=v["laps"],
                 base=round(b["base_lap_time_s"] + v["base_add"], 1), pit=b["pit_lane_loss_s"],
                 diff=b["overtaking_difficulty"], rain=b["rain_probability"], wear=b["tyre_wear_factor"],
                 profile=(b["profile"]["straight"], b["profile"]["slow"], b["profile"]["fast"]), night=b["night"],
                 scenery={k: x for k, x in b["scenery"].items() if k not in ("spans", "landmark")},
                 elevation=b["elevation"], season=2012, layout_of=v["base_id"], year=2012, length=v["length"],
                 nota_tracado=v["note"])
        build(t, src)
        print(vid, v["length"], "m de", v["geo"], "@", v["commit"])
    remap_season()


if __name__ == "__main__":
    main()
