#!/usr/bin/env python3
"""Extrai o traçado de um circuito do OpenStreetMap (© colaboradores do OpenStreetMap, licença ODbL 1.0) e grava em
tools/osm_tracks/<id>.geojson no mesmo formato do bacinger/f1-circuits (lista de [lon, lat] começando na linha de
largada, no sentido da corrida; properties.length = comprimento oficial). Depois, tools/add_extra_circuits.py gera a pista.

Usado em 2026-11-12 para as pistas de 2012 sem traçado aberto: Valência, Coreia (Yeongam) e Índia (Buddh).

Uso: python3 tools/osm_extract_track.py <arquivo.osm> <id> <ids das vias separados por vírgula> <comprimento_m>
        <lon,lat da largada | way:<id> (meio da via)> <cw|ccw> [<arquivo.osm extra> ...]
Uma via pode entrar só em parte: "123@4:" (do nó 4 ao fim). As vias são encadeadas pelas pontas (nó em comum; senão, a ponta mais próxima, com aviso da emenda em metros).
"""
import json
import math
import pathlib
import sys
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "tools" / "osm_tracks"
K = math.pi / 180 * 6371000


def load(paths):
    nodes, ways = {}, {}
    for p in paths:
        t = ET.parse(p).getroot()
        for n in t.iter("node"):
            nodes[n.get("id")] = (float(n.get("lon")), float(n.get("lat")))
        for w in t.iter("way"):
            ways[w.get("id")] = [nd.get("ref") for nd in w.iter("nd")]
    return nodes, ways


def dist(a, b):
    return math.hypot((a[0] - b[0]) * math.cos(math.radians(a[1])) * K, (a[1] - b[1]) * K)


def piece(ways, spec):
    """Via inteira ("123") ou só um pedaço pelos índices dos nós ("123@4:" = do nó 4 ao fim, "123@:5" = até o nó 5)."""
    wid, _, rng = str(spec).partition("@")
    refs = ways[wid]
    if not rng:
        return refs
    a, _, b = rng.partition(":")
    return refs[int(a) if a else 0:(int(b) + 1) if b else None]


def bezier_gap(loop, nxt, n=14):
    """Pontos de uma curva (Bézier quadrática) ligando o fim do laço ao começo do próximo trecho, seguindo a direção dos
    dois: um trecho que o OSM não tem mais (Tamburello e Villeneuve de Ímola sem as chicanes de 1995) vira uma curva."""
    a, a0 = loop[-1], loop[-2]
    b, b1 = nxt[0], nxt[1] if len(nxt) > 1 else nxt[0]
    d1 = (a[0] - a0[0], a[1] - a0[1])
    d2 = (b1[0] - b[0], b1[1] - b[1])
    den = d1[0] * d2[1] - d1[1] * d2[0]
    if abs(den) < 1e-14:
        return []
    t = ((b[0] - a[0]) * d2[1] - (b[1] - a[1]) * d2[0]) / den
    u = ((b[0] - a[0]) * d1[1] - (b[1] - a[1]) * d1[0]) / den
    if t <= 0 or u >= 0:  # as retas de chegada e saída não se cruzam à frente: fica a reta
        return []
    c = (a[0] + t * d1[0], a[1] + t * d1[1])
    return [((1 - k) ** 2 * a[0] + 2 * (1 - k) * k * c[0] + k * k * b[0], (1 - k) ** 2 * a[1] + 2 * (1 - k) * k * c[1] + k * k * b[1])
            for k in (i / n for i in range(1, n))]


def chain(nodes, ways, ids, ordered=False, curve_gaps=False):
    """Encadeia as vias. ordered=True segue a ordem da lista (só decide o sentido de cada via); senão escolhe a via cuja
    ponta está mais perto. curve_gaps=True liga emendas maiores que 30 m por uma curva em vez de reta."""
    segs = [[nodes[r] for r in piece(ways, i) if r in nodes] for i in ids]
    loop = list(segs.pop(0))
    gaps = []
    while segs:
        end = loop[-1]
        best = None
        for j, s in enumerate(segs[:1] if ordered else segs):
            for rev in (False, True):
                d = dist(end, s[-1] if rev else s[0])
                if best is None or d < best[0]:
                    best = (d, j, rev)
        d, j, rev = best
        s = segs.pop(j)
        s = list(reversed(s)) if rev else s
        if d > 1.0:
            gaps.append(round(d))
            if curve_gaps and d > 30.0:
                loop.extend(bezier_gap(loop, s))
        loop.extend(s if d > 1.0 else s[1:])
    close = dist(loop[-1], loop[0])
    if close > 1.0:
        gaps.append(round(close))
    if close < 1.0:
        loop.pop()
    return loop, gaps


