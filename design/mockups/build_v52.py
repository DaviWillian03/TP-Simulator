"""Mockup v52 — regras de 1986 na tela: combustível no cartão do piloto, campeonato com descarte e pneu de classificação.

Pedido de 2026-12-18 (temporada 1986, escolhas do usuário): combustível com barra e pane seca, pneu de corrida + pneu de
classificação, classificação em sessão única, pontos 9-6-4-3-2-1 com só os 11 melhores resultados, sem safety car.
Uso: python design/mockups/build_v52.py <captura_da_corrida.png>  (gera v52-1986-regras.html nesta pasta)
A captura entra como fundo (a pista e a tabela de tempos reais do jogo); por cima, só as peças novas.
Sem fotos: avatares com iniciais na cor da equipe.
"""
import base64
import io
import pathlib
import sys

from PIL import Image

HERE = pathlib.Path(__file__).parent
ORANGE = "#E8402A"  # McLaren 1986 (vermelho-laranja Marlboro)
WHITE2 = "#F4F4F4"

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
.f{width:1280px;height:720px;position:relative;overflow:hidden;border-radius:8px;flex:none;background:#0c182b center/cover no-repeat}
.cap{color:#8f98a7;font-size:12px;font-weight:800;letter-spacing:3px}
.av{border-radius:50%;display:grid;place-items:center;font-weight:900;flex:none}
.card{position:absolute;left:12px;width:236px;height:294px;border-radius:20px;background:rgb(58,46,40);
  box-shadow:inset 5px 0 0 #E8402A;padding:14px 14px 12px 18px;display:flex;flex-direction:column;gap:8px}
.lbl{font-size:12px;font-weight:900;color:#cfd4dc;letter-spacing:.5px}
.sm{font-size:12px;font-weight:800;color:#a2a9b5}
.bar{flex:none;height:10px;border-radius:5px;background:rgba(255,255,255,.12);position:relative;overflow:visible}
.bar i{position:absolute;left:0;top:0;bottom:0;border-radius:5px}
.tick{position:absolute;top:-4px;width:3px;height:18px;border-radius:2px;background:#fff}
.btns{display:flex;gap:8px;margin-top:auto}
.btns div{flex:1;height:44px;border-radius:12px;display:grid;place-items:center;font-weight:900}
.glass{position:absolute;background:rgba(10,20,38,.9);border:1px solid rgba(255,255,255,.08);border-radius:22px}
.trow{display:grid;grid-template-columns:34px 170px repeat(16,38px) 92px;align-items:center;height:34px;font-weight:800;font-size:14px}
.trow > *{text-align:center}
.trow .n{text-align:left;font-weight:900}
.cell{height:26px;margin:0 3px;border-radius:7px;display:grid;place-items:center;font-size:13px;font-weight:900}
.drop{opacity:.42;text-decoration:line-through}
.chip{height:34px;border-radius:17px;padding:0 14px;display:inline-flex;align-items:center;gap:8px;font-weight:900;font-size:14px}
.ty{display:inline-grid;place-items:center;border-radius:50%;border:4px solid;background:#1a1d24;color:#fff;font-weight:900}
"""


def bg_uri(path: str) -> str:
    im = Image.open(path).convert("RGB").resize((1280, 720))
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=80)
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode()


def card_top(name, pos, num, flag):
    return f"""<div style="display:flex;gap:10px;align-items:center">
<div class="av" style="width:46px;height:46px;background:{ORANGE};color:#fff;font-size:17px">{''.join(p[0] for p in name.split())}</div>
<div><div style="font-size:20px;font-weight:900;line-height:1">{name.split()[-1]} <span style="font-size:14px">{flag}</span></div>
<div style="font-size:18px;font-weight:900;color:{ORANGE}">P{pos} <span class="sm">#{num}</span></div></div></div>"""


def car_diagram():
    return f"""<div style="flex:none;height:84px;border-radius:12px;background:rgba(0,0,0,.18);display:flex;align-items:center;gap:12px;padding:0 12px">
<div style="width:28px;height:70px;border-radius:8px;background:{ORANGE};opacity:.85"></div>
<b class="ty" style="width:28px;height:28px;border-color:#F2F2F2;font-size:12px">C</b>
<div class="bar" style="flex:1"><i style="width:30%;background:#F5C400"></i></div><b style="font-size:15px">30%</b></div>"""


def buttons():
    return f'<div class="btns"><div style="background:rgba(255,255,255,.08)">◎</div><div style="background:{ORANGE}">BOX</div></div>'


def fuel_a(level, need, verdict, good):
    col = "#7fe0b1" if good else "#ff8a80"
    return f"""<div style="display:flex;align-items:center;gap:8px"><span class="lbl">⛽ Combustível</span>
<span style="margin-left:auto;font-size:13px;font-weight:900;color:{col}">{verdict}</span></div>
<div class="bar"><i style="width:{level * 100:.0f}%;background:{col}"></i><span class="tick" style="left:{need * 100:.0f}%"></span></div>"""


def fuel_b(laps_left, laps_race, good):
    col = "#7fe0b1" if good else "#ff8a80"
    pct = min(1.0, laps_left / laps_race)
    return f"""<div style="display:flex;align-items:center;gap:12px">
<div style="width:58px;height:58px;border-radius:50%;background:conic-gradient({col} {pct * 360:.0f}deg,rgba(255,255,255,.12) 0);display:grid;place-items:center">
<div style="width:44px;height:44px;border-radius:50%;background:rgb(52,40,34);display:grid;place-items:center;font-size:18px">⛽</div></div>
<div><div class="lbl">Tanque dá para</div><div style="font-size:22px;font-weight:900;line-height:1;color:{col}">{str(round(laps_left, 1)).replace('.', ',')} voltas</div>
<div class="sm">faltam {laps_race} voltas</div></div></div>"""


def ritmo(txt):
    return f"""<div style="display:flex;align-items:center;gap:8px"><span class="lbl">{txt}</span>
<span style="margin-left:auto;font-size:14px">◔</span></div><div class="bar" style="height:6px"><i style="width:45%;background:#7fe0b1"></i></div>"""


def frame_cards(bg, variant):
    if variant == "a":
        c1 = card_top("Alain Prost", 2, 1, "🇫🇷") + ritmo("Ritmo normal") + fuel_a(0.46, 0.43, "SOBRA 0,6 V", True) + car_diagram() + buttons()
        c2 = card_top("Keke Rosberg", 4, 2, "🇫🇮") + ritmo("Agressivo") + fuel_a(0.41, 0.47, "FALTA 1,2 V", False) + car_diagram() + buttons()
    else:
        c1 = card_top("Alain Prost", 2, 1, "🇫🇷") + ritmo("Ritmo normal") + fuel_b(12.6, 12, True) + car_diagram() + buttons()
        c2 = card_top("Keke Rosberg", 4, 2, "🇫🇮") + ritmo("Agressivo") + fuel_b(10.8, 12, False) + car_diagram() + buttons()
    radio = """<div class="glass" style="left:322px;top:506px;width:606px;height:200px;background:#f3f4f6;color:#11141a;padding:16px 20px">
<div class="cap" style="color:#5a6270">Rádio · Rosberg</div>
<div style="font-size:19px;font-weight:900;margin-top:8px;line-height:1.3">“O computador diz que não chego no fim. Aliviar o turbo?”</div>
<div style="display:flex;gap:8px;margin-top:14px"><div style="flex:1;height:44px;border-radius:10px;background:#11141a;color:#fff;display:grid;place-items:center;font-weight:900">Conservador até o fim</div>
<div style="flex:1;height:44px;border-radius:10px;background:#e3e6ea;display:grid;place-items:center;font-weight:900">Seguir atacando</div></div>
<div class="sm" style="margin-top:10px;color:#5a6270">Sem resposta em 2 voltas, o piloto decide sozinho</div></div>"""
    return f"""<div class="f" style="background-image:url({bg})"><div class="card" style="top:78px">{c1}</div>
<div class="card" style="top:382px">{c2}</div>{radio}</div>"""


# Campeonato de 1986 (tabela real, primeiros 6): resultado por GP; '(n)' = descartado (só os 11 melhores contam)
TABLE = [
    ("Alain Prost", "#E8402A", "Ret 3 1 1 (6) 2 3 2 3 (6) Ret 1 DSQ 2 2 1", "72", "74"),
    ("Nigel Mansell", "#1F3F8F", "Ret 2 Ret 4 1 1 5 1 1 3 3 Ret 2 1 (5) Ret", "70", "72"),
    ("Nelson Piquet", "#1F3F8F", "1 Ret 2 7 Ret 3 Ret 3 2 1 1 Ret 1 3 4 2", "69", ""),
    ("Ayrton Senna", "#151515", "2 1 Ret 3 2 5 1 Ret Ret 2 2 Ret Ret 4 3 Ret", "55", ""),
    ("Stefan Johansson", "#C1000B", "Ret Ret 4 10 3 Ret Ret Ret Ret 11 4 3 3 6 12 3", "23", ""),
    ("Keke Rosberg", "#E8402A", "Ret 4 5 2 Ret 4 Ret 4 Ret 5 Ret 9 4 Ret Ret Ret", "22", ""),
]
GPS = "BRA ESP SMR MON BEL CAN DET FRA GBR GER HUN AUT ITA POR MEX AUS".split()
CELL = {"1": "#F5C542", "2": "#C0C6D0", "3": "#C98A4B"}


def frame_table():
    head = '<div class="trow cap" style="height:28px"><span></span><span class="n">Piloto</span>' + "".join(f"<span>{g}</span>" for g in GPS) + "<span>Pts</span></div>"
    rows = []
    for i, (name, col, res, pts, total) in enumerate(TABLE):
        cells = []
        for r in res.split():
            dropped = r.startswith("(")
            v = r.strip("()")
            bgc = CELL.get(v, "rgba(127,224,177,.22)" if v.isdigit() and int(v) <= 6 else "rgba(255,255,255,.06)")
            ink = "#11141a" if v in CELL else "#eef0f3"
            cells.append(f'<span class="cell{" drop" if dropped else ""}" style="background:{bgc};color:{ink}">{v}</span>')
        tot = f'<span class="sm"> ({total})</span>' if total else ""
        rows.append(f'<div class="trow"><span style="font-weight:900;color:#a8b0bd">{i + 1}</span><span class="n">'
                    f'<i style="display:inline-block;width:5px;height:18px;border-radius:3px;background:{col};margin-right:8px;vertical-align:middle"></i>{name}</span>'
                    + "".join(cells) + f'<span style="font-size:18px;font-weight:900">{pts}{tot}</span></div>')
    note = """<div style="position:absolute;left:34px;bottom:26px;right:34px;display:flex;gap:10px;align-items:center">
<span class="chip" style="background:rgba(255,255,255,.08)">9-6-4-3-2-1</span>
<span class="chip" style="background:rgba(255,255,255,.08)">Contam os 11 melhores resultados</span>
<span class="sm" style="text-transform:none">riscado = resultado descartado · entre parênteses = total somando tudo</span></div>"""
    return f"""<div class="f" style="background:radial-gradient(ellipse at 30% 10%,#1d3a63 0,#0c182b 55%,#08111f 100%)">
<div style="position:absolute;left:34px;top:24px"><div class="cap">Mundial 1986 · depois do GP da Austrália</div>
<div style="font-size:30px;font-weight:900">Pilotos</div></div>
<div class="glass" style="left:24px;top:96px;right:24px;height:300px;padding:14px 16px">{head}{''.join(rows)}</div>{note}
<div class="glass" style="left:24px;top:416px;width:600px;height:200px;padding:18px 22px">
<div class="cap">Classificação · sessão única</div>
<div style="display:flex;gap:18px;align-items:center;margin-top:18px">
<b class="ty" style="width:58px;height:58px;border-color:#B84CF0;font-size:22px">Q</b>
<div><div style="font-size:20px;font-weight:900">Pneu de classificação</div>
<div class="sm" style="text-transform:none;font-size:14px;line-height:1.4">Muito rápido por 1 volta lançada, acaba na 2ª.<br>2 jogos por carro; não vale na corrida.</div></div></div></div>
<div class="glass" style="left:644px;top:416px;right:24px;height:200px;padding:18px 22px">
<div class="cap">Corrida</div>
<div style="display:flex;gap:18px;align-items:center;margin-top:18px">
<b class="ty" style="width:58px;height:58px;border-color:#F2F2F2;font-size:22px">C</b>
<div><div style="font-size:20px;font-weight:900">Pneu de corrida + chuva</div>
<div class="sm" style="text-transform:none;font-size:14px;line-height:1.4">Um composto seco; parar é opcional (muitos iam até o fim).<br>Sem safety car: amarela no trecho, vermelha em acidente grave.</div></div></div></div></div>"""


def main(shot: str) -> None:
    bg = bg_uri(shot)
    html = f"""<!doctype html><html lang="pt-br"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Regras 1986 v52</title><link href="https://fonts.googleapis.com/css2?family=Kanit:wght@700;800;900&display=swap" rel="stylesheet">
<style>{CSS}</style></head><body>
<h1>v52 · regras de 1986 na tela</h1>
<p class="lead">Combustível (195 litros, sem reabastecer) no lugar da barra do KERS/DRS de 2012. A pista, a tabela e o rádio do fundo
são de uma captura real; as peças novas estão por cima. O piloto e a IA gastam conforme o Ritmo das missões; se o tanque acaba, o
carro para. Escolha A ou B para o cartão.</p>
<h2>Cartão do piloto</h2>
<div class="opt"><b>A</b><span>Barra + marca do necessário</span><em>a barra é o que sobra no tanque; a marca branca é o que ainda falta gastar no ritmo atual. Texto: SOBRA / FALTA em voltas.</em></div>
{frame_cards(bg, "a")}
<div class="opt"><b>B</b><span>Anel do tanque em voltas</span><em>anel cheio = chega com folga; o número diz para quantas voltas o tanque dá no ritmo atual, ao lado das voltas que faltam.</em></div>
{frame_cards(bg, "b")}
<h2>Campeonato e pneus</h2>
<div class="opt"><b>C</b><span>Tabela com descarte + pneus de 1986</span><em>pontos da época; resultado descartado aparece riscado e o total geral entre parênteses (como 72 (74) do Prost).</em></div>
{frame_table()}
</body></html>"""
    (HERE / "v52-1986-regras.html").write_text(html, encoding="utf-8")
    print("ok")


if __name__ == "__main__":
    main(sys.argv[1])
