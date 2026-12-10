"""V44 · Campanha com menos texto: Sede/painel, Carro e fábrica, Pessoal, Finanças e patrocínio (pedido de 2026-12-10:
"menus mais fáceis de entender, com mais imagens e interfaces interativas e menos coisas escritas"). Evolui a Garagem
(vidro escuro, Kanit, caixa alta, cores de seção, botão de canto cortado). 3 opções por área; as notas amarelas descrevem
a interação no jogo (toque no celular, clique/teclado no PC).
Imagens: ícones, carro ilustrado, emblemas e arte das pistas do próprio jogo (sem logos oficiais). Marcas fictícias.
Uso: python design/mockups/build_v44.py  → design/mockups/v44-campanha-visual.html"""
import base64
import pathlib

HERE = pathlib.Path(__file__).parent
GAME = HERE.parent.parent / "game" / "assets"
OUT = HERE / "v44-campanha-visual.html"
TC = "#1347F5"  # Williams
SEC = {"home": "#f3f4f6", "champ": "#E10600", "drivers": "#4C8DFF", "car": "#FF8A1F", "hq": "#2FD38A", "cal": "#ff4d4d",
       "staff": "#A66BFF", "spons": "#22C7E8", "money": "#F5C542", "hist": "#F5C542", "board": "#FF5C8A"}
UP, DOWN, WARN = "#7fe0b1", "#ff8a80", "#ffb020"


def b64(path: pathlib.Path, mime: str) -> str:
    return f"data:{mime};base64," + base64.b64encode(path.read_bytes()).decode()


ICON = {}


def ic(name: str, color: str = "#fff", size: int = 20) -> str:
    """Ícone do jogo tingido por máscara (o SVG original é branco)."""
    if name not in ICON:
        ICON[name] = b64(GAME / "icons" / f"{name}.svg", "image/svg+xml")
    return (f'<i class="ic" style="width:{size}px;height:{size}px;background:{color};'
            f'-webkit-mask-image:url({ICON[name]});mask-image:url({ICON[name]})"></i>')


CAR = b64(GAME / "cars" / "williams.svg", "image/svg+xml")
EMB = {t: b64(GAME / "emblems" / f"{t}.svg", "image/svg+xml") for t in ["williams", "mercedes", "ferrari", "mclaren", "redbull", "astonmartin"]}
TRACK = b64(GAME / "tracks" / "albertpark.jpg", "image/jpeg")

CSS = """
*{box-sizing:border-box;margin:0;padding:0}
body{background:#07080b;font-family:Kanit,system-ui,sans-serif;color:#fff;text-transform:uppercase;padding:28px 16px;display:flex;flex-direction:column;gap:14px;align-items:center}
h1{font-size:30px;font-weight:900;font-style:italic;align-self:center;max-width:1280px;width:100%}
.lead{color:#a2a9b5;font-weight:700;font-size:14px;text-transform:none;max-width:1280px;width:100%;line-height:1.5;margin-bottom:12px}
h2{font-size:22px;font-weight:900;max-width:1280px;width:100%;margin-top:26px;display:flex;align-items:center;gap:10px}
.opt{max-width:1280px;width:100%;display:flex;align-items:baseline;gap:12px;margin-top:6px}
.opt b{font-size:15px;font-weight:900;letter-spacing:1px;padding:3px 10px;border-radius:8px;background:#fff;color:#111}
.opt span{color:#cfd4dc;font-weight:800;font-size:14px}
.opt em{color:#8f98a7;font-style:normal;font-weight:700;font-size:13px;text-transform:none}
.f{width:1280px;height:720px;position:relative;overflow:hidden;border-radius:8px;background:#0b0d12;flex:none}
.ic{display:inline-block;flex:none;-webkit-mask-size:contain;mask-size:contain;-webkit-mask-repeat:no-repeat;mask-repeat:no-repeat;-webkit-mask-position:center;mask-position:center}
/* moldura da campanha */
.top{position:absolute;left:0;right:0;top:0;height:76px;background:linear-gradient(#111419,#0c0e12);display:flex;align-items:center;padding:0 18px;gap:14px;z-index:3}
.rb{width:48px;height:48px;border-radius:50%;background:rgba(255,255,255,.08);display:grid;place-items:center}
.emb{width:40px;height:40px;border-radius:10px;background:#fff;display:grid;place-items:center}
.emb img{width:32px;height:32px}
.ttl small{display:block;color:#8f98a7;font-weight:800;font-size:12px;letter-spacing:3px}
.ttl div{font-size:26px;font-weight:900;line-height:1}
.pill{height:44px;border-radius:22px;background:rgba(255,255,255,.07);display:flex;align-items:center;gap:8px;padding:0 16px;font-weight:900;font-size:17px}
.cont{height:52px;padding:0 22px;border-radius:12px;background:#e10600;display:flex;align-items:center;gap:10px;font-weight:900;font-size:20px;clip-path:polygon(0 0,92% 0,100% 24%,100% 100%,0 100%)}
.rail{position:absolute;left:0;top:76px;bottom:0;width:84px;background:#0e1015;display:flex;flex-direction:column;align-items:center;padding-top:6px;gap:2px;z-index:3}
.rail div{width:72px;height:52px;border-radius:12px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;font-size:10px;font-weight:800;color:#a2a9b5}
.rail div.on{background:rgba(255,255,255,.09);color:#fff}
.c{position:absolute;left:84px;top:76px;right:0;bottom:0}
/* peças */
.g{position:absolute;background:rgba(14,17,24,.92);border:1px solid rgba(255,255,255,.08);border-radius:18px;overflow:hidden}
.k{color:#a2a9b5;font-weight:900;letter-spacing:2px;font-size:12px}
.big{font-size:44px;font-weight:900;font-style:italic;line-height:1}
.mid{font-size:26px;font-weight:900;line-height:1}
.sm{font-size:13px;font-weight:800;color:#a2a9b5}
.row{display:flex;align-items:center;gap:10px}
.badge{display:inline-flex;align-items:center;gap:6px;height:28px;padding:0 10px;border-radius:14px;font-size:12px;font-weight:900}
.go{position:absolute;height:56px;padding:0 24px;border-radius:12px;background:#e10600;display:flex;align-items:center;gap:10px;font-weight:900;font-size:19px;clip-path:polygon(0 0,92% 0,100% 24%,100% 100%,0 100%)}
.btn{height:44px;padding:0 16px;border-radius:12px;background:rgba(255,255,255,.1);display:inline-flex;align-items:center;gap:8px;font-weight:900;font-size:14px}
.note{position:absolute;background:#ffd24a;color:#111;font-weight:800;font-size:11.5px;border-radius:8px;padding:5px 9px;text-transform:none;max-width:250px;z-index:6;line-height:1.35;box-shadow:0 4px 14px rgba(0,0,0,.45)}
.note:before{content:"◆ ";font-size:9px}
.bar{height:10px;border-radius:5px;background:rgba(255,255,255,.1);position:relative;overflow:hidden}
.bar i{position:absolute;left:0;top:0;bottom:0;border-radius:5px}
.av{border-radius:50%;display:grid;place-items:center;font-weight:900;flex:none}
.ring{border-radius:50%;display:grid;place-items:center;flex:none}
.carimg{position:absolute;background:url(CAR) center/contain no-repeat}
"""

RAIL = [("home", "INÍCIO", "home"), ("trophy", "TABELA", "champ"), ("users", "PILOTOS", "drivers"), ("car", "CARRO", "car"),
        ("hq", "SEDE", "hq"), ("cal", "AGENDA", "cal"), ("person", "PESSOAL", "staff"), ("flag", "PATROC.", "spons"),
        ("money", "CAIXA", "money"), ("crown", "HISTÓRIA", "hist"), ("gavel", "REGRAS", "board")]


