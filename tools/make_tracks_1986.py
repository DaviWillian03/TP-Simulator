#!/usr/bin/env python3
"""Pistas da temporada 1986 (2026-12-18), cada uma com o traçado DAQUELE ano (decisão do usuário: pista que aparece em mais
de uma temporada tem o traçado de cada ano).

Três origens:
  1. bacinger/f1-circuits (MIT): Jacarepaguá (br-1977) e Estoril (pt-1972, traçado anterior a 1994).
  2. OpenStreetMap (© colaboradores do OSM, ODbL 1.0), vias encadeadas por tools/osm_extract_track.py:
     - pistas que ainda existem: Jerez (curva Criville no lugar da chicane Senna), Brands Hatch (GP), Paul Ricard curto
       (3,8 km: reta dos boxes -> ligação da Pinède -> meio da Mistral), México com a Peraltada inteira, Ímola sem as
       chicanes Tamburello/Villeneuve de 1995 (curvas refeitas por Bézier entre as retas);
     - leito antigo marcado no OSM como abandonado/desativado: Hockenheim pela floresta (até 2001) e o Österreichring
       (Westschleife, Hella-Licht e a reta de cima, hoje rua de serviço, até a curva Bosch);
     - circuitos de rua pelas RUAS REAIS (roteador por menor caminho entre pontos de passagem): Detroit (Atwater ->
       St. Antoine -> Jefferson -> Chrysler Dr. -> Congress -> Larned -> Washington Blvd -> Civic Center Dr. -> Atwater) e
       Adelaide (Victoria Park -> Wakefield Rd -> East Terrace -> Rundle Rd -> Dequetteville Tce -> grampo -> Victoria Park).
  3. Versões de pistas que já existiam, com diferença pequena demais para aparecer no desenho (Mônaco, Spa, Montreal,
     Monza, Hungaroring): mesmo desenho da pista atual, com comprimento, voltas e tempos de 1986 (`layout_of`).
Toda pista que é a versão de outra tem `layout_of` (o jogo usa a arte/cenário da original quando não há arte própria).

Uso (na raiz): python3 tools/make_tracks_1986.py <pasta do bacinger/f1-circuits> [--extract] [ids...]
  --extract refaz os geojson do OSM (precisa do cache tools/.osm_cache; tools/osm_area_ways.py baixa e mostra as vias).
Depois: tools/make_landuse.py <ids>, tools/osm_pit_lanes.py (box), tools/make_track_art.sh (arte).
"""
import glob
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from add_extra_circuits import build, OUT  # noqa: E402
from osm_extract_track import extract, route  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
CACHE = ROOT / "tools" / ".osm_cache"
OSM_OUT = ROOT / "tools" / "osm_tracks"


def tiles(prefix):
    return sorted(glob.glob(str(CACHE / f"{prefix}*")))


