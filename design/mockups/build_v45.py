"""V45 · Nova tela DADOS DA CORRIDA (pedido de 2026-12-11: "mais bonito, intuitivo e com mais informações").
Hoje: uma tabela só, com colunas cortadas (Paradas, Punição e Estado somem) e a aba "Meus pilotos" quase vazia.
Três visões; cada uma pode virar uma aba da folha nova (o usuário escolhe quais entram):
  A · CLASSIFICAÇÃO COMPLETA  — a tabela inteira cabe, com cores de volta (roxo/verde), ganho desde o grid e a estratégia
  B · PIT WALL               — torre compacta + ficha do piloto tocado (ritmo volta a volta, stints, rivais, números)
  C · GRÁFICOS               — estratégias de todos (barras de pneus) e posições volta a volta
A folha cobre a área toda abaixo da barra do topo (hoje fica espremida entre os cartões). Dados de exemplo.
Uso: python design/mockups/build_v45.py  → design/mockups/v45-dados-corrida.html"""
import base64
import json
import pathlib
import random

HERE = pathlib.Path(__file__).parent
GAME = HERE.parent.parent / "game"
OUT = HERE / "v45-dados-corrida.html"
BG = pathlib.Path(__import__("sys").argv[1]) if len(__import__("sys").argv) > 1 else None

teams = {t["id"]: t for t in json.loads((GAME / "data/teams_2026.json").read_text(encoding="utf-8"))["teams"]}
drivers = {d["code"]: d for d in json.loads((GAME / "data/drivers_2026.json").read_text(encoding="utf-8"))["drivers"]}
TYRE = {"S": "#E8261C", "M": "#F5C400", "H": "#F2F2F2", "I": "#2DB34A"}
PURPLE, GREEN, UP, DOWN, WARN = "#B678FF", "#3FD47A", "#7fe0b1", "#ff8a80", "#ffb020"
ME = "williams"
LAP, LAPS = 24, 40


def b64(path: pathlib.Path, mime: str) -> str:
    return f"data:{mime};base64," + base64.b64encode(path.read_bytes()).decode()


ICON: dict = {}


def ic(name: str, color: str = "#fff", size: int = 20) -> str:
    if name not in ICON:
        ICON[name] = b64(GAME / "assets/icons" / f"{name}.svg", "image/svg+xml")
    return (f'<i class="ic" style="width:{size}px;height:{size}px;background:{color};'
            f'-webkit-mask-image:url({ICON[name]});mask-image:url({ICON[name]})"></i>')


EMB = {t: b64(GAME / "assets/emblems" / f"{t}.svg", "image/svg+xml") for t in teams}


def emb(team: str, size: int = 20) -> str:
    return f'<span class="em" style="width:{size + 6}px;height:{size + 6}px"><img src="{EMB[team]}" style="width:{size}px;height:{size}px"></span>'


# --- dados de exemplo: volta 24/40 em Interlagos -------------------------------------------------
rnd = random.Random(45)
ORDER = ["NOR", "SAI", "HAM", "PIA", "LEC", "VER", "RUS", "ANT", "ALO", "COL", "GAS", "BOR", "HAD", "LAW", "BEA", "STR",
         "OCO", "LIN", "HUL", "ALB", "BOT", "PER"]
GRID = ["NOR", "VER", "LEC", "PIA", "HAM", "SAI", "RUS", "ANT", "ALO", "GAS", "HAD", "COL", "LAW", "BOR", "STR", "BEA",
        "ALB", "OCO", "LIN", "HUL", "BOT", "PER"]
# stints: (composto, voltas) — o último é o atual
STINTS = {}
for i, c in enumerate(ORDER):
    if i in (2, 6, 11):
        STINTS[c] = [("S", 7), ("M", 11), ("H", 6)]
    elif i % 3 == 0:
        STINTS[c] = [("M", 16), ("H", 8)]
    elif i % 3 == 1:
        STINTS[c] = [("S", 10), ("H", 14)]
    else:
        STINTS[c] = [("M", 24)]
