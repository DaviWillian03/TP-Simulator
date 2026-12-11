"""V46 · Menus com imagens: o carro 3D do jogo nos menus (pedido de 2026-12-11, comparando com o vídeo do Motorsport
Manager: "deixar o jogo pelo menos perto desse nível de qualidade"; o usuário escolheu começar pelos menus com imagens).
As imagens do carro são renders do CarModel3D do próprio jogo (gerado em código, cores da equipe, sem logos).
Três telas: Carreiras (slots), Início da campanha e Equipe (vitrine 3D). Rostos aparecem como iniciais aqui; no APK pessoal
entram as fotos locais do usuário.
Uso: python design/mockups/build_v46.py  → design/mockups/v46-menus-imagens.html"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from build_v44 import CSS, SEC, b64, ic  # noqa: E402  (mesma moldura e peças da v44)

HERE = pathlib.Path(__file__).parent
GAME = HERE.parent.parent / "game" / "assets"
OUT = HERE / "v46-menus-imagens.html"
CAR = {t: b64(HERE / "img/v46" / f"car3d_{t}.png", "image/png") for t in
       ["williams", "mercedes", "ferrari", "mclaren", "redbull", "astonmartin"]}
EMB = {t: b64(GAME / "emblems" / f"{t}.svg", "image/svg+xml") for t in ["williams", "mercedes", "ferrari", "mclaren"]}
TRACK = b64(GAME / "tracks" / "montreal.jpg", "image/jpeg")
TC = {"williams": "#1347F5", "mercedes": "#27F4D2", "ferrari": "#E8002D", "mclaren": "#FF8000"}

CSS46 = """
.car3d{position:absolute;background-size:contain;background-repeat:no-repeat;background-position:center;filter:drop-shadow(0 18px 14px rgba(0,0,0,.55))}
.slot{position:absolute;top:96px;width:372px;height:590px;border-radius:22px;overflow:hidden;border:1px solid rgba(255,255,255,.1);background:#0e1118}
.slot .hero{position:absolute;left:0;right:0;top:0;height:250px}
.slot .hero:after{content:"";position:absolute;inset:0;background:repeating-linear-gradient(115deg,rgba(255,255,255,.05) 0 2px,transparent 2px 22px)}
.av{width:54px;height:54px;border-radius:50%;display:grid;place-items:center;font-weight:900;font-size:18px;border:3px solid #0e1118}
.kv{display:flex;gap:8px}
.kv div{flex:1;background:rgba(255,255,255,.06);border-radius:12px;padding:8px 10px}
.kv b{display:block;font-size:22px;font-weight:900;line-height:1}
.kv small{color:#8f98a7;font-weight:900;font-size:11px;letter-spacing:1.5px}
.tile{position:absolute;border-radius:18px;overflow:hidden;border:1px solid rgba(255,255,255,.08)}
.tile .lbl{position:absolute;left:16px;top:14px;display:flex;align-items:center;gap:8px;font-weight:900;font-size:16px}
.tile .lbl i.sq{width:28px;height:28px;border-radius:8px;display:grid;place-items:center}
.pin{position:absolute;display:flex;align-items:center;gap:8px;z-index:4}
.pin .dot{width:16px;height:16px;border-radius:50%;border:3px solid #fff;box-shadow:0 0 0 6px rgba(255,255,255,.15)}
.pin .card{background:rgba(10,12,16,.9);border:1px solid rgba(255,255,255,.14);border-radius:12px;padding:6px 12px;font-weight:900}
.pin .card small{display:block;color:#8f98a7;font-size:11px;letter-spacing:1.5px}
"""


def top(title: str, sec: str = "home") -> str:
    rail = "".join(f'<div class="{"on" if n == title else ""}">{ic(i, SEC[s] if n != title else "#fff", 20)}{n}</div>'
                   for i, n, s in [("home", "INÍCIO", "home"), ("trophy", "TABELA", "champ"), ("users", "PILOTOS", "drivers"),
                                   ("car", "CARRO", "car"), ("hq", "SEDE", "hq"), ("cal", "AGENDA", "cal"),
                                   ("person", "PESSOAL", "staff"), ("money", "CAIXA", "money")])
    return (f'<div class="top"><span class="rb">{ic("home", "#fff", 22)}</span>'
            f'<span class="emb"><img src="{EMB["williams"]}"></span><div class="ttl"><small>WILLIAMS · QUI, 21 MAI</small><div>{title}</div></div>'
            f'<span style="margin-left:auto" class="pill">{ic("money", "#F5C542", 20)} 140 MI</span>'
            f'<span class="cont">CONTINUAR ›</span></div><div class="rail">{rail}</div>')


def avatar(initials: str, color: str, size: int = 54, left: int = 0) -> str:
    return (f'<span class="av" style="width:{size}px;height:{size}px;background:{color};margin-left:{left}px;'
            f'color:{"#111" if color in ("#27F4D2", "#FF8000") else "#fff"}">{initials}</span>')


# --- 1 · Carreiras (slots) -------------------------------------------------------------------------
def slot_card(x: int, team: str, mode: str, title: str, drivers: list, stats: list, saved: str, names: str = "") -> str:
    c = TC[team]
    avs = "".join(avatar(i, c, 54, -14 if k else 0) for k, i in enumerate(drivers))
    kv = "".join(f'<div><b>{v}</b><small>{k}</small></div>' for k, v in stats)
    return f"""<div class="slot" style="left:{x}px">
 <div class="hero" style="background:linear-gradient(135deg,{c},{c}55 60%,#0e1118)"></div>
 <div style="position:absolute;left:18px;top:16px;display:flex;align-items:center;gap:10px;z-index:2">
  <span class="emb" style="width:44px;height:44px"><img src="{EMB[team]}"></span>
  <div><div class="k" style="color:rgba(255,255,255,.8)">{mode}</div><div style="font-size:24px;font-weight:900;line-height:1">{title}</div></div></div>
 <div class="car3d" style="left:8px;right:8px;top:92px;height:170px;background-image:url({CAR[team]})"></div>
 <div style="position:absolute;left:18px;right:18px;top:282px;display:flex;align-items:center;gap:12px">
  <div style="display:flex">{avs}</div>
  <div><div class="k">PILOTOS</div><div style="font-weight:900;font-size:16px">{names}</div></div></div>
 <div class="kv" style="position:absolute;left:18px;right:18px;top:356px">{kv}</div>
 <div class="sm" style="position:absolute;left:18px;top:444px">{ic("clock", "#8f98a7", 14)} SALVO {saved}</div>
 <div style="position:absolute;left:18px;right:18px;bottom:18px;display:flex;gap:10px">
  <span class="go" style="position:static;flex:1;justify-content:center">CONTINUAR ›</span>
  <span class="btn" style="width:56px;height:56px;justify-content:center;padding:0">{ic("trash", "#fff", 20)}</span></div>
</div>"""


def frame_slots() -> str:
    empty = f"""<div class="slot" style="left:880px;border-style:dashed;background:#0b0d12">
 <div class="car3d" style="left:-10px;right:-10px;top:150px;height:150px;background-image:url({CAR["mclaren"]});filter:grayscale(1) brightness(.6) opacity(.22)"></div>
 <div style="position:absolute;left:0;right:0;top:330px;text-align:center">
  <span class="rb" style="display:inline-grid;width:60px;height:60px">{ic("plus", "#fff", 26)}</span>
  <div style="font-size:24px;font-weight:900;margin-top:10px">NOVA CARREIRA</div>
  <div class="sm" style="margin-top:4px">CAMPANHA · MUNDIAL · GRANDE PRÊMIO</div></div></div>"""
    return f"""<div class="f" style="background:radial-gradient(ellipse at 50% 0%,#1d2533,#090a0d 70%)">
<div style="position:absolute;left:28px;top:24px;display:flex;align-items:center;gap:14px"><span class="rb">‹</span>
 <div class="ttl"><small>3 ESPAÇOS</small><div>CARREIRAS</div></div></div>
{slot_card(40, "williams", "CAMPANHA · F1 2026", "WILLIAMS", ["AA", "CS"], [("POSIÇÃO", "3º"), ("RODADA", "6/23"), ("CAIXA", "140 MI")], "HOJE, 22:52", "ALBON · SAINZ")}
{slot_card(460, "ferrari", "MUNDIAL F1 2026", "FERRARI", ["CL", "LH"], [("POSIÇÃO", "1º"), ("RODADA", "11/24"), ("PONTOS", "212")], "ONTEM, 19:10", "LECLERC · HAMILTON")}
{empty}
<div class="note" style="left:470px;top:20px">Cada carreira mostra o carro 3D da equipe no ângulo de vitrine, os pilotos e os 3 números que importam.</div>
<div class="note" style="left:900px;top:630px">Espaço vazio mostra a silhueta do carro: tocar abre a escolha do modo.</div>
</div>"""


# --- 2 · Início da campanha ------------------------------------------------------------------------
def frame_hub() -> str:
    return f"""<div class="f" style="background:#0b0d12">{top("INÍCIO")}<div class="c">
 <div class="tile" style="left:14px;top:14px;width:560px;height:300px;background:url({TRACK}) center/cover">
  <div style="position:absolute;inset:0;background:linear-gradient(0deg,rgba(0,0,0,.75),transparent 60%)"></div>
  <div class="lbl"><i class="sq" style="background:#E10600">{ic("flag", "#fff", 16)}</i>PRÓXIMO GP</div>
  <div style="position:absolute;left:18px;bottom:16px"><div class="big">CANADÁ</div><div class="sm" style="color:#fff">24 MAI · 30% CHUVA · SPRINT</div></div></div>
 <div class="tile" style="left:586px;top:14px;width:596px;height:300px;background:radial-gradient(ellipse at 55% 75%,#FF8A1F44,#141821 65%)">
  <div class="lbl"><i class="sq" style="background:#FF8A1F">{ic("car", "#111", 16)}</i>CARRO</div>
  <div class="car3d" style="left:30px;right:10px;top:40px;height:200px;background-image:url({CAR["williams"]})"></div>
  <div style="position:absolute;left:18px;bottom:14px;display:flex;align-items:baseline;gap:12px"><span class="big">84</span>
   <span class="sm">5º DO GRID · +2 NA ÚLTIMA PEÇA</span></div>
  <span class="badge" style="position:absolute;right:16px;bottom:16px;background:#FF8A1F;color:#111">{ic("wrench", "#111", 14)} 2 PEÇAS NA FÁBRICA</span></div>
 <div class="tile" style="left:14px;top:326px;width:380px;height:300px;background:linear-gradient(160deg,#1347F566,#141821 70%)">
  <div class="lbl"><i class="sq" style="background:#4C8DFF">{ic("users", "#fff", 16)}</i>PILOTOS</div>
  <div style="position:absolute;left:24px;top:70px;display:flex;gap:18px">
   <div style="text-align:center">{avatar("AA", "#1347F5", 110)}<div style="font-weight:900;margin-top:8px">ALBON</div><div class="sm">P8 · 24 PTS</div></div>
   <div style="text-align:center">{avatar("CS", "#1347F5", 110)}<div style="font-weight:900;margin-top:8px">SAINZ</div><div class="sm">P6 · 31 PTS</div></div></div></div>
 <div class="tile" style="left:406px;top:326px;width:380px;height:300px;background:#141821">
  <div class="lbl"><i class="sq" style="background:#E10600">{ic("trophy", "#fff", 16)}</i>CAMPEONATO</div>
  <div style="position:absolute;left:18px;right:18px;top:64px">
   {"".join(f'<div class="row" style="height:42px;border-bottom:1px solid rgba(255,255,255,.06)"><span style="width:22px;color:#8f98a7;font-weight:900">{p}</span><span class="emb" style="width:28px;height:28px;border-radius:7px"><img src="{EMB[t]}" style="width:22px;height:22px"></span><span style="font-weight:900;flex:1">{n}</span><span style="font-weight:900">{pts}</span></div>' for p, t, n, pts in [(1, "mclaren", "MCLAREN", 121), (2, "mercedes", "MERCEDES", 98), (3, "williams", "WILLIAMS", 55), (4, "ferrari", "FERRARI", 51)])}
  </div></div>
 <div class="tile" style="left:798px;top:326px;width:384px;height:300px;background:linear-gradient(160deg,#2FD38A33,#141821 70%)">
  <div class="lbl"><i class="sq" style="background:#2FD38A">{ic("hq", "#111", 16)}</i>SEDE</div>
  <div style="position:absolute;left:18px;bottom:16px"><div class="big">3 / 5</div><div class="sm">TÚNEL DE VENTO PRONTO EM 4 DIAS</div></div></div>
</div>
<div class="note" style="left:760px;top:96px">O carro do bloco CARRO é o 3D da equipe (muda de cor com a pintura e mostra a peça nova).</div>
<div class="note" style="left:110px;top:420px">Pilotos em destaque: foto grande (no seu APK) com posição e pontos.</div>
</div>"""


# --- 3 · Equipe (vitrine 3D) -----------------------------------------------------------------------
def frame_team() -> str:
    pins = [(1020, 300, "AERODINÂMICA", "92", "#4C8DFF"), (640, 170, "CHASSI", "90", "#2FD38A"),
            (380, 190, "MOTOR", "90", "#FF8A1F"), (200, 440, "CONFIABILIDADE", "86", "#F5C542")]
    pin_html = "".join(f'<div class="pin" style="left:{x}px;top:{y}px"><span class="dot" style="background:{c}"></span>'
                       f'<span class="card"><small>{n}</small><span style="font-size:22px">{v}</span></span></div>' for x, y, n, v, c in pins)
    return f"""<div class="f" style="background:radial-gradient(ellipse at 55% 60%,#24324a,#090a0d 70%)">{top("CARRO")}<div class="c">
 <div style="position:absolute;left:170px;right:110px;top:410px;height:120px;border-radius:50%;background:radial-gradient(ellipse,rgba(19,71,245,.45),transparent 70%)"></div>
 <div style="position:absolute;left:250px;right:190px;top:440px;height:40px;border-radius:50%;border:2px solid rgba(255,255,255,.12)"></div>
 <div class="car3d" style="left:150px;right:90px;top:150px;height:330px;background-image:url({CAR["williams"]})"></div>
 {pin_html}
 <div class="g" style="left:18px;top:18px;width:300px;padding:14px 16px"><div class="k">WILLIAMS FW48</div>
  <div style="display:flex;align-items:baseline;gap:10px"><span class="big">84</span><span class="sm">5º DO GRID</span></div></div>
 <div style="position:absolute;left:18px;bottom:18px;display:flex;gap:10px">
  <span class="btn">{ic("undo", "#fff", 18)} GIRAR</span><span class="btn">{ic("expand", "#fff", 18)} ZOOM</span><span class="btn">PINTURA</span></div>
 <span class="go" style="right:18px;bottom:18px">PEÇAS ›</span>
</div>
<div class="note" style="left:860px;top:14px">Arrastar gira o carro (mouse ou dedo); ← → no teclado. Tocar num ponto abre a área do carro.</div>
<div class="note" style="left:110px;top:600px">Mesma vitrine na escolha de equipe e na criação da equipe (a pintura nova aparece no 3D).</div>
</div>"""


def main() -> None:
    html = [f'<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=1312">'
            f'<title>Menus com imagens v46</title><link href="https://fonts.googleapis.com/css2?family=Kanit:ital,wght@0,700;0,800;0,900;1,900&display=swap" rel="stylesheet">'
            f'<style>{CSS.replace("url(CAR)", "none")}{CSS46}</style></head><body>',
            '<h1>V46 · MENUS COM IMAGENS (CARRO 3D)</h1>',
            '<div class="lead">O carro destas imagens é o modelo 3D gerado pelo próprio jogo (cores de cada equipe, sem logos). '
            'Nos menus ele aparece em vitrine, e na tela Carro dá para girá-lo. Rostos aqui são iniciais; no seu APK entram as fotos.</div>']
    for letter, name, why, frame in [
        ("1", "CARREIRAS", "os 3 espaços de save como cartões de carreira, com o carro 3D", frame_slots()),
        ("2", "INÍCIO DA CAMPANHA", "blocos com imagem grande: pista, carro 3D, pilotos, campeonato e sede", frame_hub()),
        ("3", "CARRO (VITRINE 3D)", "o carro gira no palco com os números das áreas presos nas peças", frame_team())]:
        html.append(f'<div class="opt"><b>{letter}</b><span>{name}</span><em>{why}</em></div>{frame}')
    html.append("</body></html>")
    OUT.write_text("\n".join(html), encoding="utf-8")
    print(OUT, f"{OUT.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
