#!/usr/bin/env python3
"""Corrige o box de cada pista pelo pit lane REAL do OpenStreetMap (© colaboradores do OSM, ODbL 1.0).

Para cada circuito de game/data/circuits/:
  - lado do pit lane (`pit_side`: "left"/"right" em relação ao sentido de corrida);
  - entrada e saída (`pit_entry_frac`, `pit_exit_frac`) onde o pit lane deixa e volta ao traçado;
  - linha de largada: se o marcador `raceway=start-finish` do OSM estiver longe do ponto 0 do traçado (Mônaco,
    Silverstone, Sepang), o traçado é girado para começar nele. As zonas de ultrapassagem (calculadas pela geometria)
    acompanham o giro; relevo e trechos de cenário (`scenery.spans`) já estavam em frações da volta REAL e ficam.

Uso (na raiz do repositório):
  python3 tools/osm_pit_lanes.py <pasta_cache_osm> <pasta_f1-circuits> [--apply] [ids...]
A pasta de cache recebe <id>.xml de https://api.openstreetmap.org/api/0.6/map?bbox=... (baixado se faltar).
<pasta_f1-circuits> = clone de https://github.com/bacinger/f1-circuits (MIT), de onde vieram os traçados.
Sem --apply só mostra o que mudaria.
"""
import json
import math
import pathlib
import re
import sys
import time
import urllib.request
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent
CIRCUITS = ROOT / "game/data/circuits"
OSM_TRACKS = ROOT / "tools/osm_tracks"
R = 6371000.0

# Trechos (ids de way do OSM) que formam o pit lane usado pela F1 em cada pista, escolhidos olhando o mapa:
# fora ficam pit lanes de outras categorias (MotoGP, "National", "Support", kart) e ruas de serviço.
# side_way: trecho de onde se mede o lado (Yas Marina: a saída passa por baixo da pista e sai do outro lado).
# start: usar o marcador de largada do OSM (só onde o ponto 0 estava a centenas de metros do lugar).
# Sem pit lane no OSM: "side" fixo (regra: pit lane do lado de DENTRO do circuito, que acerta 22 de 26 pistas com
# dado real) e entrada/saída mantidas.
CONFIG = {
    "albertpark": {"side": "right"},
    "austin": {"ways": [514836373]},
    "bahrain": {"ways": [187123422]},
    "baku": {"ways": [1513267145]},
    "barcelona": {"ways": [33742214, 178416729, 178416733]},  # entrada, pit lane e saída próprias
    "buddh": {"ways": [188019426]},
    "hockenheim": {"ways": [15446020]},
    "hungaroring": {"ways": [231417580]},
    "interlagos": {"ways": [33779109]},  # saída longa, por dentro do S do Senna
    "lasvegas": {"ways": [1223479152]},
    "lusail": {"ways": [1037707300, 196193732]},  # entrada da F1 (mais longa que a da MotoGP)
    "madring": {"ways": [1552567031]},
    "mexico": {"ways": [638504647, 772763791]},
    "miami": {"ways": [1017340352]},
    "monaco": {"ways": [850261588, 1388331347], "start": True},
    "montreal": {"ways": [413000959]},
    "monza": {"ways": [38168747]},
    "sepang": {"ways": [23410526, 144359483], "start": True},  # entrada antes do grampo final
    "shanghai": {"side": "right"},  # prédio dos boxes à direita da reta; pit lane sem traçado claro no OSM
    "silverstone": {"ways": [227902927], "start": True},  # "International pit lane" (complexo Wing, reta Hamilton)
    "singapore": {"ways": [100484287]},
    "spa": {"ways": [323851541]},
    "spielberg": {"ways": [289111668]},
    "suzuka": {"ways": [120917578]},
    "valencia": {"side": "right"},
    "yasmarina": {"ways": [176695254, 176695255, 176695253], "side_way": 176695254},
    "yeongam": {"ways": [234767156, 1291666918]},
    "zandvoort": {"ways": [38144527]},
    # 1986 (2026-12-18)
    "adelaide": {"ways": [80333211]},
    "brandshatch": {"ways": [4906930]},
    "detroit": {"side": "left"},  # boxes de 1986 num estacionamento junto ao rio (sem pit lane no OSM); lado de dentro
    "hockenheim_1986": {"ways": [15446020]},
    "imola": {"ways": [196368195]},
    "jacarepagua": {"side": "left"},  # autódromo demolido em 2012: lado de dentro
    "jerez": {"ways": [2497138]},
    "mexico_1986": {"ways": [638504647, 772763791]},
    "paulricard": {"ways": [799477739]},
    "spielberg_1986": {"ways": [289111668]},
    "estoril": {"ways": [363050271]},
    # 2012 (2026-12-18): versões antigas, mesmo pit lane
    "albertpark_2012": {"side": "right"},
    "singapore_2012": {"ways": [100484287]},
    "yasmarina_2012": {"ways": [176695254, 176695255, 176695253], "side_way": 176695254},
}