# ---------------------------------------------------------------- traçados do OSM (ids de vias escolhidos olhando o mapa)
OSM = {
    "jerez": dict(files="-6.", sense="cw", start="way:2497138", length=4218, ids=[
        773658483, 80864063, 80804175, 773658465, 773658466, 773658467, 773658468, 2497139, 773658469, 773658470,
        773658471, 773658472, 773658473, 773658474, 773658475, 773658476, 773658477, 2497152, 773658479, 773658480,
        773658481, 773658482], note="curva Alex Crivillé (2497152) no lugar da chicane Senna, que não existia em 1986"),
    "brandshatch": dict(files="0.2", sense="cw", start="0.2600750,51.3602384", length=4206, ids=[
        25805012, 25804653, 171570161, 25804669, 171570167, 25804846, 25804824, 25804875, 820329314, 171570164, 25804935,
        171570162, 4906929, 25804993, 25804999, 25805047, 171570163, 25805049, 171570165, 25805072, 171570251, 171570252,
        820329315, 25804641, 171570166], note="traçado GP atual (3,9 km) escalado aos 4.206 m de 1986"),
    "paulricard": dict(files=("5.7", "5.8"), sense="cw", start="way:799477739", length=3813, ids=[
        686705499, 229207932, 158010780, 370529774, 686705519, 23463089, 1282557464, 1282552677, 686700676, 686700678,
        686700682, 686700685, 686700689, 686700844, 686705495, 686705498],
        note="circuito curto de 1986: da reta dos boxes direto ao meio da reta Mistral (sem os S de la Verrerie)"),
    "imola": dict(files="11.", sense="ccw", start="way:196368195", length=5040, ordered=True, curve_gaps=True, ids=(
        "1021771403@3: 1025616645 1025616644 1021771398 1021771396 1021771395 1025616642 1021771394 1025616643 "
        "1025616641 7920430 1021771393 1025616657 1021771400 1025616656 1021771399 1021771402 1025616655 1025616653 "
        "1025616654 1021771401 1025616652 1025616651 1025616650 1021771404 1025616648 1025616649 1021771403@:1 "
        "1025616647 1025616646 176764793").split(),
        note="sem as chicanes Tamburello e Villeneuve (de 1995): curvas refeitas entre as retas"),
    "mexico_1986": dict(files="-99.", sense="cw", start="-99.0936552,19.4061212", length=4421, ids=[
        772754605, 772754608, 1128592398, 1128592396, 605367312, 772755822, 772755821, 1313598528],
        note="Peraltada inteira (sem o trecho do estádio de 2015)"),
    "hockenheim_1986": dict(files="8.", sense="cw", start="way:15446020", length=6797, ids=[
        "117570507@4:", 15444543, 117570511, 117570513, 117570496, 117570499, 117568832, 117568833, "117568830@:1",
        34290197, 117568831, 564836181, 7941429, 34400487],
        note="leito antigo pela floresta (abandoned:highway=raceway no OSM, 'Alte Grandprixstrecke'), com as chicanes "
             "Jim Clark e Ostkurve"),
    "spielberg_1986": dict(files="14.", sense="cw", start="way:289111668", length=5942, ids=[
        "822592410@1:", "822592403@:2", 1409454489, 1409454488, 562636455, 1187843371, "164425543@:38"],
        note="Österreichring: Hella-Licht e Westschleife (disused:highway=raceway), a reta de cima e a curva Bosch "
             "(hoje ruas internas). O leito no OSM mede ~4,5 km: escalado aos 5.942 m oficiais"),
}
ROUTES = {
    "adelaide": dict(files="138.", sense="cw", length=3780, start=(138.6205, -34.9300),
                     names={"East Terrace", "Wakefield Road", "Rundle Road", "Dequetteville Terrace", "Britannia Roundabout"},
                     waypoints=[(138.6189381, -34.928677), (138.6152216, -34.9278798), (138.6128553, -34.9250963),
                                (138.6108259, -34.9224129), (138.615465, -34.9219709), (138.6226203, -34.9274451),
                                (138.6210484, -34.9275905), (138.6222166, -34.9309079)]),
    "detroit": dict(files="-83.", sense="ccw", length=4023, start=(-83.0358, 42.3294),
                    names={"Atwater Street", "Saint Antoine Street", "East Jefferson Avenue", "West Jefferson Avenue",
                           "Chrysler Drive", "East Congress Street", "Beaubien Street", "East Larned Street",
                           "West Larned Street", "Washington Boulevard", "Civic Center Drive"},
                    waypoints=[(-83.0380030, 42.3286636), (-83.0338671, 42.3304637), (-83.0344656, 42.3314014),
                               (-83.0370921, 42.3298253), (-83.0380168, 42.331129), (-83.0356707, 42.3321878),
                               (-83.0359244, 42.3336328), (-83.0407055, 42.3324011), (-83.0402008, 42.3315996),
                               (-83.0485935, 42.3279693), (-83.047782, 42.3270646), (-83.0467651, 42.3271455),
                               (-83.0459646, 42.3259723)],
                    # a rampa da Washington Blvd à Civic Center Dr. e o grampo do fim da reta (Atwater -> faixa paralela,
                    # hoje o pit lane do GP de 2023) não estão ligados no OSM
                    links=[((-83.047782, 42.3270646), (-83.0467651, 42.3271455)),
                           ((-83.0338671, 42.3304637), (-83.0344656, 42.3314014))],
                    note="largada na Atwater; volta pela faixa paralela (o estacionamento dos boxes de 1986)"),
}

