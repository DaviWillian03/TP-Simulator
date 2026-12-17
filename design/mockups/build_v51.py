"""Mockup v51 — resultado da corrida (fim da corrida jogada) e resultado de sessão simulada.

Pedido de 2026-12-17: "deixe a tela final que apresenta os resultados da corrida mais bonita, não está legal e as
informações estão confusas" e "ao simular uma sessão, apresente os resultados com a tela bonita".
Uso: python design/mockups/build_v51.py  (gera v51-resultados.html nesta pasta)
Sem fotos: avatares são círculos com as iniciais na cor da equipe (as fotos pessoais do usuário entram só no jogo).
"""
import json
import pathlib

HERE = pathlib.Path(__file__).parent
ROOT = HERE.parent.parent
TEAMS = {t["id"]: t for t in json.loads((ROOT / "game/data/teams_2026.json").read_text(encoding="utf-8"))["teams"]}
DRV = {d["code"]: d for d in json.loads((ROOT / "game/data/drivers_2026.json").read_text(encoding="utf-8"))["drivers"]}
ME = "mclaren"
TYRE = {"S": "#E8261C", "M": "#F5C400", "H": "#F2F2F2"}

# corrida de exemplo (GP da Austrália, 15 voltas): código, grid, diferença, paradas, melhor volta, pts, pneus
RACE = [
    ("NOR", 5, "24:16.237", 2, "1:30.479", 25, "SMH"), ("ANT", 1, "+0.223", 2, "1:30.827", 18, "SMH"),
    ("VER", 3, "+0.656", 2, "1:31.374", 15, "MSH"), ("RUS", 16, "+2.036", 2, "1:31.580", 12, "SMH"),
    ("ALO", 3, "+9.415", 1, "1:32.279", 10, "MH"), ("HAD", 4, "+10.373", 2, "1:32.140", 8, "SMH"),
    ("BOR", 7, "+15.121", 2, "1:32.803", 6, "SMH"), ("HAM", 9, "+16.511", 1, "1:32.701", 4, "MH"),
    ("PIA", 11, "+17.421", 2, "1:30.485", 2, "SSH"), ("LEC", 16, "+19.634", 2, "1:31.201", 1, "SMH"),
    ("LAW", 15, "+20.880", 2, "1:32.012", 0, "SMH"), ("LIN", 6, "+21.403", 2, "1:32.330", 0, "SMH"),
    ("ALB", 20, "+22.118", 1, "1:32.611", 0, "MH"), ("STR", 13, "+24.902", 2, "1:32.740", 0, "SMH"),
    ("SAI", 12, "+26.330", 2, "1:32.903", 0, "SMH"), ("OCO", 17, "+27.014", 1, "1:33.004", 0, "MH"),
    ("GAS", 14, "+29.871", 2, "1:33.120", 0, "SMH"), ("BEA", 18, "+31.500", 2, "1:33.207", 0, "SMH"),
    ("HUL", 19, "+33.906", 1, "1:33.415", 0, "MH"), ("BOT", 21, "+1 volta", 2, "1:33.880", 0, "SMH"),
    ("COL", 10, "Abandono · motor", 0, "1:33.002", 0, "S"), ("PER", 22, "Abandono · batida", 1, "1:34.101", 0, "MH"),
]


def team(code):
    return TEAMS[DRV[code]["team"]]


def ink(hexcol):
    h = hexcol.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return "#11141a" if 0.2126 * r + 0.7152 * g + 0.0722 * b > 0.55 else "#fff"


def av(code, size=56, ring=True):
    t = team(code)
    ini = "".join(p[0] for p in DRV[code]["name"].split()[:2])
    return (f'<div class="av" style="width:{size}px;height:{size}px;background:{t["color"]};color:{ink(t["color"])};'
            f'font-size:{size * 0.36:.0f}px;{"box-shadow:0 0 0 3px rgba(255,255,255,.85)" if ring else ""}">{ini}</div>')


def stripe(code, w=6, h=22):
    return f'<i class="st" style="width:{w}px;height:{h}px;background:{team(code)["color"]}"></i>'