def despike(loop):
    """Tira as farpas das emendas: ponto onde o traçado volta para trás (curva > 120°) em trechos curtos (< 40 m)."""
    changed = True
    while changed and len(loop) > 10:
        changed = False
        for i in range(len(loop)):
            a, b, c = loop[i - 1], loop[i], loop[(i + 1) % len(loop)]
            if dist(a, b) > 40 and dist(b, c) > 40:
                continue
            v1 = ((b[0] - a[0]) * math.cos(math.radians(b[1])), b[1] - a[1])
            v2 = ((c[0] - b[0]) * math.cos(math.radians(b[1])), c[1] - b[1])
            ang = abs(math.degrees(math.atan2(v1[0] * v2[1] - v1[1] * v2[0], v1[0] * v2[0] + v1[1] * v2[1])))
            if ang > 120:
                loop.pop(i)
                changed = True
                break
    return loop


def start_at(loop, q):
    """Gira o laço para começar no ponto do traçado mais perto de q (projeção no segmento, não só nos nós)."""
    cl = math.cos(math.radians(q[1]))
    best = None
    for i in range(len(loop)):
        a, b = loop[i], loop[(i + 1) % len(loop)]
        dx, dy = (b[0] - a[0]) * cl, b[1] - a[1]
        l2 = dx * dx + dy * dy or 1e-18
        t = max(0.0, min(1.0, ((q[0] - a[0]) * cl * dx + (q[1] - a[1]) * dy) / l2))
        p = (a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1]))
        d = dist(p, q)
        if best is None or d < best[0]:
            best = (d, i, p)
    _, i, p = best
    out = [p] + loop[i + 1:] + loop[:i + 1]
    return [out[0]] + [x for j, x in enumerate(out[1:], 1) if dist(x, out[j - 1]) > 0.5]


def signed_area(pts):
    a = 0.0
    for i in range(len(pts)):
        x1, y1 = pts[i]
        x2, y2 = pts[(i + 1) % len(pts)]
        a += x1 * y2 - x2 * y1
    return a / 2.0


def extract(files, tid, ids, length, start, sense, out_dir=OUT, note="", ordered=False, curve_gaps=False):
    """Encadeia as vias `ids` (lista) dos arquivos .osm e grava <out_dir>/<tid>.geojson. Devolve (pontos, emendas)."""
    nodes, ways = load(files)
    loop, gaps = chain(nodes, ways, [str(i) for i in ids], ordered, curve_gaps)
    loop = despike(loop)
    # sentido: área com sinal em lon/lat (positiva = anti-horário visto de cima, com o norte para cima)
    ccw = signed_area(loop) > 0
    if (sense == "ccw") != ccw:
        loop.reverse()
    if start.startswith("way:"):  # largada no meio de uma via (ex.: o pit lane, quando o OSM não marca a linha)
        w = [nodes[r] for r in ways[start[4:]] if r in nodes]
        half = sum(dist(a, b) for a, b in zip(w, w[1:])) / 2  # meio pelo comprimento, não pela contagem de nós
        for a, b in zip(w, w[1:]):
            if dist(a, b) >= half:
                t = half / max(dist(a, b), 1e-9)
                sx, sy = a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])
                break
            half -= dist(a, b)
    else:
        sx, sy = (float(v) for v in start.split(","))
    loop = start_at(loop, (sx, sy))
    raw = sum(dist(loop[i], loop[(i + 1) % len(loop)]) for i in range(len(loop)))
    out_dir.mkdir(parents=True, exist_ok=True)
    src = "© OpenStreetMap contributors, ODbL 1.0 (https://www.openstreetmap.org/copyright)"
    g = {"type": "FeatureCollection", "features": [{"type": "Feature", "properties": {
        "id": tid, "length": int(length), "osm_length": round(raw), "gaps_m": gaps,
        "source": src + (f"; {note}" if note else ""), "osm_ways": ",".join(str(i) for i in ids)},
        "geometry": {"type": "LineString", "coordinates": [[round(x, 7), round(y, 7)] for x, y in loop + [loop[0]]]}}]}
    (out_dir / f"{tid}.geojson").write_text(json.dumps(g), encoding="utf-8")
    print(f"{tid}: {len(loop)} pontos, {round(raw)} m no OSM (oficial {length}), emendas {gaps}")
    return loop, gaps


