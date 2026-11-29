"""V43 · Corrida Caótica, Imprensa (manchetes + duelo de companheiros) e Retrospectiva com premiação (escolhas do
usuário em 2026-11-29). Imprensa e retrospectiva valem para a Campanha e o Campeonato Mundial.
Quadros: 1 Corrida Caótica — escolha da variante e dos eventos; 2 Corrida Caótica — roleta e cartas durante a corrida;
3 Manchetes depois do GP + duelo dos companheiros; 4 Retrospectiva do ano; 5 Cerimônia de premiação.
Marcas, troféus e manchetes são do jogo (sem logos oficiais). Uso: python design/mockups/build_v43.py"""
import pathlib

HERE = pathlib.Path(__file__).parent
TC = "#1347F5"  # Williams

CSS = """
*{box-sizing:border-box;margin:0;padding:0}
body{background:#07080b;font-family:Kanit,system-ui,sans-serif;color:#fff;text-transform:uppercase;padding:24px;display:flex;flex-direction:column;gap:28px;align-items:center}
.cap{color:#8f98a7;font-weight:800;letter-spacing:2px;font-size:13px;align-self:flex-start;margin-left:calc(50% - 640px)}
.f{width:1280px;height:720px;position:relative;overflow:hidden;border-radius:6px;background:radial-gradient(circle at 30% 20%,#2a1640,#0b0d12 60%)}
.f.track{background:linear-gradient(160deg,#304a2c,#1d2b1b 40%,#141a14)}
.f.news{background:radial-gradient(circle at 70% 10%,#1d2a44,#0b0d12 65%)}
.f.gold{background:radial-gradient(circle at 50% 0%,#4a3a12,#0b0d12 65%)}
.g{position:absolute;background:rgba(12,15,22,.8);border:1px solid rgba(255,255,255,.08);border-radius:18px;padding:16px}
.k{color:#a2a9b5;font-weight:900;letter-spacing:2px;font-size:12px;margin-bottom:10px}
.t{font-size:22px;font-weight:900}
.h1{position:absolute;left:40px;top:28px;font-size:34px;font-weight:900;font-style:italic}
.sub{position:absolute;left:42px;top:76px;color:#a2a9b5;font-weight:800;font-size:14px;letter-spacing:1px}
.tile{position:absolute;width:262px;height:150px;border-radius:18px;background:rgba(255,255,255,.06);padding:16px}
.tile.on{background:#fff;color:#111}
.tile small{display:block;color:#8f98a7;font-size:12px;font-weight:800;margin-top:8px;text-transform:none;line-height:1.4}
.tile.on small{color:#4b5260}
.ev{display:flex;align-items:center;gap:12px;height:44px;border-radius:12px;background:rgba(255,255,255,.05);padding:0 12px;margin-bottom:6px;font-weight:900;font-size:14px}
.ev i{font-style:normal;width:28px;height:28px;border-radius:8px;display:grid;place-items:center;font-size:16px}
.ev .sw{margin-left:auto;width:44px;height:24px;border-radius:12px;background:#7fe0b1;position:relative}
.ev .sw:after{content:"";position:absolute;right:3px;top:3px;width:18px;height:18px;border-radius:50%;background:#111}
.ev .sw.off{background:rgba(255,255,255,.15)}.ev .sw.off:after{left:3px;right:auto;background:#666}
.go{position:absolute;height:56px;padding:0 26px;border-radius:12px;background:#e10600;display:flex;align-items:center;font-weight:900;font-size:19px;clip-path:polygon(0 0,93% 0,100% 25%,100% 100%,0 100%)}
.ghost{position:absolute;height:48px;padding:0 18px;border-radius:12px;background:rgba(255,255,255,.1);display:flex;align-items:center;font-weight:900;font-size:15px}
.note{position:absolute;background:#ffd24a;color:#111;font-weight:900;font-size:11px;border-radius:8px;padding:4px 8px;text-transform:none;max-width:260px;z-index:5}
.row{display:flex;justify-content:space-between;align-items:center;font-weight:900;font-size:15px}
.mute{color:#a2a9b5}.up{color:#7fe0b1}.dn{color:#ff7a6b}
.tw{position:absolute;left:24px;top:110px;width:300px}
.tr{display:flex;align-items:center;gap:10px;height:32px;font-weight:900;font-size:14px}
.tr b{width:22px;text-align:right;color:#a2a9b5}
.tr i{width:6px;height:20px;border-radius:2px}
.wheel{position:absolute;left:390px;top:18px;width:500px;height:92px;border-radius:20px;background:rgba(10,10,14,.9);border:2px solid #ffd24a;overflow:hidden}
.strip{position:absolute;top:14px;left:-60px;display:flex;gap:10px}
.strip div{width:150px;height:62px;border-radius:12px;background:rgba(255,255,255,.07);display:grid;place-items:center;font-weight:900;font-size:13px;text-align:center;padding:0 6px}
.strip div.on{background:#ffd24a;color:#111;transform:scale(1.06)}
.ptr{position:absolute;left:246px;top:0;width:8px;height:92px;background:#ffd24a;clip-path:polygon(0 0,100% 0,50% 18%,50% 82%,100% 100%,0 100%)}
.banner{position:absolute;left:390px;top:120px;width:500px;height:46px;border-radius:12px;background:#ffd24a;color:#111;display:flex;align-items:center;justify-content:center;font-weight:900;font-size:17px}
.card{position:absolute;bottom:22px;width:170px;height:230px;border-radius:18px;padding:14px;background:linear-gradient(160deg,#5b2a8c,#2a1640);border:2px solid rgba(255,255,255,.25);box-shadow:0 12px 30px rgba(0,0,0,.5)}
.card .ic{font-size:40px;margin:10px 0}
.card .n{font-weight:900;font-size:18px}
.card small{display:block;color:#d8cfe6;font-size:12px;font-weight:800;text-transform:none;margin-top:8px;line-height:1.35}
.card.blue{background:linear-gradient(160deg,#1f4f9c,#12234a)}.card.red{background:linear-gradient(160deg,#9c2a1f,#4a1612)}
.pill{display:inline-block;padding:4px 10px;border-radius:8px;font-size:11px;font-weight:900;letter-spacing:1px}
.head{position:absolute;border-radius:18px;padding:18px;background:rgba(12,15,22,.85);border:1px solid rgba(255,255,255,.08)}
.head .m{font-size:26px;font-weight:900;font-style:italic;line-height:1.05;margin:10px 0 8px}
.head .s{color:#a2a9b5;font-size:13px;font-weight:800;text-transform:none;line-height:1.4}
.duel{display:flex;align-items:center;gap:10px;margin:10px 0;font-weight:900}
.duel .bar{flex:1;height:14px;border-radius:7px;background:#3a3f4a;position:relative;overflow:hidden}
.duel .bar i{position:absolute;left:0;top:0;bottom:0}
.av{width:56px;height:56px;border-radius:50%;background:#1d2230;border:3px solid;display:grid;place-items:center;font-weight:900}
.stat{position:absolute;border-radius:16px;padding:14px;background:rgba(255,255,255,.06)}
.stat .v{font-size:30px;font-weight:900;font-style:italic}
.pod{position:absolute;bottom:120px;width:200px;border-radius:14px 14px 0 0;display:flex;flex-direction:column;align-items:center;justify-content:flex-start;padding-top:14px;font-weight:900}
.trophy{position:absolute;left:590px;top:96px;width:100px;height:120px}
"""