# ---------------------------------------------------------------- dados de cada pista (tempos de volta: PROVISÓRIOS, pela
# volta mais rápida de 1986; desgaste, ultrapassagem e chuva estimados)
FLAT = [[0.0, 0.0], [1.0, 0.0]]
NEW = [
    dict(id="jacarepagua", geo="br-1977", gp="GP do Brasil", name="Autódromo Internacional do Rio de Janeiro",
         short="Jacarepaguá", country="Brasil", cc="br", city="Rio de Janeiro", rnd=1, date="1986-03-23", laps=61, base=94.0,
         pit=22.0, diff=0.5, rain=0.2, wear=1.15, profile=(0.35, 0.35, 0.30), night=False,
         scenery={"theme": "coast", "landmarks": ["palms"], "trees": 0.08, "kerbs": ["#d42020", "#f2f2f2"]},
         elevation=[[0.0, 0.0], [0.3, 1.0], [0.6, 2.0], [1.0, 0.0]]),
    dict(id="jerez", osm="jerez", gp="GP da Espanha", name="Circuito de Jerez", short="Jerez", country="Espanha", cc="es",
         city="Jerez de la Frontera", rnd=2, date="1986-04-13", laps=72, base=88.0, pit=21.0, diff=0.6, rain=0.08, wear=1.05,
         profile=(0.30, 0.45, 0.25), night=False,
         scenery={"theme": "prairie", "landmarks": [], "trees": 0.04, "ground": "#b4a774", "kerbs": ["#d42020", "#f2f2f2"]},
         elevation=[[0.0, 0.0], [0.25, 4.0], [0.5, 8.0], [0.75, 3.0], [1.0, 0.0]]),
    dict(id="imola", osm="imola", gp="GP de San Marino", name="Autodromo Dino Ferrari", short="Ímola", country="Itália",
         cc="sm", city="Ímola", rnd=3, date="1986-04-27", laps=60, base=89.5, pit=22.0, diff=0.5, rain=0.25, wear=1.0,
         profile=(0.40, 0.25, 0.35), night=False,
         scenery={"theme": "hills", "landmarks": [], "trees": 0.25, "kerbs": ["#d42020", "#f2f2f2"]},
         elevation=[[0.0, 0.0], [0.25, -4.0], [0.4, 6.0], [0.5, 14.0], [0.6, 12.0], [0.75, 4.0], [0.85, 8.0], [1.0, 0.0]]),
    dict(id="detroit", osm="detroit", gp="GP de Detroit", name="Detroit Street Circuit", short="Detroit",
         country="Estados Unidos", cc="us", city="Detroit", rnd=7, date="1986-06-22", laps=63, base=102.5, pit=22.0, diff=0.85,
         rain=0.15, wear=1.1, profile=(0.25, 0.60, 0.15), night=False,
         scenery={"theme": "city", "landmarks": [], "trees": 0.02, "city": 0.6, "street": True, "kerbs": ["#d42020", "#f2f2f2"]},
         elevation=[[0.0, 0.0], [0.4, 3.0], [0.7, 2.0], [1.0, 0.0]]),
    dict(id="paulricard", osm="paulricard", gp="GP da França", name="Circuit Paul Ricard", short="Paul Ricard",
         country="França", cc="fr", city="Le Castellet", rnd=8, date="1986-07-06", laps=80, base=71.0, pit=20.0, diff=0.35,
         rain=0.1, wear=1.05, profile=(0.50, 0.25, 0.25), night=False,
         scenery={"theme": "prairie", "landmarks": [], "trees": 0.12, "ground": "#a7a06a", "kerbs": ["#d42020", "#f2f2f2"]},
         elevation=[[0.0, 0.0], [0.3, 3.0], [0.6, 6.0], [0.85, 2.0], [1.0, 0.0]]),
    dict(id="brandshatch", osm="brandshatch", gp="GP da Grã-Bretanha", name="Brands Hatch", short="Brands Hatch",
         country="Reino Unido", cc="gb", city="West Kingsdown", rnd=9, date="1986-07-13", laps=75, base=70.5, pit=20.0,
         diff=0.55, rain=0.35, wear=1.05, profile=(0.35, 0.25, 0.40), night=False,
         scenery={"theme": "forest", "landmarks": [], "trees": 0.3, "kerbs": ["#d42020", "#f2f2f2"]},
         elevation=[[0.0, 0.0], [0.06, -10.0], [0.12, -14.0], [0.2, -4.0], [0.35, 8.0], [0.5, 14.0], [0.65, 6.0], [0.8, 2.0], [1.0, 0.0]]),
    dict(id="estoril", geo="pt-1972", gp="GP de Portugal", name="Autódromo do Estoril", short="Estoril", country="Portugal",
         cc="pt", city="Estoril", rnd=14, date="1986-09-21", laps=70, base=82.0, pit=21.0, diff=0.55, rain=0.15, wear=1.1,
         profile=(0.35, 0.35, 0.30), night=False,
         scenery={"theme": "hills", "landmarks": [], "trees": 0.12, "kerbs": ["#d42020", "#f2f2f2"]},
         elevation=[[0.0, 0.0], [0.2, -8.0], [0.4, -4.0], [0.6, 10.0], [0.8, 6.0], [1.0, 0.0]]),
    dict(id="adelaide", osm="adelaide", gp="GP da Austrália", name="Adelaide Street Circuit", short="Adelaide",
         country="Austrália", cc="au", city="Adelaide", rnd=16, date="1986-10-26", laps=82, base=82.0, pit=20.0, diff=0.6,
         rain=0.15, wear=1.05, profile=(0.40, 0.45, 0.15), night=False,
         scenery={"theme": "city", "landmarks": [], "trees": 0.1, "city": 0.35, "street": True, "kerbs": ["#d42020", "#f2f2f2"]},
         elevation=FLAT),
]
# versões de 1986 com traçado próprio (OSM), herdando o resto da pista atual
REDRAWN = {
    "mexico_1986": dict(base_id="mexico", rnd=15, date="1986-10-12", laps=68, base=80.5, name="Autódromo Hermanos Rodríguez"),
    "hockenheim_1986": dict(base_id="hockenheim", rnd=10, date="1986-07-27", laps=44, base=108.0, name="Hockenheimring"),
    "spielberg_1986": dict(base_id="spielberg", rnd=12, date="1986-08-17", laps=52, base=90.5, name="Österreichring",
                           short="Österreichring", elevation=[[0.0, 0.0], [0.1, 10.0], [0.25, 30.0], [0.45, 40.0], [0.6, 25.0], [0.8, 8.0], [1.0, 0.0]]),
}
# versões de 1986 com o MESMO desenho (diferença de poucos metros), só os números do ano
SAME = {
    "monaco_1986": dict(base_id="monaco", rnd=4, date="1986-05-11", laps=78, base=87.5, length=3328,
                        note="1986: chicane do porto e piscina um pouco diferentes (3.328 m); na escala do jogo, o mesmo desenho"),
    "spa_1986": dict(base_id="spa", rnd=5, date="1986-05-25", laps=43, base=120.0, length=6940,
                     note="1986: Bus Stop antiga (6.940 m); na escala do jogo, o mesmo desenho"),
    "montreal_1986": dict(base_id="montreal", rnd=6, date="1986-06-15", laps=69, base=86.5, length=4410,
                          note="1986: 4.410 m, boxes ainda antes do grampo; na escala do jogo, o mesmo desenho"),
    "hungaroring_1986": dict(base_id="hungaroring", rnd=11, date="1986-08-10", laps=76, base=92.0, length=4014,
                             note="1986: 4.014 m (reta menor e o S depois da curva 3, tirado em 1989); desenho da pista atual"),
    "monza_1986": dict(base_id="monza", rnd=13, date="1986-09-07", laps=51, base=89.0, length=5800,
                       note="1986: variante Goodyear e Lesmos antigas (5.800 m); na escala do jogo, o mesmo desenho"),
}
CALENDAR_IDS = {"monaco": "monaco_1986", "spa": "spa_1986", "montreal": "montreal_1986", "hockenheim": "hockenheim_1986",
                "hungaroring": "hungaroring_1986", "spielberg": "spielberg_1986", "monza": "monza_1986", "mexico": "mexico_1986"}