def tyres(seq, s=18):
    return "".join(f'<b class="ty" style="width:{s}px;height:{s}px;border-color:{TYRE[c]};font-size:{s * 0.5:.0f}px">{c}</b>' for c in seq)


def surname(code):
    return DRV[code]["name"].split()[-1]


def delta(grid, pos):
    d = grid - pos
    if d > 0:
        return f'<span class="up">▲{d}</span>'
    if d < 0:
        return f'<span class="dn">▼{-d}</span>'
    return '<span class="eq">—</span>'


CSS = """
*{box-sizing:border-box;margin:0;padding:0}
body{background:#07080b;font-family:Kanit,system-ui,sans-serif;color:#eef0f3;text-transform:uppercase;padding:28px 16px;display:flex;flex-direction:column;gap:14px;align-items:center}
h1{font-size:30px;font-weight:900;font-style:italic;max-width:1280px;width:100%}
.lead{color:#a2a9b5;font-weight:700;font-size:14px;text-transform:none;max-width:1280px;width:100%;line-height:1.5}
h2{font-size:22px;font-weight:900;max-width:1280px;width:100%;margin-top:26px}
.opt{max-width:1280px;width:100%;display:flex;align-items:baseline;gap:12px}
.opt b{font-size:15px;font-weight:900;padding:3px 10px;border-radius:8px;background:#fff;color:#111}
.opt span{color:#cfd4dc;font-weight:800;font-size:14px}
.opt em{color:#8f98a7;font-style:normal;font-weight:700;font-size:13px;text-transform:none}
.f{width:1280px;height:720px;position:relative;overflow:hidden;border-radius:8px;flex:none;
  background:radial-gradient(ellipse at 30% 10%,#1d3a63 0,#0c182b 55%,#08111f 100%)}
.cap{color:#8f98a7;font-size:12px;font-weight:800;letter-spacing:3px}
.av{border-radius:50%;display:grid;place-items:center;font-weight:900;flex:none}
.st{display:inline-block;border-radius:3px;flex:none}
.ty{display:inline-grid;place-items:center;border-radius:50%;border:3px solid;background:#1a1d24;color:#fff;font-weight:900;margin-right:3px}
.up{color:#7fe0b1;font-weight:900}.dn{color:#ff8a80;font-weight:900}.eq{color:#8f98a7;font-weight:900}
.btn{height:56px;padding:0 26px;border-radius:12px;display:flex;align-items:center;gap:10px;font-weight:900;font-size:20px}
.go{background:#e10600;clip-path:polygon(0 0,92% 0,100% 24%,100% 100%,0 100%)}
.ghost{background:rgba(255,255,255,.08)}
.chip{height:34px;border-radius:17px;padding:0 14px;display:inline-flex;align-items:center;gap:8px;font-weight:900;font-size:14px}
.glass{position:absolute;background:rgba(10,20,38,.86);border:1px solid rgba(255,255,255,.08);border-radius:22px}
.row{display:flex;align-items:center;gap:10px;height:30px;padding:0 10px;border-radius:9px;font-weight:800;font-size:15px}
.row.me{background:rgba(255,128,0,.18);box-shadow:inset 4px 0 0 #FF8000}
.row.out{opacity:.5}
.pos{width:26px;text-align:center;font-weight:900;color:#a8b0bd}
.nm{flex:1;font-weight:900;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.r{text-align:right;color:#cfd4dc}
"""


def head(title_cap, title, right):
    return f"""<div style="position:absolute;left:30px;top:22px;display:flex;align-items:center;gap:14px">
<div class="av" style="width:48px;height:48px;background:rgba(255,255,255,.08);color:#fff;font-size:22px">‹</div>
<div><div class="cap">{title_cap}</div><div style="font-size:30px;font-weight:900;line-height:1">{title}</div></div></div>
<div style="position:absolute;right:30px;top:30px;display:flex;gap:8px">{right}</div>"""


