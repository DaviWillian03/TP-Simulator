# Código, dados e assets de terceiros

Tudo que vem de fora do projeto, com origem e licença. Atualizar ao adicionar qualquer item.

| Item | Onde está | Origem | Licença | Observação |
|---|---|---|---|---|
| GUT 9.7.1 | `game/addons/gut/` | https://github.com/bitwes/Gut (tag `v9.7.1`) | MIT (`game/addons/gut/LICENSE.md`) | Só para testes; não precisa ir no APK |
| Kanit (Bold, Bold Italic, SemiBold, Medium) | `game/assets/fonts/Kanit-*.ttf` | https://github.com/google/fonts/tree/main/ofl/kanit | SIL OFL 1.1 (`game/assets/fonts/OFL-Kanit.txt`) | Fonte de todo o jogo (substituiu Titillium Web e Archivo) |
| Fontes dos mockups (Titillium Web, Saira Condensed, Barlow, Chakra Petch, Oxanium, Archivo, Bebas Neue, Space Mono, IBM Plex Mono, Russo One, Kanit) | `design/mockups/fonts/` | https://github.com/google/fonts (pasta `ofl/`) | SIL OFL 1.1 (arquivos `OFL-*.txt` na pasta) | Só para os mockups; não vão no jogo |
| Traçado de Interlagos | `game/data/circuits/interlagos.json` (`points`) | https://github.com/bacinger/f1-circuits, `circuits/br-1940.geojson` | MIT (`game/data/circuits/LICENSE-f1-circuits.md`) | Convertido para metros e escalado para 4.309 m |

## Criados para o projeto
- **Logo e ícone** (`game/assets/branding/logo.svg`, `logo-light.svg`, `game/icon.svg`): originais,
  gerados por `tools/make_logo.py`. As letras são contornos da fonte Inter 4.0 (OFL; licença em
  `game/assets/fonts/OFL-Inter.txt` — o OFL não restringe obras criadas com a fonte).
- **Emblemas das equipes** (`game/assets/emblems/`): originais (forma + sigla), gerados por
  `tools/make_emblems.py`. **Não** são os logos reais das equipes.

## Dados factuais
- Grid de 2026 (nomes, números, equipes, motores) confirmado por busca na web em 2026-11-01.
  Fatos não têm direito autoral; nomes reais usados por decisão do usuário (`docs/DECISIONS.md`).
- Sem logos oficiais nem fotos: cores das equipes são só valores hexadecimais aproximados.

Arte própria (sem terceiros): carro ilustrado `game/assets/cars/*.svg` (tools/make_car_art.py) e
ícones `game/assets/icons/*.svg` (tools/make_icons.py) e sons da corrida `game/assets/audio/*.wav`
(síntese em tools/make_sounds.py, sem gravações de terceiros).

Logos pessoais das equipes: o usuário forneceu um zip (formula1.com/en/teams, versões brancas dos
símbolos, 02/11/2026) para uso no **próprio celular**. As imagens ficam em `game/local/emblems/`
(ignorada pelo git) e **não entram no repositório**; `tools/prepare_logos.py` as padroniza e
`TeamEmblems` as compõe sobre um quadrado na cor da equipe.

## Bandeiras dos países (game/assets/flags/)
- **flag-icons** 7.2.3 — https://github.com/lipis/flag-icons (via cdn.jsdelivr.net/npm/flag-icons@7.2.3/flags/4x3/).
  Licença **MIT** (texto em `game/assets/flags/LICENSE-flag-icons.txt`). Usadas como fundo translúcido do nome do GP e na nacionalidade dos pilotos (cartão da corrida).

## Dados de resultados reais (data/real_form_2026.json)
- Posições de chegada de 2026 (fatos esportivos) levantadas por busca na web em 2026-11-10 (planetf1, the-race, crash.net, sky sports, formula1.com) e resumidas em `tools/real_results_2026.json`; só fatos (posições), nenhum texto ou imagem copiado. Parcial e sem checagem contra a classificação oficial.

