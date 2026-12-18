#!/usr/bin/env python3
"""Instala fotos de pilotos e logos de equipe de uma temporada extra (ex.: 2012) no APK PESSOAL do jogador.
As imagens vão só para game/local/ (ignorada pelo git): fotos de imprensa e logos oficiais NUNCA entram no repositório.

Uso: python3 tools/prepare_season_media.py <pasta_extraida> [temporada=2012]
Entrada (2012): <pasta>/Pilotos/<equipe>/<Nome_do_Piloto>.png (retrato de rosto e ombros, fundo transparente)
                <pasta>/Equipes/<Nome_da_Equipe>.png (logo da época)
Entrada (1986): <pasta>/fotos/NN_Nome_do_Piloto_Equipe.jpg e <pasta>/logos/NN_Equipe.png (arquivos soltos, numerados)
Fotos com fundo (jpg): o recorte se centraliza no rosto (detector de rosto do OpenCV, se instalado).
Pilotos fora do grid (substitutos) ficam guardados com o id = nome sem acentos (ex.: elio_de_angelis).
Saída:   game/local/drivers/<temporada>/<id>_face.png (384x384) e game/local/emblems/<temporada>/<id>.png (quadrado 512)
O id vem de game/data/seasons/<temporada>/drivers.json e teams.json (pelo nome, sem acentos).
"""
import json
import pathlib
import shutil
import sys
import unicodedata

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
FACE = 384
EMBLEM = 512
# nomes de arquivo da época -> id do jogo
TEAM_ALIASES = {"vodafone_mclaren_mercedes": "mclaren", "mercedes_amg_petronas": "mercedes", "scuderia_ferrari": "ferrari",
                "red_bull_racing": "redbull", "sahara_force_india": "forceindia", "scuderia_toro_rosso": "tororosso",
                "lotus_f1_team": "lotus", "sauber_f1_team": "sauber", "williams_f1_team": "williams",
                "caterham_f1_team": "caterham", "marussia_f1_team": "marussia", "hrt_f1_team": "hrt"}
TEAM_ALIASES |= {"lola_haas": "lola"}
DRIVER_ALIASES = {"jerome_dambrosio": "dambrosio"}  # substituto (GP da Itália): foto guardada, fora do grid titular


def slug(name: str) -> str:
    s = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode().lower()
    return "".join(c if c.isalnum() else "_" for c in s).strip("_")


