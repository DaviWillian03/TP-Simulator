"""V47 · Cores do menu: 4 opções para trocar o preto (pedido de 2026-12-11: "estou achando esse preto muito morto").
Mesma tela (Início da campanha v46) em 4 paletas; só os tons de fundo/painel mudam, as cores de seção e da equipe ficam.
Uso: python design/mockups/build_v47.py  → design/mockups/v47-cores-menu.html"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from build_v44 import CSS  # noqa: E402
import build_v46 as v46  # noqa: E402

HERE = pathlib.Path(__file__).parent
OUT = HERE / "v47-cores-menu.html"

# (nome, por quê, fundo profundo, fundo, painel, brilho)
PALETTES = [
    ("A", "AZUL-NOITE", "azul-marinho profundo: frio e limpo, combina com o vidro sobre a pista", "#0a1426", "#0f1d33", "#172a47", "#2a4a7a"),
    ("B", "VERDE-BOX", "verde-petróleo, lembra pit lane e telemetria; fica vivo sem brigar com as cores das equipes", "#08191b", "#0d2427", "#143338", "#1f5a5c"),
    ("C", "ARDÓSIA", "cinza-azulado médio: bem mais claro que o preto, ainda escuro para ler na rua", "#1b212b", "#262e3b", "#313b4b", "#4a5870"),
    ("D", "VINHO", "vinho escuro puxado para o vermelho da F1: quente e dramático", "#1a0b10", "#26111a", "#331824", "#5a2234"),
]
DEEP = ["#07080b", "#090a0d", "#0c0e12"]
BASE = ["#0b0d12", "#0e1015", "#0e1118"]
PANEL = ["#111419", "#141821"]
GLOW = ["#1d2533", "#24324a"]


def recolor(html: str, deep: str, base: str, panel: str, glow: str) -> str:
    for group, new in [(DEEP, deep), (BASE, base), (PANEL, panel), (GLOW, glow)]:
        for old in group:
            html = html.replace(old, new).replace(old.upper(), new)
    return html


def main() -> None:
    hub = v46.frame_hub()
    css = CSS.replace("url(CAR)", "none") + v46.CSS46
    out = [f'<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=1312">'
           f'<title>Cores do menu v47</title><link href="https://fonts.googleapis.com/css2?family=Kanit:ital,wght@0,700;0,800;0,900;1,900&display=swap" rel="stylesheet">'
           f'<style>{css}</style></head><body>', '<h1>V47 · CORES DO MENU</h1>',
           '<div class="lead">A mesma tela em 4 fundos. Muda só o fundo e os painéis; cores das equipes e das seções continuam.</div>']
    for letter, name, why, deep, base, panel, glow in PALETTES:
        frame = recolor(hub, deep, base, panel, glow)
        frame = frame.replace('<div class="note"', '<div class="note" style="display:none"', 2)
        frame = frame.replace('class="f" style="background:', f'class="f" style="background:radial-gradient(ellipse at 70% 0%,{glow}88,transparent 60%),', 1)
        out.append(f'<div class="opt"><b>{letter}</b><span>{name}</span><em>{why}</em></div>'
                   f'<style>.p{letter} .top,.p{letter} .rail{{background:{deep}!important}}</style><div class="p{letter}">{frame}</div>')
    out.append("</body></html>")
    OUT.write_text(recolor("\n".join(out[:1]), "#07080b", "#0b0d12", "#111419", "#1d2533") + "\n".join(out[1:]), encoding="utf-8")
    print(OUT, f"{OUT.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