STINTS["SAI"] = [("S", 11), ("H", 13)]
STINTS["ALB"] = [("M", 19), ("H", 5)]
GAPS, t = [], 0.0
for i in range(len(ORDER)):
    t += 0 if i == 0 else rnd.uniform(0.4, 3.6)
    GAPS.append(t)
LAPT = {c: 72.4 + i * 0.06 + rnd.uniform(-0.35, 0.45) for i, c in enumerate(ORDER)}
BEST = {c: LAPT[c] - rnd.uniform(0.2, 0.9) for c in ORDER}
FASTEST = min(BEST, key=BEST.get)
STATE = {"ANT": ("BOX", "#4C8DFF"), "BEA": ("+5 S", WARN), "LIN": ("ASA DANIF.", DOWN), "PER": ("FORA", "#6b7280"),
         "HAM": ("ATACANDO", "#E10600")}
WEAR = {c: min(0.95, STINTS[c][-1][1] / 30 + rnd.uniform(0, .1)) for c in ORDER}


def ft(s: float) -> str:
    m = int(s // 60)
    return f"{m}:{s - 60 * m:06.3f}"


CSS = """
*{box-sizing:border-box;margin:0;padding:0}
body{background:#07080b;font-family:Kanit,system-ui,sans-serif;color:#fff;text-transform:uppercase;padding:28px 16px;display:flex;flex-direction:column;gap:14px;align-items:center}
h1{font-size:30px;font-weight:900;font-style:italic;max-width:1280px;width:100%}
.lead{color:#a2a9b5;font-weight:700;font-size:14px;text-transform:none;max-width:1280px;width:100%;line-height:1.5}
.opt{max-width:1280px;width:100%;display:flex;align-items:baseline;gap:12px;margin-top:18px}
.opt b{font-size:15px;font-weight:900;letter-spacing:1px;padding:3px 10px;border-radius:8px;background:#fff;color:#111}
.opt span{color:#cfd4dc;font-weight:800;font-size:15px}
.opt em{color:#8f98a7;font-style:normal;font-weight:700;font-size:13px;text-transform:none}
.f{width:1280px;height:720px;position:relative;overflow:hidden;border-radius:8px;background:#0b0d12 BG center/cover;flex:none}
.f:before{content:"";position:absolute;inset:0;background:rgba(5,6,9,.55)}
.ic{display:inline-block;flex:none;-webkit-mask-size:contain;mask-size:contain;-webkit-mask-repeat:no-repeat;mask-repeat:no-repeat;-webkit-mask-position:center;mask-position:center}
.em{display:inline-grid;place-items:center;background:#fff;border-radius:6px;flex:none}
.topbar{position:absolute;left:0;right:0;top:0;height:72px;background:linear-gradient(#0c0e12,rgba(12,14,18,.0));display:flex;align-items:center;gap:10px;padding:0 12px;z-index:2}
.chip{height:44px;border-radius:22px;background:rgba(10,12,16,.85);display:flex;align-items:center;gap:8px;padding:0 16px;font-weight:900;font-size:16px}
.chip.on{background:#fff;color:#111}
.sheet{position:absolute;left:12px;right:12px;top:76px;bottom:10px;background:rgba(9,11,15,.97);border:1px solid rgba(255,255,255,.08);border-radius:22px;padding:14px 18px;z-index:2;display:flex;flex-direction:column;gap:10px}
.head{display:flex;align-items:center;gap:14px}
.head .t{font-size:24px;font-weight:900;font-style:italic}
.seg{display:flex;background:rgba(255,255,255,.07);border-radius:24px;padding:4px;gap:2px}
.seg span{height:40px;padding:0 16px;border-radius:20px;display:flex;align-items:center;gap:7px;font-weight:900;font-size:15px;color:#a2a9b5}
.seg span.on{background:#fff;color:#111}
.x{width:44px;height:44px;border-radius:50%;background:rgba(255,255,255,.08);display:grid;place-items:center;margin-left:auto}
.k{color:#8f98a7;font-weight:900;letter-spacing:1.5px;font-size:12px}
.stats{display:flex;gap:8px}
.st{flex:1;background:rgba(255,255,255,.05);border-radius:14px;padding:8px 12px;display:flex;align-items:center;gap:10px}
.st b{font-size:20px;font-weight:900;line-height:1}
.st small{display:block;color:#8f98a7;font-weight:900;font-size:11px;letter-spacing:1.5px}
table{border-collapse:collapse;width:100%}
th{color:#8f98a7;font-weight:900;font-size:12px;letter-spacing:1.5px;text-align:left;padding:0 6px 4px;white-space:nowrap}
td{padding:0 6px;height:27px;font-weight:800;font-size:15px;white-space:nowrap;border-top:1px solid rgba(255,255,255,.04)}
tr.me td{background:rgba(19,71,245,.28)}
tr.me td:first-child{box-shadow:inset 4px 0 #1347F5}
tr.out td{color:#6b7280}
.r{text-align:right}
.pos{display:inline-grid;place-items:center;width:28px;height:22px;border-radius:6px;font-weight:900;font-size:14px;color:#111}
.dl{font-size:12px;font-weight:900}
.ty{display:inline-grid;place-items:center;width:22px;height:22px;border-radius:50%;border:3px solid;font-size:10px;font-weight:900;background:#111}
.wear{display:inline-block;width:38px;height:6px;border-radius:3px;background:rgba(255,255,255,.12);position:relative;vertical-align:middle;margin-left:6px}
.wear i{position:absolute;left:0;top:0;bottom:0;border-radius:3px}
.strat{display:inline-flex;gap:2px;vertical-align:middle}
.strat i{height:8px;border-radius:2px;display:block}
.tag{display:inline-block;padding:2px 8px;border-radius:9px;font-size:12px;font-weight:900}
.note{position:absolute;background:#ffd24a;color:#111;font-weight:800;font-size:11.5px;border-radius:8px;padding:5px 9px;text-transform:none;max-width:250px;z-index:6;line-height:1.35;box-shadow:0 4px 14px rgba(0,0,0,.45)}
.note:before{content:"◆ ";font-size:9px}
.card{background:rgba(255,255,255,.045);border:1px solid rgba(255,255,255,.06);border-radius:16px;padding:12px 14px;position:relative}
.big{font-size:52px;font-weight:900;font-style:italic;line-height:.9}
.mid{font-size:24px;font-weight:900;line-height:1}
"""


def topbar() -> str:
    return ('<div class="topbar"><span class="chip" style="width:44px;padding:0;justify-content:center">‹</span>'
            '<span class="chip">GP DE SÃO PAULO · VOLTA 24/40</span><span class="chip">' + ic("play", "#fff", 16) +
            '</span><span class="chip">1×</span><span class="chip on">2×</span><span class="chip">4×</span>'
            f'<span class="chip" style="margin-left:auto">{ic("sun", "#ffd24a", 20)} SECA</span><span class="chip on">DADOS</span></div>')


def head(active: int) -> str:
    tabs = [("CLASSIFICAÇÃO", "flag"), ("PIT WALL", "headset"), ("GRÁFICOS", "gauge")]
    seg = "".join(f'<span class="{"on" if i == active else ""}">{ic(icn, "#111" if i == active else "#a2a9b5", 18)}{n}</span>'
                  for i, (n, icn) in enumerate(tabs))
    return (f'<div class="head"><span class="t">DADOS DA CORRIDA</span><div class="seg">{seg}</div>'
            f'<span class="x">{ic("close", "#fff", 18)}</span></div>')


def tyre(c: str, size: int = 22) -> str:
    return f'<span class="ty" style="border-color:{TYRE[c]};width:{size}px;height:{size}px">{c}</span>'


def strat_bar(code: str, scale: float = 2.2) -> str:
    return '<span class="strat">' + "".join(
        f'<i style="width:{n * scale:.0f}px;background:{TYRE[c]}"></i>' for c, n in STINTS[code]) + '</span>'


# --- A · CLASSIFICAÇÃO COMPLETA -------------------------------------------------------------------
def frame_a() -> str:
    stats = [("timer", PURPLE, ft(BEST[FASTEST]), f"VOLTA MAIS RÁPIDA · {FASTEST}"), ("swap", "#fff", "37", "ULTRAPASSAGENS"),
             ("pit", "#fff", "29", "PARADAS NO BOX"), ("flag", "#ffd24a", "0", "SAFETY CAR"), ("wrench", DOWN, "1", "ABANDONO")]
    st = "".join(f'<div class="st">{ic(i, c, 24)}<div><b>{v}</b><small>{k}</small></div></div>' for i, c, v, k in stats)
    rows = []
    for i, code in enumerate(ORDER):
        d = drivers[code]
        team = d["team"]
        col = teams[team]["color"]
        gained = GRID.index(code) - i
        dl = (f'<span class="dl" style="color:{UP}">▲{gained}</span>' if gained > 0 else
              f'<span class="dl" style="color:{DOWN}">▼{-gained}</span>' if gained < 0 else '<span class="dl" style="color:#6b7280">–</span>')
        out = code == "PER"
        last_col = PURPLE if code == FASTEST else (GREEN if i % 5 == 1 else "#fff")
        cur, age = STINTS[code][-1]
        w = WEAR[code]
        wc = UP if w < .45 else (WARN if w < .7 else DOWN)
        state = STATE.get(code)
        stag = f'<span class="tag" style="background:{state[1]}22;color:{state[1]}">{state[0]}</span>' if state else ""
        rows.append(
            f'<tr class="{"me" if team == ME else ""}{" out" if out else ""}">'
            f'<td><span class="pos" style="background:{"#3a3f48" if out else col};color:{"#fff" if team in ("williams", "racingbulls", "mercedes", "audi", "cadillac", "astonmartin", "redbull") else "#111"}">{"–" if out else i + 1}</span></td>'
            f'<td style="width:34px">{dl}</td>'
            f'<td>{emb(team, 16)} <span style="margin-left:6px">{d["name"].split()[-1] if team != ME else d["name"]}</span></td>'
            f'<td class="r">{"LÍDER" if i == 0 else ("FORA" if out else f"+{GAPS[i] - GAPS[i - 1]:.1f}")}</td>'
            f'<td class="r" style="color:#a2a9b5">{"—" if i == 0 or out else f"+{GAPS[i]:.1f}"}</td>'
            f'<td class="r" style="color:{last_col}">{"—" if out else ft(LAPT[code])}</td>'
            f'<td class="r" style="color:{PURPLE if code == FASTEST else "#cfd4dc"}">{ft(BEST[code])}</td>'
            f'<td>{tyre(cur, 20)} <span style="font-size:13px;color:#cfd4dc">{age} V</span><span class="wear"><i style="width:{w * 100:.0f}%;background:{wc}"></i></span></td>'
            f'<td>{strat_bar(code)}</td>'
            f'<td class="r">{len(STINTS[code]) - 1}</td>'
            f'<td>{stag}</td></tr>')
    half = 11
    table = lambda rs: ('<table><tr><th>POS</th><th></th><th>PILOTO</th><th class="r">INTERV.</th><th class="r">LÍDER</th>'
                        '<th class="r">ÚLTIMA</th><th class="r">MELHOR</th><th>PNEU · DESGASTE</th><th>ESTRATÉGIA</th><th class="r">PAR.</th><th></th></tr>'
                        + "".join(rs) + '</table>')
    filt = ('<div class="seg" style="margin-left:auto;transform:scale(.9);transform-origin:right"><span class="on">TODOS</span>'
            '<span>PERTO DE MIM</span><span>MEUS</span></div>')
    return f"""<div class="f">{topbar()}<div class="sheet">{head(0)}
<div class="stats">{st}</div>
<div style="display:flex;align-items:center"><span class="k">22 CARROS · ROXO = VOLTA MAIS RÁPIDA DA PROVA · VERDE = MELHOR DO PILOTO · ▲▼ = DESDE O GRID</span>{filt}</div>
<div style="flex:1;overflow:hidden">{table(rows[:22])}</div>
</div>
<div class="note" style="left:330px;top:640px">Todas as colunas cabem (hoje 3 somem). Equipe vira o emblema; o nome inteiro fica só para os seus pilotos.</div>
<div class="note" style="left:640px;top:640px">Estratégia: cada barra é um stint na cor do pneu; o comprimento é o nº de voltas.</div>
<div class="note" style="left:960px;top:560px">Tocar/clicar num piloto abre a ficha dele (aba Pit wall). Filtro "Perto de mim" mostra 3 à frente e 3 atrás.</div>
</div>"""


# --- B · PIT WALL ---------------------------------------------------------------------------------
def frame_b() -> str:
    sel = "SAI"
    tower = []
    for i, code in enumerate(ORDER):
        team = drivers[code]["team"]
        on = code == sel
        tower.append(f'<div style="display:flex;align-items:center;gap:6px;height:24px;padding:0 6px;border-radius:6px;'
                     f'{"background:#1347F5;" if on else ("background:rgba(19,71,245,.22);" if team == ME else "")}font-weight:900;font-size:14px">'
                     f'<span style="width:20px;text-align:right;color:#a2a9b5">{i + 1}</span>'
                     f'<i style="width:4px;height:16px;border-radius:2px;background:{teams[team]["color"]};display:block"></i>{code}'
                     f'<span style="margin-left:auto;color:#a2a9b5;font-size:12px">{"LÍDER" if i == 0 else f"+{GAPS[i]:.1f}"}</span>'
                     f'{tyre(STINTS[code][-1][0], 16)}</div>')
    # ritmo volta a volta (24 voltas): barras com a melhor em roxo/verde e o pit em cinza
    laps = []
    base = 72.6
    for lap in range(1, LAP + 1):
        if lap == 12:
            laps.append((lap, 93.5, "pit"))
            continue
        v = base + (1.2 if lap == 1 else 0) + (0.6 if lap < 12 else 0) - (lap % 12) * 0.035 + rnd.uniform(-0.2, 0.25)
        laps.append((lap, v, ""))
    best = min(v for _, v, k in laps if not k)
    bars = ""
    x0, w = 0, 26
    for idx, (lap, v, k) in enumerate(laps):
        h = 26 if k else max(8, min(120, (74.6 - v) * 55))
        col = "#4b5563" if k else (GREEN if v == best else ("#1347F5" if True else "#fff"))
        bars += (f'<div style="position:absolute;left:{x0 + idx * w}px;bottom:18px;width:{w - 6}px;height:{h}px;border-radius:4px 4px 0 0;background:{col}">'
                 + (f'<span style="position:absolute;top:-17px;left:-6px;font-size:10px;color:{GREEN}">{ft(v)[2:]}</span>' if v == best else "")
                 + (f'<span style="position:absolute;top:4px;left:2px;font-size:9px;color:#fff">BOX</span>' if k else "") +
                 f'</div><span style="position:absolute;left:{x0 + idx * w}px;bottom:0;width:{w - 6}px;text-align:center;font-size:10px;color:#6b7280">{lap}</span>')
    strip = ""
    total_w = 560
    x = 0
    for c, n in STINTS[sel]:
        ww = n / LAPS * total_w
        strip += f'<div style="position:absolute;left:{x:.0f}px;top:0;height:30px;width:{ww - 3:.0f}px;border-radius:7px;background:{TYRE[c]};color:#111;font-weight:900;font-size:13px;display:flex;align-items:center;padding-left:8px">{c} · {n} V</div>'
        x += ww
    plan = (LAPS - LAP) / LAPS * total_w
    strip += (f'<div style="position:absolute;left:{x:.0f}px;top:0;height:30px;width:{plan - 3:.0f}px;border-radius:7px;border:2px dashed #F5C400;'
              f'color:#F5C400;font-weight:900;font-size:12px;display:flex;align-items:center;padding-left:8px">PLANO: M ATÉ O FIM</div>'
              f'<div style="position:absolute;left:{LAP / LAPS * total_w:.0f}px;top:-6px;width:2px;height:42px;background:#fff"></div>')
    rival = lambda code, pos, gap, trend, good: (
        f'<div class="card" style="flex:1;display:flex;align-items:center;gap:12px;padding:10px 12px">'
        f'<span class="k" style="width:58px">{pos}</span>{emb(drivers[code]["team"], 20)}<span class="mid" style="font-size:20px">{code}</span>'
        f'<span style="margin-left:auto;text-align:right"><span class="mid" style="font-size:22px">{gap}</span>'
        f'<span style="display:block;font-size:12px;font-weight:900;color:{UP if good else DOWN}">{trend}</span></span></div>')
    chips = [("timer", "MELHOR VOLTA", ft(best), GREEN), ("swap", "ULTRAPASSAGENS", "4 FEITAS · 0 SOFRIDAS", "#fff"),
             ("pit", "PARADAS", "1 · 2,4 S", "#fff"), ("gavel", "PUNIÇÕES", "NENHUMA", "#fff"), ("gauge", "TOP SPEED", "318 KM/H", "#fff")]
    chip = "".join(f'<div class="st">{ic(i, c, 22)}<div><small>{k}</small><b style="font-size:16px;color:{c}">{v}</b></div></div>' for i, k, v, c in chips)
    return f"""<div class="f">{topbar()}<div class="sheet">{head(1)}
<div style="display:flex;gap:12px;flex:1;min-height:0">
 <div class="card" style="width:230px;padding:8px;display:flex;flex-direction:column;gap:1px">{"".join(tower)}</div>
 <div style="flex:1;display:flex;flex-direction:column;gap:10px;min-width:0">
  <div style="display:flex;gap:10px">
   <div class="card" style="width:300px;display:flex;align-items:center;gap:14px">
    <div style="width:64px;height:64px;border-radius:50%;background:#1347F5;display:grid;place-items:center">{ic("person", "#fff", 34)}</div>
    <div><div class="k">CARLOS SAINZ · WILLIAMS</div><div style="display:flex;align-items:baseline;gap:10px"><span class="big">P2</span>
    <span style="color:{UP};font-weight:900;font-size:15px;white-space:nowrap">▲4 DESDE O GRID</span></div></div></div>
   {rival("NOR", "À FRENTE", "−3,1 S", "TIRANDO 0,4 S/V", True)}
   {rival("HAM", "ATRÁS", "+1,2 S", "CHEGANDO 0,2 S/V", False)}
  </div>
  <div class="card" style="height:200px">
   <div style="display:flex"><span class="k">RITMO VOLTA A VOLTA</span><span class="k" style="margin-left:auto">BARRA MAIS ALTA = VOLTA MAIS RÁPIDA · <span style="color:{GREEN}">VERDE = MELHOR</span></span></div>
   <div style="position:absolute;left:14px;right:14px;top:40px;bottom:8px">{bars}</div>
  </div>
  <div class="card" style="height:92px">
   <div class="k">PNEUS · CORRIDA INTEIRA</div>
   <div style="position:relative;margin-top:12px;height:30px;width:{total_w}px">{strip}</div>
   <div style="position:absolute;right:16px;top:22px;text-align:right"><div class="k">PNEU ATUAL</div>
    <div style="display:flex;align-items:center;gap:8px;justify-content:flex-end">{tyre("H", 30)}<span class="mid">13 V · 41%</span></div></div>
  </div>
  <div class="stats">{chip}</div>
 </div>
</div></div>
<div class="note" style="left:40px;top:640px">Toque/clique em qualquer piloto da torre para ver a ficha dele (teclado: ↑ ↓).</div>
<div class="note" style="left:860px;top:150px">Rivais diretos com a tendência: está tirando ou perdendo tempo por volta.</div>
<div class="note" style="left:720px;top:420px">Plano do engenheiro tracejado (só para os seus; dos outros mostra só o que já fizeram).</div>
</div>"""


# --- C · GRÁFICOS ---------------------------------------------------------------------------------
def frame_c() -> str:
    # estratégias: uma linha por piloto, barras de pneu volta 0..40 (até a volta atual)
    W = 470
    rows = ""
    for i, code in enumerate(ORDER[:22]):
        team = drivers[code]["team"]
        x, segs = 0.0, ""
        for c, n in STINTS[code]:
            ww = n / LAPS * W
            segs += f'<i style="position:absolute;left:{x:.0f}px;width:{ww - 2:.0f}px;top:3px;bottom:3px;border-radius:3px;background:{TYRE[c]}"></i>'
            x += ww
        rows += (f'<div style="display:flex;align-items:center;height:19px;gap:6px;font-size:12px;font-weight:900;'
                 f'{"background:rgba(19,71,245,.25);border-radius:4px" if team == ME else ""}">'
                 f'<span style="width:18px;text-align:right;color:#8f98a7">{i + 1}</span><span style="width:34px">{code}</span>'
                 f'<span style="position:relative;width:{W}px;height:19px">{segs}</span></div>')
    now_x = 64 + LAP / LAPS * W
    # posições volta a volta: linhas para o top 10 + seus pilotos
    PW, PH = 520, 400
    lines = ""
    track = ORDER[:8] + ["ALB"]
    for code in track:
        team = drivers[code]["team"]
        start = GRID.index(code)
        end = ORDER.index(code)
        pts = []
        p = start
        r = random.Random(code)
        for lap in range(LAP + 1):
            target = start + (end - start) * lap / LAP
            p = round(target + r.uniform(-0.7, 0.7)) if 0 < lap < LAP else (start if lap == 0 else end)
            pts.append((lap / LAP * PW, (max(0, min(21, p))) / 21 * PH))
        path = " ".join(f"{x:.0f},{y:.0f}" for x, y in pts)
        mine = team == ME
        col = teams[team]["color"]
        lines += (f'<polyline points="{path}" fill="none" stroke="{col}" stroke-width="{5 if mine else 2.2}" '
                  f'stroke-opacity="{1 if mine else .75}" stroke-linejoin="round"/>'
                  f'<text x="{PW + 6}" y="{pts[-1][1] + 4:.0f}" fill="{"#fff" if mine else col}" font-size="12" font-weight="900">{code}</text>')
    grid_lines = "".join(f'<line x1="0" x2="{PW}" y1="{k / 21 * PH:.0f}" y2="{k / 21 * PH:.0f}" stroke="rgba(255,255,255,.06)"/>'
                         f'<text x="-8" y="{k / 21 * PH + 4:.0f}" fill="#6b7280" font-size="10" text-anchor="end">P{k + 1}</text>' for k in range(0, 22, 3))
    laps_lbl = "".join(f'<text x="{l / LAP * PW:.0f}" y="{PH + 16}" fill="#6b7280" font-size="10" text-anchor="middle">{l}</text>' for l in range(0, LAP + 1, 4))
    pit_marks = ""
    for code, lap in (("SAI", 11), ("NOR", 16), ("HAM", 7), ("HAM", 18), ("ALB", 19)):
        y = ORDER.index(code) / 21 * PH if lap > 15 else GRID.index(code) / 21 * PH
        pit_marks += f'<circle cx="{lap / LAP * PW:.0f}" cy="{y:.0f}" r="5" fill="#0b0d12" stroke="#fff" stroke-width="2"/>'
    return f"""<div class="f">{topbar()}<div class="sheet">{head(2)}
<div style="display:flex;gap:12px;flex:1;min-height:0">
 <div class="card" style="flex:1">
  <div style="display:flex;align-items:center;gap:8px"><span class="k">ESTRATÉGIAS · VOLTA 1 A {LAPS}</span>
   <span style="margin-left:auto;display:flex;gap:8px;font-size:12px;font-weight:900">{tyre("S", 18)}MACIO {tyre("M", 18)}MÉDIO {tyre("H", 18)}DURO</span></div>
  <div style="margin-top:8px;position:relative">{rows}
   <div style="position:absolute;left:{now_x:.0f}px;top:-4px;bottom:-4px;width:2px;background:#fff"></div>
   <div style="position:absolute;left:{now_x - 26:.0f}px;top:-22px;font-size:11px;font-weight:900">AGORA</div></div>
 </div>
 <div class="card" style="width:610px">
  <div style="display:flex;align-items:center"><span class="k">POSIÇÕES VOLTA A VOLTA</span>
   <div class="seg" style="margin-left:auto;transform:scale(.8);transform-origin:right"><span class="on">POSIÇÕES</span><span>DISTÂNCIA</span><span>RITMO</span></div></div>
  <svg width="580" height="450" style="margin-top:4px"><g transform="translate(30,14)">{grid_lines}{laps_lbl}{lines}{pit_marks}</g></svg>
 </div>
</div></div>
<div class="note" style="left:250px;top:620px">Mostra quem já parou e com qual pneu: dá para ver de cara quem está numa estratégia diferente.</div>
<div class="note" style="left:980px;top:610px">Linha grossa = seus pilotos; bolinha = parada no box. "Distância" mostra o intervalo para o líder; "Ritmo", os tempos de volta.</div>
</div>"""


def main() -> None:
    bg = f"url({b64(BG, 'image/png')})" if BG and BG.exists() else ""
    html = [f'<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=1312">'
            f'<title>Dados da corrida v45</title><link href="https://fonts.googleapis.com/css2?family=Kanit:ital,wght@0,700;0,800;0,900;1,900&display=swap" rel="stylesheet">'
            f'<style>{CSS.replace("BG", bg)}</style></head><body>',
            '<h1>V45 · DADOS DA CORRIDA</h1>',
            '<div class="lead">A folha passa a ocupar a tela toda abaixo da barra do topo (hoje fica espremida e corta colunas). '
            'Três visões, cada uma pode virar uma aba: escolha quais entram. A corrida continua rodando por baixo; Esc/✕ fecha. '
            'Dados de exemplo; emblemas e ícones do próprio jogo.</div>']
    for letter, name, why, frame in [
        ("A", "CLASSIFICAÇÃO COMPLETA", "a tabela inteira cabe: intervalos, cores de volta, ganho desde o grid, pneu com desgaste e estratégia", frame_a()),
        ("B", "PIT WALL", "torre à esquerda + ficha do piloto tocado: ritmo volta a volta, stints, rivais e números", frame_b()),
        ("C", "GRÁFICOS", "estratégias de todos em barras de pneu + posições volta a volta", frame_c())]:
        html.append(f'<div class="opt"><b>{letter}</b><span>{name}</span><em>{why}</em></div>{frame}')
    html.append("</body></html>")
    OUT.write_text("\n".join(html), encoding="utf-8")
    print(OUT, f"{OUT.stat().st_size / 1024:.0f} KB")


main()