def _face_box(im: Image.Image):
    """Maior rosto de frente na foto (x, y, w, h) pelo OpenCV; None sem OpenCV ou sem rosto."""
    try:
        import cv2
        import numpy
    except ImportError:
        return None
    gray = cv2.cvtColor(numpy.array(im.convert("RGB")), cv2.COLOR_RGB2GRAY)
    det = cv2.CascadeClassifier(cv2.data.haarcascades + "haarcascade_frontalface_default.xml")
    faces = det.detectMultiScale(gray, scaleFactor=1.1, minNeighbors=6, minSize=(max(24, min(gray.shape) // 10),) * 2)
    return max(faces, key=lambda f: f[2] * f[3]) if len(faces) else None


def face_crop(im: Image.Image) -> Image.Image:
    """Retrato de rosto e ombros. Com rosto detectado: quadrado de ~2,6 rostos de lado, rosto um pouco acima do meio.
    Sem rosto (ou PNG já recortado): quadrado do topo da foto (boné ao queixo/pescoço), sem a marca d'água de baixo."""
    box = _face_box(im) if im.mode != "RGBA" or im.getextrema()[3][0] == 255 else None
    if box is None:
        side = min(im.width, im.height)
        x0 = (im.width - side) // 2
        return im.crop((x0, 0, x0 + side, side)).resize((FACE, FACE), Image.LANCZOS)
    x, y, w, h = (int(v) for v in box)
    side = min(int(h * 2.6), im.width, im.height)
    cx, cy = x + w / 2, y + h / 2
    x0 = int(min(max(cx - side / 2, 0), im.width - side))
    y0 = int(min(max(cy - side * 0.42, 0), im.height - side))
    return im.crop((x0, y0, x0 + side, y0 + side)).resize((FACE, FACE), Image.LANCZOS)


def _flat_name(stem: str, team_words: set) -> str:
    """'17_Christian_Danner_Osella_Arrows' -> 'christian_danner' (tira o número e as equipes do fim)."""
    parts = [p for p in slug(stem).split("_") if p]
    while parts and parts[0].isdigit():
        parts.pop(0)
    while len(parts) > 2 and parts[-1] in team_words:
        parts.pop()
    return "_".join(parts)


LIGHT_TILE = (244, 245, 247, 255)


def _is_dark(im: Image.Image) -> bool:
    """Logo escuro (preto/azul-marinho): some no vidro escuro das telas sem um fundo claro."""
    small = im.convert("RGBA").resize((64, 64))
    acc = small.load()
    px = [acc[x, y] for y in range(64) for x in range(64) if acc[x, y][3] > 128]
    if not px:
        return False
    lum = sum(0.2126 * r + 0.7152 * g + 0.0722 * b for r, g, b, _ in px) / (255.0 * len(px))
    return lum < 0.42


def square_logo(im: Image.Image) -> Image.Image:
    """Logo no quadrado de 512 px. Logo escuro ganha um quadrado claro de cantos arredondados atrás (como na
    transmissão); logos brancos o jogo já emoldura na cor da equipe (TeamEmblems._framed)."""
    bb = im.getbbox() or (0, 0, im.width, im.height)
    im = im.crop(bb)
    dark = _is_dark(im)
    k = (EMBLEM * (0.78 if dark else 0.92)) / max(im.width, im.height)
    im = im.resize((max(1, int(im.width * k)), max(1, int(im.height * k))), Image.LANCZOS)
    out = Image.new("RGBA", (EMBLEM, EMBLEM), (0, 0, 0, 0))
    if dark:
        ImageDraw.Draw(out).rounded_rectangle((0, 0, EMBLEM - 1, EMBLEM - 1), radius=EMBLEM // 5, fill=LIGHT_TILE)
    out.alpha_composite(im, ((EMBLEM - im.width) // 2, (EMBLEM - im.height) // 2))
    return out


def main(src: pathlib.Path, season: str) -> None:
    data = ROOT / "game/data/seasons" / season
    drivers = json.loads((data / "drivers.json").read_text(encoding="utf-8"))["drivers"]
    by_slug = {slug(d["name"]): d["id"] for d in drivers} | {d["id"]: d["id"] for d in drivers} | DRIVER_ALIASES
    teams = {t["id"] for t in json.loads((data / "teams.json").read_text(encoding="utf-8"))["teams"]}
    ddir = ROOT / "game/local/drivers" / season
    edir = ROOT / "game/local/emblems" / season
    ddir.mkdir(parents=True, exist_ok=True)
    edir.mkdir(parents=True, exist_ok=True)
    done, unknown, kept = [], [], []
    team_words = set(teams) | {w for a in TEAM_ALIASES for w in a.split("_")} | {"haas"}
    for f in sorted((src / "Pilotos").rglob("*.png")):
        did = by_slug.get(slug(f.stem))
        if not did:
            unknown.append(f.name)
            continue
        face_crop(Image.open(f).convert("RGBA")).save(ddir / f"{did}_face.png")
        done.append(did)
    flat = sorted(p for p in (src / "fotos").glob("*") if p.suffix.lower() in (".jpg", ".jpeg", ".png", ".webp"))
    for f in flat:
        name = _flat_name(f.stem, team_words)
        did = by_slug.get(name)
        if not did:  # substituto: guarda com o nome como id
            did = name
            kept.append(did)
        else:
            done.append(did)
        face_crop(Image.open(f).convert("RGB")).save(ddir / f"{did}_face.png")
    logos = sorted((src / "Equipes").glob("*.png")) + sorted((src / "logos").glob("*.png"))
    for f in logos:
        parts = [p for p in slug(f.stem).split("_") if p and not p.isdigit()]
        key = "_".join(parts)
        tid = TEAM_ALIASES.get(key, key)
        if tid not in teams:
            unknown.append(f.name)
            continue
        square_logo(Image.open(f).convert("RGBA")).save(edir / f"{tid}.png")
        done.append(tid)
    for extra in ("Fontes.csv", "Leia-me.txt"):
        if (src / extra).exists():
            shutil.copy(src / extra, ddir / extra)
    print(f"{len(done)} imagens instaladas; guardadas fora do grid: {kept}; sem correspondência: {unknown}")
    missing = [d["id"] for d in drivers if not (ddir / f"{d['id']}_face.png").exists()]
    if missing:
        print("pilotos do grid sem foto:", missing)


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]), sys.argv[2] if len(sys.argv) > 2 else "2012")