def podium_block(code, place, x, h, col):
    t = team(code)
    return f"""<div style="position:absolute;left:{x}px;bottom:0;width:178px;height:{h}px;border-radius:18px 18px 0 0;
background:linear-gradient(180deg,{t['color']}55,{t['color']}18);border-top:4px solid {col};display:flex;flex-direction:column;align-items:center;padding-top:14px;gap:6px">
<div style="font-size:34px;font-weight:900;color:{col};line-height:1">{place}</div>
{av(code, 84 if place == 1 else 70)}
<div style="font-size:16px;font-weight:900;text-align:center;line-height:1.05">{DRV[code]['name']}</div>
<div class="cap" style="letter-spacing:1px">{t['name']}</div>
<div class="chip" style="background:rgba(255,255,255,.1);height:28px">+{[r for r in RACE if r[0] == code][0][5]} PTS</div></div>"""


def frame_a():
    right = (f'<span class="chip" style="background:#F5C542;color:#11141a">🏆 POLE · ANTONELLI 1:19,261</span>'
             f'<span class="chip" style="background:rgba(255,255,255,.1)">⏱ MELHOR VOLTA · NORRIS 1:30,479</span>')
    h = head("GP da Austrália · corrida · 15 voltas", "Resultado final", right)
    pod = f"""<div class="glass" style="left:30px;top:96px;width:600px;height:530px;overflow:hidden">
<div class="cap" style="position:absolute;left:22px;top:16px">Pódio</div>
<div style="position:absolute;left:0;right:0;bottom:0;height:420px">
{podium_block('ANT', 2, 22, 300, '#C0C6D0')}{podium_block('NOR', 1, 211, 360, '#F5C542')}{podium_block('VER', 3, 400, 260, '#C98A4B')}</div></div>"""
    rows = []
    for i, (c, g, gap, stops, best, pts, seq) in enumerate(RACE):
        out = gap.startswith("Abandono")
        cls = "row" + (" me" if DRV[c]["team"] == ME else "") + (" out" if out else "")
        rows.append(f"""<div class="{cls}"><span class="pos">{'–' if out else i + 1}</span>{stripe(c, 5, 18)}
<span class="nm">{surname(c)}</span><span style="width:34px">{delta(g, i + 1) if not out else ''}</span>
<span style="width:84px">{tyres(seq, 16)}</span><span class="r" style="width:150px">{gap}</span>
<span class="r" style="width:40px;color:#F5C542">{pts if pts else ''}</span></div>""")
    lst = f"""<div class="glass" style="left:650px;top:96px;width:600px;height:530px;padding:14px 12px">
<div style="display:flex;gap:10px;padding:0 10px 6px" class="cap"><span style="width:26px">Pos</span><span style="flex:1;padding-left:15px">Piloto</span>
<span style="width:34px">Grid</span><span style="width:84px">Pneus</span><span style="width:150px;text-align:right">Tempo</span><span style="width:40px;text-align:right">Pts</span></div>
<div style="display:flex;flex-direction:column;gap:2px;height:470px;overflow:hidden">{''.join(rows[:15])}
<div class="cap" style="text-align:center;padding-top:4px;letter-spacing:1px">arraste para ver do 16º ao 22º</div></div></div>"""
    foot = f"""<div style="position:absolute;left:30px;bottom:22px;display:flex;gap:10px;align-items:center">
<div class="chip" style="background:rgba(255,128,0,.2);height:44px;font-size:16px">{stripe('NOR',5,20)} NORRIS 1º ▲4 · +25 PTS</div>
<div class="chip" style="background:rgba(255,128,0,.12);height:44px;font-size:16px">{stripe('PIA',5,20)} PIASTRI 9º ▲2 · +2 PTS</div></div>
<div style="position:absolute;right:30px;bottom:18px;display:flex;gap:12px"><div class="btn ghost">MENU</div><div class="btn go">CONTINUAR ›</div></div>"""
    return f'<div class="f">{h}{pod}{lst}{foot}</div>'


