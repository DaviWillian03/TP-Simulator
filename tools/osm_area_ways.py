#!/usr/bin/env python3
"""Ajuda a montar traçados pelo OpenStreetMap (© colaboradores do OSM, ODbL 1.0): baixa a área (mesmo cache de
tools/make_landuse.py), lista as vias (pistas e ruas) com id, nome e comprimento e desenha um PNG com os ids, para escolher
as vias que tools/osm_extract_track.py encadeia. Criado em 2026-12-18 para as pistas de 1986 (Detroit e Adelaide pelas
ruas reais; Jerez, Brands Hatch, Paul Ricard curto etc.).

Uso: python3 tools/osm_area_ways.py <lon0,lat0,lon1,lat1> <saida.png> [--all] [--grep=texto]
     sem --all: só highway=raceway e as ruas com nome (primary..residential)
"""
import math
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from make_landuse import fetch, parse, K  # noqa: E402

ROADS = {"raceway", "motorway", "trunk", "primary", "secondary", "tertiary", "unclassified", "residential", "service",
         "motorway_link", "trunk_link", "primary_link", "secondary_link", "tertiary_link", "living_street"}


def main():
    bbox = [float(v) for v in sys.argv[1].split(",")]
    out = sys.argv[2]
    every = "--all" in sys.argv
    grep = next((a.split("=", 1)[1].lower() for a in sys.argv if a.startswith("--grep=")), "")
    nodes, ways, _ = parse(fetch(bbox))
    lat0 = (bbox[1] + bbox[3]) / 2
    cosl = math.cos(math.radians(lat0))
    W = 2400
    sx = W / ((bbox[2] - bbox[0]) * cosl * K)
    H = int((bbox[3] - bbox[1]) * K * sx)
    px = lambda p: ((p[0] - bbox[0]) * cosl * K * sx, (bbox[3] - p[1]) * K * sx)
    img = Image.new("RGB", (W, H), (250, 250, 246))
    d = ImageDraw.Draw(img)
    try:
        font = ImageFont.truetype(str(pathlib.Path(__file__).parent.parent / "game/assets/fonts/Kanit-Bold.ttf"), 13)
    except OSError:
        font = None
    rows = []
    for wid, (refs, tags) in ways.items():
        hw = tags.get("highway", "")
        if hw not in ROADS and not every:
            continue
        if not every and hw != "raceway" and not tags.get("name"):
            continue
        pts = [nodes[r] for r in refs if r in nodes]
        if len(pts) < 2 or not any(bbox[0] <= p[0] <= bbox[2] and bbox[1] <= p[1] <= bbox[3] for p in pts):
            continue
        name = tags.get("name", "")
        if grep and grep not in (name + " " + hw).lower():
            continue
        L = sum(math.hypot((a[0] - b[0]) * cosl * K, (a[1] - b[1]) * K) for a, b in zip(pts, pts[1:]))
        col = (220, 30, 30) if hw == "raceway" else (60, 60, 60) if hw in ("primary", "secondary", "trunk") else (140, 140, 160)
        d.line([px(p) for p in pts], fill=col, width=3 if hw == "raceway" else 2)
        m = px(pts[len(pts) // 2])
        d.text(m, wid, fill=(0, 0, 160), font=font)
        rows.append((hw, name, wid, round(L), refs[0], refs[-1]))
    img.save(out)
    for r in sorted(rows):
        print(*r, sep="\t")


if __name__ == "__main__":
    main()