def shell(sec: str, title: str, body: str, money: str = "74 MI") -> str:
    rail = "".join(f'<div class="{"on" if s == sec else ""}">{ic(i, SEC[s], 18)}{n}</div>' for i, n, s in RAIL)
    col = SEC[sec] if sec != "home" else "#fff"
    return f"""<div class="f" style="background:radial-gradient(circle at 70% 0%,{col}22,#0b0d12 55%)">
<div class="top"><div class="rb">{ic("home", "#fff", 20)}</div><div class="emb"><img src="{EMB['williams']}"></div>
<div class="ttl"><small>WILLIAMS · DOM, 08 MAR</small><div style="color:{col}">{title}</div></div><div style="flex:1"></div>
<div class="pill">{ic("money", SEC["money"], 18)}{money}</div><div class="pill">{ic("smile", UP, 18)}<span class="bar" style="width:54px"><i style="width:70%;background:{UP}"></i></span></div>
<div class="rb">{ic("bell", "#fff", 20)}</div><div class="cont">CONTINUAR {ic("chevron", "#fff", 18)}</div></div>
<div class="rail">{rail}</div><div class="c">{body}</div></div>"""


def ring(val: int, color: str, size: int = 86, label: str = "", track: str = "rgba(255,255,255,.1)") -> str:
    deg = int(val * 3.6)
    inner = size - 14
    return (f'<div class="ring" style="width:{size}px;height:{size}px;background:conic-gradient({color} {deg}deg,{track} 0)">'
            f'<div class="ring" style="width:{inner}px;height:{inner}px;background:#11141b;flex-direction:column">'
            f'<b style="font-size:{size // 3.3:.0f}px;font-weight:900">{label or val}</b></div></div>')


def note(x: int, y: int, txt: str, w: int = 230) -> str:
    return f'<div class="note" style="left:{x}px;top:{y}px;max-width:{w}px">{txt}</div>'


# ----------------------------------------------------------------------------------------------------------------
# SEDE / PAINEL
# ----------------------------------------------------------------------------------------------------------------

def sede_a() -> str:
    """Pôsteres: cada área é uma imagem grande com UM número e UM aviso."""
    def poster(x, y, w, h, sec, icon, title, num, sub, art, alert=None):
        a = (f'<div class="badge" style="position:absolute;right:14px;top:14px;background:{WARN};color:#111">{ic("bell", "#111", 14)}{alert}</div>'
             if alert else "")
        return (f'<div class="g" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:linear-gradient(160deg,{SEC[sec]}30,#10131a 70%)">'
                f'{art}<div style="position:absolute;left:18px;top:16px" class="row">{ic(icon, SEC[sec], 22)}<span class="k" style="color:#fff">{title}</span></div>{a}'
                f'<div style="position:absolute;left:18px;bottom:16px"><div class="big">{num}</div><div class="sm" style="margin-top:4px">{sub}</div></div></div>')
    gp_art = f'<div style="position:absolute;inset:0;background:url({TRACK}) center/cover;opacity:.75"></div><div style="position:absolute;inset:0;background:linear-gradient(0deg,#0b0d12 8%,transparent 60%)"></div>'
    car_art = '<div class="carimg" style="left:40px;right:30px;top:70px;height:120px"></div>'
    drv_art = (f'<div style="position:absolute;right:20px;top:56px;display:flex;gap:-10px">'
               f'<div class="av" style="width:84px;height:84px;background:{TC};font-size:28px;border:4px solid #10131a">AA</div>'
               f'<div class="av" style="width:84px;height:84px;background:{TC};font-size:28px;border:4px solid #10131a;margin-left:-18px">CS</div></div>')
    hq_art = f'<div style="position:absolute;right:16px;top:50px;opacity:.9">{iso_campus(0.55)}</div>'
    money_art = f'<div style="position:absolute;right:18px;top:60px">{ring(62, SEC["money"], 96, "62%")}</div>'
    pend = "".join(f'<div class="btn" style="background:{c}26;color:{c}">{ic(i, c, 16)}{t}</div>' for i, c, t in
                   [("check", UP, "ASA B ENTREGUE"), ("flag", SEC["spons"], "1 OFERTA NOVA"), ("person", WARN, "CONTRATO VENCE")])
    return shell("home", "INÍCIO", f"""
<div style="position:absolute;left:20px;top:16px" class="row"><span class="k">AGORA</span>{pend}</div>
{poster(20, 70, 560, 300, "cal", "flag", "PRÓXIMO GP", "AUSTRÁLIA", "08 MAR · EM 7 DIAS · CHUVA 15%", gp_art)}
{poster(596, 70, 290, 300, "car", "car", "CARRO", "81", "5º DO GRID · RIVAL 84", car_art, "1 NOVA")}
{poster(902, 70, 280, 300, "drivers", "users", "PILOTOS", "79 · 84", "ALBON · SAINZ", drv_art)}
{poster(20, 386, 380, 244, "hq", "hq", "SEDE", "3 / 5", "SIMULADOR EM OBRAS · 45 DIAS", hq_art)}
{poster(416, 386, 380, 244, "money", "money", "CAIXA", "US$ 74 MI", "DÁ PARA 14 CORRIDAS", money_art)}
{poster(812, 386, 370, 244, "board", "target", "CONSELHO", "5º", "META 9º · SATISFEITO", f'<div style="position:absolute;right:18px;top:60px">{ring(80, SEC["board"], 96, "★")}</div>')}
{note(720, 8, "As pendências viram fichas: tocar abre direto a tela certa (sem procurar no menu).", 260)}
{note(170, 120, "No PC o pôster cresce sob o mouse e mostra 1 linha extra; no celular, toque = abrir.", 240)}""")


def iso_campus(s: float = 1.0) -> str:
    """Sede isométrica simplificada (blocos coloridos) — no jogo é o HqCampus."""
    blocks = [(40, 90, "#5b8cff", 70, "AERO"), (130, 50, "#ffb020", 50, "PEÇAS"), (210, 100, "#2FD38A", 40, "SIM"), (110, 140, "#a66bff", 30, "MKT")]
    parts = []
    for x, y, c, h, _ in blocks:
        parts.append(f'<polygon points="{x},{y} {x+40},{y-20} {x+80},{y} {x+40},{y+20}" fill="{c}"/>'
                     f'<polygon points="{x},{y} {x+40},{y+20} {x+40},{y+20+h} {x},{y+h}" fill="{c}" opacity=".75"/>'
                     f'<polygon points="{x+80},{y} {x+40},{y+20} {x+40},{y+20+h} {x+80},{y+h}" fill="{c}" opacity=".55"/>')
    return f'<svg width="{300*s:.0f}" height="{220*s:.0f}" viewBox="0 0 300 220"><polygon points="20,150 150,85 290,150 150,215" fill="#1d3a2c"/>{"".join(parts)}</svg>'