TEAMS = [("MERCEDES", "#00a19b"), ("FERRARI", "#e8392e"), ("MCLAREN", "#ff8000"), ("RED BULL", "#3671c6"), ("WILLIAMS", TC),
         ("ALPINE", "#0093cc"), ("ASTON MARTIN", "#229971"), ("RACING BULLS", "#6692ff")]


def frame_setup():
    tiles = [("CAOS TOTAL", "Todos os eventos e cartas. Roleta a cada 4 voltas.", True), ("SÓ CHUVA", "Tempestades e pneus na roleta; nada de inverter pista.", False),
             ("TUDO INVERTIDO", "Pista invertida e grid embaralhado mais vezes.", False), ("PERSONALIZADA", "Você liga e desliga cada evento ao lado.", False)]
    t = "".join(f'<div class="tile{" on" if on else ""}" style="left:{40 + (i % 2) * 278}px;top:{120 + (i // 2) * 166}px"><div class="t">{n}</div><small>{d}</small></div>' for i, (n, d, on) in enumerate(tiles))
    evs = [("🔄", "#ffd24a", "PISTA INVERTIDA", True), ("⛈", "#5c93ea", "TEMPESTADE NUM SETOR", True), ("🛞", "#e8392e", "ROLETA DE PNEUS", True),
           ("💨", "#7fe0b1", "VÁCUO GIGANTE", True), ("⛔", "#ff7a6b", "PIT LANE FECHADO", True), ("🔀", "#c084fc", "GRID EMBARALHADO", True),
           ("🦘", "#f5c542", "INVASÃO DE PISTA (ANIMAIS DA REGIÃO)", True), ("✖2", "#ffd24a", "VOLTA DE PONTOS EM DOBRO", False), ("⇄", "#a2a9b5", "TROCA DE PILOTOS", True)]
    ev = "".join(f'<div class="ev"><i style="background:{c}33;color:{c}">{ic}</i>{n}<span class="sw{"" if on else " off"}"></span></div>' for ic, c, n, on in evs)
    return f"""<div class="f"><div class="h1">CORRIDA CAÓTICA</div><div class="sub">ROLETA DO CAOS · INTERLAGOS · 15 VOLTAS · WILLIAMS</div>
{t}
<div class="g" style="left:620px;top:110px;width:620px;height:510px"><div class="k">EVENTOS DA ROLETA</div>{ev}</div>
<div class="g" style="left:40px;top:460px;width:540px;height:150px"><div class="k">CARTAS DE CAOS</div>
<div class="row"><span>COMEÇA COM</span><span>3 CARTAS</span></div><div class="row" style="margin-top:8px"><span>GANHA MAIS</span><span class="mute">A CADA ULTRAPASSAGEM E 5 VOLTAS</span></div>
<div class="row" style="margin-top:8px"><span>A IA TAMBÉM USA</span><span class="up">SIM</span></div></div>
<div class="ghost" style="left:40px;bottom:30px">‹ VOLTAR</div><div class="ghost" style="left:170px;bottom:30px">PISTA · VOLTAS · EQUIPE</div>
<div class="go" style="right:40px;bottom:26px">LARGAR NO CAOS ›</div>
<span class="note" style="left:330px;top:96px">variantes prontas + personalizada (P8 aprovado)</span>
<span class="note" style="left:900px;top:84px">liga/desliga cada evento; os animais mudam por pista (capivara em Interlagos, canguru em Melbourne…)</span></div>"""