## Sons de menu e logo
- `game/assets/audio/ui_*.wav` e `menu_music.wav`: síntese própria (`tools/make_sounds.py`), sem amostras de terceiros.
- Logo e ícone novos: desenho próprio (`tools/make_logo_v2.py`); texto em contornos da fonte Kanit (OFL). Carros genéricos, sem marcas.
- **bacinger/f1-circuits** (MIT): traçados extras de 2012 — Sepang (`my-1999`), Bahrein (`bh-2002`) e Hockenheim (`de-1932`), via `tools/add_extra_circuits.py`.
- **OpenStreetMap** (© colaboradores do OpenStreetMap, **ODbL 1.0**, https://www.openstreetmap.org/copyright): traçados de
  Valência (relação 280461 "Circuito Urbano de Valencia"), Coreia/Yeongam (via 708763326 "YEONGAM F1 Track") e Índia/Buddh
  (vias 188020620, 188020619, 169886195, 188020614, 188020617, 188020613), baixados pela API do OSM em 2026-11-12 e
  convertidos por `tools/osm_extract_track.py` em `tools/osm_tracks/*.geojson` (o banco derivado continua sob ODbL; a
  atribuição acima e em cada arquivo é obrigatória). Escalados ao comprimento oficial em `game/data/circuits/{valencia,yeongam,buddh}.json`.
- **flag-icons** 7.2.3 (MIT): bandeiras da Malásia (`my.svg`) e do Bahrein (`bh.svg`) adicionadas em 2026-11-12 (pacote npm).

- **OpenStreetMap — pit lanes e linhas de largada** (© colaboradores do OpenStreetMap, **ODbL 1.0**): lado, entrada e saída do
  box e marcador `raceway=start-finish` de cada pista, lidos por `tools/osm_pit_lanes.py` (só os números derivados vão para os JSON).
- **OpenStreetMap — uso do solo em volta das pistas** (© colaboradores do OpenStreetMap, **ODbL 1.0**): florestas, campos,
  áreas urbanas, estacionamentos, água, ruas e plantas/alturas de prédios, baixados pela API do OSM (2026-11-13) por
  `tools/make_landuse.py` e convertidos em `game/assets/ground/<id>.jpg`, `<id>_mask.png` e `game/data/scenery/<id>.json`
  (banco derivado sob ODbL; atribuição obrigatória). Cores, texturas e modelagem 3D são originais do projeto.
- **Pistas de 1986** (2026-12-18, `tools/make_tracks_1986.py`): traçados de **bacinger/f1-circuits** (MIT) para Jacarepaguá
  (`br-1977`) e Estoril (`pt-1972`); os demais do **OpenStreetMap** (© colaboradores do OpenStreetMap, **ODbL 1.0**): Jerez,
  Brands Hatch GP, Paul Ricard curto, Ímola sem as chicanes de 1995, México com a Peraltada, Hockenheim da floresta e
  Österreichring (trechos `disused:highway=raceway`, rua de serviço e via antiga), com os ids das vias em cada geojson de
  `tools/osm_tracks/`; Detroit e Adelaide encadeando ruas reais do OSM (`osm_extract_track.route`). O desenho de cada
  traçado de época foi conferido com https://en.wikipedia.org/wiki/Detroit_street_circuit,
  https://en.wikipedia.org/wiki/Adelaide_Street_Circuit, https://racingcircuits.info/north-america/usa/detroit.html e
  https://racingcircuits.info/australasia/australia/adelaide.html (só a ordem das ruas; nada copiado). Mapa em volta,
  pit lanes e escapes: mesmas fontes OSM acima. Bandeiras de Portugal (`pt.svg`) e San Marino (`sm.svg`): flag-icons 7.2.3 (MIT).
- **Pistas de 2012** (2026-12-18, `tools/make_tracks_2012.py`): versões antigas dos arquivos do **bacinger/f1-circuits** (MIT),
  tiradas do histórico do git do repositório: `ae-2009` no commit 87f827b (Yas Marina 2009–2020), `sg-2008` no 086f5fb
  (Marina Bay 2015–2022) e `au-1953` no 1d45fce (Albert Park até 2020), gravadas em `tools/track_variants/` com a origem.

## Texturas da pista 3D (game/assets/textures/)
- **Poly Haven** (https://polyhaven.com, licença **CC0 1.0** — domínio público, sem atribuição obrigatória; creditado por
  cortesia): `asphalt_track` (asfalto e relevo), `asphalt_pit_lane`, `leafy_grass`, `sandy_gravel`, `concrete_floor_02`.
  Baixadas e reduzidas a 512 px por `tools/prepare_textures.py`; grama, brita e concreto viram "grão" em cinza.

## Skills do Claude (.claude/skills/)
- **game-developer** (MIT, © Jeffallan / Synergetic Solutions): https://github.com/Jeffallan/claude-skills, pasta
  `plugin/skills/game-developer` (versão 1.1.0, commit 14dd644), copiada sem alterações em 2026-12-10. Lida por inteiro
  antes de instalar (sem comandos, links de download nem instruções suspeitas). **Atenção:** é focada em Unity e Unreal
  (C#, MonoBehaviour, Blueprints); o jogo usa Godot e GDScript. Vale pelas ideias gerais (máquina de estados, pool de
  objetos, perfil de desempenho, dados fora do código), não pelo código de exemplo.
- **three-best-practices** e **r3f-best-practices** (MIT, © emalorenzo): https://github.com/emalorenzo/three-agent-skills,
  pasta `skills/` (commit f950f95), copiadas sem alterações em 2026-12-10 (o `.zip` duplicado ficou de fora). Lidas
  antes de instalar, sem nada suspeito. São para Three.js e React Three Fiber (JavaScript na web); o jogo usa Godot e
  GDScript, então valem só como referência de ideias de desempenho em 3D (instâncias, draw calls, pooling, mobile).
- **3d-modeling** (categoria `gaming`): catálogo https://github.com/majiayu000/claude-skill-registry (MIT), arquivo
  arquivado em `claude-skill-registry-data`, commit a21980a, copiado sem alterações em 2026-12-10. O registro tem 4
  skills com esse nome (gaming, creative, data, other); foi usada a de `gaming`. **Incompleta:** o texto manda consultar
  `references/patterns.md`, `sharp_edges.md` e `validations.md`, mas esses arquivos não existem no registro (404). O autor
  original e a licença da skill em si não são declarados no arquivo. Fala de Blender, Maya e topologia, não de Godot.