def frame_b():
    right = '<span class="chip" style="background:rgba(255,255,255,.1)">🏁 GP da Austrália · 15 voltas</span>'
    h = head("Corrida encerrada", "Norris vence em Melbourne", right)
    # faixa do vencedor + sua equipe
    hero = f"""<div class="glass" style="left:30px;top:96px;width:1220px;height:150px;overflow:hidden;
background:linear-gradient(100deg,#FF800055 0,rgba(10,20,38,.9) 45%)">
<div style="position:absolute;left:26px;top:24px;display:flex;gap:18px;align-items:center">{av('NOR', 100)}
<div><div class="cap">Vencedor</div><div style="font-size:40px;font-weight:900;line-height:1">Lando Norris</div>
<div style="display:flex;gap:8px;margin-top:8px"><span class="chip" style="background:rgba(255,255,255,.12)">largou 5º · ganhou 4</span>
<span class="chip" style="background:rgba(255,255,255,.12)">{tyres('SMH',18)} 2 paradas</span><span class="chip" style="background:#F5C542;color:#11141a">+25 pts</span></div></div></div>
<div style="position:absolute;right:26px;top:22px;display:flex;gap:14px">
<div style="width:190px;height:106px;border-radius:16px;background:rgba(255,255,255,.07);padding:12px 14px"><div class="cap">2º</div>
<div style="display:flex;gap:10px;align-items:center;margin-top:6px">{av('ANT', 44, False)}<div><div style="font-weight:900;font-size:18px">Antonelli</div><div class="cap" style="letter-spacing:1px">+0.223 · +18</div></div></div></div>
<div style="width:190px;height:106px;border-radius:16px;background:rgba(255,255,255,.07);padding:12px 14px"><div class="cap">3º</div>
<div style="display:flex;gap:10px;align-items:center;margin-top:6px">{av('VER', 44, False)}<div><div style="font-weight:900;font-size:18px">Verstappen</div><div class="cap" style="letter-spacing:1px">+0.656 · +15</div></div></div></div></div></div>"""

    def col(rows, x):
        out = []
        for i, (c, g, gap, stops, best, pts, seq) in rows:
            o = gap.startswith("Abandono")
            cls = "row" + (" me" if DRV[c]["team"] == ME else "") + (" out" if o else "")
            out.append(f"""<div class="{cls}" style="height:30px"><span class="pos">{'–' if o else i + 1}</span>{stripe(c, 5, 18)}
<span class="nm">{DRV[c]['name']}</span><span style="width:34px">{delta(g, i + 1) if not o else ''}</span><span style="width:62px">{tyres(seq, 15)}</span>
<span class="r" style="width:132px">{gap.split(" ·")[0]}</span><span class="r" style="width:30px;color:#F5C542">{pts if pts else ''}</span></div>""")
        return f'<div style="position:absolute;left:{x}px;top:16px;width:584px;display:flex;flex-direction:column;gap:2px">{"".join(out)}</div>'
    idx = list(enumerate(RACE))
    table = f"""<div class="glass" style="left:30px;top:262px;width:1220px;height:368px">{col(idx[:11], 16)}{col(idx[11:], 620)}</div>"""
    foot = """<div style="position:absolute;left:30px;bottom:22px;display:flex;gap:16px;align-items:center" class="cap">
<span>▲▼ posições ganhas desde o grid</span></div>
<div style="position:absolute;right:30px;bottom:18px;display:flex;gap:12px"><div class="btn ghost">MENU</div><div class="btn go">CONTINUAR ›</div></div>"""
    return f'<div class="f">{h}{hero}{table}{foot}</div>'


QUALI = ["ANT", "RUS", "VER", "HAD", "NOR", "LIN", "BOR", "ALO", "HAM", "COL", "PIA", "SAI", "STR", "GAS", "LAW", "LEC",
         "OCO", "BEA", "HUL", "ALB", "BOT", "PER"]