def sede_b() -> str:
    """Pit wall: o próximo GP domina; à direita 3 medidores com o único alerta de cada um."""
    gauges = [("car", "CARRO × RIVAL", 81, "−3 PARA A ALPINE", DOWN), ("money", "CAIXA", 62, "14 CORRIDAS DE FÔLEGO", UP),
              ("board", "CONSELHO", 80, "META 9º · VOCÊ 5º", UP)]
    gz = "".join(f'<div class="g" style="left:0;top:{i * 186}px;width:360px;height:172px;position:absolute;padding:18px">'
                 f'<div class="row">{ic({"car": "car", "money": "money", "board": "target"}[s], SEC[s], 20)}<span class="k" style="color:#fff">{t}</span></div>'
                 f'<div class="row" style="margin-top:14px;gap:18px">{ring(v, SEC[s], 92)}<div><div class="mid" style="color:{c}">{a}</div>'
                 f'<div class="btn" style="margin-top:12px;height:36px">VER {ic("chevron", "#fff", 14)}</div></div></div></div>' for i, (s, t, v, a, c) in enumerate(gauges))
    return shell("home", "INÍCIO", f"""
<div class="g" style="left:20px;top:20px;width:776px;height:604px">
 <div style="position:absolute;inset:0;background:url({TRACK}) center/cover"></div>
 <div style="position:absolute;inset:0;background:linear-gradient(0deg,#0b0d12 12%,transparent 55%)"></div>
 <div style="position:absolute;left:26px;top:22px" class="row"><div class="badge" style="background:#e10600">{ic("flag", "#fff", 14)}RODADA 1</div><div class="badge" style="background:rgba(0,0,0,.5)">{ic("rain", "#9cc3ff", 14)}15%</div></div>
 <div style="position:absolute;left:26px;bottom:110px"><div style="font-size:64px;font-weight:900;font-style:italic;line-height:.9">AUSTRÁLIA</div><div class="sm" style="font-size:16px;margin-top:8px">ALBERT PARK · 08 MAR</div></div>
 <div style="position:absolute;left:26px;right:26px;bottom:24px;display:flex;gap:12px">
  {"".join(f'<div style="flex:1;height:64px;border-radius:14px;background:rgba(255,255,255,{.16 if i == 0 else .07});display:flex;align-items:center;justify-content:center;flex-direction:column"><b style="font-size:20px">{d}</b><span class="sm">{n}</span></div>' for i, (d, n) in enumerate([("7", "DIAS"), ("SEX", "TREINOS"), ("SÁB", "CLASSIF."), ("DOM", "CORRIDA")]))}
 </div>
</div>
<div style="position:absolute;left:812px;top:20px;width:360px;height:604px">{gz}</div>
{note(560, 46, "Contagem regressiva do fim de semana: cada dia vira um bloco; tocar no bloco mostra o que acontece.", 220)}
{note(960, 150, "Cada medidor mostra só o alerta mais importante; VER abre a área.", 200)}""")


def sede_c() -> str:
    """Fila de cartas: decisões pendentes empilhadas; resolve com um toque; status compacto embaixo."""
    cards = [(SEC["spons"], "flag", "NOVA OFERTA", "PAMPA LOGÍSTICA", [("money", "+1,3 MI/CORRIDA"), ("target", "TOP 9")], "ASSINAR", "DEPOIS"),
             (UP, "check", "PEÇA ENTREGUE", "ASA DIANTEIRA B", [("up", "−0,06 S/VOLTA"), ("check", "101%")], "VER NO CARRO", "OK"),
             (WARN, "person", "CONTRATO", "ALBON VENCE EM 2028", [("money", "US$ 3,3 MI"), ("person", "NOTA 79")], "RENOVAR", "DEPOIS")]
    st = ""
    for i, (c, icon, kind, title, facts, yes, no) in enumerate(reversed(cards)):
        depth = len(cards) - 1 - i
        x = 300 + depth * 22
        y = 40 + depth * 22
        sc = 1 - depth * 0.05
        fx = "".join(f'<div class="row" style="height:54px;border-radius:14px;background:rgba(255,255,255,.06);padding:0 14px;font-weight:900;font-size:18px">{ic(a, c, 22)}{b}</div>' for a, b in facts)
        if depth:
            st += (f'<div class="g" style="left:{x}px;top:{y}px;width:520px;height:440px;transform:scale({sc});transform-origin:top center;'
                   f'background:linear-gradient(165deg,{c}55,#151820 40%);border:2px solid {c}66;box-shadow:0 20px 40px rgba(0,0,0,.5)"></div>')
            continue
        st += (f'<div class="g" style="left:{x}px;top:{y}px;width:520px;height:440px;transform:scale({sc});transform-origin:top center;'
               f'background:linear-gradient(165deg,{c}33,#12151c 55%);border:2px solid {c}66;box-shadow:0 20px 40px rgba(0,0,0,.5);padding:26px">'
               f'<div class="row"><div class="ring" style="width:58px;height:58px;background:{c}33">{ic(icon, c, 30)}</div><span class="k" style="color:{c};font-size:14px">{kind}</span></div>'
               f'<div style="font-size:38px;font-weight:900;font-style:italic;margin:22px 0 18px;line-height:1">{title}</div>'
               f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">{fx}</div>'
               f'<div style="position:absolute;left:26px;right:26px;bottom:24px;display:flex;gap:12px"><div class="btn" style="flex:1;justify-content:center;height:56px;background:{c};color:#111;font-size:18px">{yes}</div>'
               f'<div class="btn" style="width:150px;justify-content:center;height:56px">{no}</div></div></div>')
    dots = "".join(f'<div style="width:{26 if i == 0 else 10}px;height:10px;border-radius:5px;background:{"#fff" if i == 0 else "rgba(255,255,255,.25)"}"></div>' for i in range(3))
    stat = "".join(f'<div class="row" style="flex:1;justify-content:center;gap:10px">{ic(i, SEC[s], 20)}<b style="font-size:20px">{v}</b><span class="sm">{n}</span></div>'
                   for i, s, v, n in [("flag", "cal", "7 DIAS", "AUSTRÁLIA"), ("car", "car", "81", "CARRO"), ("money", "money", "74 MI", "CAIXA"), ("target", "board", "5º", "META 9º")])
    return shell("home", "INÍCIO", f"""
<div style="position:absolute;left:20px;top:20px" class="k">3 DECISÕES ANTES DO GP</div>
{st}
<div style="position:absolute;left:520px;top:540px;display:flex;gap:8px">{dots}</div>
<div class="g" style="left:20px;right:20px;bottom:16px;height:56px;display:flex;align-items:center">{stat}</div>
{note(860, 120, "Arrastar a carta para o lado = DEPOIS (volta ao fim da fila). No PC: Enter = ação, → = depois.", 230)}
{note(40, 300, "Sem pendências a pilha some e fica só o próximo GP grande.", 200)}""")


# ----------------------------------------------------------------------------------------------------------------
# CARRO E FÁBRICA
# ----------------------------------------------------------------------------------------------------------------

def car_top(x, y, w, hot=True) -> str:
    """Carro visto de cima (no jogo: CarDiagram) com pontos das áreas."""
    zones = [(0.07, 0.5, "p_fwing", "ASA D.", 84, None), (0.36, 0.5, "p_floor", "ASSOALHO", 80, "11 D"), (0.55, 0.5, "p_pu", "MOTOR", 82, None),
             (0.70, 0.18, "p_susp", "SUSP.", 79, None), (0.92, 0.5, "p_rwing", "ASA T.", 81, "24 D")]
    h = w * 0.36
    body = (f'<svg width="{w}" height="{h:.0f}" viewBox="0 0 400 144" style="position:absolute;left:0;top:0">'
            f'<rect x="4" y="34" width="44" height="76" rx="6" fill="{TC}"/><rect x="8" y="40" width="36" height="64" rx="4" fill="#0e1b4a"/>'
            f'<path d="M44 66 L110 60 L140 44 L270 40 L300 54 L346 58 L346 86 L300 90 L270 104 L140 100 L110 84 L44 78Z" fill="{TC}"/>'
            f'<path d="M150 50 L262 48 L262 96 L150 94Z" fill="#1a3fb8"/><path d="M175 62 L238 60 L248 72 L238 84 L175 82Z" fill="#0e1b4a"/>'
            f'<path d="M188 64 Q214 56 230 72 Q214 88 188 80" fill="none" stroke="#e8e8e8" stroke-width="4"/>'
            f'<rect x="340" y="38" width="52" height="68" rx="5" fill="{TC}"/><rect x="346" y="44" width="40" height="56" rx="3" fill="#0e1b4a"/>'
            + "".join(f'<rect x="{wx}" y="{wy}" width="{ww}" height="26" rx="7" fill="#050608" stroke="#3a3f4a" stroke-width="2"/>' for wx, wy, ww in [(84, 14, 34), (84, 104, 34), (290, 10, 40), (290, 106, 40)])
            + '</svg>')
    pins = ""
    if hot:
        for fx, fy, icon, name, val, busy in zones:
            px, py = fx * w, fy * h
            col = WARN if busy else "#fff"
            pins += (f'<div style="position:absolute;left:{px - 30:.0f}px;top:{py - 30:.0f}px;width:60px;height:60px;border-radius:50%;background:#11141bdd;border:3px solid {col};display:grid;place-items:center">{ic(icon, col, 28)}</div>'
                     f'<div style="position:absolute;left:{px - 50:.0f}px;top:{py + 34:.0f}px;width:100px;text-align:center;font-weight:900;font-size:13px">{name} <span style="color:{col}">{busy or val}</span></div>')
    return f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h + 60:.0f}px">{body}{pins}</div>'


