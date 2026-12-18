#!/usr/bin/env python3
"""Gera o pacote de equipes, pilotos, calendário e forma real da temporada 1986 (game/data/seasons/1986/).

Fontes e status (2026-12-18):
- Grid, números, motores, calendário, pódio de cada GP e pontos de construtores: tabelas da Wikipédia em inglês
  ("1986 Formula One World Championship"); vencedores, voltas e tempos conferidos em formula1.com/en/results/1986/races.
- Carreira até o FIM DE 1985: contada nas tabelas de pilotos da Wikipédia de 1972 a 1985 (largada = qualquer resultado
  que não seja DNQ/DNPQ/DNS/WD; pole e volta mais rápida pelas marcas p/f). Aproximada: pode errar 1 a 5 largadas.
- Datas de nascimento: caixa de informações da página de cada piloto (Wikipédia).
- Cores: tabela "Formula One sponsorship liveries" (Wikipédia) e conhecimento do projeto; tons ESTIMATIVA. Emblemas
  ORIGINAIS (sem logos oficiais nem marcas de patrocinador).
- Engenheiros: Patrick Head (Mansell) e Frank Dernie (Piquet) pela coluna do GPTotal "1986 - A temporada dos quatro
  titãs"; Steve Hallam (Senna) é parceria conhecida da época, sem fonte lida nesta pesquisa.
- Notas, atributos, potencial, habilidade de largada e car_traits: ESTIMATIVA do projeto (o usuário ajusta depois).
- Grid (escolha do usuário em 2026-12-18): um piloto fixo por carro, o que fez mais GPs nele (Warwick na Brabham,
  Danner na Arrows, Berg na Osella, Laffite na Ligier); sem substitutos. AGS (2 GPs, 1 carro) fica de fora: 13 equipes,
  26 carros.
- Altura e peso: sem fonte; ficam vazios (a ficha mostra "—").

Força dos carros (mesma ideia de tools/make_season_2012.py):
1. nota base pelos pontos finais de construtores: 79 + 11 * (pontos / maior) ** 0.5;
2. BALANCE = 0.40 (o de 2026; 1986 tinha diferenças grandes, 2012 usa 0.48): a distância ao centro do grid cai 40%;
3. desvio por pista pelos pontos de pódio de cada equipe na corrida (9/6/4 de 1986, em escala 25/18/15 para manter
   o mesmo PTS_PER_RATING) em relação à média da equipe, limitado a +-MAX_OFFSET e pesado por TRACK_WEIGHT.

Uso: python3 tools/make_season_1986.py
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "game/data/seasons/1986"
WEIGHTS = {"pace": 0.30, "quali": 0.15, "consistency": 0.15, "racecraft": 0.20, "wet": 0.10, "tyres": 0.10}
BALANCE = 0.40
PTS_PER_RATING = 9.0
TRACK_WEIGHT = 0.5
MAX_OFFSET = 4.0
# Equipes sem pontos: na pista a Zakspeed terminava mais vezes que a Minardi (Motori Moderni quebrava muito),
# e a Osella vinha atrás de todas.
CALIBRATION = {"zakspeed": 0.0, "minardi": -0.4, "osella": -1.2}

# id, nome, motor, cor, cor2, chefe, diretor técnico, estreia, títulos até 1985, pontos 1986, sede, fundação,
# características (reta, lenta, rápida, confiabilidade), emblema (forma, texto), história
TEAMS = [
    ("williams", "Williams", "Honda", "#1F3F8F", "#F2C400", "Frank Williams", "Patrick Head", 1977, 2, 141,
     "Didcot, Reino Unido", 1977, (2.0, 0.5, 1.5, 80), ("chevron", "W"),
     "FW11 com o Honda turbo, o motor mais forte do ano; Patrick Head tocou a equipe com Frank Williams afastado."),
    ("mclaren", "McLaren", "TAG-Porsche", "#E8402A", "#F4F4F4", "Ron Dennis", "John Barnard", 1966, 3, 96,
     "Woking, Reino Unido", 1963, (0.5, 1.0, 0.5, 84), ("chevron", "Mc"),
     "Campeã de 1984 e 1985; o MP4/2C já não era o mais rápido, mas era o que melhor economizava combustível."),
    ("lotus", "Lotus", "Renault", "#151515", "#C9A646", "Peter Warr", "Gérard Ducarouge", 1958, 7, 58,
     "Ketteringham Hall, Reino Unido", 1952, (1.0, 1.5, 1.0, 76), ("diamond", "LT"),
     "O 98T era o carro mais rápido numa volta (8 poles de Senna), mas bebia mais que os rivais no domingo."),
    ("ferrari", "Ferrari", "Ferrari", "#C1000B", "#F5D000", "Marco Piccinini", "Harvey Postlethwaite", 1950, 8, 37,
     "Maranello, Itália", 1929, (0.5, -0.5, 0.0, 74), ("shield", "F"),
     "Vice em 1985, a F1/86 ficou longe da frente: só pódios, nenhuma vitória."),
    ("ligier", "Ligier", "Renault", "#2A6FD1", "#F4F6FA", "Guy Ligier", "Michel Têtu", 1976, 0, 29,
     "Vichy, França", 1968, (0.5, 0.0, 0.5, 82), ("octagon", "LG"),
     "Equipe francesa de Guy Ligier; Laffite levou o JS27 a dois pódios no começo do ano."),
    ("benetton", "Benetton", "BMW", "#1E9B4B", "#E03A2F", "Peter Collins", "Rory Byrne", 1986, 0, 19,
     "Witney, Reino Unido", 1986, (2.5, -1.0, 0.5, 70), ("pill", "B"),
     "A antiga Toleman, comprada pela Benetton; BMW muito potente e a primeira vitória (Berger, México)."),
    ("tyrrell", "Tyrrell", "Renault", "#1C1C22", "#F2F2F2", "Ken Tyrrell", "Maurice Philippe", 1970, 1, 11,
     "Ockham, Reino Unido", 1958, (-0.5, 0.5, 0.0, 84), ("hex", "T"),
     "Equipe de Ken Tyrrell, campeã em 1971; carro simples e constante com o Renault turbo."),
    ("lola", "Lola", "Ford", "#A6192E", "#1C3F8F", "Carl Haas", "Neil Oatley", 1985, 0, 6,
     "Colnbrook, Reino Unido", 1984, (-0.5, 0.0, 0.0, 74), ("square", "L"),
     "A Team Haas americana com chassi Lola; trocou o Hart pelo Ford turbo no começo do ano."),
    ("brabham", "Brabham", "BMW", "#0E2F5C", "#F4F6FA", "Bernie Ecclestone", "Gordon Murray", 1962, 2, 2,
     "Chessington, Reino Unido", 1960, (1.5, -1.0, -1.0, 66), ("ring", "BR"),
     "O BT55 rebaixado de Gordon Murray era ousado, mas quebrava muito; ano difícil depois da saída de Piquet."),
    ("arrows", "Arrows", "BMW", "#C9A54A", "#C8202E", "Jackie Oliver", "Dave Wass", 1978, 0, 1,
     "Milton Keynes, Reino Unido", 1977, (1.0, -0.5, -0.5, 70), ("peak", "A"),
     "Equipe pequena com o BMW turbo de cliente; Boutsen e Danner brigando por pontos."),
    ("zakspeed", "Zakspeed", "Zakspeed", "#E0242C", "#F5F5F5", "Erich Zakowski", "Paul Brown", 1985, 0, 0,
     "Niederzissen, Alemanha", 1968, (0.0, -0.5, -0.5, 70), ("hex", "Z"),
     "Equipe alemã que fazia o próprio motor turbo; segundo ano na Fórmula 1."),
    ("minardi", "Minardi", "Motori Moderni", "#141414", "#F2C400", "Giancarlo Minardi", "Giacomo Caliri", 1985, 0, 0,
     "Faenza, Itália", 1979, (-1.0, 0.0, -0.5, 60), ("peak", "M"),
     "Equipe de Faenza no segundo ano; o motor Motori Moderni quebrava em quase toda corrida."),
    ("osella", "Osella", "Alfa Romeo", "#1F4FA0", "#F4F4F4", "Enzo Osella", "Giuseppe Petrotta", 1980, 0, 0,
     "Volpiano, Itália", 1965, (-0.5, -1.0, -1.0, 68), ("square", "O"),
     "Equipe de orçamento curto com o V8 turbo da Alfa Romeo; costumava fechar o grid."),
]

# id, nome, sigla, nº, nacionalidade, equipe, nascimento, títulos até 1985,
# carreira até 1985 (largadas, vitórias, pódios, poles, voltas mais rápidas), largada (0-100)
DRIVERS = [
    ("prost", "Alain Prost", "PRO", 1, "França", "mclaren", "1955-02-24", 1, (89, 21, 37, 15, 16), 60),
    ("keke_rosberg", "Keke Rosberg", "ROS", 2, "Finlândia", "mclaren", "1948-12-06", 1, (99, 5, 16, 4, 3), 64),
    ("brundle", "Martin Brundle", "BRU", 3, "Reino Unido", "tyrrell", "1959-06-01", 0, (21, 0, 0, 0, 0), 52),
    ("streiff", "Philippe Streiff", "STR", 4, "França", "tyrrell", "1955-06-26", 0, (4, 0, 0, 0, 0), 48),
    ("mansell", "Nigel Mansell", "MAN", 5, "Reino Unido", "williams", "1953-08-08", 0, (74, 2, 8, 2, 2), 50),
    ("piquet", "Nelson Piquet", "PIQ", 6, "Brasil", "williams", "1952-08-17", 2, (111, 13, 29, 18, 12), 58),
    ("patrese", "Riccardo Patrese", "PAT", 7, "Itália", "brabham", "1954-04-17", 0, (121, 1, 9, 2, 3), 56),
    ("warwick", "Derek Warwick", "WAR", 8, "Reino Unido", "brabham", "1954-08-27", 0, (53, 0, 4, 0, 2), 56),
    ("dumfries", "Johnny Dumfries", "DUM", 11, "Reino Unido", "lotus", "1958-04-26", 0, (0, 0, 0, 0, 0), 46),
    ("ayrton_senna", "Ayrton Senna", "SEN", 12, "Brasil", "lotus", "1960-03-21", 0, (30, 2, 9, 7, 4), 66),
    ("palmer", "Jonathan Palmer", "PAL", 14, "Reino Unido", "zakspeed", "1956-11-07", 0, (21, 0, 0, 0, 0), 50),
    ("rothengatter", "Huub Rothengatter", "ROT", 29, "Países Baixos", "zakspeed", "1954-10-08", 0, (13, 0, 0, 0, 0), 46),
    ("jones", "Alan Jones", "JON", 15, "Austrália", "lola", "1946-11-02", 1, (104, 12, 25, 6, 13), 54),
    ("tambay", "Patrick Tambay", "TAM", 16, "França", "lola", "1949-06-25", 0, (95, 2, 11, 4, 2), 52),
    ("danner", "Christian Danner", "DAN", 17, "Alemanha", "arrows", "1958-04-04", 0, (2, 0, 0, 0, 0), 48),
    ("boutsen", "Thierry Boutsen", "BOU", 18, "Bélgica", "arrows", "1957-07-13", 0, (38, 0, 0, 0, 0), 52),
    ("fabi", "Teo Fabi", "FAB", 19, "Itália", "benetton", "1955-03-09", 0, (31, 0, 1, 1, 0), 44),
    ("berger", "Gerhard Berger", "BER", 20, "Áustria", "benetton", "1959-08-27", 0, (18, 0, 0, 0, 0), 56),
    ("ghinzani", "Piercarlo Ghinzani", "GHI", 21, "Itália", "osella", "1952-01-16", 0, (31, 0, 0, 0, 0), 46),
    ("berg", "Allen Berg", "BRG", 22, "Canadá", "osella", "1961-08-01", 0, (0, 0, 0, 0, 0), 44),
    ("decesaris", "Andrea de Cesaris", "DEC", 23, "Itália", "minardi", "1959-05-31", 0, (68, 0, 2, 1, 1), 50),
    ("nannini", "Alessandro Nannini", "NAN", 24, "Itália", "minardi", "1959-07-07", 0, (0, 0, 0, 0, 0), 50),
    ("arnoux", "René Arnoux", "ARN", 25, "França", "ligier", "1948-07-04", 0, (97, 7, 22, 18, 12), 54),
    ("laffite", "Jacques Laffite", "LAF", 26, "França", "ligier", "1943-11-21", 0, (172, 6, 30, 7, 7), 60),
    ("alboreto", "Michele Alboreto", "ALB", 27, "Itália", "ferrari", "1956-12-23", 0, (73, 5, 15, 2, 4), 56),
    ("johansson", "Stefan Johansson", "JOH", 28, "Suécia", "ferrari", "1956-09-08", 0, (26, 0, 2, 0, 0), 52),
]

# Fundo do quadradinho do emblema onde a cor da equipe não dá contraste (amarelo/dourado e branco).
EMBLEM_BG = {"arrows": "#2a2a2e"}

# Pódio real de cada GP de 1986 (1º, 2º, 3º), da tabela de pilotos.
PODIUMS = {
    "jacarepagua": ("piquet", "ayrton_senna", "laffite"),
    "jerez": ("ayrton_senna", "mansell", "prost"),
    "imola": ("prost", "piquet", "berger"),
    "monaco": ("prost", "keke_rosberg", "ayrton_senna"),
    "spa": ("mansell", "ayrton_senna", "johansson"),
    "montreal": ("mansell", "prost", "piquet"),
    "detroit": ("ayrton_senna", "laffite", "prost"),
    "paulricard": ("mansell", "prost", "piquet"),
    "brandshatch": ("mansell", "piquet", "prost"),
    "hockenheim": ("piquet", "ayrton_senna", "mansell"),
    "hungaroring": ("piquet", "ayrton_senna", "mansell"),
    "spielberg": ("prost", "alboreto", "johansson"),
    "monza": ("piquet", "mansell", "johansson"),
    "estoril": ("mansell", "prost", "piquet"),
    "mexico": ("berger", "prost", "ayrton_senna"),
    "adelaide": ("prost", "piquet", "johansson"),
}
POD_PTS = (25, 18, 15)

# Calendário: id, GP, data, voltas reais, situação da pista no jogo.
# "missing" = ainda não existe no jogo; "old_layout" = existe, mas com o traçado atual (o de 1986 era outro).
CALENDAR = [
    ("jacarepagua", "GP do Brasil", "1986-03-23", 61, "missing"),
    ("jerez", "GP da Espanha", "1986-04-13", 72, "missing"),
    ("imola", "GP de San Marino", "1986-04-27", 60, "missing"),
    ("monaco", "GP de Mônaco", "1986-05-11", 78, ""),
    ("spa", "GP da Bélgica", "1986-05-25", 43, ""),
    ("montreal", "GP do Canadá", "1986-06-15", 69, ""),
    ("detroit", "GP de Detroit", "1986-06-22", 63, "missing"),
    ("paulricard", "GP da França", "1986-07-06", 80, "missing"),
    ("brandshatch", "GP da Grã-Bretanha", "1986-07-13", 75, "missing"),
    ("hockenheim", "GP da Alemanha", "1986-07-27", 44, "old_layout"),
    ("hungaroring", "GP da Hungria", "1986-08-10", 76, ""),
    ("spielberg", "GP da Áustria", "1986-08-17", 52, "old_layout"),
    ("monza", "GP da Itália", "1986-09-07", 51, ""),
    ("estoril", "GP de Portugal", "1986-09-21", 70, "missing"),
    ("mexico", "GP do México", "1986-10-12", 68, "old_layout"),
    ("adelaide", "GP da Austrália", "1986-10-26", 82, "missing"),
]

# Nota geral de 1986: ESTIMATIVA do projeto (o usuário ajusta). Escala da 2012 (70 a 96).
TARGET = {"prost": 96, "ayrton_senna": 95, "piquet": 93, "mansell": 92, "keke_rosberg": 87, "alboreto": 85,
          "berger": 84, "arnoux": 84, "patrese": 83, "warwick": 83, "laffite": 82, "johansson": 82, "brundle": 81,
          "boutsen": 80, "fabi": 80, "tambay": 80, "jones": 80, "palmer": 77, "decesaris": 77, "nannini": 77,
          "streiff": 76, "danner": 74, "dumfries": 73, "ghinzani": 72, "rothengatter": 70, "berg": 70}
# Perfil pela temporada real (ESTIMATIVA do projeto), na ordem ritmo, quali, constância, disputa, chuva, pneus:
PROFILE = {
    "prost": (0, -2, 3, 2, -2, 3),         # campeão pela conta: poupava combustível e pneus, pontuava sempre
    "ayrton_senna": (1, 5, -1, 0, 5, -3),  # 8 poles; mestre da chuva; carro sedento (gastava mais no domingo)
    "piquet": (0, 1, 0, 2, -1, 0),         # 4 vitórias; a ultrapassagem da Hungria
    "mansell": (1, 1, -2, 3, 0, -1),       # 5 vitórias, a maior soma do ano; alguns erros (Rio)
    "keke_rosberg": (1, 2, -2, 1, 1, -4),  # muito rápido numa volta, sofria com o desgaste do MP4/2C
    "alboreto": (0, -1, 1, 0, 0, 0),
    "berger": (1, 1, -3, 1, 0, 0),         # primeira vitória (México); muitos abandonos
    "arnoux": (1, 2, -3, 1, 0, -1),
    "patrese": (0, 0, -1, 0, 1, 0),
    "warwick": (0, 0, 1, 1, 0, 0),
    "laffite": (0, -2, 3, 1, 0, 1),        # experiente: pódios no Rio e em Detroit
    "johansson": (0, -2, 2, 1, 0, 1),      # 4 pódios de regularidade
    "brundle": (0, -1, 1, 1, 1, 0),
    "boutsen": (0, -1, 2, 0, 0, 1),
    "fabi": (1, 5, -4, -2, -1, 0),         # 2 poles (Áustria e Itália) e muitos abandonos
    "tambay": (0, 0, 0, 0, 1, 0),
    "jones": (0, -1, 0, 1, 0, 0),
    "palmer": (0, 0, 2, 0, 0, 0),
    "decesaris": (1, 1, -5, 0, 0, -1),     # rápido, mas com muitos acidentes
    "nannini": (1, 1, -2, 0, 0, 0),        # estreante promissor
    "streiff": (0, 0, 0, 0, 0, 0),
    "danner": (0, 0, 0, 0, 0, 0),
    "dumfries": (0, -1, 0, 0, 1, 0),
    "ghinzani": (0, 0, 0, 0, 0, 0),
    "rothengatter": (0, 0, 0, 0, 0, 0),
    "berg": (0, 0, 0, 0, 0, 0),
}

STAFF = {
    "_notas": ("Engenheiros de corrida de 1986 (pesquisa de 2026-12-18). Com fonte (coluna do GPTotal): Patrick Head "
               "(Mansell) e Frank Dernie (Piquet). Parceria conhecida da época, sem fonte lida nesta pesquisa: Steve "
               "Hallam (Senna). Notas (skill) = ESTIMATIVA. Quem não está aqui usa engenheiro genérico."),
    "engineers": {
        "mansell": {"name": "Patrick Head", "skill": 88},
        "piquet": {"name": "Frank Dernie", "skill": 84},
        "ayrton_senna": {"name": "Steve Hallam", "skill": 80},
    },
}


def attrs_of(did):
    """Atributos que somam (média ponderada) exatamente a nota estimada."""
    target = TARGET[did]
    prof = dict(zip(WEIGHTS, PROFILE[did]))
    bias = sum(WEIGHTS[k] * v for k, v in prof.items())
    a = {k: min(99, round(target + v - bias)) for k, v in prof.items()}
    for _ in range(20):  # acerta o arredondamento no ritmo (peso maior)
        err = sum(WEIGHTS[k] * a[k] for k in WEIGHTS) - target
        if abs(err) < 0.5:
            break
        a["pace"] -= round(err / WEIGHTS["pace"]) or (1 if err > 0 else -1)
    return a


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    assert len(DRIVERS) == 26 and len({d[3] for d in DRIVERS}) == 26 and len({d[2] for d in DRIVERS}) == 26
    team_ids = [t[0] for t in TEAMS]
    for tid in team_ids:
        assert sum(1 for d in DRIVERS if d[5] == tid) == 2, tid
    top = max(t[9] for t in TEAMS)
    raw = {t[0]: 79.0 + 11.0 * (t[9] / top) ** 0.5 for t in TEAMS}
    centre = sum(raw.values()) / len(raw)
    base = {k: round(centre + (v - centre) * (1.0 - BALANCE) + CALIBRATION.get(k, 0.0), 2) for k, v in raw.items()}

    team_of = {d[0]: d[5] for d in DRIVERS}
    per = {cid: {t: 0.0 for t in team_ids} for cid in PODIUMS}
    for cid, pod in PODIUMS.items():
        for i, d in enumerate(pod):
            per[cid][team_of[d]] += POD_PTS[i]
    mean = {t: sum(per[c][t] for c in PODIUMS) / len(PODIUMS) for t in team_ids}
    rounds = {cid: {t: round(max(-MAX_OFFSET, min(MAX_OFFSET, (per[cid][t] - mean[t]) / PTS_PER_RATING)) * TRACK_WEIGHT, 2)
                    for t in team_ids} for cid in PODIUMS}

    # consumo do motor turbo com o tanque de 195 L (1 = referência; ESTIMATIVA do projeto, PROVISÓRIO): o TAG-Porsche da
    # McLaren era o mais econômico (Prost administrava o consumo), Honda bom, Renault e BMW gastões (pane seca de Senna,
    # BMW de 4 cilindros com muita pressão), Motori Moderni e Alfa Romeo os piores.
    FUEL_EFF = {"mclaren": 0.96, "williams": 0.98, "ferrari": 1.0, "lola": 1.0, "tyrrell": 1.02, "lotus": 1.03,
                "ligier": 1.03, "benetton": 1.04, "brabham": 1.04, "arrows": 1.04, "zakspeed": 1.03,
                "minardi": 1.05, "osella": 1.05}
    teams = []
    for (tid, name, pu, c1, c2, boss, td, debut, titles, pts, hq, founded, tr, emb, story) in TEAMS:
        teams.append({"id": tid, "name": name, "power_unit": pu, "color": c1, "color2": c2, "emblem_bg": EMBLEM_BG.get(tid, c1),
                      "car_rating": base[tid], "emblem": {"shape": emb[0], "text": emb[1]}, "principal": boss,
                      "technical_director": td, "debut": debut, "constructors_titles": titles, "points_1986": pts,
                      "car_traits": {"straight": tr[0], "slow": tr[1], "fast": tr[2], "rel": tr[3]},
                      "fuel_eff": FUEL_EFF.get(tid, 1.0),
                      "hq": hq, "founded": founded, "heritage": story, "era": "1986"})
    drivers = []
    for (did, name, code, num, nat, team, birth, titles, car, _start) in DRIVERS:
        a = attrs_of(did)
        rating = round(sum(a[k] * wt for k, wt in WEIGHTS.items()))
        assert rating == TARGET[did], (did, rating)
        age = 1986 - int(birth[:4])
        pot = min(97, rating + max(0, 27 - age))  # jovens ainda crescem (Berger, Nannini, Senna…)
        drivers.append({"id": did, "name": name, "code": code, "number": num, "nationality": nat, "team": team,
                        "rating": rating, "birth": birth, "titles": titles,
                        "attrs": a, "potential": pot,
                        "career": dict(zip(("starts", "wins", "podiums", "poles", "fastest_laps"), car)),
                        "height_cm": None, "weight_kg": None})
    calendar = []
    for i, (cid, gp, date, laps, state) in enumerate(CALENDAR):
        r = {"round": i + 1, "id": cid, "grand_prix": gp, "date": date, "sprint": False, "night": False, "laps_real": laps}
        if state == "missing":
            r["missing"] = True
        elif state == "old_layout":
            r["old_layout"] = True
        calendar.append(r)

    note_t = ("Grid de 1986 (tools/make_season_1986.py). Nomes reais; cores da época (tons aproximados) e emblemas "
              "ORIGINAIS (sem logos oficiais). car_rating = forma real (pontos de construtores de 1986, equilíbrio 0.40). "
              "car_traits: ESTIMATIVA. Lola = Team Haas (Lola-Hart nas 2 primeiras etapas, Lola-Ford depois).")
    note_d = ("Grid de 1986 com um piloto fixo por carro (o que fez mais GPs nele), sem substitutos; sem a AGS. "
              "career = carreira até o FIM DE 1985 (contada nas tabelas da Wikipédia; aproximada). rating, attrs e "
              "potential: ESTIMATIVA do projeto, para o usuário ajustar. Altura e peso: sem fonte.")
    note_c = ("16 GPs de 1986 (ordem, datas e voltas reais). 'missing' = pista ainda não existe no jogo (Jacarepaguá, "
              "Jerez, Ímola, Detroit, Paul Ricard, Brands Hatch, Estoril, Adelaide); 'old_layout' = a pista existe, mas "
              "com o traçado atual (Hockenheim antigo pela floresta, Österreichring antigo, México com a Peraltada "
              "inteira). Pneus Goodyear/Pirelli de 1986: regras pendentes.")
    (OUT / "teams.json").write_text(json.dumps({"season": 1986, "_notas": note_t, "teams": teams}, ensure_ascii=False, indent=1), encoding="utf-8")
    (OUT / "drivers.json").write_text(json.dumps({"season": 1986, "_notas": note_d, "drivers": drivers}, ensure_ascii=False, indent=1), encoding="utf-8")
    (OUT / "calendar.json").write_text(json.dumps({"season": 1986, "_notas": note_c, "rounds": calendar}, ensure_ascii=False, indent=1), encoding="utf-8")
    (OUT / "real_form.json").write_text(json.dumps({
        "_notas": "Gerado por tools/make_season_1986.py: 'base' pelos pontos finais de construtores de 1986 (equilíbrio 0.40); "
                  "'rounds' pelo pódio real de cada GP.",
        "balance": BALANCE, "base": base, "rounds": rounds}, ensure_ascii=False, indent=1), encoding="utf-8")
    (OUT / "staff.json").write_text(json.dumps(STAFF, ensure_ascii=False, indent=1), encoding="utf-8")
    (OUT / "season.json").write_text(json.dumps({
        "id": "1986", "year": 1986, "name": "Temporada 1986", "category": "F1_1986", "ready": False,
        "teams_file": "res://data/seasons/1986/teams.json", "drivers_file": "res://data/seasons/1986/drivers.json",
        "calendar_file": "res://data/seasons/1986/calendar.json", "real_form_file": "res://data/seasons/1986/real_form.json",
        "staff_file": "res://data/seasons/1986/staff.json",
        "_notas": ("Só os dados (2026-12-18). Ainda NÃO aparece no jogo (ready = false; fora de Season.ids): faltam as regras "
                   "F1_1986 (turbo e combustível, pneus, classificação, pontos 9-6-4-3-2-1 com descartes, sem safety car), "
                   "8 pistas e 3 traçados antigos."),
    }, ensure_ascii=False, indent=1), encoding="utf-8")

    skill_path = ROOT / "game/data/start_skill.json"
    sk = json.loads(skill_path.read_text(encoding="utf-8"))
    for d in DRIVERS:
        sk["skill"].setdefault(d[0], d[9])  # quem já está na lista mantém a nota atual
    skill_path.write_text(json.dumps(sk, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print("nota base:", dict(sorted(base.items(), key=lambda x: -x[1])))
    print("pilotos:", {d["id"]: d["rating"] for d in drivers})


if __name__ == "__main__":
    main()