def load_tagged(paths):
    """Nós e vias com etiquetas (para o roteador pelas ruas)."""
    nodes, ways = {}, {}
    for p in paths:
        t = ET.parse(p).getroot()
        for n in t.iter("node"):
            nodes[n.get("id")] = (float(n.get("lon")), float(n.get("lat")))
        for w in t.iter("way"):
            ways[w.get("id")] = ([nd.get("ref") for nd in w.iter("nd")], {x.get("k"): x.get("v") for x in w.iter("tag")})
    return nodes, ways


def route(files, tid, waypoints, length, sense, names=(), out_dir=OUT, note="", start=None, links=()):
    """Circuito de rua pelas ruas reais (2026-12-18): menor caminho entre pontos de passagem (lon, lat), em ordem, andando
    só por highway=raceway e pelas ruas cujo nome está em `names`. O laço fecha no primeiro ponto. `links`: pares de pontos
    ligados em linha reta (rampa ou passagem que o OSM não liga às ruas, ex.: Detroit, da Washington Blvd à Civic Center Dr)."""
    import heapq
    nodes, ways = load_tagged(files)
    adj = {}
    for wid, (refs, tags) in ways.items():
        hw = tags.get("highway", "")
        if not hw or hw in ("footway", "path", "cycleway", "steps", "pedestrian", "track", "bridleway", "construction"):
            continue
        if hw != "raceway" and tags.get("name") not in names:
            continue
        r = [x for x in refs if x in nodes]
        for a, b in zip(r, r[1:]):
            d = dist(nodes[a], nodes[b])
            adj.setdefault(a, []).append((b, d))
            adj.setdefault(b, []).append((a, d))

    def near(q):
        return min(adj, key=lambda n: dist(nodes[n], q))

    for qa, qb in links:
        a, b = near(qa), near(qb)
        adj[a].append((b, dist(nodes[a], nodes[b])))
        adj[b].append((a, dist(nodes[a], nodes[b])))

    def path(a, b):
        best, prev, pq = {a: 0.0}, {}, [(0.0, a)]
        while pq:
            d, n = heapq.heappop(pq)
            if n == b:
                break
            if d > best.get(n, 1e18):
                continue
            for m, w in adj[n]:
                if d + w < best.get(m, 1e18):
                    best[m], prev[m] = d + w, n
                    heapq.heappush(pq, (d + w, m))
        out = [b]
        while out[-1] != a:
            out.append(prev[out[-1]])
        return out[::-1]

    ends = [near(q) for q in waypoints]
    seq = []
    for i in range(len(ends)):
        seg = path(ends[i], ends[(i + 1) % len(ends)])
        seq.extend(seg[1:] if seq else seg)
    seq.pop()  # o último nó é o primeiro
    loop = despike([nodes[n] for n in seq])
    if (sense == "ccw") != (signed_area(loop) > 0):
        loop.reverse()
    loop = start_at(loop, start or waypoints[0])
    raw = sum(dist(loop[i], loop[(i + 1) % len(loop)]) for i in range(len(loop)))
    out_dir.mkdir(parents=True, exist_ok=True)
    src = "© OpenStreetMap contributors, ODbL 1.0 (https://www.openstreetmap.org/copyright)"
    g = {"type": "FeatureCollection", "features": [{"type": "Feature", "properties": {
        "id": tid, "length": int(length), "osm_length": round(raw), "gaps_m": [],
        "source": src + "; ruas reais encadeadas por tools/osm_extract_track.route" + (f"; {note}" if note else ""),
        "streets": sorted(names)},
        "geometry": {"type": "LineString", "coordinates": [[round(x, 7), round(y, 7)] for x, y in loop + [loop[0]]]}}]}
    (out_dir / f"{tid}.geojson").write_text(json.dumps(g), encoding="utf-8")
    print(f"{tid}: {len(loop)} pontos, {round(raw)} m pelas ruas (oficial {length})")
    return loop


def main():
    osm, tid, ids, length, start, sense = sys.argv[1:7]
    extract([osm] + sys.argv[7:], tid, ids.split(","), length, start, sense)


if __name__ == "__main__":
    main()