def carro_a() -> str:
    """Placas de box: 3 placas enormes com um número cada; o carro de cima é o menu das peças."""
    def board(x, title, num, sub, col):
        return (f'<div class="g" style="left:{x}px;top:20px;width:370px;height:200px;background:#15171c;border:3px solid #2a2e38;padding:20px">'
                f'<div class="k">{title}</div><div style="font-size:84px;font-weight:900;font-style:italic;color:{col};line-height:1;margin-top:8px">{num}</div>'
                f'<div class="sm" style="font-size:15px;margin-top:4px">{sub}</div></div>')
    return shell("car", "CARRO", f"""
{board(20, "NOTA DO CARRO", "81", "RIVAL DIRETO 84 · 5º DO GRID", "#fff")}
{board(406, "PROJETOS", "2/3", "1 VAGA LIVRE", SEC["car"])}
{board(792, "PRÓXIMA PEÇA", "11 D", "ASSOALHO GRANDE", UP)}
<div class="g" style="left:20px;top:236px;width:1142px;height:390px">
 <div style="position:absolute;left:22px;top:18px" class="k">TOQUE NUMA PEÇA</div>
 {car_top(150, 60, 820)}
 <div class="go" style="right:22px;bottom:22px">{ic("plus", "#fff", 20)}NOVO PROJETO</div>
</div>
{note(940, 250, "Cada ponto do carro abre a peça: nota, rival, projeto em andamento e o botão de projetar.", 220)}
{note(300, 205, "Número grande, uma linha embaixo: some o parágrafo de explicação.", 220)}""")


def carro_b() -> str:
    """Antes × depois: a peça escolhida aparece como 'fantasma' e as barras mostram o ganho antes de confirmar."""
    rows = [("t_straight", "RETA", 83, 86, 0), ("t_slow", "LENTAS", 80, 84, 3), ("t_fast", "RÁPIDAS", 81, 85, 2), ("t_rel", "CONFIAB.", 82, 83, 0)]
    bars = ""
    for i, (icon, n, v, r, d) in enumerate(rows):
        bars += (f'<div style="display:grid;grid-template-columns:40px 110px 1fr 70px;align-items:center;gap:12px;height:62px">{ic(icon, "#fff", 26)}<b style="font-size:17px">{n}</b>'
                 f'<div class="bar" style="height:18px;border-radius:9px"><i style="width:{v}%;background:{TC}"></i><i style="left:{v}%;width:{d}%;background:{UP};border-radius:0 9px 9px 0"></i>'
                 f'<i style="left:{r}%;width:3px;background:#fff"></i></div><b style="font-size:20px;text-align:right">{v + d}{f" <small style=color:{UP}>+{d}</small>" if d else ""}</b></div>')
    opts = "".join(f'<div class="g" style="position:relative;width:250px;height:120px;padding:14px;{"border:2px solid " + SEC["car"] + ";background:" + SEC["car"] + "22" if i == 1 else ""}">'
                   f'<div class="row">{ic(icon, SEC["car"], 24)}<b style="font-size:16px">{n}</b></div><div class="row" style="margin-top:14px;gap:14px">'
                   f'<span class="row" style="gap:5px;font-weight:900">{ic("clock", "#a2a9b5", 16)}{d}D</span><span class="row" style="gap:5px;font-weight:900">{ic("money", SEC["money"], 16)}{c}</span></div></div>'
                   for i, (icon, n, d, c) in enumerate([("p_fwing", "ASA D. PEQ.", 14, "2,1 MI"), ("p_floor", "ASSOALHO MÉD.", 24, "4,8 MI"), ("p_susp", "SUSP. PEQ.", 12, "1,9 MI"), ("p_rwing", "ASA T. GR.", 32, "6,5 MI")]))
    return shell("car", "CARRO · NOVO PROJETO", f"""
<div class="g" style="left:20px;top:20px;width:560px;height:290px">
 <div class="row" style="position:absolute;left:20px;top:16px;gap:16px"><span class="k" style="color:#fff">O QUE MUDA</span></div>
 <div class="carimg" style="left:20px;top:60px;width:520px;height:150px"></div>
 <div style="position:absolute;left:190px;top:178px;width:210px;height:30px;border-radius:50%;background:radial-gradient({UP}cc,transparent 70%);filter:blur(4px)"></div>
 <div class="badge" style="position:absolute;left:230px;top:212px;background:{UP}33;color:{UP}">{ic("p_floor", UP, 14)}ASSOALHO NOVO</div>
 <div style="position:absolute;left:20px;bottom:18px" class="row"><div class="badge" style="background:{UP};color:#111">{ic("up", "#111", 14)}−0,10 S/VOLTA</div><div class="badge" style="background:rgba(255,255,255,.1)">ENTREGA ANTES DA RD 4</div></div>
</div>
<div class="g" style="left:596px;top:20px;width:566px;height:290px;padding:16px 22px">
 <div class="row" style="justify-content:space-between"><span class="k">ONDE O CARRO GANHA</span><span class="row sm" style="gap:6px"><i style="width:3px;height:14px;background:#fff"></i>MELHOR RIVAL</span></div>{bars}
</div>
<div style="position:absolute;left:20px;top:330px;display:flex;gap:14px">{opts}</div>
<div class="g" style="left:20px;top:470px;width:1142px;height:156px;padding:18px 22px">
 <div class="k">TAMANHO</div>
 <div style="display:flex;gap:12px;margin-top:12px">{"".join(f'<div class="btn" style="width:200px;height:64px;justify-content:center;font-size:18px;{"background:#fff;color:#111" if i == 1 else ""}">{s}</div>' for i, s in enumerate(["PEQUENO", "MÉDIO", "GRANDE"]))}</div>
 <div class="go" style="right:22px;bottom:22px">COMEÇAR · 4,8 MI {ic("chevron", "#fff", 18)}</div>
</div>
{note(330, 250, "Escolher peça ou tamanho atualiza o carro-fantasma e a faixa verde das barras na hora.", 230)}""")