def frame_race():
    rows = "".join(f'<div class="tr"><b>{i + 1}</b><i style="background:{c}"></i>{n}<span style="margin-left:auto" class="mute">{"+%.1f" % (i * 1.7) if i else "LÍDER"}</span></div>' for i, (n, c) in enumerate(TEAMS))
    strip = "".join(f'<div class="{"on" if n == "PIT LANE FECHADO" else ""}">{n}</div>' for n in ["VÁCUO GIGANTE", "ROLETA DE PNEUS", "PIT LANE FECHADO", "TEMPESTADE NUM SETOR", "GRID EMBARALHADO"])
    cards = [("🛢", "ÓLEO NA PISTA", "Deixa uma mancha na curva que você escolher: quem passar perde tempo.", ""), ("🛡", "ESCUDO", "Seu piloto ignora o próximo evento ruim.", "blue"),
             ("⚡", "TURBO DE BATERIA", "Bateria cheia na hora, por 1 volta.", "red")]
    c = "".join(f'<div class="card {cl}" style="left:{720 + i * 186}px;transform:rotate({(i - 1) * 4}deg)"><div class="k" style="color:#fff;opacity:.7">CARTA</div><div class="ic">{ic}</div><div class="n">{n}</div><small>{d}</small></div>' for i, (ic, n, d, cl) in enumerate(cards))
    return f"""<div class="f track">
<div class="g tw" style="padding:12px"><div class="k">VOLTA 7/15</div>{rows}</div>
<div class="wheel"><div class="strip">{strip}</div><div class="ptr"></div></div>
<div class="banner">⛔ PIT LANE FECHADO NA VOLTA 8 · POR 3 VOLTAS</div>
<div style="position:absolute;left:380px;top:250px;width:300px;height:220px;border:10px solid #3a3a3a;border-radius:120px;opacity:.85"></div>
<div style="position:absolute;left:560px;top:250px;width:44px;height:16px;background:#2a2014;border-radius:8px;box-shadow:0 0 0 4px rgba(0,0,0,.4)"></div>
{c}
<div class="g" style="left:24px;bottom:22px;width:300px;height:110px"><div class="k">ATIVO AGORA</div><div class="row"><span>💨 VÁCUO GIGANTE</span><span class="mute">2 VOLTAS</span></div>
<div class="row" style="margin-top:8px"><span>🛢 ÓLEO · CURVA DO S</span><span class="dn">HAAS USOU</span></div></div>
<span class="note" style="left:900px;top:30px">a roleta gira sem pausar; o evento sorteado avisa 1 volta antes</span>
<span class="note" style="left:470px;top:340px">pista 3D ao vivo, como na corrida normal (aqui só o contorno)</span>
<span class="note" style="left:720px;top:430px">toque (ou clique) numa carta para usar; teclas 1, 2, 3 no PC</span></div>"""