def do_extract(only):
    for tid, c in OSM.items():
        if only and tid not in only:
            continue
        pre = c["files"] if isinstance(c["files"], tuple) else (c["files"],)
        files = [f for p in pre for f in tiles(p)]
        extract(files, tid, c["ids"], c["length"], c["start"], c["sense"], out_dir=OSM_OUT, note=c.get("note", ""),
                ordered=c.get("ordered", False), curve_gaps=c.get("curve_gaps", False))
    for tid, c in ROUTES.items():
        if only and tid not in only:
            continue
        route(tiles(c["files"]), tid, c["waypoints"], c["length"], c["sense"], names=c["names"], out_dir=OSM_OUT,
              note=c.get("note", ""), start=c["start"], links=c.get("links", ()))


def year_fields(t, d):
    d["season"] = 1986
    d["round"] = t["rnd"]
    d["date"] = t["date"]
    d["laps"] = t["laps"]
    d["base_lap_time_s"] = t["base"]
    d["sprint"] = False


def main():
    src = pathlib.Path(sys.argv[1])
    only = {a for a in sys.argv[2:] if not a.startswith("--")}
    if "--extract" in sys.argv:
        do_extract(only)
    for t in NEW:
        if not only or t["id"] in only:
            build(dict(t, season=1986, nota_tracado=OSM.get(t["id"], ROUTES.get(t["id"], {})).get("note", "")), src)
    for tid, v in REDRAWN.items():
        if only and tid not in only:
            continue
        b = json.loads((OUT / f"{v['base_id']}.json").read_text(encoding="utf-8"))
        t = dict(id=tid, osm=tid, gp=b["grand_prix"], name=v.get("name", b["name"]), short=v.get("short", b["short_name"]),
                 country=b["country"], cc=b["country_code"], city=b["city"], rnd=v["rnd"], date=v["date"], laps=v["laps"],
                 base=v["base"], pit=b["pit_lane_loss_s"], diff=b["overtaking_difficulty"], rain=b["rain_probability"],
                 wear=b["tyre_wear_factor"], profile=(b["profile"]["straight"], b["profile"]["slow"], b["profile"]["fast"]),
                 night=False, scenery={k: x for k, x in b["scenery"].items() if k not in ("spans", "landmark")},
                 elevation=v.get("elevation", b["elevation"]), season=1986, layout_of=v["base_id"], year=1986,
                 nota_tracado=OSM[tid]["note"])
        if t["scenery"].get("landmarks") and "stadium_section" in t["scenery"]["landmarks"]:
            t["scenery"]["landmarks"] = [x for x in t["scenery"]["landmarks"] if x != "stadium_section"]
        build(t, src)
    for tid, v in SAME.items():
        if only and tid not in only:
            continue
        d = json.loads((OUT / f"{v['base_id']}.json").read_text(encoding="utf-8"))
        d["id"] = tid
        year_fields(v | {"rnd": v["rnd"]}, d)
        d["length_m"] = float(v["length"])
        d["layout_of"] = v["base_id"]
        d["year"] = 1986
        d.pop("sprint_round", None)
        notes = dict(d.get("_notas", {}))
        notes["tracado"] = f"mesmo desenho de {v['base_id']}.json ({notes.get('tracado', '')}). {v['note']}"
        notes["temporada"] = f"traçado de 1986 da pista {v['base_id']} (calendário de 1986); arte e cenário de {v['base_id']}"
        d["_notas"] = notes
        pts = d.pop("points")
        d.pop("_notas")
        d["_notas"] = notes
        d["points"] = pts
        (OUT / f"{tid}.json").write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
        print(tid, "cópia de", v["base_id"], v["length"], "m")


if __name__ == "__main__":
    main()