def carro_c() -> str:
    """Fábrica isométrica: cada estrutura é um prédio; altura = nível; obra = andaime + contagem."""
    blds = [(90, 360, "#5b8cff", 4, "TÚNEL DE VENTO", "bolt", False), (330, 250, "#ffb020", 3, "FÁBRICA DE PEÇAS", "factory", False),
            (570, 360, "#2FD38A", 3, "SIMULADOR", "sim", True), (330, 470, "#ff5c8a", 3, "MARKETING", "flag", False)]
    svg = ['<svg width="820" height="644" viewBox="0 0 820 644" style="position:absolute;left:0;top:0">',
           '<polygon points="80,380 560,140 1060,380 560,620" fill="#163126"/><polygon points="120,380 560,160 1020,380 560,600" fill="#1c3b2e"/>']
    labels = ""
    for x, y, c, lvl, name, icon, works in blds:
        h = 26 * lvl
        top = y - h
        svg.append(f'<polygon points="{x},{top} {x+80},{top-40} {x+160},{top} {x+80},{top+40}" fill="{c}"/>'
                   f'<polygon points="{x},{top} {x+80},{top+40} {x+80},{y+40} {x},{y}" fill="{c}" opacity=".78"/>'
                   f'<polygon points="{x+160},{top} {x+80},{top+40} {x+80},{y+40} {x+160},{y}" fill="{c}" opacity=".58"/>')
        for k in range(1, lvl):
            svg.append(f'<polyline points="{x},{y - 26*k} {x+80},{y+40-26*k} {x+160},{y-26*k}" fill="none" stroke="#000" stroke-opacity=".18" stroke-width="2"/>')
        if works:
            svg.append(f'<g stroke="#ffd24a" stroke-width="3" opacity=".95"><line x1="{x+10}" y1="{top-30}" x2="{x+10}" y2="{y}"/><line x1="{x+150}" y1="{top-30}" x2="{x+150}" y2="{y}"/>'
                       f'<line x1="{x+10}" y1="{top-30}" x2="{x+150}" y2="{top-30}"/><line x1="{x+10}" y1="{top}" x2="{x+150}" y2="{top-30}"/></g>')
        dots = "".join(f'<i style="width:12px;height:12px;border-radius:3px;background:{c if k < lvl else "rgba(255,255,255,.18)"}"></i>' for k in range(5))
        extra = (f'<div class="badge" style="background:#ffd24a;color:#111;margin-top:6px">{ic("clock", "#111", 14)}NÍVEL 4 EM 45 D</div>' if works else "")
        ly = y + 52 if name == "MARKETING" else top - (128 if works else 100)
        labels += (f'<div style="position:absolute;left:{x + 10}px;top:{ly}px;width:190px"><div class="row" style="gap:8px">{ic(icon, c, 20)}<b style="font-size:14px">{name}</b></div>'
                   f'<div class="row" style="gap:4px;margin-top:6px">{dots}</div>{extra}</div>')
    svg.append("</svg>")
    sheet = (f'<div class="g" style="right:20px;top:20px;width:330px;height:604px;padding:20px;background:rgba(14,17,24,.97);border:2px solid #5b8cff66">'
             f'<div class="row">{ic("bolt", "#5b8cff", 26)}<b style="font-size:22px">TÚNEL DE VENTO</b></div>'
             f'<div class="row" style="margin-top:22px;justify-content:space-between"><div style="text-align:center"><div class="sm">AGORA</div><div class="big">4</div></div>'
             f'{ic("arrow", "#fff", 30)}<div style="text-align:center"><div class="sm" style="color:{UP}">DEPOIS</div><div class="big" style="color:{UP}">5</div></div></div>'
             f'<div style="margin-top:26px;display:flex;flex-direction:column;gap:12px">'
             + "".join(f'<div class="row" style="height:58px;border-radius:14px;background:rgba(255,255,255,.06);padding:0 14px;justify-content:space-between"><span class="row">{ic(i, "#fff", 22)}<b>{n}</b></span><b style="color:{UP};font-size:20px">{d}</b></div>'
                       for i, n, d in [("clock", "DIAS", "−22% → −28%"), ("up", "GANHO", "+9% → +12%")])
             + f'</div><div class="row" style="margin-top:22px;gap:16px"><span class="row" style="gap:6px;font-weight:900;font-size:18px">{ic("money", SEC["money"], 20)}48 MI</span>'
             f'<span class="row" style="gap:6px;font-weight:900;font-size:18px">{ic("clock", "#a2a9b5", 20)}60 D</span></div>'
             f'<div class="go" style="left:20px;right:20px;bottom:20px;justify-content:center">AMPLIAR</div></div>')
    return shell("hq", "SEDE · FÁBRICA", f"""
<div style="position:absolute;left:0;top:0;width:820px;height:644px">{"".join(svg)}{labels}</div>
{sheet}
{note(40, 560, "Tocar num prédio abre a folha da direita: antes × depois em 2 números, custo e prazo.", 240)}
{note(560, 30, "Obra em andamento = andaime amarelo com a contagem regressiva.", 200)}""")


# ----------------------------------------------------------------------------------------------------------------
# PESSOAL
# ----------------------------------------------------------------------------------------------------------------

def person(x, y, w, h, ini, name, role, rate, col, tier=None, extra="", big=False):
    t = tier or col
    return (f'<div class="g" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:linear-gradient(165deg,{t}40,#12151c 60%);border:2px solid {t}88;padding:14px">'
            f'<div class="av" style="width:{64 if big else 48}px;height:{64 if big else 48}px;background:{col};font-size:{22 if big else 17}px">{ini}</div>'
            f'<div style="position:absolute;right:14px;top:10px;font-size:{50 if big else 36}px;font-weight:900;font-style:italic">{rate}</div>'
            f'<div style="font-size:{19 if big else 15}px;font-weight:900;margin-top:10px;line-height:1.1">{name}</div><div class="sm" style="font-size:12px;margin-top:3px">{role}</div>{extra}</div>')


def pessoal_a() -> str:
    """Escalação: o time como quadro de posições; o mercado é o banco de reservas à direita."""
    slots = [(330, 40, "AA", "ALBON", "PILOTO #23", 79, TC), (570, 40, "CS", "SAINZ", "PILOTO #55", 84, TC),
             (210, 300, "PF", "PAT FRY", "DIRETOR TÉCNICO", 85, "#5a6070"), (450, 300, "AK", "KENYON", "AERODINÂMICA", 80, "#5a6070"),
             (690, 300, "MH", "HARMAN", "PROJETISTA", 82, "#5a6070"), (450, 460, "RC", "CALLOWAY", "PISTA", 77, "#5a6070")]
    lines = '<svg style="position:absolute;left:0;top:0" width="900" height="644"><g stroke="rgba(255,255,255,.14)" stroke-width="3" fill="none">'
    lines += '<path d="M425 210 V270 H305 V300"/><path d="M665 210 V270 H785 V300"/><path d="M545 270 V300"/><path d="M545 440 V460"/></g></svg>'
    cards = "".join(person(x, y, 190, 140 if i > 1 else 170, ini, n, r, v, c, big=i < 2,
                           extra=(f'<div class="bar" style="margin-top:10px"><i style="width:{v}%;background:{SEC["staff"]}"></i></div>' if i > 1 else
                                  f'<div class="badge" style="margin-top:10px;background:rgba(255,255,255,.1)">{ic("cal", "#fff", 13)}ATÉ 2028</div>'))
                    for i, (x, y, ini, n, r, v, c) in enumerate(slots))
    bench = "".join(f'<div class="row" style="height:64px;border-radius:14px;background:rgba(255,255,255,.05);padding:0 12px;gap:12px">'
                    f'<div class="av" style="width:40px;height:40px;background:{c};font-size:14px">{ini}</div><div style="flex:1"><b style="font-size:15px">{n}</b><div class="sm" style="font-size:11px">{t}</div></div>'
                    f'<b style="font-size:24px;font-style:italic">{v}</b></div>'
                    for ini, n, t, v, c in [("OB", "BEARMAN", "HAAS · ATÉ 2027", 85, "#6b6f7a"), ("GB", "BORTOLETO", "AUDI · ATÉ 2027", 81, "#9a3b3b"),
                                            ("JD", "DOOHAN", "LIVRE", 74, "#0093cc"), ("FD", "DRUGOVICH", "LIVRE", 76, "#229971"), ("LL", "LAWSON", "RB · ATÉ 2026", 80, "#6692ff")])
    return shell("staff", "PESSOAL", f"""
<div style="position:absolute;left:0;top:0;width:900px;height:644px">
 <div class="carimg" style="left:330px;top:190px;width:430px;height:110px;opacity:.25"></div>
 {lines}{cards}
</div>
<div class="g" style="right:20px;top:20px;width:300px;height:604px;padding:16px">
 <div class="row" style="justify-content:space-between"><span class="k" style="color:#fff">BANCO · MERCADO</span>{ic("swap", SEC["staff"], 20)}</div>
 <div class="row" style="margin:12px 0;gap:6px">{"".join(f'<div class="btn" style="height:34px;font-size:12px;{"background:#fff;color:#111" if i == 0 else ""}">{t}</div>' for i, t in enumerate(["PILOTOS", "TÉCNICOS"]))}</div>
 <div style="display:flex;flex-direction:column;gap:8px">{bench}</div>
</div>
{note(40, 60, "Arrastar alguém do banco para uma posição = propor contrato (no PC: clicar e depois clicar na vaga).", 250)}
{note(40, 470, "A barra de cada técnico já é o efeito dele no jogo (dias, acerto); tocar mostra o número.", 230)}""")