def frame_news():
    heads = [("BRIGA PELO TÍTULO", "#e8392e", "LECLERC VENCE E CORTA A DIFERENÇA PARA 6 PONTOS", "Com Norris em 4º, a disputa chega aberta às três últimas etapas."),
             ("SURPRESA", "#7fe0b1", "ALBON LEVA A WILLIAMS AO PÓDIO EM INTERLAGOS", "Primeiro pódio da equipe no ano, largando do 11º lugar com uma parada a menos."),
             ("TOQUE", "#ffd24a", "VERSTAPPEN E RUSSELL SE TOCAM NA S DO SENNA", "Os comissários não puniram ninguém; Russell perdeu a asa e terminou em 14º.")]
    h = "".join(f'<div class="head" style="left:40px;top:{110 + i * 150}px;width:690px;height:136px"><span class="pill" style="background:{c};color:#111">{tag}</span><div class="m">{m}</div><div class="s">{s}</div></div>' for i, (tag, c, m, s) in enumerate(heads))
    return f"""<div class="f news"><div class="h1">DEPOIS DO GP · SÃO PAULO</div><div class="sub">MANCHETES DO PADDOCK · RODADA 21 DE 23</div>
{h}
<div class="g" style="left:750px;top:110px;width:490px;height:436px"><div class="k">DUELO DE COMPANHEIROS · WILLIAMS</div>
<div class="row" style="margin:6px 0 14px"><div style="display:flex;align-items:center;gap:10px"><div class="av" style="border-color:{TC}">ALB</div>ALBON</div><div style="display:flex;align-items:center;gap:10px">SAINZ<div class="av" style="border-color:{TC}">SAI</div></div></div>
<div class="k" style="margin:0">CLASSIFICAÇÃO</div><div class="duel"><span>12</span><div class="bar"><i style="width:57%;background:{TC}"></i></div><span>9</span></div>
<div class="k" style="margin:0">CORRIDA (TERMINOU À FRENTE)</div><div class="duel"><span>10</span><div class="bar"><i style="width:48%;background:{TC}"></i></div><span>11</span></div>
<div class="k" style="margin:0">PONTOS</div><div class="duel"><span>64</span><div class="bar"><i style="width:55%;background:{TC}"></i></div><span>52</span></div>
<div class="k" style="margin:0">MÉDIA NA CLASSIFICAÇÃO</div><div class="duel"><span>−0,084 s</span><div class="bar"><i style="width:60%;background:{TC}"></i></div><span>+0,084 s</span></div>
<div class="mute" style="font-size:12px;font-weight:800;margin-top:12px;text-transform:none">Toque em outra equipe para ver o duelo dela.</div></div>
<div class="ghost" style="left:750px;top:562px">TODAS AS EQUIPES ›</div>
<div class="go" style="right:40px;bottom:26px">CONTINUAR ›</div>
<span class="note" style="left:420px;top:90px">3 manchetes geradas pelo que aconteceu (briga de título, surpresa, toque, abandono, virada…)</span>
<span class="note" style="left:990px;top:600px">igual na Campanha e no Campeonato Mundial</span></div>"""


