# F1 Guidelines (repositório TP-Simulator)

Jogo mobile Android de gestão de automobilismo (temporada 2026). **Fase: implementação.**
- Decisões do usuário: `docs/DECISIONS.md` (fonte oficial). Histórico das ideias: `docs/IDEAS.md`.
- Próximos marcos: `docs/ROADMAP.md`. Ambiente e limitações: `docs/ENVIRONMENT.md`.
- Novas ideias do usuário: registrar em `docs/IDEAS.md`; dúvidas sempre em **múltipla escolha**
  (AskUserQuestion). Não invente requisitos.

Usuário: estudante de Sistemas de Informação. Responda em português, explicando o porquê
das escolhas técnicas.

**Duas versões (decisão de 2026-11-18):** toda mudança vale para o celular (Android) e o PC (Windows). Ao entregar: gerar e
enviar o APK (`scripts/build-apk.sh`) e o zip do Windows (`scripts/build-exe.sh`); conferir telas novas no visual do PC
(Forward+, padrão das capturas) e do celular (`--rendering-method gl_compatibility`); pensar também em mouse/teclado
(Esc = voltar, nada que dependa só de toque ou pinça).

## Stack
- Godot **4.7.2-stable** + GDScript, tela paisagem 1280×720 (expand). Renderizador: Compatibility no celular
  (`rendering_method.mobile`), Forward+ no PC (versão Windows: `scripts/build-exe.sh`; Esc = voltar, espaço = pausa, F11).
- Testes: GUT **9.7.1** em `game/addons/gut` (a versão do GUT acompanha a do Godot).

## Estrutura (`game/` é o projeto Godot)
- `data/` — JSON orientado a dados (equipes, pilotos, pneus, circuitos). Valores de desempenho
  marcados PROVISÓRIO até a pesquisa de atributos.