def source_coords(d: dict, f1c: pathlib.Path) -> list:
    m = re.search(r"(\w\w-\d{4})\.geojson", d["_notas"].get("tracado", ""))
    p = f1c / "circuits" / f"{m.group(1)}.geojson" if m else OSM_TRACKS / f"{d['id']}.geojson"
    variant = OSM_TRACKS.parent / "track_variants" / f"{d['id']}.geojson"  # traçado de um ano (make_tracks_2012.py)
    if variant.exists():
        p = variant
    if not p.exists() and d.get("layout_of"):  # versão de um ano com o mesmo desenho da original
        return source_coords(json.loads((CIRCUITS / f"{d['layout_of']}.json").read_text(encoding="utf-8")), f1c)
    return json.loads(p.read_text(encoding="utf-8"))["features"][0]["geometry"]["coordinates"]


def projector(coords: list, length_m: float):
    """Mesma projeção de tools/geojson_to_track.py (centro, equiretangular, y = sul, escala do comprimento oficial)."""
    lat0 = sum(c[1] for c in coords) / len(coords)
    lon0 = sum(c[0] for c in coords) / len(coords)
    k = math.pi / 180 * R
    cl = math.cos(math.radians(lat0))
    pts = [((c[0] - lon0) * cl * k, -(c[1] - lat0) * k) for c in coords]
    if math.dist(pts[0], pts[-1]) < 0.5:
        pts = pts[:-1]
    sc = length_m / sum(math.dist(pts[i], pts[(i + 1) % len(pts)]) for i in range(len(pts)))
    return lambda lon, lat: ((lon - lon0) * cl * k * sc, -(lat - lat0) * k * sc)


def locator(P: list):
    n = len(P)
    cum = [0.0]
    for i in range(n):
        cum.append(cum[-1] + math.dist(P[i], P[(i + 1) % n]))

    def locate(q):
        """(distância ao eixo, fração da volta, +1 = à direita do sentido de corrida / -1 = à esquerda)"""
        best = None
        for i in range(n):
            a, b = P[i], P[(i + 1) % n]
            dx, dy = b[0] - a[0], b[1] - a[1]
            l2 = dx * dx + dy * dy or 1e-9
            t = max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dy) / l2))
            px, py = a[0] + t * dx, a[1] + t * dy
            dd = math.hypot(q[0] - px, q[1] - py)
            if best is None or dd < best[0]:
                cross = dx * (q[1] - py) - dy * (q[0] - px)  # tela (y para baixo): > 0 = direita
                best = (dd, (cum[i] + t * math.sqrt(l2)) / cum[-1], 1 if cross > 0 else -1)
        return best

    return locate, cum


def arc(fracs: list) -> tuple:
    """Menor trecho da volta que contém todas as frações: (início, fim) no sentido de corrida."""
    s = sorted(fracs)
    gap, i = max(((s[(i + 1) % len(s)] - s[i]) % 1.0, i) for i in range(len(s)))
    return s[(i + 1) % len(s)], s[i]


def fetch_osm(cid: str, coords: list, cache: pathlib.Path) -> ET.Element:
    f = cache / f"{cid}.xml"
    if not f.exists():
        lons = [c[0] for c in coords]
        lats = [c[1] for c in coords]
        m = 0.002
        bb = f"{min(lons) - m:.6f},{min(lats) - m:.6f},{max(lons) + m:.6f},{max(lats) + m:.6f}"
        try:
            req = urllib.request.Request("https://api.openstreetmap.org/api/0.6/map?bbox=" + bb,
                                         headers={"User-Agent": "TPSimulator-trackcheck/1.0"})
            f.write_bytes(urllib.request.urlopen(req, timeout=180).read())
            time.sleep(3)
        except urllib.error.HTTPError:
            # caixa grande demais (400) ou limite de pedidos (429): junta os pedaços do cache de tools/make_landuse.py
            sys.path.insert(0, str(pathlib.Path(__file__).parent))
            from make_landuse import fetch
            root = ET.Element("osm")
            for tile in fetch([min(lons) - m, min(lats) - m, max(lons) + m, max(lats) + m]):
                for el in ET.parse(tile).getroot():
                    if el.tag in ("node", "way"):
                        root.append(el)
            ET.ElementTree(root).write(f)
    return ET.parse(f).getroot()


