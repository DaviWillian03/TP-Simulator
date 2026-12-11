"""V48 · Cenas animadas (pedido de 2026-12-11, olhando o vídeo do Motorsport Manager): as 3 escolhidas pelo usuário,
em quadros-chave (o que a tela mostra em cada momento da animação).
1 · Abertura da sessão: a pista 3D (o mapa real do jogo, recortado como uma ilha) girando entre nuvens + título.
2 · Carregamento com o carro 3D no estúdio, câmera passeando.
3 · Carro entrando nos menus: na escolha de equipe o carro 3D chega deslizando, para e gira; trocar de equipe troca o carro.
Imagens: render do próprio jogo (pista de Montreal vista de cima, CarModel3D em vários ângulos), em azul-noite (v47).
Uso: python design/mockups/build_v48.py  → design/mockups/v48-cenas-animadas.html"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from build_v44 import CSS, b64, ic  # noqa: E402

HERE = pathlib.Path(__file__).parent
IMG = HERE / "img/v48"
GAME = HERE.parent.parent / "game" / "assets"
OUT = HERE / "v48-cenas-animadas.html"
ISLS = {k: b64(IMG / f"island_{k}.png", "image/png") for k in "abc"}
CAR = {k: b64(IMG / f"car_{k}.png", "image/png") for k in ["williams_0", "williams_40", "williams_130", "ferrari_0", "mclaren_0"]}
TS = b64(IMG / "ts_base.jpg", "image/jpeg")
EMB = b64(GAME / "emblems" / "williams.svg", "image/svg+xml")
NAVY = "#0c182b"

CSS48 = """
.t{position:absolute;right:18px;top:16px;z-index:9;background:#ffd24a;color:#111;font-weight:900;border-radius:10px;padding:6px 12px;font-size:16px}
.sky{position:absolute;inset:0;background:radial-gradient(ellipse at 50% 40%,#21406b,#0c182b 70%)}
.cloud{position:absolute;border-radius:50%;background:radial-gradient(ellipse,rgba(255,255,255,.95),rgba(235,242,250,.75) 45%,rgba(220,232,245,0) 70%);filter:blur(6px)}
.stage3d{position:absolute;inset:0;perspective:1500px;display:grid;place-items:center}
.isl{position:relative;transform-style:preserve-3d}
.isl .top{position:absolute;inset:0;background-size:cover;box-shadow:0 0 0 1px rgba(255,255,255,.1)}
.isl .s1,.isl .s2{position:absolute;background:linear-gradient(#6b4a2c,#3b2716 60%,#1d140c)}
.isl .s1{left:0;right:0;bottom:0;height:46px;transform-origin:bottom;transform:rotateX(-90deg) translateY(46px)}
.isl .s2{top:0;bottom:0;right:0;width:46px;transform-origin:right;transform:rotateY(90deg) translateX(46px)}
.title{position:absolute;font-weight:900;font-style:italic;letter-spacing:.5px;text-shadow:0 4px 18px rgba(0,0,0,.5)}
.flagbar{display:inline-block;width:46px;height:30px;border-radius:5px;background:linear-gradient(90deg,#d52b1e 25%,#fff 25% 75%,#d52b1e 75%);vertical-align:middle;margin-right:14px}
.chipw{display:inline-flex;align-items:center;gap:8px;background:rgba(10,20,38,.85);border:1px solid rgba(255,255,255,.14);border-radius:14px;padding:8px 14px;font-weight:900;font-size:16px}
.studio{position:absolute;inset:0;background:radial-gradient(ellipse at 50% 30%,#22406a,#0c182b 62%,#081221)}
.floor{position:absolute;left:0;right:0;bottom:0;height:300px;background:linear-gradient(#10203a,#081221);border-top:1px solid rgba(255,255,255,.06)}
.spot{position:absolute;left:50%;top:-80px;width:900px;height:760px;transform:translateX(-50%);background:radial-gradient(ellipse at 50% 0%,rgba(190,215,255,.22),transparent 65%);clip-path:polygon(38% 0,62% 0,100% 100%,0 100%)}
.car{position:absolute;background-size:contain;background-repeat:no-repeat;background-position:center}
.refl{transform:scaleY(-1);opacity:.16;-webkit-mask-image:linear-gradient(transparent 40%,#000);mask-image:linear-gradient(transparent 40%,#000)}
.bar{position:absolute;left:300px;right:300px;bottom:70px;height:8px;border-radius:4px;background:rgba(255,255,255,.12)}
.bar i{display:block;height:100%;border-radius:4px;background:#e10600}
.streak{position:absolute;height:3px;border-radius:2px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.7))}
.path{position:absolute;border-top:2px dashed rgba(255,210,74,.8)}
"""


def cloud(x, y, w, h, o=1.0):
    return f'<div class="cloud" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;opacity:{o}"></div>'


def island(name, cx, cy, w):
    """Ilha (render da pista do jogo recortado em bloco com perspectiva: tools em img/v48/island_*.png)."""
    return (f'<div style="position:absolute;left:{cx - w // 2}px;top:{cy}px;width:{w}px;height:{w}px;background:url({ISLS[name]}) center top/contain no-repeat;'
            f'filter:drop-shadow(0 30px 40px rgba(0,0,0,.45))"></div>')


def frame(t, body, note="", note_xy=(30, 640)):
    n = f'<div class="note" style="left:{note_xy[0]}px;top:{note_xy[1]}px;width:520px">{note}</div>' if note else ""
    return f'<div class="f" style="background:{NAVY}"><span class="t">{t}</span>{body}{n}</div>'


# --- 1 · abertura da sessão --------------------------------------------------------------------
def opening():
    f1 = frame("0,0 s", '<div class="sky"></div>' + island('a', 640, 250, 260)
               + cloud(-200, -100, 900, 600) + cloud(500, 200, 1000, 600) + cloud(200, -200, 800, 500, .9) + cloud(-100, 380, 800, 500),
               "Entra pelas nuvens: a câmera desce e as nuvens se abrem (0,8 s).")
    f2 = frame("1,2 s", '<div class="sky"></div>' + island('b', 700, 30, 640)
               + cloud(-380, -60, 620, 380, .85) + cloud(980, 380, 620, 380, .85) + cloud(900, -140, 520, 300, .6)
               + '<div class="title" style="left:70px;top:520px;font-size:58px"><span class="flagbar"></span>GP DO CANADÁ</div>'
               + '<div class="k" style="position:absolute;left:132px;top:600px;color:#cfd4dc">CIRCUITO GILLES VILLENEUVE · MONTREAL</div>',
               "A ilha é o mapa real da pista (o mesmo 3D da corrida), girando devagar; o título entra da esquerda.", (720, 640))
    f3 = frame("2,5 s", '<div class="sky"></div>' + island('c', 640, 20, 760)
               + cloud(-420, 420, 640, 380, .7) + cloud(1000, -120, 600, 360, .7)
               + '<div class="title" style="left:0;right:0;top:250px;text-align:center;font-size:120px">CORRIDA</div>'
               + '<div style="position:absolute;left:0;right:0;top:400px;display:flex;justify-content:center;gap:10px">'
               + f'<span class="chipw">{ic("flag", "#fff", 18)} 70 VOLTAS</span><span class="chipw">{ic("rain", "#7fa7d6", 18)} 30% CHUVA</span>'
               + f'<span class="chipw">{ic("sun", "#F5C542", 18)} 18°C</span></div>'
               + '<div class="sm" style="position:absolute;left:0;right:0;bottom:30px;text-align:center;color:#cfd4dc">TOQUE (OU ESC) PARA PULAR</div>',
               "Nome da sessão no meio (TREINO 1, CLASSIFICAÇÃO, SPRINT, CORRIDA) e o essencial; em 3 s abre a tela da sessão.", (30, 470))
    return [f1, f2, f3]


# --- 2 · carregamento ---------------------------------------------------------------------------
def loading():
    def scene(car, cx, cw, ch, cy, prog, tip, t, note, nxy):
        return frame(t, f'<div class="studio"></div><div class="floor"></div><div class="spot"></div>'
                     f'<div class="car" style="left:{cx}px;width:{cw}px;top:{cy}px;height:{ch}px;background-image:url({car})"></div>'
                     f'<div class="car refl" style="left:{cx}px;width:{cw}px;top:{cy + ch - 26}px;height:{ch}px;background-image:url({car})"></div>'
                     f'<div style="position:absolute;left:30px;top:26px;display:flex;align-items:center;gap:12px"><span class="emb"><img src="{EMB}"></span>'
                     f'<div class="ttl"><small>CARREGANDO</small><div>GP DO CANADÁ</div></div></div>'
                     f'<div class="bar"><i style="width:{prog}%"></i></div>'
                     f'<div class="sm" style="position:absolute;left:300px;right:300px;bottom:36px;text-align:center;color:#cfd4dc">{tip}</div>',
                     note, nxy)
    return [scene(CAR["williams_40"], 180, 920, 300, 230, 35, "DICA · PNEU FRIO NA SAÍDA DO BOX PERDE ATÉ 2 S NA PRIMEIRA VOLTA", "0 s",
                  "Carro da SUA equipe no estúdio (pintura atual), reflexo no chão e luz de cima.", (30, 110)),
            scene(CAR["williams_0"], 120, 1040, 340, 210, 80, "DICA · TOQUE NO CARTÃO DO PILOTO PARA A CÂMERA SEGUIR O CARRO DELE", "4 s",
                  "A câmera dá a volta no carro devagar enquanto carrega (uma volta a cada ~10 s).", (30, 110))]


# --- 3 · carro entrando nos menus ------------------------------------------------------------
def entering():
    base = f'<div style="position:absolute;inset:0;background:url({TS}) center/cover"></div>'
    streaks = "".join(f'<div class="streak" style="left:{x}px;top:{y}px;width:{w}px"></div>' for x, y, w in
                      [(860, 420, 300), (900, 470, 260), (880, 520, 340), (950, 445, 200)])
    f1 = frame("0,0 s", base + streaks
               + f'<div class="car" style="left:640px;width:620px;top:360px;height:200px;background-image:url({CAR["ferrari_0"]});filter:blur(3px)"></div>',
               "Ao abrir: o carro 3D chega pela direita, rápido, com rastro.", (360, 560))
    f2 = frame("0,5 s", base
               + f'<div class="car" style="left:330px;width:620px;top:350px;height:210px;background-image:url({CAR["ferrari_0"]})"></div>'
               + f'<div class="car refl" style="left:330px;width:620px;top:530px;height:210px;background-image:url({CAR["ferrari_0"]})"></div>',
               "Freia no centro (leve balanço da suspensão) e começa a girar devagar; arrastar gira à mão.", (360, 570))
    f3 = frame("troca", base.replace("center/cover", "center/cover;filter:hue-rotate(35deg) saturate(1.2)")
               + f'<div class="car" style="left:-160px;width:560px;top:370px;height:190px;background-image:url({CAR["ferrari_0"]});filter:blur(4px);opacity:.7"></div>'
               + f'<div class="car" style="left:640px;width:600px;top:355px;height:205px;background-image:url({CAR["mclaren_0"]})"></div>'
               + '<div class="path" style="left:420px;top:470px;width:200px"></div>',
               "Tocar noutra equipe: o carro atual sai pela esquerda, o novo entra pela direita e a cor do fundo passa para a da equipe.", (360, 570))
    return [f1, f2, f3]


def main():
    html = [f'<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=1312">'
            f'<title>Cenas animadas v48</title><link href="https://fonts.googleapis.com/css2?family=Kanit:ital,wght@0,700;0,800;0,900;1,900&display=swap" rel="stylesheet">'
            f'<style>{CSS.replace("url(CAR)", "none")}{CSS48}</style></head><body>', '<h1>V48 · CENAS ANIMADAS</h1>',
            '<div class="lead">Quadros-chave das 3 animações escolhidas (o selo amarelo é o tempo). Tudo pulável com toque ou Esc, '
            'e desligável em Configurações (para quem quer ir direto).</div>']
    for letter, name, why, frames in [("1", "ABERTURA DA SESSÃO", "antes de cada treino, classificação, sprint e corrida", opening()),
                                      ("2", "CARREGAMENTO COM O CARRO", "enquanto o GP carrega", loading()),
                                      ("3", "CARRO ENTRANDO NOS MENUS", "escolha de equipe e vitrine do carro", entering())]:
        html.append(f'<div class="opt"><b>{letter}</b><span>{name}</span><em>{why}</em></div>' + "".join(frames))
    html.append("</body></html>")
    OUT.write_text("\n".join(html), encoding="utf-8")
    print(OUT, f"{OUT.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