def pessoal_b() -> str:
    """Grade de cartões: pilotos em cartões grandes com 5 atributos desenhados; técnicos em cartões menores."""
    def drv(x, ini, name, num, rate, attrs):
        bars = "".join(f'<div style="display:grid;grid-template-columns:28px 1fr 34px;gap:8px;align-items:center;height:30px">{ic(i, "#a2a9b5", 18)}'
                       f'<div class="bar"><i style="width:{v}%;background:{SEC["drivers"]}"></i></div><b>{v}</b></div>' for i, v in attrs)
        return (f'<div class="g" style="left:{x}px;top:20px;width:400px;height:400px;background:linear-gradient(170deg,{TC}55,#12151c 50%);padding:22px">'
                f'<div class="row" style="gap:16px"><div class="av" style="width:96px;height:96px;background:{TC};font-size:34px;border:4px solid #fff3">{ini}</div>'
                f'<div><div style="font-size:30px;font-weight:900;line-height:1">{name}</div><div class="sm" style="margin-top:6px">#{num} · ATÉ 2028</div></div>'
                f'<div style="margin-left:auto;font-size:64px;font-weight:900;font-style:italic">{rate}</div></div>'
                f'<div style="margin-top:22px">{bars}</div></div>')
    a1 = [("timer", 81), ("t_slow", 78), ("rain", 76), ("shield", 80), ("tyre", 79)]
    a2 = [("timer", 86), ("t_slow", 84), ("rain", 82), ("shield", 83), ("tyre", 85)]
    techs = "".join(person(20 + i * 288, 438, 272, 188, ini, n, r, v, "#5a6070",
                           extra=f'<div class="badge" style="margin-top:12px;background:{SEC["staff"]}33;color:#e4d4ff">{ic(icon, "#e4d4ff", 14)}{eff}</div>')
                    for i, (ini, n, r, v, icon, eff) in enumerate([("PF", "PAT FRY", "DIRETOR TÉCNICO", 85, "clock", "−6% DIAS"), ("AK", "ADAM KENYON", "AERODINÂMICA", 80, "wind", "+4 ACERTO"),
                                                                   ("MH", "MATT HARMAN", "PROJETISTA", 82, "wrench", "+4 ACERTO"), ("RC", "R. CALLOWAY", "PISTA", 77, "gear", "35% SORTE")]))
    return shell("staff", "PESSOAL", f"""
{drv(20, "AA", "ALBON", 23, 79, a1)}{drv(436, "CS", "SAINZ", 55, 84, a2)}
<div class="g" style="left:852px;top:20px;width:310px;height:400px;padding:22px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:16px;border:2px dashed rgba(255,255,255,.18);background:transparent">
 <div class="ring" style="width:90px;height:90px;background:{SEC["staff"]}26">{ic("swap", SEC["staff"], 40)}</div><b style="font-size:20px">MERCADO</b><span class="sm">142 PILOTOS · 38 TÉCNICOS</span>
</div>
{techs}
{note(250, 370, "Ícones no lugar das palavras: volta rápida, curva lenta, chuva, defesa, pneu (legenda ao tocar/passar o mouse).", 240)}
{note(900, 438, "O efeito real do técnico vira um selo (sem a frase longa de hoje).", 200)}""")


def pessoal_c() -> str:
    """Cartas colecionáveis: nota grande e cor de raridade pela nota; o mercado abre como leque de cartas."""
    tiers = {"ouro": "#f5c542", "prata": "#c9d1dc", "bronze": "#c9804a"}

    def card(x, y, ini, name, role, v, tier, rot=0, w=200, h=280):
        c = tiers[tier]
        return (f'<div class="g" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;transform:rotate({rot}deg);background:linear-gradient(160deg,{c}66,#191c24 45%,#12151c);border:3px solid {c};padding:16px;box-shadow:0 18px 36px rgba(0,0,0,.55)">'
                f'<div style="font-size:58px;font-weight:900;font-style:italic;color:{c};line-height:1">{v}</div><div class="sm" style="color:{c}">{tier.upper()}</div>'
                f'<div class="av" style="width:90px;height:90px;background:{TC if role.startswith("PILOTO") else "#5a6070"};font-size:32px;margin:12px auto 10px;border:3px solid {c}">{ini}</div>'
                f'<div style="text-align:center;font-weight:900;font-size:19px">{name}</div><div class="sm" style="text-align:center;font-size:12px">{role}</div></div>')
    team = (card(30, 30, "CS", "SAINZ", "PILOTO #55", 84, "ouro") + card(250, 30, "AA", "ALBON", "PILOTO #23", 79, "prata")
            + card(30, 330, "PF", "PAT FRY", "DIR. TÉCNICO", 85, "ouro", 0, 150, 260) + card(196, 330, "MH", "HARMAN", "PROJETISTA", 82, "prata", 0, 150, 260)
            + card(362, 330, "AK", "KENYON", "AERO", 80, "prata", 0, 150, 260))
    fan = "".join(card(600 + i * 88, 150 + abs(i - 2) * 22, ini, n, r, v, t, (i - 2) * 6).replace('class="g" style="', f'class="g" style="z-index:{10 - abs(i - 2)};', 1) for i, (ini, n, r, v, t) in
                  enumerate([("JD", "DOOHAN", "PILOTO · LIVRE", 74, "bronze"), ("LL", "LAWSON", "PILOTO · RB", 80, "prata"), ("OB", "BEARMAN", "PILOTO · HAAS", 85, "ouro"),
                             ("GB", "BORTOLETO", "PILOTO · AUDI", 81, "prata"), ("FD", "DRUGOVICH", "PILOTO · LIVRE", 76, "bronze")]))
    return shell("staff", "PESSOAL", f"""
<div style="position:absolute;left:20px;top:6px" class="k">SEU TIME</div>
{team}
<div style="position:absolute;left:560px;top:20px" class="row"><span class="k" style="color:#fff">MERCADO</span>{"".join(f'<div class="btn" style="height:34px;font-size:12px;{"background:#fff;color:#111" if i == 0 else ""}">{t}</div>' for i, t in enumerate(["PILOTOS", "TÉCNICOS", "LIVRES"]))}</div>
<div style="position:absolute;left:0;top:0;right:0;bottom:0;pointer-events:none">{fan}</div>
<div class="go" style="right:20px;bottom:20px">PROPOR CONTRATO {ic("chevron", "#fff", 18)}</div>
<div class="row" style="position:absolute;left:600px;bottom:24px;gap:14px"><div class="btn">{ic("back", "#fff", 16)} ANTERIOR</div><div class="btn">PRÓXIMA</div></div>
{note(760, 60, "A carta do meio cresce; tocar vira a carta: contrato, multa e salário no verso.", 230)}
{note(30, 610, "Cor = faixa da nota (ouro 84+, prata 78–83, bronze até 77): dá para ler o time sem ler nada.", 300)}""")