- `src/sim/` — simulação **sem dependência de tela**: RaceSim (orquestra), TrackModel, TyreModel,
  WeatherModel (clima real), TeamForecast (previsão de cada equipe: erra pelo pessoal, nunca 100%; a IA decide por ela; folha `WeatherSheet` aberta pelo selo do clima, dev `--ui=weather`; fim de semana `WeekendSim.team_forecast`, dev `--ui=forecast`), RaceControl (incidentes, bandeiras, punições), StartModel (largada: fator sorteado + habilidade em `data/start_skill.json`), RadioSystem (rádio),
  StrategyAI (IA), Missions (missões do stint: o piloto dosa ritmo e bateria; a IA usa as mesmas); fim de semana: WeekendSim (sessões, previsão, grids, pontos), CarSetup (acerto),
  PracticeSession (programas de blocos), TyreAllocation (jogos de pneus reais do fim de semana), RaceStrategy (planos dos
  engenheiros; na corrida só avisam), QualiSim (Q1/Q2/Q3; cortes pelo nº de carros);
  **Campeonato Mundial F1**: `WorldChampionship` (temporada 2026 real, sem P&D; save `user://world_championship.json`), `WorldParts` (limite de motor/câmbio),
  `data/real_form_2026.json` (de `tools/make_real_form.py`); temporadas em `data/seasons/<id>/` via `Season` (`Season.active` + `TeamEmblems.use_season` trocam cores, logos e fotos da época; 2012 de `tools/make_season_2012.py`; 1986 de `tools/make_season_1986.py` com as regras `F1_1986` (`FuelModel`: tanque em voltas, pane seca, pergunta no rádio e anel no cartão; pneu de classificação só na `QualiSim` via `TyreModel.for_quali`; classificação única; sem SC: `RaceControl.yellow` amarela local e vermelha com volta de apresentação; `failure_k`/`turbo_risk`; 11 melhores resultados em `WorldChampionship.best_results`), pistas de `tools/make_tracks_1986.py` (versões da época `<base>_1986` com `layout_of`/`year`: arte e mapa caem na base via `GameData.art_id`; Detroit/Adelaide por `osm_extract_track.route`, que encadeia ruas reais; `tools/osm_area_ways.py` lista e desenha as vias de uma área), liberada (`--season=1986`); versões de 2012 (`yasmarina_2012`, `singapore_2012`, `albertpark_2012`) por `tools/make_tracks_2012.py`, de versões antigas do bacinger guardadas em `tools/track_variants/`; fotos pessoais por `tools/prepare_season_media.py`, que recorta pelo rosto com OpenCV), telas `world_hub_screen`, `world_table_screen` (campeonato em tela cheia) com o componente `WorldTables` (tabelas que rolam e estatísticas clicáveis) e `world_final_screen`, `tools/world_report.gd` (calibra); dev: `--world --team=<id> [--rounds=<n>]`;
  campanha: `Campaign` (equipe real ou criada = 12ª equipe, 24 carros; salva em
  user://campaign.json; na F2/F3 usa `FeederCareer` + `campaign_feeder_hub_screen`, e a F1 roda simulada rápida), `CategoryRules`
  (regras F1/F2/F3 em `data/categories.json`), `CarDevelopment` (fábrica v42: 4 estruturas com efeito em números,
  `data/factory.json`; a árvore antiga só serve à migração, `data/rd_tree_legacy.json`), `CarParts` (projetos de peça v42:
  área × tamanho em `data/car_parts.json` → `projects`; ganho real 60–120%, esforço do ano seguinte `next_share`/`next_bank`;
  a IA usa a mesma regra), `Sponsorship` (v42: principal + 3 secundários, 3 ofertas por vaga, metas; marcas fictícias em
  `data/sponsors.json`), `PressRoom` (v43: manchetes do GP, duelo de companheiros e retrospectiva, Campanha e Mundial;
  telas `press_screen` e `season_review_screen`, `Session.press_mode`; dev `--world --rounds=<n> --ui=press|review|ceremony`),
  `StrategyAI.team_risk` (estilo de estratégia por equipe; `tools/strategy_report.gd` mede a variedade), `ChaosMode` (Corrida
  Caótica v43: roleta de eventos + cartas por cima da RaceSim; `RaceSim.pit_closed`, `CarState.chaos_bonus_s`; telas
  `chaos_setup_screen` e `ChaosOverlay` na corrida; `Session.chaos_cfg`; dev `--chaos` e `--race --chaos[=total|rain|shuffle]`). Passo fixo `DT`, semente
  determinística. Regras novas entram aqui, com teste.
- Telas do GP: `gp_setup_screen` (só pista/duração/clima: abas ano | Circuitos extra, emblema da equipe escolhida, `Session.gp_sprint` vira sprint qualquer GP da F1 2026, clima `dynamic` = `WeekendSim.dynamic_weather`; calendário 2026 com Malásia entre Baku e Singapura, saves antigos via `Campaign.legacy_calendar`/`cal_rev`; etapas F2/F3 em `round_circuits`), `weekend_screen` (treino é sempre simulado: engenheiro, chance de acerto e folha de resultado), `quali_screen` (folha de saída: jogo, atitude, voltas), `strategy_screen` (estratégias possíveis, v41: sempre 1/2/3 paradas, ajustáveis; dev `--ui=stratedit`) e
  `QualiResultSheet` (resultado entre Q1/Q2/Q3; `QualiSim.pause_between`/`resume()`), folhas de resultado v51: `RaceResultView` (pódio + classificação; fim da corrida jogada e corrida simulada; dados de `WeekendSim.race_sheet` → `sheets`) e `QualiSimView` (classificação simulada; `WeekendSim.show_result_sheet`), `SafeArea` (furo da câmera), `grid_screen` (grid fila a fila) antes de toda corrida/sprint jogada (peças comuns
  em `ScreenKit`); o fim de semana ativo fica em `Session.weekend`.
  Módulos que guardam o RaceSim usam `WeakRef` (ciclo de referência vazaria memória).
- `src/ui/` — telas montadas em código (os `.tscn` só apontam para o script). **Todas** as
  cores/fontes/raios/espaços vêm de `UiStyle` — nada de cor solta nas telas. Direção atual:
  **Garagem** (seção "Garagem" do UiStyle + peças em `ScreenKit`, `GarageBackdrop`, `CutButton`,
  `CarHero`, `CarShowcase` (v46: carro 3D `CarModel3D` em SubViewport; parado desenha 1 vez, vitrine gira; usado em Carreiras, Início e na vitrine `campaign_showcase_screen`, entrada do menu CARRO, dev `--showcase`), v48 cenas animadas: `SessionIntro` (abertura da sessão: pista como ilha + título; dev `--intro=<s>`), `LoadingScreen` (carregamento com o carro 3D; dev `--loading`), carro 3D entrando na escolha de equipe e na vitrine; opção `Settings.scenes_on`, `CarDiagram`: carro visto de cima com o estado das 5 peças e do pneu; no cartão do piloto e na folha do carro); migradas: tudo (tela inicial, GP, fim de semana, treino, classificação, corrida, box e campanha)
  (`TimingTable` com estilo "garage"). Todas as telas jogáveis já são Garagem (corrida, box, classificação, resultados e campanha).
  Fonte: **Kanit** e tudo em **caixa alta** (`AllCaps` no `Session`; meta `keep_case` para exceção). Cartão do piloto: cores via
  `UiStyle.team_accent/team_glass/ink_on`, nome + bandeira via `NameFlag`.
  Mínimos: texto 12 px, alvo de toque 44 px (ação principal 56). Tamanho de fonte **sempre** via `UiStyle.fs()`
  (escala global da letra). Listas/colunas que podem passar da tela: `DragScroll` (arrastar rola; nunca ScrollContainer puro)
  ou `ScreenKit.scroll_column`. Campanha (v26): `CampaignFrame` (barra do topo + barra de ícones; telas novas usam
  `CampaignFrame.CONTENT`), cores de seção em `UiStyle.SECTION`, `RingGauge`, `HqCampus` (Sede isométrica); v44 "mostrar antes de escrever" (`PRODUCT.md`): Sede em pôsteres, Carro com placas + carro de cima clicável, Novo projeto antes × depois, Fábrica isométrica, Pessoal em cartões (3 técnicos: `Personnel.ROLES` = director, design, strategy; cargos reais convertidos por `ROLE_OF`), Patrocínios em pista de metas (dev `--ui=clean|market`); arte 3D das
  pistas em `assets/tracks/` (chão do mapa real: `Materials3D.LAND_SHADER`, grão por tipo de chão; prédios com platibanda e telhado em `Scenery3D._real_buildings`) (`tools/make_track_art.sh`). Emblemas sempre via
  `TeamEmblems` (prioridade: `user://import/emblems/`, depois `game/local/emblems/` — ignorada
  pelo git, para logos pessoais —, depois os originais).
- `src/audio/race_audio.gd` — som da corrida (sons originais de `tools/make_sounds.py` em `assets/audio/`).
  Na pista 3D cada carro é um disco plano na cor da equipe com o número do piloto (`CarMarker3D`; do jogador: maior, com anel; etiquetas `TrackTags` desligadas desde 2026-12-17: `TrackView3D.SHOW_TAGS`);
  zoom só por pinça. A pista mostra corrida ou classificação via `TrackFeed` (adaptador). Corrida e classificação usam a pista em
  tela cheia com painéis de vidro (`UiStyle.G_GLASS`, `ScreenKit.top_shade`/`glass_*`); clima fica na `WeatherSheet` (selo do topo).
- `src/core/session.gd` — autoload `Session` (escolhas do menu + opções de desenvolvimento).
  Também em `src/core/`: `Settings` (opções do jogador, `user://settings.json`) e `SaveSlots` (3 slots, `save_version`, migração do save antigo). **Autosave do fim de semana**: `WeekendSim.to_save()/from_save()` + `SaveSlots.save_weekend/load_weekend` (após cada sessão via sinal `session_done`). **Corrida ao vivo salva** (GP, Mundial, Campanha; corrida rápida e Caótica não): `SaveSlots.save_live_race` guarda o fim de semana do início da corrida + passos + comandos do jogador (`RaceSim.command`: toda ação da tela passa por ele); `Session.resume_weekend` abre a corrida e `RaceSim.begin_replay/replay_some` refaz aos poucos (determinístico; a luz da largada tem RNG própria); voltar na corrida pergunta antes de sair (`LeaveSheet`). Dev `--worldrace`, `--worldresume`, `--ui=pitback`, `--ui=leave`, `--ui=resume`.
  Tela inicial = painel (`title_screen`: `MenuBackdrop` + carro ilustrado `CarHero`, mockup v39); GP, fim de semana e Início da campanha usam `ScreenKit.live_backdrop` + `glass_box` + `stagger_in` (v40). Telas de acabamento: `settings_screen`, `slots_screen`, `splash_screen` (main scene), `HelpSheet` + `Tips` (`data/help.json`); sons de menu em `src/audio/ui_sound.gd`.
  Dev: `--settings`, `--slots[=world]`, `--ui=help`. Logo: `tools/make_logo_v2.py --install`. Dados reais: `tools/enrich_team_info.py`, `tools/add_real_round.py`. Box das pistas (lado, entrada, saída e largada) pelo pit lane real do OSM: `tools/osm_pit_lanes.py`.
- `test/unit`, `test/integration` — GUT. `test_clickable.gd` (`TestClickable.covered_buttons`): confere se algum botão está coberto por outro Control (o teste sem tela não processa toque; refaz a escolha do Godot). `tools/race_report.gd` — relatório de corridas simuladas. `tools/scenery_audit.gd [-- --circuit=<id> --verbose]` — cenário 3D sobre o asfalto (`SceneryCheck`; ~15 s por pista; peça à beira da pista consulta `Track3D.clear_at/area_clear` antes de entrar). `tools/balance_report.gd` —
  calibra carro × piloto × resto (meta 55/25/20; `--incidents=0 --weather=dry`). `CarForm` = forma da equipe em cada GP (só F2/F3). F1: `RaceMeta` (sorteio interno e secreto: meta de paradas 20/35/45% e forma do carro por faixa 45/35/20%, plano às cegas; `tools/meta_report.gd` e `tools/meta_check.gd` calibram) e `GameData.F1_SPREAD` (+10%).
- Notas: pilotos F1 em `tools/enrich_drivers.py` (PROFILE), base/agentes livres em `tools/rescale_feeder_ratings.py`, carros em `tools/enrich_teams.py`.
- Raiz: `tools/make_logo.py` (logo), `tools/make_emblems.py` (emblemas), `tools/make_car_art.py`
  (carro ilustrado por equipe), `tools/make_icons.py` (ícones), `tools/geojson_to_track.py`.
- `design/mockups/` — mockups HTML (gerador `build.py`). **Tela nova = mockup primeiro**, usuário
  aprova, depois Godot, depois captura de tela comparando com o mockup.

## Comandos verificados (rodar dentro de `game/`)
```bash
godot --headless --import                                   # após adicionar arquivos
godot --headless -d -s --path "$PWD" addons/gut/gut_cmdln.gd -gexit   # testes (usa .gutconfig.json)
godot --headless -s tools/race_report.gd -- --pct=1.0 --seeds=1,2,3    # balanceamento
DISPLAY=:99 godot --resolution 1280x720 -- --race --team=williams --advance=420 --screenshot=/caminho/x.png --frames=60
```
Opções de desenvolvimento (depois de `--`): `--rain-at=<s> --rain=<0..1>`, `--weather=dry`,
`--incidents=<mult>`, `--sc` (aciona safety car), `--data[=0|1|2]` (abre o menu DADOS na aba Classificação/Pit wall/Gráficos; peças desenhadas em `RaceDataViews`), `--seed`, `--pct`,
`--pause` (começa pausado: grid parado), `--circuit=<id>`, câmera 3D `--cam=<n> --yaw --pitch --dist`
(a câmera vai direto ao alvo nas capturas). Grande Prêmio: `--gp` (configuração), `--weekend`
(painel) e `--play` (sessão atual ao vivo; num treino, simula e abre a folha de resultado), com `--skip=<n>` para simular as n primeiras sessões
(ex.: `--play --circuit=shanghai --skip=2` abre a sprint; `--grid` abre a animação do grid; `--live` vai direto à corrida com o plano dos engenheiros; `--team=f2_<equipe>` joga a F2/F3); `--advance` vale também na
classificação. Capturas de interface: `--ui=team` (folha da tela inicial), `--ui=out` (folha de saída da classificação), `--ui=plan` (aviso da estratégia na corrida), `--ui=champ|champ-poster|champ-teams` (animação de campeão), `--ui=missions` (folha de missões), `--ui=gallery`
(estados dos componentes), `--view-only` (só o 3D, base de mockups). Escolha de equipe: `--teamselect=campaign|gp` (com `--team=<id>`). Campanha: `--campaign`, `--history [--demo-history] [--tab=legends|current|seasons]`, `--car` (tela Carro v42), `--project` (novo projeto), `--factory`, `--sponsors` (com `--fresh --demo --team=<id>`: campanha nova com exemplos),
`--creator [--ui=<passo 0..3>]`, `--hub` e `--camp-race` (usam a campanha salva; `tools/make_demo_campaign.gd -- --round=<n> [--dev]` grava uma campanha de reta final; `--dev` simula o desenvolvimento rodada a rodada).
Testes de regras usam `{"weather": "dry", "incident_rate": 0.0}` salvo quando testam clima/incidentes.
- Captura de tela precisa de display: `Xvfb :99 -screen 0 1280x720x24 &` (capturas saem em Forward+ = visual do PC, com o
  Vulkan por software `mesa-vulkan-drivers`; o visual do celular: `godot --rendering-method gl_compatibility ...`). Use para conferir
  layout depois de mexer na interface (ler logs não mostra a tela).
- O GUT sai com 0 se tudo passar e 1 se algo falhar. Erro de áudio ALSA no container é esperado.
- Instalar o Godot numa sessão nova: `scripts/setup-godot.sh --with-android-templates --with-windows-templates` (na raiz);
  para as capturas em Forward+: `apt-get install -y mesa-vulkan-drivers`.

## Godot MCP (`.mcp.json`, servidor `godot`)
- `create_scene` **sobrescreve cena existente sem avisar**. `run_project` precisa de display.
- Ler logs NÃO é ver a tela nem testar jogabilidade. Validação de toque/UX é do usuário no aparelho.

## Documentação sob demanda (não carregue tudo)
- Referência de classes com descrições: `https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/doc/classes/<Classe>.xml`.
  `godot --doctool <pasta>` gera só assinaturas (sem descrições) — útil para conferir parâmetros.
- Manual: `https://raw.githubusercontent.com/godotengine/godot-docs/stable/<caminho>.rst` (stable = 4.7).
- Traçados de circuitos: `bacinger/f1-circuits` (MIT) via git; converter com `tools/geojson_to_track.py`.
- Na nuvem, godotengine.org, wikipedia, formula1.com e fia.com estão bloqueados; WebSearch funciona.

## Skills do projeto (`.claude/skills/`)
- `game-developer` (MIT, de terceiros, origem em `docs/THIRD_PARTY.md`): padrões gerais de jogo, mas os exemplos são de Unity/Unreal.
  Aqui a engine é Godot + GDScript: aproveitar as ideias (máquina de estados, pool, perfil de desempenho), nunca copiar o código C#.
- `three-best-practices`, `r3f-best-practices` (MIT, Three.js/R3F, JavaScript na web) e `3d-modeling` (sem as referências que cita):
  todas de terceiros e fora da stack do jogo. Usar só como consulta de ideias; nada do código delas entra no projeto.

## Regras do repositório
- Nomes reais de pilotos/equipes no jogo (decisão do usuário). **Nunca** incluir fotos oficiais,
  logos oficiais de equipes/F1/marcas, nem retratos realistas imitando pessoas reais.
  Eventos criminais/escandalosos só com personagens e marcas fictícios.
- Assets e código de terceiros: registrar origem e licença em `docs/THIRD_PARTY.md`.
- Nunca versionar keystores, senhas, `.env` ou `.godot/`. Versionar `.import` e `.uid`.
- Não criar repositórios remotos, publicar ou conectar contas sem pedido explícito.