def frame_retro():
    stats = [("MAIOR VIRADA", "NORRIS", "18º → 2º NO GP DA HUNGRIA", "#ff8000"), ("MELHOR CORRIDA", "GP DO JAPÃO", "7 trocas de liderança e chuva no fim", "#5c93ea"),
             ("MAIS VITÓRIAS", "LECLERC · 8", "e 11 poles", "#e8392e"), ("ESTREANTE DO ANO", "LINDBLAD", "4 vezes nos pontos", "#6692ff")]
    s = "".join(f'<div class="stat" style="left:{40 + (i % 2) * 300}px;top:{120 + (i // 2) * 150}px;width:284px;height:136px"><div class="k" style="color:{c}">{k}</div><div class="v">{v}</div><div class="mute" style="font-size:12px;font-weight:800;text-transform:none;margin-top:6px">{d}</div></div>' for i, (k, v, d, c) in enumerate(stats))
    teams = "".join(f'<div class="row" style="height:40px;border-bottom:1px solid rgba(255,255,255,.06)"><span style="display:flex;gap:10px;align-items:center"><i style="width:6px;height:22px;border-radius:2px;background:{c}"></i>{n}</span><span class="mute" style="font-size:12px">{d}</span></div>'
                    for (n, c), d in zip(TEAMS, ["Campeã de construtores", "8 vitórias de Leclerc", "Norris vice por 6 pontos", "Melhor pit stop: 1,9 s", "1º pódio desde 2021", "Gasly nos pontos 9 vezes", "Melhor ritmo na chuva", "Hadjar 3º no Japão"]))
    return f"""<div class="f gold"><div class="h1">RETROSPECTIVA 2026</div><div class="sub">O ANO EM NÚMEROS · CAMPANHA (TAMBÉM NO MUNDIAL)</div>
{s}
<div class="g" style="left:40px;top:430px;width:584px;height:180px"><div class="k">SUA TEMPORADA · WILLIAMS</div>
<div class="row"><span>POSIÇÃO FINAL</span><span>5º <span class="up">(META 7º ✔)</span></span></div><div class="row" style="margin-top:8px"><span>PONTOS</span><span>116</span></div>
<div class="row" style="margin-top:8px"><span>MELHOR RESULTADO</span><span>2º · SÃO PAULO</span></div><div class="row" style="margin-top:8px"><span>CARRO</span><span>81 → 86 NA NOTA</span></div></div>
<div class="g" style="left:650px;top:110px;width:590px;height:500px"><div class="k">DESTAQUE DE CADA EQUIPE</div>{teams}</div>
<div class="go" style="right:40px;bottom:26px">CERIMÔNIA DE PREMIAÇÃO ›</div>
<span class="note" style="left:380px;top:96px">páginas que deslizam (arrastar, setas ou toque)</span></div>"""