# ----------------------------------------------------------------------------------------------------------------
# FINANÇAS E PATROCÍNIO
# ----------------------------------------------------------------------------------------------------------------

def money_a() -> str:
    """Carteira: o caixa é a peça central; entradas como 'cheques' empilhados à esquerda, contas a pagar à direita."""
    ins = [(SEC["spons"], "flag", "GRANITO", "+1,6 MI", "POR CORRIDA"), (SEC["spons"], "flag", "BRISA CAFÉ", "+0,35 MI", "POR CORRIDA"),
           (SEC["champ"], "trophy", "PRÊMIO FIM DO ANO", "+? MI", "5º = ~42 MI"), (UP, "target", "BÔNUS EM JOGO", "+9,4 MI", "4 METAS")]
    outs = [("person", "SALÁRIOS", "−0,9 MI", "POR CORRIDA"), ("factory", "OBRA SIMULADOR", "−40 MI", "EM 45 DIAS"), ("wrench", "PEÇAS", "−4,8 MI", "ASSOALHO"), ("pit", "OPERAÇÃO", "−1,2 MI", "POR CORRIDA")]

    def cheque(i, c, icon, n, v, s, x, sign_col):
        return (f'<div class="g" style="left:{x}px;top:{20 + i * 150}px;width:330px;height:136px;padding:16px;background:linear-gradient(120deg,{c}26,#12151c 65%);border-left:0">'
                f'<div class="row">{ic(icon, c, 22)}<b style="font-size:16px">{n}</b></div><div class="mid" style="margin-top:16px;color:{sign_col}">{v}</div><div class="sm" style="margin-top:4px">{s}</div></div>')
    left = "".join(cheque(i, c, icon, n, v, s, 20, UP) for i, (c, icon, n, v, s) in enumerate(ins))
    right = "".join(cheque(i, "#ff8a80", icon, n, v, s, 832, DOWN) for i, (icon, n, v, s) in enumerate(outs))
    return shell("money", "CAIXA", f"""
{left}{right}
<div class="g" style="left:366px;top:20px;width:450px;height:604px;padding:24px;display:flex;flex-direction:column;align-items:center;background:radial-gradient(circle at 50% 30%,{SEC["money"]}30,#12151c 65%)">
 <span class="k">EM CAIXA</span><div style="font-size:72px;font-weight:900;font-style:italic;margin-top:10px">74 MI</div>
 <div style="margin-top:22px">{ring(62, SEC["money"], 190, "14")}</div><b style="margin-top:12px;font-size:18px">CORRIDAS DE FÔLEGO</b>
 <div style="width:100%;margin-top:26px"><div class="row" style="justify-content:space-between"><span class="k">TETO DE GASTOS</span><b>31 / 150</b></div>
  <div class="bar" style="height:16px;margin-top:8px;border-radius:8px"><i style="width:21%;background:#c084fc"></i></div></div>
 <div class="btn" style="margin-top:22px;width:100%;justify-content:center;height:52px">{ic("money", SEC["money"], 18)}PEDIR DINHEIRO</div>
</div>
{note(650, 260, "Fôlego = quantas corridas o caixa aguenta no ritmo atual (a pergunta que o jogador faz de verdade).", 170)}""")


def money_b() -> str:
    """Pista de metas: a temporada é uma pista; metas dos patrocinadores são placas ao longo dela; o teto é um tanque."""
    pts = [(80, 300), (230, 170), (420, 150), (560, 260), (700, 330), (860, 220), (1000, 150), (1100, 300)]
    path = "M" + " L".join(f"{x} {y}" for x, y in pts)
    goals = [(230, 170, "BRISA CAFÉ", "8 NOS PONTOS", "0/8", SEC["spons"], False), (560, 260, "ATLAS", "TOP 9", "5º ✓", UP, True),
             (860, 220, "PAMPA", "TOP 9", "5º ✓", UP, True), (1000, 150, "BRISA CAFÉ", "TOP 9", "5º ✓", UP, True)]
    flags = "".join(f'<circle cx="{x}" cy="{y}" r="16" fill="{c}"/>' for x, y, _, _, _, c, _ in goals)
    labels = "".join(f'<div style="position:absolute;left:{x - 80}px;top:{y - 104}px;width:160px;text-align:center"><b style="font-size:14px">{n}</b><div class="sm" style="font-size:11px">{g}</div>'
                     f'<div class="badge" style="margin-top:4px;background:{c};color:#111">{v}</div></div>' for x, y, n, g, v, c, ok in goals)
    me = f'<div style="position:absolute;left:{80 - 22}px;top:{300 - 22}px;width:44px;height:44px;border-radius:50%;background:{TC};border:4px solid #fff;display:grid;place-items:center;font-weight:900;font-size:13px">RD1</div>'
    slots = "".join(f'<div class="g" style="position:relative;width:268px;height:150px;padding:16px;{"border:2px dashed " + SEC["spons"] + ";background:transparent" if n is None else ""}">'
                    + (f'<div class="row" style="flex-direction:column;justify-content:center;height:100%;gap:8px">{ic("plus", SEC["spons"], 30)}<b>{p}</b><span class="sm">3 OFERTAS</span></div>' if n is None else
                       f'<div class="row">{ic("flag", SEC["spons"], 20)}<b style="font-size:17px">{n}</b></div><div class="sm" style="margin-top:4px">{p}</div><div class="mid" style="margin-top:18px">{v}</div><div class="sm">POR CORRIDA</div>')
                    + '</div>' for p, n, v in [("PRINCIPAL", "GRANITO", "1,6 MI"), ("BICO", "BRISA CAFÉ", "0,35 MI"), ("HALO", None, ""), ("ASA DIANTEIRA", "ATLAS", "0,35 MI")])
    return shell("spons", "PATROCÍNIOS", f"""
<div class="g" style="left:20px;top:20px;width:1142px;height:420px">
 <div style="position:absolute;left:22px;top:18px" class="k">METAS NA TEMPORADA</div>
 <svg width="1142" height="420" style="position:absolute;left:0;top:0"><path d="{path}" stroke="#2a2f3a" stroke-width="26" fill="none" stroke-linejoin="round" stroke-linecap="round"/>
 <path d="{path}" stroke="#fff" stroke-width="2" stroke-dasharray="10 12" fill="none" opacity=".35"/>{flags}</svg>{labels}{me}
 <div style="position:absolute;right:22px;bottom:18px" class="row"><b style="font-size:26px;color:{UP}">+9,4 MI</b><span class="sm">EM BÔNUS AINDA EM JOGO</span></div>
</div>
<div style="position:absolute;left:20px;top:458px;display:flex;gap:23px">{slots}</div>
{note(140, 330, "O carro anda pela pista a cada GP; meta cumprida acende verde, meta perdida apaga.", 230)}
{note(600, 420, "Vaga livre pisca: tocar mostra as 3 ofertas lado a lado.", 200)}""")