def rotate(d: dict, frac: float) -> None:
    """Traçado passa a começar na fração `frac` (pontos no mesmo lugar; só muda o ponto 0)."""
    P = [tuple(p) for p in d["points"]]
    locate, cum = locator(P)
    s = frac * cum[-1]
    i = max(j for j in range(len(P)) if cum[j] <= s)
    a, b = P[i], P[(i + 1) % len(P)]
    t = (s - cum[i]) / max(1e-9, cum[i + 1] - cum[i])
    q = (round(a[0] + t * (b[0] - a[0]), 1), round(a[1] + t * (b[1] - a[1]), 1))
    new = [q] + P[i + 1:] + P[:i + 1]
    if math.dist(new[0], new[1]) < 0.5:
        new.pop(1)
    if math.dist(new[0], new[-1]) < 0.5:
        new.pop()
    d["points"] = [list(p) for p in new]
    for z in d.get("overtaking_zones", []):  # calculadas pela geometria antiga: acompanham o giro
        z["braking_frac"] = round((z["braking_frac"] - frac) % 1.0, 3)


def process(cid: str, cache: pathlib.Path, f1c: pathlib.Path, apply: bool) -> None:
    path = CIRCUITS / f"{cid}.json"
    d = json.loads(path.read_text(encoding="utf-8"))
    cfg = CONFIG[cid]
    before = (d.get("pit_side", "left"), d["pit_entry_frac"], d["pit_exit_frac"])
    coords = source_coords(d, f1c)
    proj = projector(coords, float(d["length_m"]))
    P = [tuple(p) for p in d["points"]]
    locate, _ = locator(P)
    root = fetch_osm(cid, coords, cache)
    nodes = {x.get("id"): (float(x.get("lon")), float(x.get("lat"))) for x in root.findall("node")}
    shift = 0.0
    if cfg.get("start"):
        for x in root.findall("node"):
            tags = {a.get("k"): a.get("v") for a in x.findall("tag")}
            if tags.get("raceway") == "start-finish":
                shift = locate(proj(*nodes[x.get("id")]))[1]
                break
    entry, exit_, side = before[1], before[2], cfg.get("side", before[0])
    if cfg.get("ways"):
        ways = {w.get("id"): [nd.get("ref") for nd in w.findall("nd") if nd.get("ref") in nodes] for w in root.findall("way")}
        locs = {wid: [locate(proj(*nodes[r])) for r in ways[str(wid)]] for wid in cfg["ways"]}
        near = [l for wid in cfg["ways"] for l in locs[wid] if l[0] < 80.0]
        entry, exit_ = arc([l[1] for l in near])
        side_locs = [l for l in locs[cfg.get("side_way", cfg["ways"][0])] if l[0] > 5.0]
        side = "right" if sum(l[2] for l in side_locs) > 0 else "left"
    entry = round((entry - shift) % 1.0, 3)
    exit_ = round((exit_ - shift) % 1.0, 3)
    after = (side, entry, exit_)
    print(f"{cid:12s} antes {before}  depois {after}" + (f"  largada girada {shift:+.4f} ({shift * d['length_m']:.0f} m)" if shift else ""))
    if not apply:
        return
    if shift:
        rotate(d, shift)
    d["pit_entry_frac"] = entry
    d["pit_exit_frac"] = exit_
    d.pop("pit_side", None)
    d = {k: v for kv in [((k, v),) if k != "pit_exit_frac" else ((k, v), ("pit_side", side)) for k, v in d.items()] for k, v in kv}
    src = "pit lane real do OpenStreetMap" if cfg.get("ways") else "lado pela regra 'pit lane do lado de dentro' (sem pit lane no OSM); entrada/saída estimadas"
    d["_notas"]["box"] = f"lado, entrada e saída: {src} (tools/osm_pit_lanes.py)" + ("; largada no marcador start-finish do OSM" if shift else "")
    path.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")  # mesmo formato dos arquivos


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    cache, f1c, ids = pathlib.Path(args[0]), pathlib.Path(args[1]), args[2:]
    cache.mkdir(parents=True, exist_ok=True)
    for cid in ids or sorted(CONFIG):
        process(cid, cache, f1c, "--apply" in sys.argv)


if __name__ == "__main__":
    main()