def frame_ceremony():
    pods = [("NORRIS", "#ff8000", 2, 210, 330), ("LECLERC", "#e8392e", 1, 270, 540), ("VERSTAPPEN", "#3671c6", 3, 170, 750)]
    p = ""
    for n, c, pos, h, x in pods:
        p += f'<div class="av" style="position:absolute;left:{x + 72}px;bottom:{120 + h + 14}px;border-color:{c};width:62px;height:62px">{n[:3]}</div>'
        p += f'<div class="pod" style="left:{x}px;height:{h}px;background:linear-gradient(180deg,{c},{c}55)"><span style="font-size:48px;font-style:italic">{pos}</span><span>{n}</span><span class="mute" style="font-size:13px">{[0, 412, 406, 360][pos]} PTS</span></div>'
    trophy = '<svg class="trophy" viewBox="0 0 100 120"><path d="M25 8h50v22c0 20-12 34-25 34S25 50 25 30z" fill="#f5c542"/><path d="M25 14H8c0 16 8 24 19 26M75 14h17c0 16-8 24-19 26" fill="none" stroke="#f5c542" stroke-width="6"/><rect x="44" y="62" width="12" height="22" fill="#d9a826"/><rect x="28" y="84" width="44" height="12" rx="3" fill="#d9a826"/><rect x="22" y="96" width="56" height="14" rx="3" fill="#b8891f"/></svg>'
    return f"""<div class="f gold"><div class="h1">CAMPEÃO DO MUNDO 2026</div><div class="sub">PILOTOS · TOQUE PARA VER OS CONSTRUTORES</div>
{trophy}{p}
<div style="position:absolute;left:0;right:0;bottom:0;height:120px;background:rgba(0,0,0,.5)"></div>
<div class="g" style="left:40px;top:140px;width:300px;height:250px"><div class="k">CONSTRUTORES</div>
<div class="row" style="height:46px"><span>🥇 MERCEDES</span><span>702</span></div><div class="row" style="height:46px"><span>🥈 FERRARI</span><span>655</span></div><div class="row" style="height:46px"><span>🥉 MCLAREN</span><span>640</span></div>
<div class="mute" style="font-size:12px;font-weight:800;margin-top:10px;text-transform:none">Na aba Construtores o pódio mostra os emblemas.</div></div>
<div class="g" style="left:940px;top:140px;width:300px;height:250px"><div class="k">VOCÊ</div><div class="row" style="height:46px"><span>WILLIAMS</span><span>5º</span></div>
<div class="row" style="height:46px"><span>ALBON</span><span>9º</span></div><div class="row" style="height:46px"><span>SAINZ</span><span>11º</span></div></div>
<div class="ghost" style="left:40px;bottom:34px">‹ RETROSPECTIVA</div><div class="go" style="right:40px;bottom:30px">PRÓXIMA TEMPORADA ›</div>
<span class="note" style="left:380px;top:96px">reaproveita a animação de campeão; fotos só da pasta local (sem retratos reais)</span></div>"""


def main():
    html = (f'<!doctype html><html lang="pt-BR"><meta charset="utf-8"><title>V43 · Caos, Imprensa e Retrospectiva</title><style>{CSS}</style><body>'
            f'<div class="cap">1 · Corrida Caótica · variante e eventos</div>{frame_setup()}'
            f'<div class="cap">2 · Corrida Caótica · roleta e cartas na corrida</div>{frame_race()}'
            f'<div class="cap">3 · Depois do GP · manchetes e duelo de companheiros</div>{frame_news()}'
            f'<div class="cap">4 · Retrospectiva do ano</div>{frame_retro()}'
            f'<div class="cap">5 · Cerimônia de premiação</div>{frame_ceremony()}</body></html>')
    (HERE / "v43-caos-imprensa-retrospectiva.html").write_text(html, encoding="utf-8")
    print("ok")


if __name__ == "__main__":
    main()