def money_c() -> str:
    """Linha do tempo: projeção do caixa até o fim do ano, com marcos tocáveis (pagamentos, obras, prêmio)."""
    xs = [i * 47 for i in range(24)]
    v, vals = 74.0, []
    for i in range(24):  # caixa projetado: −1,2 MI por corrida + os marcos abaixo
        v += {4: -40, 9: 11, 14: -6, 23: 42}.get(i, 0) - (1.2 if i else 0)
        vals.append(v)
    ys = [380 - val * 3.2 for val in vals]
    pts = " ".join(f"{60 + x},{y:.0f}" for x, y in zip(xs, ys))
    area = f"60,380 {pts} {60 + xs[-1]},380"
    low = 380 - 20 * 3.2
    marks = [(4, "factory", "OBRA −40 MI", DOWN), (9, "flag", "BÔNUS TOP 9", UP), (14, "wrench", "PEÇAS −6 MI", DOWN), (23, "trophy", "PRÊMIO ~42 MI", UP)]
    m = "".join(f'<line x1="{60 + xs[i]}" y1="40" x2="{60 + xs[i]}" y2="380" stroke="{c}" stroke-dasharray="4 6" opacity=".7"/>' for i, _, _, c in marks)
    ml = "".join(f'<div class="badge" style="position:absolute;left:{min(60 + xs[i] - 60, 960)}px;top:{12 + (k % 2) * 34}px;background:{c};color:#111">{ic(icon, "#111", 14)}{t}</div>' for k, (i, icon, t, c) in enumerate(marks))
    tiles = "".join(f'<div class="g" style="position:relative;flex:1;height:170px;padding:18px"><div class="row">{ic(i, c, 22)}<span class="k" style="color:#fff">{t}</span></div>'
                    f'<div class="big" style="margin-top:18px;color:{c}">{v}</div><div class="sm" style="margin-top:6px">{s}</div></div>'
                    for i, c, t, v, s in [("up", UP, "ENTRA NO ANO", "+86 MI", "PATROCÍNIO + BÔNUS + PRÊMIO"), ("arrow", DOWN, "SAI NO ANO", "−107 MI", "SALÁRIOS, PEÇAS, OBRAS"),
                                          ("lock", "#c084fc", "TETO", "21%", "31 DE 150 MI"), ("money", SEC["money"], "FIM DO ANO", f"{vals[-1]:.0f} MI", "SE NADA MUDAR")])
    return shell("money", "CAIXA", f"""
<div class="g" style="left:20px;top:20px;width:1142px;height:420px">
 <svg width="1142" height="420" style="position:absolute;left:0;top:0"><defs><linearGradient id="ga" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{SEC["money"]}" stop-opacity=".45"/><stop offset="1" stop-color="{SEC["money"]}" stop-opacity="0"/></linearGradient></defs>
 <polygon points="{area}" fill="url(#ga)"/><polyline points="{pts}" fill="none" stroke="{SEC["money"]}" stroke-width="4"/>{m}
 <circle cx="60" cy="{ys[0]:.0f}" r="10" fill="#fff"/><line x1="60" y1="{low:.0f}" x2="1140" y2="{low:.0f}" stroke="#ff8a80" stroke-width="2" stroke-dasharray="2 6"/></svg>{ml}
 <div style="position:absolute;left:80px;top:{ys[0] - 60:.0f}px"><div class="mid">74 MI</div><div class="sm">HOJE</div></div>
 <div class="sm" style="position:absolute;left:80px;top:{low + 6:.0f}px;color:#ff8a80">ABAIXO DE 20 MI: SEM DINHEIRO PARA OBRAS</div>
 <div class="badge" style="position:absolute;left:{60 + xs[19] - 70}px;top:{ys[19] + 14:.0f}px;background:#ff8a80;color:#111">{ic("bell", "#111", 14)}APERTO NA RD 18–23</div>
 <div style="position:absolute;left:60px;right:20px;bottom:14px;display:flex;justify-content:space-between" class="sm"><span>RD 1</span><span>RD 8</span><span>RD 16</span><span>RD 24</span></div>
</div>
<div style="position:absolute;left:20px;top:456px;right:20px;display:flex;gap:16px">{tiles}</div>
{note(560, 60, "Arrastar o dedo/mouse pela linha mostra o caixa em cada rodada; um projeto novo redesenha a curva antes de confirmar.", 250)}""")


def main() -> None:
    sections = [
        ("home", "SEDE / PAINEL", "A tela que abre a campanha: o que decidir agora e como está cada área.",
         [("A", "PÔSTERES", "cada área é uma imagem grande com um número e um aviso", sede_a()),
          ("B", "PIT WALL", "o próximo GP domina; 3 medidores com o alerta de cada área", sede_b()),
          ("C", "FILA DE DECISÕES", "as pendências viram cartas para resolver uma a uma", sede_c())]),
        ("car", "CARRO E FÁBRICA", "Ver como o carro está, onde melhorar e o que cada obra rende.",
         [("A", "PLACAS DE BOX", "3 números enormes + o carro de cima como menu das peças", carro_a()),
          ("B", "ANTES × DEPOIS", "escolher a peça mostra o ganho no carro e nas barras antes de confirmar", carro_b()),
          ("C", "FÁBRICA ISOMÉTRICA", "as 4 estruturas como prédios: altura = nível, andaime = obra", carro_c())]),
        ("staff", "PESSOAL E PILOTOS", "Quem está no time, quanto rende e quem contratar.",
         [("A", "ESCALAÇÃO", "o time como quadro de posições; o mercado é o banco de reservas", pessoal_a()),
          ("B", "CARTÕES COM ATRIBUTOS", "pilotos grandes com os atributos desenhados; técnicos com o efeito em selo", pessoal_b()),
          ("C", "CARTAS COLECIONÁVEIS", "nota grande e cor de faixa; o mercado abre em leque", pessoal_c())]),
        ("money", "FINANÇAS E PATROCÍNIO", "Quanto dinheiro tem, para quanto tempo dá e o que os patrocinadores pedem.",
         [("A", "CARTEIRA", "o caixa no centro, entradas e contas como cheques (tocar abre o detalhe); fôlego em corridas", money_a()),
          ("B", "PISTA DE METAS", "as metas dos patrocinadores como placas ao longo da temporada", money_b()),
          ("C", "LINHA DO TEMPO", "a projeção do caixa até o fim do ano, com os marcos tocáveis", money_c())]),
    ]
    html = [f'<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=1312">'
            f'<title>Campanha Visual v44</title><link href="https://fonts.googleapis.com/css2?family=Kanit:ital,wght@0,700;0,800;0,900;1,900&display=swap" rel="stylesheet">'
            f'<style>{CSS.replace("CAR", CAR)}</style></head><body>',
            '<h1>V44 · CAMPANHA COM MENOS TEXTO</h1>',
            '<div class="lead">Evolução da Garagem (mesmas cores de seção, vidro escuro, Kanit e botão de canto cortado). Três opções por área: '
            'escolha uma letra por área (dá para misturar, ex.: Sede A + Carro B + Fábrica do Carro C). As notas amarelas explicam a interação no jogo; '
            'no PC tudo funciona com mouse e teclado (Esc = voltar). Ícones, carro, emblemas e arte da pista são do próprio jogo; marcas de patrocínio são fictícias.</div>']
    for sec, title, desc, opts in sections:
        html.append(f'<h2>{ic({"home": "home", "car": "car", "staff": "person", "money": "money"}[sec], SEC[sec] if sec != "home" else "#fff", 24)}{title}</h2>'
                    f'<div class="lead" style="margin-bottom:0">{desc}</div>')
        for letter, name, why, frame in opts:
            html.append(f'<div class="opt"><b>{letter}</b><span>{name}</span><em>{why}</em></div>{frame}')
    html.append("</body></html>")
    import re
    doc = "\n".join(html)
    # vidro dos cartões opaco por baixo do degradê (cartas empilhadas não podem deixar ver o que está atrás)
    doc = re.sub(r'(class="g" style="[^"]*?background:linear-gradient\([^;"]*\))', r'\1,#0e1118', doc)
    OUT.write_text(doc, encoding="utf-8")
    print(OUT, f"{OUT.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