def frame_c():
    right = '<span class="chip" style="background:rgba(255,255,255,.1)">simulada · 3 sessões</span>'
    h = head("GP da Austrália · sábado", "Classificação", right)
    pole = f"""<div class="glass" style="left:30px;top:96px;width:400px;height:534px;overflow:hidden;background:linear-gradient(180deg,#27F4D244,rgba(10,20,38,.9) 55%)">
<div class="cap" style="position:absolute;left:24px;top:18px">Pole position</div>
<div style="position:absolute;left:0;right:0;top:56px;display:flex;flex-direction:column;align-items:center;gap:10px">{av('ANT', 120)}
<div style="font-size:32px;font-weight:900">Kimi Antonelli</div><div class="cap" style="letter-spacing:1px">Mercedes</div>
<div style="font-size:44px;font-weight:900;color:#F5C542">1:19.261</div></div>
<div style="position:absolute;left:20px;right:20px;bottom:20px;display:flex;flex-direction:column;gap:8px">
<div class="row me" style="height:48px;font-size:17px">{stripe('NOR',5,22)}<span class="nm">Norris</span><span>5º no grid</span><span class="r" style="width:90px">+0.412</span></div>
<div class="row me" style="height:48px;font-size:17px">{stripe('PIA',5,22)}<span class="nm">Piastri</span><span>11º · caiu no Q2</span><span class="r" style="width:90px">+0.988</span></div></div></div>"""
    gaps = [0, .118, .203, .377, .412, .455, .501, .560, .611, .702, .988, 1.002, 1.054, 1.101, 1.230, 1.310, 1.402, 1.455, 1.522, 1.603, 1.880, 2.104]
    cells = []
    for i, c in enumerate(QUALI):
        cls = "row" + (" me" if DRV[c]["team"] == ME else "")
        cut = ""
        if i == 10:
            cut = '<div class="cap" style="color:#ff8a80;letter-spacing:1px;padding:2px 10px">— fora no Q2 —</div>'
        if i == 16:
            cut = '<div class="cap" style="color:#ff8a80;letter-spacing:1px;padding:2px 10px">— fora no Q1 —</div>'
        cells.append(f"""{cut}<div class="{cls}" style="height:29px"><span class="pos">{i + 1}</span>{stripe(c,5,18)}<span class="nm">{DRV[c]['name']}</span>
<span class="cap" style="letter-spacing:1px;width:60px">{'Q3' if i < 10 else ('Q2' if i < 16 else 'Q1')}</span><span class="r" style="width:80px">{'1:19.261' if i == 0 else '+%.3f' % gaps[i]}</span></div>""")
    grid = f"""<div class="glass" style="left:450px;top:96px;width:800px;height:534px;padding:14px">
<div class="cap" style="padding:0 10px 8px">Grid de largada</div>
<div style="display:grid;grid-template-columns:1fr 1fr;column-gap:16px"><div style="display:flex;flex-direction:column;gap:2px">{''.join(cells[:11])}</div>
<div style="display:flex;flex-direction:column;gap:2px">{''.join(cells[11:])}</div></div></div>"""
    foot = """<div style="position:absolute;right:30px;bottom:18px;display:flex;gap:12px"><div class="btn go">CONTINUAR ›</div></div>"""
    return f'<div class="f">{h}{pole}{grid}{foot}</div>'


html = f"""<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=1312">
<title>Resultados v51</title><link href="https://fonts.googleapis.com/css2?family=Kanit:ital,wght@0,700;0,800;0,900;1,900&display=swap" rel="stylesheet">
<style>{CSS}</style></head><body>
<h1>Resultados v51 · fim da corrida e sessões simuladas</h1>
<p class="lead">Duas direções para o resultado da corrida (A e B). A escolhida também vira a folha da corrida/sprint SIMULADA no painel do
fim de semana; a classificação simulada usa a C, no mesmo estilo. Avatares com iniciais só no mockup: no jogo entram as fotos que já aparecem hoje.</p>
<h2>Fim da corrida</h2>
<div class="opt"><b>A</b><span>Pódio + classificação</span><em>pódio grande à esquerda, lista com grid ▲▼, pneus usados, tempo e pontos à direita; seus pilotos resumidos embaixo.</em></div>
{frame_a()}
<div class="opt"><b>B</b><span>Vencedor em faixa + tabela inteira</span><em>faixa do vencedor com 2º e 3º, os 22 pilotos em duas colunas sem precisar rolar.</em></div>
{frame_b()}
<h2>Sessão simulada</h2>
<div class="opt"><b>C</b><span>Classificação simulada</span><em>pole em destaque, seus pilotos e o grid em duas colunas com os cortes do Q1/Q2. Treinos continuam com a folha atual.</em></div>
{frame_c()}
</body></html>"""
(HERE / "v51-resultados.html").write_text(html, encoding="utf-8")
print("ok")
