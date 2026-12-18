# Decisões do projeto — F1 Guidelines

Respostas do usuário na rodada de múltipla escolha (2026-11-01). Este arquivo é a fonte
oficial do que foi decidido; `docs/IDEAS.md` guarda o histórico das ideias.
Números entre parênteses = dúvida correspondente em IDEAS.md.

## Identidade e distribuição
- **Destino**: grátis, fora da loja (APK distribuído publicamente). (19)
- **Nome**: "F1 Guidelines", **definitivo**. (#6)
- **Nomes no jogo base**: **reais direto no jogo** (pilotos, equipes, chefes, engenheiros,
  patrocinadores). (20, 25, 26)
  - Aviso registrado ao usuário: distribuição pública + nome "F1" + nomes reais tem risco jurídico
    (marca e direito de imagem). Decisão consciente do usuário.
  - Limites técnicos/éticos mantidos pelo Claude: **sem fotos oficiais, sem logos oficiais de
    equipes, da F1 ou de marcas** dentro do jogo; esses só via importação pessoal (Modo Edição).
- **Retratos**: **ilustração estilizada** — retratos genéricos no estilo do jogo, sem imitar o rosto
  real de ninguém; fotos reais só via importação. (21)

## Corrida
- **Pneus**: regra oficial 2026 — pelo menos 2 compostos secos diferentes, isento se usar
  intermediário/chuva. (1)
- **Tempo**: acelerar (1×/2×/4×/8×) + pausa opcional; menus funcionam sem pausar. (3)
- **Duração**: escolhível — 25%, 50% ou 100% das voltas reais. (4)
- **Tela**: paisagem (deitado). (10)
- **Ordens aos pilotos**: ritmo (atacar/normal/poupar pneus), energia/motor, defender/atacar
  rival, trocas entre companheiros. (2)
- **Clima**: dinâmico, pode mudar durante a corrida. (7)
- **Neutralizações**: safety car, VSC e bandeira vermelha. (8)
- **Punições**: tempo (5s/10s/drive-through) + pontos na licença + multas na campanha. (9)
- **Grid**: 11 equipes / 22 carros (2026). (6)

## Modos
- **Grande Prêmio — fim de semana**: completo (treinos livres, Q1/Q2/Q3, corrida, formato sprint
  nos GPs sprint), qualquer sessão pode ser simulada. (12)
- **Grande Prêmio — configuração**: tudo configurável (circuito, equipe, duração, clima). (13)
- **Corrida Caótica**: "Roleta do Caos" completa (roleta + cartas + variantes). (18)

## Propostas
- **Aprovadas**: P1 (rádio com personalidade), P3 (radar de chuva), P8 (Roleta do Caos).
- **Aprovadas (cont.)**: P5 (pista que evolui), P6 (safety car estratégico), P9 (estúdio de
  design completo), P10 (origens da equipe completa), P11 → **Academia de pilotos**, P12 (teto de
  gastos, restrição de túnel de vento, anos de mudança de regulamento), P13 (conselho com voto e
  lobby), P14 (eventos inesperados completa).
- **Recusadas**: P2 (prévia de retorno do pit), P4 (batalhas em destaque), P7 (som ambiente
  reativo), coletiva de imprensa (alternativa da P11).

## Campanha
- **Duração**: sem fim; objetivos da diretoria a cada temporada. (14)
- **Fracasso**: demissão/falência possíveis, mais tolerante nas dificuldades fáceis; demitido pode
  receber proposta de outra equipe. (17)
- **Criação de equipe**: 4 origens (Garagem, Investidor, Montadora estreante, Resgate) + objetivo
  de longo prazo + nível Essencial/Avançado + dificuldade da IA. (16, P10)
- **Motor próprio**: qualquer origem pode escolher motor próprio na criação. (30)
- **P&D**: árvore completa sempre existe; modo Essencial (diretor técnico decide detalhes) ou
  Avançado, trocável a qualquer momento. (31)
- **Tempo**: dias de calendário, com "avançar até o próximo evento". (32)
- **Contratos**: simples — salário + duração → aceita / recusa / contraproposta. (33)
- **Design do carro**: P9 completa; tinta/acabamento **só visual**. (28)
- **Pilotos disponíveis** (resposta livre do usuário): (27)
  - F1, **F2, F3 e F4 com nomes e informações reais**;
  - pilotos **no radar da F1 como agentes livres** (WEC, IndyCar, Fórmula E etc.), também reais;
  - o restante: **pilotos fictícios criados ao longo dos anos**.
- **F2/F3/F4**: simuladas ao fundo (resultados automáticos, sem corridas jogáveis). (27)
- **Mudanças de regras**: Conselho com voto e lobby (P13). Regras mutáveis: pontuação, tipo de
  carro, motor, chassi, pneus, **reabastecimento, corridas sprint, aero ativa/asa móvel,
  calendário**. (35, 36, 37)
- **Eventos**: frequência configurável (desligados/raros/normais/frequentes). (38)
- **Tom dos eventos** (resposta livre do usuário): realista, incluindo acontecimentos dolorosos
  possíveis na vida real. (39)
  - Aplicação pelo Claude: eventos graves e realistas (lesões sérias, fim de carreira,
    cancelamentos por crises, falências) escritos em tom sóbrio de drama esportivo. Como o jogo usa
    **nomes reais**, eventos de natureza criminal ou escandalosa (prisões, doping, escândalos
    pessoais) só atingem **personagens e marcas fictícios**, para não atribuir fatos falsos e
    difamatórios a pessoas reais.

## Modo Edição
- Altera: **nomes e fotos, pinturas e logos, atributos, circuitos** (nomes e fundos). (22)
- Importação: **arquivo único .zip** com manifest, validado antes de aplicar. (23)

## Logo e primeiro marco
- **Logo**: conceito "linha de corrida" (traçado ideal formando o desenho), original, sem imitar a
  logo oficial da F1.
- **Primeiro marco**: base do projeto + corrida simulada — um circuito 2026 com 22 carros,
  pneus com desgaste e tabela de posições.
- **Primeiro circuito**: Interlagos (Brasil).

## Direção visual (2026-11-01)
- Método "mockup primeiro" (inspirado em github.com/halilc4/tabbyspaces): 8 direções em HTML
  puro em `design/mockups/`; o usuário escolheu a **03 · Paddock** (estilo revista impressa).
  (Chegou a indicar a 04 · Retrô 70 e se corrigiu em seguida.)
- Tokens no código: `game/src/ui/ui_style.gd` — papel `#efe9de`, tinta `#141414`, vermelho
  `#E10600`; Archivo Black (títulos/nomes/números) + Archivo Narrow 600 (texto); fios grossos.
- Novas telas: primeiro mockup em `design/mockups/`, depois implementação, depois conferência
  por captura de tela comparando com o mockup.
- **Tabela da corrida** no formato da transmissão: posição, emblema da equipe, SOBRENOME.
- **Emblemas das equipes**: o usuário pediu os símbolos reais. Logos oficiais são marcas
  registradas e não entram no jogo distribuído. Solução aplicada (padrão recomendado; a pergunta
  ficou sem resposta explícita): emblemas **originais** nas cores de cada equipe
  (`game/assets/emblems/`, gerados por `tools/make_emblems.py`) e **importação pelo jogador**:
  uma imagem em `user://import/emblems/<id_da_equipe>.png` substitui o emblema.
- Escopo aplicado (padrão; pergunta sem resposta explícita): menu, corrida e resultado.

## Marco 2 — corrida completa (2026-11-01)
- Mockups aprovados como estão: `design/mockups/m2-a-chuva-radio.html` e `m2-b-safety-car-dados.html`
  (rádio no canto inferior do mapa, radar no canto superior direito, ordens de equipe nos
  painéis, menu DADOS cobrindo o mapa, faixa de status no topo da tabela).
- Rádio com perguntas **só em momentos-chave** (~1 pergunta a cada 8–10 voltas por piloto).
- Incidentes no padrão **realista**: na seca, safety car em ~metade das corridas e 1–3
  abandonos; na chuva, bem mais.

## Estilo das tabelas (2026-11-01)
- Pedido do usuário: linha separando cada piloto e tabelas mais bonitas. Mockups em
  `design/mockups/t-*.html`; escolhida a **C · Folha de cronometragem** (grade completa, cabeçalho
  em tinta), com o **quadrado da posição na cor da equipe** mantendo bom contraste (número
  preto ou branco conforme a luminosidade da cor).
- Pneu: **círculo colorido com a letra + porcentagem de desgaste**.
- Vale para a tabela da corrida, o menu DADOS e o resultado final.

## Marco 3 — modo Grande Prêmio (2026-11-01)
- Mockups `design/mockups/m3-*.html`: telas de configuração, fim de semana e classificação aprovadas
  no conceito.
- **Cenário e pista em 3D** (resposta livre do usuário): cenário mais detalhado e **tridimensional**,
  com câmera que o jogador gira para ver de outros ângulos. Substitui o cenário 2D proposto.
- **Treinos livres** (resposta livre): o jogador **monta um programa** combinando blocos
  predefinidos e os pilotos seguem. Pode **jogar** o treino (acompanhar a execução) ou **simular**
  (resultados aleatórios desses programas).
- **Classificação**: o jogador escolhe o pneu e o momento de sair para a volta rápida (pista
  evolui; risco de tráfego, bandeira vermelha e chuva).
- **Sprint**: formato real 2026 — TL1, classificação sprint, corrida sprint (~1/3 da distância,
  sem parada obrigatória, pontos para o top 8), classificação e corrida.
- **Visual 3D** (respostas em múltipla escolha): **tudo em 3D** (o mapa 2D sai), **relevo
  aproximado** por pista (subidas/descidas conhecidas, valores provisórios) e estilo **mais
  realista** (texturas, sombras, iluminação). Texturas geradas por código (ruído procedural), pois
  bibliotecas de assets estão bloqueadas na rede; protótipo em Interlagos para aprovação antes de
  estender aos 22 circuitos.
- **Protótipo 3D** (design/mockups/png/3d/): usuário pediu **mais realismo antes** de seguir com o
  resto do Marco 3 e vai **liberar kenney.nl e polyhaven.com** na rede para usar modelos e
  texturas CC0 (registrar origem/licença em docs/THIRD_PARTY.md). Enquanto isso: detalhes de pista
  independentes de assets (brita, barreiras, prédio dos boxes, grid).
- **Tempo acelerado no 3D** (múltipla escolha): continua 3D; no **4× e 8×** a câmera vai sozinha
  para a **vista geral** e volta à câmera anterior no 1×/2×. Se o jogador trocar a câmera enquanto
  acelerado, vale a escolha dele. (Sem mapa 2D: o custo do 3D não depende da velocidade.)

## Reformulação visual — direção Garagem (2026-11-02)
- Usuário pediu reformulação profunda dos menus (Paddock deixa de ser obrigatória). Três direções
  em `design/mockups/v3-*` (Garagem, Central da equipe, Largada); escolhida a **Garagem**:
  ambiente escuro de box, o carro da equipe iluminado como destaque, a cor da equipe tinge os
  destaques; vermelho = marca e ação principal; fonte Titillium Web (OFL) — trocada pela Kanit em 2026-11-10.
- Implementadas como referência de qualidade: **tela inicial** e **configuração do GP**. As demais
  telas seguem Paddock até serem migradas (UiStyle tem as duas seções; ver CLAUDE.md).
- Carro em destaque: ilustração vetorial **original** (`tools/make_car_art.py`), uma por equipe.
- **Logos oficiais**: usuário pediu; continuam fora do repositório (marcas registradas). Para o
  APK pessoal: pasta `game/local/emblems/` (ignorada pelo git) ou `user://import/emblems/`.
- **Aprovadas** (múltipla escolha): tela inicial e configuração do GP na Garagem viram o padrão.
  Ordem de migração: painel do fim de semana → treino ao vivo (mockup próprio antes) →
  classificação → resultados → corrida; depois os ajustes do 3D.

## Campanha — prioridade e primeira camada (2026-11-02)
- **Foco**: a campanha é o modo principal; telas do Grande Prêmio são adaptadas depois.
- **1ª camada** (múltipla escolha): **criação da equipe** (4 origens, motor próprio, objetivo de
  longo prazo, nível Essencial/Avançado, dificuldade da IA) + temporada simples em seguida.
- **Entrada** (múltipla escolha): **equipe real ou criada**; a equipe real entra junto.
- **Grid** (múltipla escolha): a equipe criada é a **12ª equipe — 24 carros**.
- **Temporada da campanha** (mockups aprovados): sede com tempo em dias, campeonatos e relatório da
  diretoria. Meta = posição final nos construtores (origem ou nível do carro; sobe 1 posição quando
  cumprida). Demissão com a confiança zerada; falência com o caixa negativo. Finanças só no básico
  (contratos, patrocínios e P&D ficam nas próximas camadas).
- **Logos oficiais** (usuário joga só no celular pessoal): ficam fora do repositório; o usuário envia
  as imagens, o Claude padroniza e devolve um zip para `game/local/emblems/` (ignorada pelo git).

## Tela de corrida na Garagem e box (2026-11-02)
- **Layout aprovado** (mockup v7): pista 3D maior (916×462), cartões de controle baixos, ordens de
  equipe em botão com popover, câmera por botões diretos, logos e rostos do usuário.
- **Pneu**: a vida do pneu dos **seus** carros é uma barra que esvazia; dos **rivais** só composto +
  **idade em voltas** (desgaste exato é telemetria interna). A torre alterna intervalo **à frente** e **líder**.
- **Fotos de pilotos** (uso pessoal do usuário): só o **rosto**, recortado por `tools/prepare_portraits.py`
  para `game/local/drivers/` (ignorada pelo git). Sem foto (F2/F3, equipe criada): círculo com iniciais.
- **Chamar para o box** abre uma **tela própria**, sem pausar a corrida (fica em **1× ou 2×**), com todas
  as opções da parada. Recursos escolhidos (múltipla escolha): **estoque limitado de pneus** (jogos novos
  e usados por composto; no GP vem da classificação), **ajustes do carro** (ângulo da asa dianteira, troca
  de asa, reparo parcial do assoalho, cada um custa tempo parado) e **parada dupla** (fila no box; decidir
  a ordem). Execução: **mini-jogo de toque na hora certa** (ganha ou perde décimos). Não escolhido: modos
  seguro/agressivo da equipe de box. A "prévia de retorno do pit" (P2) segue recusada.
- **Indicadores na torre** (ícones com formas diferentes, não só cores): relógio **roxo** = melhor volta
  da corrida; triângulo **amarelo** "!" = piloto sob investigação; círculo **vermelho** "!" = punição de
  tempo ainda não cumprida.
- **Investigação** (nova regra, pedido do usuário): um toque entre carros abre investigação do causador
  (1–2 voltas); o veredito mantém a chance atual de punição (50%) ou arquiva sem punição.
- **Punição de tempo no box por escolha**: na tela do box o jogador decide cumprir a punição parado
  agora (soma ao tempo parado) ou levá-la ao fim (soma ao tempo final). Drive-through segue como está.
- **Cor da equipe como ambiente** (ideia do usuário): todos os menus, inclusive a corrida, passam a ter o
  fundo tingido pela cor da equipe gerenciada (paredes, painéis e pista). Um único ponto no `UiStyle`
  (cor ativa da equipe) controla; aplicado na migração da tela de corrida e das demais.
- **Câmera pela torre**: tocar na linha de um piloto segue o carro dele na pista; tocar de novo volta à
  vista geral. Os botões "Seguir ALB/SAI/Líder/Geral" sobre a pista saem.

## Tela de corrida e tela do box implementadas (Garagem)
- Corrida na Garagem: barra de topo (velocidade 1×–8×, Dados, selo de bandeira SC/VSC/vermelha, voltas),
  pista 3D 916×462 com cantos arredondados, dois cartões dos seus carros e torre de 320 px.
  Fundo na cor da equipe do jogador (também na tela do box).
- Tocar na linha da torre segue o carro; tocar de novo volta à vista geral. Botões "Seguir…" removidos.
- Tela do box (`PitScreen`) não pausa a corrida: limita a 1×/2× e restaura a velocidade ao fechar.
  Nada vale até "Confirmar box". Parada dupla: só este carro · companheiro na volta seguinte · junto (fila).
- Mini-jogo de toque (`PitTapOverlay`): carro parado = 1×; verde perfeito −0,3 s, fora do verde +0,6 s;
  sem toque a parada fica neutra (IA e simulações em lote nunca passam por ele).
- Decidido sem perguntar durante a ausência do usuário (revisar se quiser): ao fechar a tela do box a câmera
  volta ao que era antes; o companheiro na parada dupla usa o mesmo composto, jogo novo; pista seca deixa
  intermediário/chuva apagados (ainda escolhíveis).
- Flags de captura: `--pit` (abre a tela do box) e `--tap` (leva um carro ao box e abre o mini-jogo).

## Rostos e ambiente nos menus (decisão do usuário: "Rostos + ambiente nos menus")
- Rostos (só locais, `game/local/drivers/`; sem foto, iniciais na cor da equipe): placas da tela inicial,
  cartões dos pilotos no painel do fim de semana, vencedor do GP, cartões da corrida, rádio, box e resultado.
- Ambiente na cor da equipe: já vem de `ScreenKit.garage_page` em todas as telas Garagem (início, GP, fim de
  semana, treino, campanha, corrida, box). A classificação ao vivo também foi migrada (mesmo layout do treino).

## Balanceamento do desgaste de pneus (pedido do usuário, valores PROVISÓRIOS)
- Problema: em corridas curtas (25%) o desgaste crescia na proporção cheia (÷ duração) e o pneu morria em ~6–8
  voltas, com 2–3 paradas em 18 voltas.
- Ajuste: o multiplicador de corrida curta agora é `1 / duração^0,5` (`RaceSim.WEAR_SHORT_RACE_EXP`) e o desgaste
  base dos compostos secos caiu ~9% (macio 0,042 · médio 0,028 · duro 0,020 por volta).
- Resultado medido (`tools/race_report.gd --weather=dry`, 4 sementes, Interlagos): 25% → quase todos 1 parada;
  50% → 1–2; 100% → 2 (às vezes 3 com SC). Ferramenta ganhou `--weather=dry`.
- Rever depois com a pesquisa de atributos e circuitos de alto desgaste (`tyre_wear_factor`).

## P&D (árvore do carro) e Fábrica — respostas do usuário (2026-11-02), mockups v9 aguardando aprovação
- Referência: árvore do F1 2017 (Codemasters): 4 departamentos (Motor, Aerodinâmica, Chassi, Durabilidade), cada um
  com 4 categorias em braços (as duas últimas sempre "Eficiência do departamento" e "Controle de qualidade") e nós
  menor (hexágono) / importante (quadrado) / definitiva (quadrado grande). Motor só desenvolve com motor próprio.
- **Moeda: dinheiro do orçamento** (sem Pontos de Recurso). Cada nó tem custo em US$ mi.
- **Tempo: dias de calendário**, com limite de projetos simultâneos definido pela fábrica.
- **Carro do ano seguinte: duas abas (carro atual / próximo), mesma reserva de dinheiro e de projetos.**
- **Fábrica: 4 estruturas** com níveis 1–5: Túnel de vento e CFD · Simulador e centro de dados · Fábrica de peças e
  controle de qualidade · Marketing, mídia e patrocínios. Uma obra por vez em cada estrutura.
- Modo Essencial (diretor técnico escolhe os projetos dentro de um teto de gasto) × Avançado (jogador escolhe),
  trocável a qualquer momento (decisão anterior #31).
- Efeito na pista (PROVISÓRIO): nós somam à nota do carro (`car_rating`); durabilidade reduz falhas. Valores de custo,
  prazo, nota e níveis dos mockups são exemplos.

### P&D e Fábrica implementados (mockups v9 aprovados pelo usuário)
- `CarDevelopment` (sem tela): 92 nós (4 depts × 4 braços); custo em US$ mi, dias de calendário, vagas de projeto =
  nível da fábrica de peças (mín. 2); chance de acerto = 58% + túnel (aero) ou fábrica de peças (demais) + nós de
  qualidade; defeito de produção devolve metade do dinheiro; resultado parcial rende metade do efeito.
- Efeitos: nós "perf" somam à `car_rating` da equipe; "rel" reduz quebras (`failure_mult`); "eff" reduz dias do
  departamento; "qual" soma chance de acerto. Simulador aumenta o ganho dos treinos; marketing, o patrocínio.
- Virada de temporada: o carro do ano seguinte vira o atual; o carro velho deixa 50% do bônus. Projetos do carro
  velho não terminados são perdidos.
- Modo Essencial: o diretor técnico preenche as vagas livres (teto US$ 40 mi/mês, 30% para o carro do ano seguinte),
  com foco escolhível; no Avançado nada é automático. Trocável a qualquer momento.
- Telas: `campaign_car_screen` (Carro) e `campaign_factory_screen` (Fábrica), abas na sede (`ScreenKit.campaign_nav`).
  Capturas: `--car` / `--factory` (+ `--fresh --demo --team=<id>`).
- Pendente: IA das outras equipes não desenvolve (o jogador pode ultrapassar com o tempo); balancear custos/efeitos.

## IA rival e Pessoal/Contratos (2026-11-02)
- **IA rival (implementada)**: as outras equipes evoluem a nota do carro ao longo do calendário: ganho anual =
  3,0 (fácil 2,0 · difícil 4,5) × fator do ranking (mais estrutura, mais ganho) × sorte da temporada (0,55–1,45);
  na virada guardam 50% do ganho. A meta da diretoria usa a nota de base (não muda no meio do ano).
- **Pessoal e contratos — respostas do usuário**: escopo = **pilotos + diretor técnico e engenheiros**; contratos
  **vencem na virada** e a negociação é **a qualquer hora** (troca só vale na virada; piloto de outra equipe só depois
  que vence ou pagando multa); a **IA também renova, dispensa e contrata na virada** e os que sobram viram agentes
  livres. Contrato simples: salário + duração → aceita / recusa / contraproposta.
- Mockups v10 (`v10-1-pessoal`, `v10-2-negociacao`) aguardando aprovação. Técnicos de exemplo são fictícios; salários
  e notas PROVISÓRIOS. A aba "Pilotos" da sede passa a se chamar "Pessoal".

### Pessoal e contratos implementados (mockups v10 aprovados)
- `Personnel` (sem tela): contratos de pilotos e técnicos, mercado (livres, F2/F3, outras equipes, agentes livres reais
  PROVISÓRIOS em `free_agents.json`, técnicos FICTÍCIOS em `staff_pool.json` via `tools/make_staff_pool.py`), salário
  pedido por nota, avaliação aceita/contraproposta/recusa (apelo da equipe pelo ranking do carro), multa de 50% do salário
  restante para tirar alguém de outra equipe, assinaturas valem na virada. Folha entra no custo por corrida.
- Virada: a IA renova (≈70% + nota−75), dispensa e contrata (equipes melhores escolhem primeiro); o jogador recebe os
  contratos; vaga de piloto vazia é preenchida automaticamente (melhor custo-benefício). Grid sempre com 2 pilotos por equipe.
- Técnicos: diretor técnico reduz dias de todos os projetos e engenheiros melhoram dias e acerto do departamento.
- Tela `campaign_staff_screen` (aba Pessoal; captura `--staff --fresh --team=<id>`).

## Finanças e Patrocínios — respostas do usuário (2026-11-02), mockups v11 aguardando aprovação
- Patrocínio por **zonas do carro com valor** (asa traseira ×1,0 · laterais ×0,9 · bico ×0,7 · asa dianteira ×0,6 ·
  halo ×0,5): um patrocinador por zona, contrato de 1 a 3 anos, valor por corrida e bônus por pódio.
- **Marcas fazem ofertas** (mudam todo mês) conforme a influência; o jogador aceita, recusa ou pede mais.
- **Marcas reais só em texto, sem logos**, categorias seguras (sem tabaco/apostas).
- **Finanças = resumo claro**: receitas × despesas da temporada, projeção do caixa, histórico das temporadas.
  Empréstimo e teto de gastos ficam para depois (P12).

### Finanças e Patrocínios implementados (mockups v11 aprovados)
- `Sponsorship` (sem tela, `data/sponsors.json`, 28 marcas reais só em texto): patrocínio inicial escalado para o
  valor base da campanha (equilíbrio preservado); ofertas por zona mudam todo mês (3 marcas de nível ≤ influência);
  "pedir mais" 1× por oferta (chance 35% + 5%×influência de subir 15%, senão a marca desiste); rescindir paga multa
  (meia temporada por ano restante); contratos vencem na virada.
- Livro-caixa (`Campaign.ledger`): patrocínios, bônus por pódio, prêmio, operação, folha, manutenção, P&D, obras,
  contratos/multas e dívida; histórico do caixa por rodada (`cash_log`) e projeção do fim da temporada.
- Abas da sede: Início · Campeonatos · Pessoal · Carro · Fábrica · Patrocínios · Finanças.
- Efeito do marketing mudou: a fábrica sobe a influência (nível das marcas) e o valor das ofertas (×), não multiplica mais o
  patrocínio já contratado. Balanceamento: com folha de pagamento e manutenção, o saldo por corrida fica ligeiramente
  negativo para a maioria — o prêmio do fim da temporada fecha a conta (PROVISÓRIO).

## Dados reais — atributos dos pilotos (respostas do usuário, 2026-11-02)
- **6 atributos + potencial** (0–100): ritmo, classificação, regularidade, ultrapassagem/defesa, chuva, gestão de pneus.
  A nota geral é a média ponderada (30/15/15/20/10/10). Entram na simulação: ritmo (volta), classificação (volta lançada),
  regularidade (erros, incidentes, problemas no treino), ultrapassagem (vantagem na disputa), chuva (perda de tempo
  molhado), pneus (desgaste); idade/potencial mudam as notas na virada da campanha (jovens sobem, > 33 anos caem).
  F2/F3 e agentes livres sem atributos usam a nota geral.
- **Dados verificados**: nascimento e títulos mundiais até 2025; equipes: chefe de equipe, diretor técnico (só os
  confirmados), estreia e títulos de construtores; o resto é null ("—"). **Altura, peso, vitórias e pódios** ainda não
  entram: as buscas e o acesso a páginas de estatísticas na nuvem não deram fonte confiável (nada inventado).
- Os valores dos atributos são **estimativa do projeto** (resultados 2024–2025 e reputação), não dados oficiais.
- **Ficha do piloto implementada** (mockup v12 aprovado): toque num piloto (seu ou do mercado) abre a ficha; "Negociar/Renovar" leva à folha de contrato; técnicos vão direto à negociação. Captura: `--staff --fresh --team=<id> --profile=<id>`.

### Dados reais pesquisados (2026-11-02, sites liberados pelo usuário)
- Retrato de **02/11/2026 (após o GP do México, 20 rodadas)** em `tools/research/snapshot_2026-11-02.json`, com fontes: Wikipedia
  (carreira e títulos), RacingNews365 (altura e peso; chefes de equipe), PlanetF1 (alturas de 10 pilotos e nascimentos conferem),
  ESPN (pontos de pilotos e construtores). Bearman: PlanetF1 (1,88 m) × RacingNews365 (1,84 m) em conflito -> altura vazia.
- **Notas dos carros recalibradas pela temporada real**: 74 + 19×raiz(pontos/líder): Mercedes 93, Ferrari 91, Red Bull 88,8,
  McLaren 88,5, Racing Bulls 81,9, Alpine 80,3, Haas 78,2, Audi 77,9, Williams 76,6, Aston Martin 76, Cadillac 74.
- **Atributos dos pilotos**: base estimada (reputação, 2024-2025) ajustada pelo desempenho de 2026 contra o companheiro (até ±5);
  Antonelli (campeão de 2026, 9 vitórias) tratado à parte. Continua estimativa, não dado oficial.
- Chefes de equipe: Stella, Wolff, Mekies, Vasseur, Vowles, Permane, Newey (Aston Martin), Komatsu, Wheatley, Lowdon; Alpine sem
  chefe oficial (Briatore assume as funções, Steve Nielsen é diretor-geral). Diretores técnicos só onde há fonte recente
  (Waché, Fallows, Elliott (CTO da Alpine), Chester); o resto fica "—".
- Nota técnica: o `WebFetch` não resolve esses sites; a pesquisa foi feita com `curl` no terminal (a rota de rede é outra).

## Eventos inesperados e Conselho de regras — respostas do usuário (2026-11-02), mockups v13 aguardando aprovação
- **Eventos (4 tipos)**: pilotos (lesão, crise emocional, proposta de outra equipe), calendário (corrida cancelada), equipe e
  fábrica (incêndio, peças com defeito, patrocinador sai) e mercado/finanças (crise econômica, apoio do país-sede).
  Tom sóbrio; criminal/escandaloso só com personagens fictícios. Frequência configurável (desligados/raros/normais/frequentes).
- **Resposta: consequência automática com aviso** (sem escolhas): cartão ao avançar o tempo + lista de notícias na sede.
- **Conselho de regras (1ª versão)**: pontuação, corridas sprint e regra de pneus; valem na temporada seguinte.
- **Votação**: todas as equipes votam (IA pelo próprio interesse); o jogador só vota, **sem lobby**; maioria simples
  (empate barra a proposta).

### Eventos inesperados e Conselho de regras implementados (mockups v13 aprovados)
- `CampaignEvents` (`data/events.json`): sorteio por dia (raros ≈1/60 dias, normais ≈1/28, frequentes ≈1/14), 10 eventos em 4 categorias,
  consequência automática + notícia. Lesão troca o titular por um reserva da F2/F3 no grid (volta depois das corridas de afastamento),
  crise reduz ritmo/regularidade por rodadas, corrida cancelada é pulada no calendário, incêndio atrasa projetos e custa caixa,
  lote defeituoso perde um projeto, patrocinador sai sem multa, avanço adianta um projeto, crise econômica reduz ofertas, apoio do país-sede soma caixa.
- `Regulations` (`data/rules.json`): pontuação, número de fins de semana sprint e compostos obrigatórios; 3 propostas por fim de temporada, todas as
  equipes votam (IA por força do carro + 15% de ruído), jogador só vota, maioria simples, empate barra; valem na temporada seguinte e entram nos
  fins de semana (`points_race`, `sprint`, `min_dry_compounds`).
- Telas: cartão de evento na sede (`EventCard`), lista e frequência (`NewsSheet`, botão Notícias), `campaign_council_screen` (aba Conselho, botão no relatório).

### Ajustes de jogabilidade pedidos após testar o APK (2026-11-02)
- **Som na corrida** (muda a decisão antiga de deixar som fora): ronco de fundo de vários carros, passagens de carro
  alternadas (3 variações com efeito Doppler, em intervalos aleatórios), torcida em loop, torcida vibrando nas ultrapassagens
  (mais forte com os carros do jogador) e na bandeirada, semáforo da largada, pistola do box nas paradas do jogador, clique de
  rádio e alerta de bandeira/safety car. Sons **originais por síntese** (`tools/make_sounds.py` → `game/assets/audio/`);
  botão de som na barra da corrida. Código: `src/audio/race_audio.gd` (só escuta os sinais do RaceSim).
- **Zoom da pista**: pinça com dois dedos (tratada à mão, porque no celular o gesto chega como dois toques), botões + / −
  na pista e roda do mouse; distância entre 40 e 4000 m.
- **Bolinhas na cor da equipe** no lugar dos carros 3D; os carros do jogador são maiores e têm anel branco — sem siglas.
- **Letra maior em todo o jogo**: `UiStyle.fs()` — até 22 px cresce 20% (12 → 14), títulos ganham +4 px. Tudo passa por ela.
- **Arrastar para rolar** em todas as listas, tabelas e faixas laterais: `DragScroll` lê o arrasto antes dos botões; arrastar
  não aperta botão; inércia ao soltar. Colunas que passam do fim da tela rolam (`ScreenKit.scroll_column`), a barra de abas da
  campanha e os blocos do treino deslizam para o lado, e a tabela de Dados da corrida desliza para o lado.

### Marcadores estilo MM3, zoom só por pinça e som refeito (2026-11-03)
- **Marcador do carro** (`CarMarker3D`): disco plano na cor da equipe com o **número do piloto** por cima, sempre de frente
  para a câmera e com tamanho constante na tela; carros do jogador maiores e com anel branco; o líder desenha por cima.
  Testado número × logo da equipe dentro da bola: **número venceu** (identifica o piloto; o logo repete nos dois carros e some pequeno).
- **Cores de equipe distintas**: Williams passou de `#1868DB` para `#1347F5` (estava quase igual à Red Bull); teste garante distância mínima.
- **Zoom**: só pinça com dois dedos (e roda do mouse). **Sem botões + / −** na tela.
- **Som refeito**: a 1ª versão soava como sirene (tons puros que deslizam + alerta de dois tons). Agora cada explosão do motor é um
  estalo áspero com irregularidade, passagens com Doppler sobre cada estalo, avisos viraram toques curtos. Segue por síntese (`tools/make_sounds.py`).

### Corrida refeita estilo MM3 e classificação jogável (2026-11-03, mockups v14)
- **Corrida**: a pista 3D ocupa a **tela toda**; por cima, barra de topo (voltar, GP, pausa/velocidades, selo do clima, Dados, som, volta),
  **cartões dos seus pilotos na vertical à esquerda** (236 px, foto de 62 px com a posição num selo, sem a fileira de pneus — o pneu
  se escolhe na tela do box) e a **torre à direita** (290 px). Painéis são "vidro escuro" translúcido (`UiStyle.G_GLASS`).
- **Radar de chuva saiu da pista**: vive em **Dados > Clima**; na barra fica só um selo ("Seca · chuva 67% em 6–8 v") que abre essa aba.
  O rádio virou faixa baixa no centro da área livre.
- **Classificação jogável**: a mesma pista 3D mostra os carros andando (volta de saída, lançada e de entrada) via `TrackFeed`; o jogador
  escolhe o pneu e manda cada piloto sair (como já era), vendo a volta acontecer. Tocar na foto segue o carro. Nível de controle escolhido:
  **ver ao vivo e mandar sair** (sem ordens durante a volta e sem setores — ficam como ideia futura).
- **Bug corrigido**: `QualiSim.advance` e `PracticeSession.advance` descartavam o resto do quadro (a 60 fps e 4× cada quadro dá menos de um
  passo), então o relógio **não andava** na tela e só dava para "simular". Agora acumulam o resto (teste `test_session_clock`).

### Fundo dos logos e logos de volta (2026-11-03)
- Campo opcional `emblem_bg` em `teams_2026.json` define o fundo do quadradinho do logo (usado por `TeamEmblems._frame_color`).
  McLaren **laranja** `#FF8000` (caía no preto porque o laranja passa do limite de luminância); Racing Bulls **azul-marinho** `#26398C`
  (melhor contraste com o logo branco e distinto da Red Bull e da Williams; testado contra vermelho, azul real e azul escuro).
- Os logos das equipes voltaram nos cartões dos pilotos (canto da foto) e na tabela da classificação. Nos marcadores da pista 3D continua o número.

### Equilíbrio de forças, notas, incidentes, largada e pódio (2026-11-03)
- **Notas dos pilotos (definidas pelo usuário)**: Verstappen 96, Leclerc 93, Hamilton 92, Antonelli 90, Alonso 89, Norris 88,
  Russell 87, Bearman 85, Sainz 84, Piastri 83, Gasly 81, Hadjar/Hülkenberg/Pérez 80, Albon 79, Bortoleto/Ocon 78, Lawson 77,
  Lindblad/Bottas 75, Colapinto/Stroll 74. Atributos por perfil (reputação + estatísticas de carreira) em `tools/enrich_drivers.py`,
  com média ponderada exatamente igual à nota.
- **Base e outras categorias** (`tools/rescale_feeder_ratings.py`): F2 64–78, F3 50–70 (escolha do usuário), IndyCar/WEC/FE topo 84,
  mediana ~78, piores abaixo de 74. Colton Herta saiu da F2 (é da IndyCar; já está nos agentes livres).
- **Carros mais equilibrados (estilo 2012)**: escala 79–90 (`tools/enrich_teams.py`); `CarForm` dá a cada equipe uma forma por GP
  (variação normal, afinidade com a pista e 20% de chance de fim de semana muito bom/ruim). Pesos calibrados com
  `tools/balance_report.gd` (Shapley do R² da posição final): **sem incidentes, seco: carro 53,6% · piloto 23,6% · resto 22,7%**
  (alvo 55/25/20). Com incidentes e clima, Alpine, Haas e Racing Bulls venceram corridas em 30 GPs de teste.
  `CAR_K` 0,07→0,105, `DRIVER_K` 0,035→0,019, `RACECRAFT_K` 0,012→0,009. Equipe criada: 77–82 na nova escala.
- **Mais erros e quebras**: erros de piloto 0,0013→0,0024 por volta (novo: travada/escapada com pneu "quadrado"; rodadas danificam a asa
  com mais frequência; escapadas podem danificar o assoalho); quebras 0,0004→0,0018, 35% delas parciais (o carro segue mais lento até
  o fim). Resultado na seca: ~2,5 abandonos por corrida (0 a 5).
- **5 luzes de largada** (`StartLights`): acendem uma a uma, espera variável e apagam — só então a corrida começa (som sincronizado).
- **Bandeira quadriculada** ao lado do nome na torre para quem recebeu a bandeirada.
- **Pódio animado** (`PodiumView`): 3º, 2º e vencedor sobem nos degraus com foto, logo e confete; botão leva ao resultado completo.
- Correção: a herança de desenvolvimento da IA na virada era calculada equipe por equipe, mudando a ordem das seguintes; agora calcula tudo antes.

### Torre estilo TV, bateria, ultrapassagens, animações e cartão do piloto (2026-11-03)
- **Torre** (`StandingsPanel`, 266 px): posição na cor da equipe · emblema · seta verde/vermelha ao ganhar/perder posição (vira bandeira
  quadriculada após a bandeirada) · **sigla de 3 letras** · diferença (ou NO BOX em vermelho, RODOU, FORA) · pneu · idade/vida ·
  **extras na ponta direita, alinhados** (volta mais rápida e investigação/punição; cabem os dois). Volta atual no cabeçalho da torre
  (o contador vermelho da barra de cima saiu). Classificação também usa as siglas.
- **Bandeira do país** translúcida atrás do nome do GP (`ScreenKit.flag_title`; bandeiras flag-icons, MIT; `country_code` nos circuitos).
- **Bateria**: Equilíbrio recarrega +5%/volta (antes 0), Carregar +18%, Usar −14%; o bônus de ultrapassagem gasta 3% e só é usado quando
  faz diferença, no máximo uma vez por volta (antes era gasto em toda tentativa e a bateria vivia vazia). Largada com 80%.
- **Ultrapassagens um pouco mais fáceis** (vantagem mínima 0,45→0,40 s, dificuldade da pista 1,5→1,4, ar sujo 0,3→0,25 s): ~1,2–1,4×
  mais trocas de posição. Equilíbrio conferido depois: carro 53,6% · piloto 23,2% · resto 23,2%.
- **Animações na pista** (`MarkerMotion`): ultrapassagem = o carro de trás passa por dentro do outro em ~1,2 s; rodada/escapada = sai da
  pista (anel amarelo piscando), para e volta; batida/quebra = fica parado fora da pista, apagando, por ~14 s.
- **Cartão do piloto**: faixa na cor da equipe, logo ao lado da foto, posição que pulsa verde/vermelho ao mudar, velocímetro no ritmo e
  ícone de bateria com a carga (raio ao usar, seta ao carregar); tocar no cartão segue o piloto na pista (cartão destacado).
- Correção: o fundo vermelho do `CutButton` ficava cinza depois de o botão voltar a ficar ativo.

### Decisões a partir da análise externa (2026-11-03)
- **Classificação** (fazer primeiro): (1) **abortar ou repetir a volta** — quando a volta lançada é comprometida (tráfego, erro), o
  rádio oferece continuar, abortar e tentar de novo, ou voltar ao box; sem resposta, o piloto decide. (2) **Plano de 1 ou 2 voltas
  rápidas** por saída. (3) **Objetivo da volta (garantir tempo × buscar o limite) é decidido pelo PILOTO**, não pelo jogador: depende da
  "leitura de corrida" (regularidade + ultrapassagem/defesa, sem atributo novo), da situação da sessão (zona de eliminação, tempo,
  disputa da pole) e, na campanha, da situação no campeonato. Janela de saída com previsão de tráfego: **não**.
- **Corrida** (depois): manter os botões de ritmo e bateria e **somar planos** com duração (atalhos; o piloto ajusta ritmo e bateria
  durante o plano); **reagir à parada do rival** (cobrir / estender / manter); **desacelerar em momentos-chave** (opção). Previsão de
  retorno do box e engenheiro explicando o resultado: não por enquanto.
- **Implementado (classificação)**: `QualiSim.choose_lap_mode` (garantir: +0,10 s e metade do risco; limite: −0,12 s e 1,8× o risco; acerto
  da escolha 55–95% pela leitura de corrida; líder do campeonato evita risco desnecessário, a partir da metade da temporada); plano
  1/2 VOLTAS no cartão; problema da volta sorteado no início e revelado no meio (25–70%) → rádio Continuar / Abortar e tentar de novo
  (volta lenta até a linha, pneu usado) / Voltar ao box; 25 s de sessão para responder, senão o piloto decide; rivais decidem sozinhos.
  "Pausa em decisões" (padrão SIM) baixa a velocidade para 2× quando o rádio pergunta.

### Campanha — próximas frentes (2026-11-04)
O usuário marcou as quatro frentes: pilotos novos ao longo dos anos, estúdio de design, regras técnicas que mudam, dinheiro e pessoas.
- **Aposentadoria**: idade mínima 32 e máxima 47; a média fica em 36–37 anos, com exceções (pilotos muito bons ou muito
  ruins podem fugir da curva).
- **Corpo técnico**: além do chefe de equipe e dos pilotos, cada equipe tem **somente 4 cargos**, escolhidos pelo Claude como os
  mais importantes da vida real. Nomes **reais** de 2026 quando encontrados em fonte; senão, nomes genéricos. Cada um tem
  **nota**, como os pilotos, e influencia diretamente a qualidade dos treinos livres, o desenvolvimento das atualizações do carro etc.
- Ordem de trabalho: (1) aposentadoria + pilotos novos + corpo técnico; (2) regras técnicas que mudam; (3) dinheiro e pessoas;
  (4) estúdio de design (precisa de mockups antes).
- **Implementado (2026-11-04) — carreiras** (`DriverCareer`): risco de aposentadoria por idade de 32 a 47 (craques ×0,55, fracos ×1,4,
  sem vaga ×1,8, com contrato ×0,4; o seu piloto cumpre o contrato). Medido em 4 campanhas × 20 anos: **média 36,8** em regime
  estável (os veteranos de 2026 puxam a média dos primeiros anos para cima). A base (F2/F3) e os pilotos de outras categorias
  agora são da campanha: evoluem para o potencial, os 6 melhores da F3 sobem para a F2, F2 com mais de 26 anos ou excedente fica
  "sem vaga", e **pilotos novos fictícios** (16–18 anos, nomes de `data/name_pool.json`, 8% de chance de "joia") completam a F3
  todo ano — em 20 anos ~20 deles chegam à F1 por campanha. Idade da base: ano conhecido ou estimado (`tools/add_ages.py`).
- **Implementado (2026-11-04) — corpo técnico** (`data/staff_2026.json`, `tools/make_staff_2026.py`): 4 cargos escolhidos pelo
  Claude — **diretor técnico** (todos os departamentos de P&D), **chefe de aerodinâmica** (depto. aero), **projetista-chefe**
  (chassi, durabilidade e motor) e **diretor de engenharia de pista** (ganho dos treinos livres: ±1,2% por ponto acima de 75).
  34 dos 44 nomes são reais com fonte (cargo da equipe em `real_title`); sem fonte, nome fictício. Notas = estimativa.
  Equipes da IA: corpo técnico melhor desenvolve o carro mais rápido (±1,5% por ponto da média acima de 82) e treina melhor;
  na virada a IA renova (85%) ou contrata o melhor livre do cargo. Substituiu os 5 cargos antigos (saves antigos são refeitos).

### Campanha em 3 categorias — F3, F2 e F1 (2026-11-04, a fazer depois das frentes já combinadas)
- Começar a campanha na **F3, F2 ou F1**, com equipe real da categoria ou equipe criada. Os **3 campeonatos** correm sempre
  (as categorias em que o jogador não está são simuladas rodada a rodada, com tabelas atuais).
- **Acesso e rebaixamento automáticos** todo ano, para todas as equipes (inclusive a do jogador): campeão de construtores da F3 sobe
  e o último da F2 desce; campeão da F2 sobe e o último da F1 desce. O número de equipes por categoria nunca muda.
- **Grids reais**: F1 11×2, F2 11×2, F3 10×3. Equipe criada entra **no lugar** de uma equipe da categoria inicial.
- **Formato real** na F2/F3: um treino, classificação de sessão única, sprint com os 10 primeiros invertidos e corrida principal com
  parada obrigatória.
- **Equilíbrio na F2/F3** (carros iguais): ~30% carro / 50% piloto / 20% decisões; F1 continua 55/25/20.
- Equipe promovida/rebaixada **mantém os pilotos com contrato** (a IA pode trocar quem não tiver nível).
- Equipe que sobe para a F1 entra com o **carro mais fraco**, motor de fornecedor e **verba de entrada** para montar a fábrica.
- **Tabelas novas** (design inovador, mockup antes): grade de resultados por corrida (cores de pódio/pontos/abandono), destaques do
  top 3 com fotos e logos, e zona de acesso/rebaixamento nos construtores.
- **Nomes, fotos e logos oficiais** de F2/F3 2026 enviados pelo usuário: ficam só em `game/local/` (fora do git, APK pessoal),
  como já é com F1. Fotos precisam de **fundo transparente**: o avatar já pinta o fundo com a cor da equipe ATUAL, então a foto
  acompanha a troca de equipe automaticamente.

### Regras técnicas — implementado (2026-11-04)
Decisões do usuário: o Conselho pode mudar **motor, aerodinâmica, chassi/peso, reabastecimento e calendário**; valem na temporada
**seguinte**; ano de virada embaralha **bastante, mas com lógica**; as regras **mudam a corrida**.
- `TechRules` (efeitos, PROVISÓRIO): motor V6 híbrido (2026) / V8 / V10 / híbrido com mais elétrico (tempo de volta, peso dos modos de
  energia e da bateria, som mais agudo no V8/V10); aerodinâmica ativa / efeito solo (ultrapassar −25% de vantagem exigida, ar sujo
  ×0,6) / asas com DRS (−15%, ar sujo ×1,3); chassi padrão / leve (−0,8 s, pneu ×0,9) / pesado (+0,6 s, ×1,15); reabastecimento
  (largam leves, tanque dura 42% da corrida → pelo menos 2 paradas, +3,5 s parado); calendário 20 ou 22 corridas (saem Madri e Catar).
- Conselho: além das 3 esportivas, **1 proposta técnica por temporada**. Motor, aerodinâmica e chassi novos = **ano de virada**
  (`Campaign.regulation_reset`): notas dos carros se aproximam pela metade, desenvolvimento antigo vale 40%, o carro do ano seguinte
  da P&D vale inteiro, corpo técnico ajuda (±0,12 por ponto da média acima de 82), sorte do fabricante quando o motor muda, ±1 de acaso.
- Correção: a chance de ultrapassagem usava uma segunda conta da vantagem exigida, sem os ajustes (defesa forte já estava somada
  duas vezes); agora uma conta só.

### Elenco oficial F2/F3 2026 e fotos (2026-11-04)
- Zip do usuário (fontes fiaformula2.com / fiaformula3.com): equipes de cada piloto (`series_team`), **Colton Herta volta para a F2
  (Hitech)** — tinha sido removido por engano —, Nico Varrone (F2) e 8 estreantes da F3 entram (notas estimadas). F2 = 22, F3 = 35
  inscritos; tamanhos da carreira passam aos reais (F2 22, F3 30). `tools/sync_feeder_roster.py`.
- Fotos e logos ficam **só em `game/local/`** (rostos via `tools/prepare_portraits.py`, que agora lê F2/F3 e subpastas; logos em
  `game/local/series/f2|f3/`), fora do git, para o APK pessoal.

### Campanha reestruturada a partir do prompt mestre (2026-11-04)
Diagnóstico: a P&D vira bônus direto na nota da equipe (os dois carros, sem peça física); nota única por equipe e pistas sem perfil;
sem componentes/limites; IA só mexe no mercado na virada; finanças sem compromissos futuros; sede sem "assuntos".
Respostas do usuário:
- **Peças: ciclo completo por carro** — pesquisa libera a especificação → fabricar unidades (custo/prazo da fábrica) → instalar em
  cada carro; estrear num piloto só, esperar a segunda unidade ou pagar para acelerar; só o carro equipado ganha o efeito.
- **Carro com 4 características**: velocidade de reta, curvas lentas, curvas rápidas e confiabilidade; cada pista com um perfil;
  aerodinâmica como compromisso; a nota geral continua como resumo.
- **Componentes simplificados com punição**: unidade de potência e câmbio com limite por temporada, desgaste por corrida, risco de
  quebra com peça gasta, punição de grid acima do limite; preparação automática com preferência e aviso antes do GP.
- **Ordem**: ciclo de peças primeiro (com a sede nova), depois finanças/mercado; depois estúdio de design e 3 categorias.
- **Mercado: só contratos futuros** (jogador e IA assinam durante o ano, entrada na virada, cadeia F1→F2→F3); sem troca imediata.
- **IA com perfis por objetivo**: candidata ao título (ritmo e experiência), meio (custo-benefício), reconstrução (potencial, salário).
- **Finanças**: patrocínio garantido × por meta; compromissos futuros separados do saldo; prêmio de construtores pela posição
  oficial. (Simulação "e se" não foi escolhida.)
- **Sede**: próximo GP + até 3 assuntos (NOTÍCIA × DECISÃO) com atalho e "avançar com preparação recomendada" — mockup antes.
- **Tela de peças centrada no carro** (pedido 2026-11-04): carro da categoria visto de cima, nas cores da equipe, com etiquetas
  apontando para cada peça (asa dianteira, asa traseira, assoalho, suspensão, unidade de potência, câmbio). Tocar abre um painel
  com **Usar** (unidades com anel de desgaste e para onde vai cada uma) e **Desenvolver** (direções da próxima versão com efeitos,
  custo, prazo e GP previsto). Mockups v15-2/2b/3/4 aguardando aprovação.
- **P&D ligada à equipe técnica e à fábrica** (2026-11-04): prazo e qualidade das pesquisas dependem das notas do corpo técnico
  (chefe de aerodinâmica, projetista, diretor técnico) e do nível das instalações (túnel de vento etc.).
- **Upgrade pode dar errado**, para o jogador e para a IA: cada pesquisa tem chance de acertar, de render menos ou de piorar
  (correlação túnel × pista); a chance vem da equipe técnica + fábrica + ousadia da direção. O resultado real só aparece na
  pista; o jogador decide voltar à versão anterior, corrigir ou testar mais. Assim a ordem de forças muda ao longo do ano.
- **Interface**: todos os menus novos devem ser os mais bonitos e interativos possíveis, com símbolos no lugar de texto longo
  sempre que der, criativos e simples.
- **Mockups do passo 1 aprovados** (2026-11-04): Peças com carro interativo, Desenvolver com chance de acerto, upgrade que
  falhou, pesquisa concluída e Sede.
- **Upgrade errado só aparece depois da corrida**: o jogador corre um GP inteiro com a peça antes de saber o resultado real
  (mais arriscado); só então decide voltar, corrigir ou testar mais.
- **Implementação (simulação) do ciclo de peças** (2026-11-04): `CarParts` por equipe (jogador e IA). Carro com
  características de fábrica (`car_traits` em teams_2026.json: desvio de reta/lentas/rápidas + confiabilidade) e pistas com
  perfil (`profile` nos circuitos). A árvore de P&D não soma mais direto na nota: os nós de desempenho viram
  **conhecimento** (+15% por ponto no tamanho das peças novas do departamento) e, os do carro do ano seguinte, base do carro
  novo. Desgaste das unidades (asas, assoalho, suspensão) tira rendimento a partir de 60%. Calibração: a IA ganha em média
  +3 de nota por temporada (como antes), mas cada equipe varia de ~+1 a ~+5 conforme acerta ou erra
  (`tools/parts_report.gd`).
- **Menu principal e escolha de equipe aprovados** (2026-11-04, mockups v16): menu só com logo e modos; escolha de
  equipe dentro de cada modo. Ajuste: todos os blocos da fileira de emblemas com a cor de fundo da equipe (não só o
  escolhido). Na Campanha, primeiro a pergunta "Equipe real" × "Criar equipe"; depois a escolha.
- **Campeonato ao vivo na corrida** (2026-11-04, mockups v17 aprovados): pop-up "se terminar assim" de pilotos e de
  construtores só quando a projeção muda a ordem do top 5 (no máximo 1 a cada 3 voltas) e o cartão dourado "título em
  jogo" na hora em que a corrida, terminando assim, decide o título. Só na campanha (no Grande Prêmio avulso não há).
- **Estúdio de design implementado** (2026-11-04, mockups v18): aba Design na campanha. Lançamento do carro na virada:
  nota da crítica 1–5 → bônus das marcas (até US$ 0,9 mi) e confiança da diretoria (−2 a +5). Pinturas especiais valem no
  GP escolhido e zeram a cada temporada.
- **Demissão com proposta** (#17): ao ser demitido, até 3 equipes da metade de baixo do grid oferecem o cargo; aceitar troca
  de equipe no mesmo mundo (grid, histórico, regras), e a equipe antiga passa para a IA.
- **Item 5 — dinheiro e estrutura (respostas de 2026-11-04)**: **teto de gastos com trava rígida** (não deixa gastar além
  do limite anual: projetos e peças ficam bloqueados quando acaba); **restrição de túnel de vento pela posição do ano
  anterior** (campeão ~70% do tempo de pesquisa aerodinâmica, último ~115%; muda dias e chance das pesquisas de aero, também
  para a IA); **empréstimo: banco com juros e adiantamento de patrocínio**; **academia de pilotos fica para depois**.
- **3 categorias — fase 1 aprovada** (2026-11-04, mockups v20): F2 e F3 correm em paralelo (simuladas rodada a rodada,
  nomes reais das equipes; emblemas originais no jogo, logos oficiais só em `game/local/`), tabelas novas das 3 categorias,
  acesso/rebaixamento das equipes no fim do ano (campeão da F3 ↑ F2, último da F2 ↓; campeão da F2 ↑ F1, último da F1 ↓),
  equipe que sobe para a F1 com o carro mais fraco, motor de fornecedor e verba de entrada. **Sua equipe rebaixada**: ela
  desce para a F2 e você recebe propostas de equipes da F1 (como na demissão). Jogar na F2/F3 = fase 2.
- **Auditoria e calibragem da economia** (2026-11-08, pedido "avalie o que dá para melhorar" → "1 e 2 juntos"): uma temporada
  no modo Essencial quebrava a equipe (caixa de 140 → 2 na rodada 18, falência na 2ª temporada) e o carro piorava. Correções:
  manutenção da fábrica pela metade; o teto de gastos reserva a operação e a manutenção do resto do ano (`cap_left_rd`); o
  diretor técnico (Essencial) tem verba mensal (caixa acima de US$ 25 mi + o que a temporada ainda rende, dividido pelos meses,
  limitado ao teto) e gasta 70% em **pesquisa de peças** (a árvore agora só dá conhecimento); o diretor comercial fecha as
  zonas de patrocínio livres. Resultado (tools/season_audit.gd, Williams, 3 temporadas): caixa sempre positivo (111 → 82 → 72
  no fim de cada ano), carro +2,4 / +1,9 / +1,3, meta cumprida.
- **IA de estratégia com plano de corrida** (2026-11-08, pedido do usuário + auditoria): cada carro da IA decide na largada
  quantas paradas e em que voltas (stints quase iguais, um pouco antes do meio; variação por equipe; quem aposta faz uma parada a
  mais ou um primeiro stint longo), refaz o plano depois de qualquer parada fora dele, não para nas 3 últimas voltas sem
  emergência e, no safety car, só aproveita se a janela estiver perto ou o pneu gasto (quem aposta fica fora). Auditoria
  (tools/strategy_audit.gd, 24 corridas curtas no seco): paradas nas últimas voltas 232 → 12; corridas inteiras com mistura de
  1, 2 e 3 paradas espalhadas. Equilíbrio mantido: carro 56,4% / piloto 22,1% / resto 21,5%.
- **Números e idade (implementado 2026-11-08)**: o campeão de pilotos usa o 1 no ano seguinte; quem tinha o 1 volta ao número
  de carreira (Norris = 4). Novato que chega à F1: 50% mantém o número da categoria de base, 50% herda o de um piloto que
  saiu (sem repetir número em uso). Menores de 18 anos (na temporada do contrato) não entram no mercado da F1, não assinam e
  não servem de reserva.
- **IA reage aos rivais** (2026-11-08): perto da janela planejada, a IA cobre o undercut de quem vinha logo atrás (<2,5 s) e
  parou (equipes conservadoras cobrem mais) ou tenta o undercut em quem a segura há 2+ voltas (as que apostam tentam mais).
  Nas últimas voltas não para por pneu gasto (salvo pneu no limite) e no safety car do fim só troca quem está com pneu muito
  gasto. Item 6 da fila: a parte da IA está feita; os planos táticos do JOGADOR (tela) continuam pendentes.
- **Treinos sempre simulados + engenheiros de corrida** (respostas de 2026-11-08): o treino livre não é mais jogado ao vivo; o
  jogador escolhe os programas e o acerto é sorteado pela capacidade — **diretor (engenharia de pista) 35%, engenheiro de
  corrida 30%, piloto 15%, sorte 20%**. Engenheiros de corrida: 1 por carro nas 11 equipes, **nomes reais quando houver fonte**
  (senão genéricos), com nota, salário e contrato no mercado de Pessoal (a IA também troca). Mockup antes.
- **Pneus do fim de semana, saídas da classificação e estratégia** (respostas de 2026-11-08; vale para **todos os modos**):
  distribuição **real** (13 jogos secos: 8 macios, 3 médios, 2 duros; sprint 12 = 6/4/2; 2 jogos devolvidos depois de cada
  treino; 1 macio guardado para o Q3) e **o treino gasta sozinho** pelos blocos do programa. Classificação: ao mandar para a
  pista abre uma tela com todos os jogos disponíveis; o jogador escolhe o jogo, a **atitude em 2 níveis** (garantir tempo ×
  buscar o limite) e **1 ou 2 voltas rápidas** na saída. Estratégia antes da corrida: **passo antes da largada** (GP, campanha e
  corrida rápida) com o **plano pronto dos engenheiros, que o jogador pode alterar**; na corrida o plano **só avisa** (a parada
  só acontece se o jogador confirmar no box). O cartão do piloto **mantém o pneu atual só como informação**; o pneu só se
  escolhe na tela do box. Mockup antes.
- **F2/F3 jogáveis — fase 2** (respostas de 2026-11-08): F1/F2/F3 nos modos (Campanha e Grande Prêmio);
  no GP só aparecem as **etapas do calendário da categoria** (F2 14, F3 10). Carro: **nível de operação da
  equipe** (engenharia, mecânicos, simulador; sem árvore de P&D — o chassi é o mesmo). Dinheiro: **pilotos pagantes +
  patrocínio** (quanto melhor o piloto, menos paga; orçamento de poucos milhões). Acesso: **sobe automático com verba de
  entrada** a cada subida. Fim de semana: treino simulado; **classificação (sessão única), sprint (grid invertido) e corrida
  principal ao vivo**, com estratégia e grid de largada. Pessoal: **chefe de engenharia + 1 engenheiro de corrida por carro**
  (2 na F2, 3 na F3), genéricos, mercado próprio. Corrida: **sem bateria**, com **DRS** automático nas zonas. Regras reais a
  usar: F2 com dois compostos e parada obrigatória na corrida principal (sprint sem parada, 10 primeiros invertidos); F3 com
  4 jogos secos de um composto, sem parada obrigatória, sprint com os 12 primeiros invertidos. Mockup antes.
- **Modo Corrida rápida removido** (usuário, 2026-11-08: "modo corrida rapida nem é pra existir mais"): o menu tem Campanha e
  Grande Prêmio (Corrida Caótica segue bloqueada). "Só a corrida" continua como formato dentro do Grande Prêmio.
- **Histórico e animação de campeão** (respostas de 2026-11-08): aba **Histórico** na campanha com **Lendas = os 15 maiores
  campeões já aposentados** (pilotos em atividade entram quando se aposentam na campanha), **Pilotos atuais = só o grid da
  F1** (números até 2025 + o que a campanha somar) e **Campeonatos** (campeões de cada ano). **Animação de campeão = pista +
  pôster** (câmera no carro do campeão, pista na cor da equipe, fogos/confete; depois pôster com foto grande, "CAMPEÃO
  MUNDIAL", número e números da temporada), para **pilotos e construtores de qualquer equipe** (mais festa quando é a sua).
  Mockup antes.
- **Missões do stint no lugar da bateria** (respostas de 2026-11-09): a bateria (Carregar/Equil./Usar) passa para o piloto,
  que dosa ritmo, bateria e pneus volta a volta conforme as notas (regularidade, gestão de pneus, ultrapassagem). O jogador
  dá **missões**: uma **de base** para o stint e **missões curtas com fim automático** (terminada a curta, volta à base).
  Missões: **Atacar o carro da frente**, **Defender a posição**, **Poupar pneus até a volta X**, **Abrir gap / undercut**,
  **Ritmo seguro (trazer o carro)**. O piloto **pode discordar pelo rádio** (aceitar ou insistir; sem barra de confiança por
  enquanto). Substitui Poupar/Normal/Atacar e a bateria no cartão do piloto. Mockup antes.
- **2026-11-09 — Pneus mais no limite + estouro.** Nas corridas curtas (25%) o pneu fica mais perto do limite: o desgaste
  cresce quase na proporção da duração e a perda de ritmo do pneu também aumenta (~2,5x com 25%), para que **2 paradas não
  sejam muito piores** em algumas pistas e o **duro tenha papel**. Cada pista tem o seu desgaste (alto: Lusail, Silverstone,
  Suzuka, Barcelona; baixo: Mônaco, Las Vegas, Monza, Baku, Montreal). **Estouro de pneu**: possível com **20% de vida ou
  menos**, chance maior quanto menos vida (≈2%/volta com 15%, ≈7% com 10%, 30% com 0%); volta lenta até o box com troca
  obrigatória e dano no assoalho, ou abandono (~15%), com VSC/SC pelos detritos. O rádio avisa do risco.
- **2026-11-09 — Redesenho dos menus (inspiração: campanha do MM3, sem copiar).** Diagnóstico: a campanha estava ao mesmo
  tempo cheia de texto (10 abas escritas, frases nos cartões) e monótona (uma cor, cartões iguais, poucas imagens).
  Escolhas: **Início em mosaico** de blocos grandes com imagem + **barra de ícones** com rótulo curto no lugar das abas +
  barra fixa no topo com dinheiro e um botão **CONTINUAR**. Arte/3D: **pista 3D no cartão do próximo GP**, **Sede 3D
  isométrica**, **carro grande** (equipe/mosaico, pilotos com número gigante) e **calendário em cartões** (arte da pista,
  pneus do fim de semana, afinidade). Recurso novo: **Sede com instalações** que evoluem por níveis (item 11 do roadmap).
  Alcance: **mockups do jogo todo de uma vez** (tela inicial, GP, fim de semana e campanha). Mais símbolos, menos escrita,
  uma cor de destaque por seção.
- **2026-11-09 — Mockups v26 aprovados (todos).** Pedido extra: a **bandeira do país** aparece em todo cartão de pista
  (próximo GP, agenda, Grande Prêmio, fim de semana). Pista 3D dos cartões: vista do próprio cenário do jogo.
- **2026-11-09 — Setores na classificação.** No cartão de cada piloto do jogador (só na classificação), três faixas
  finas (sem texto, como na transmissão) acendem quando o carro fecha cada setor da volta lançada: **roxo** = melhor setor da sessão, **verde** =
  melhor setor do piloto, **amarelo** = mais lento que o melhor dele. O problema da volta (tráfego/erro) cai no setor em
  que aparece; voltas apagadas mostram as cores mas não contam como melhor.
- **2026-11-09 — Pistas 3D mais detalhadas e boxes corrigidos.** Pedido: pistas bonitas, coloridas e legíveis de longe,
  com a entrada dos boxes demarcada (referência de nível de detalhe: jogos de gestão; nada copiado). Feito em Godot, gerado
  em código (`CircuitDressing`): gramado aparado em listras, escapes (asfalto + brita) e barreiras de pneus nas curvas,
  muros com placas coloridas, pit lane com diagonais de entrada/saída zebradas, muro e tela do pit, linhas de limite de
  velocidade, prédio dos boxes com as cores das equipes, torre de controle, pórtico de largada, paddock com motorhomes,
  arquibancadas cobertas, passarelas, linha de chegada quadriculada; árvores de dois tipos; luz e cores mais vivas.
  Circuitos de rua (`"street": true`: Mônaco, Baku, Singapura, Las Vegas, Madri) têm calçada e muros colados na pista.
  Mônaco ganhou relevo (subida do Cassino) e porto com iates ao lado dos boxes; Silverstone, hangares do antigo aeródromo.
  **Boxes corrigidos** (entrada/saída reais): Interlagos 0,87 → 0,12 (depois da Junção até a Curva do Sol), Mônaco
  0,905 → 0,07 (piscina/Rascasse até depois da Sainte Devote), Silverstone 0,93 → 0,06 (depois do Vale até depois de
  Abbey). As outras 19 pistas ainda usam a entrada genérica (0,95 → 0,05) e precisam de revisão. O lado do pit lane é
  configurável (`pit_side`), padrão esquerda.
- **2026-11-09 — Cores das zebras por circuito** (tabela enviada pelo usuário; referência geral, não curva a curva):
  Albert Park verde/amarelo, Spa vermelho/amarelo, Interlagos verde/amarelo/branco, Monza verde/branco/vermelho,
  Madring vermelho/amarelo/branco; as demais vermelho/branco (Silverstone preto/branco (confirmado pelo usuário)). Campo `scenery.kerbs`.
- **2026-11-10 — Marcos visuais por circuito** (lista do usuário; prioridade para os que funcionam em tela pequena).
  `Landmarks3D`, lista em `scenery.landmarks`, formas originais e sem logotipos, ampliadas (~1,5–3,4×) para aparecer na
  vista geral: roda-gigante (Suzuka, Singapura), escultura de touro em bronze genérica (Áustria), esfera de telão (Las
  Vegas), torre de observação (Austin), iates (Mônaco, Miami, Abu Dhabi), torres-chama (Baku), três torres com a
  prancha no topo (Singapura), domo geodésico (Montreal), estádio (Miami, Cidade do México), oval inclinado (Monza),
  hotel com casca sobre treliça (Abu Dhabi), arquibancada com asas (Xangai), palmeiras, dunas (Zandvoort), hotéis com
  néon (Las Vegas), torres de iluminação (Lusail), além dos já existentes (lago e skyline, hangares, montanhas).
  Ainda faltam: túnel de Mônaco, Muro dos Campeões, teto do Silverstone Wing, subida da Eau Rouge (relevo de Spa),
  muralhas de Baku, trecho dentro do estádio no México e a curva inclinada do Madring. Sepang não está no calendário do jogo.
- **2026-11-10 — Item 7: mercado vivo, componentes e finanças** (escolhas do usuário). **Componentes**: limite por
  temporada de unidade de potência e câmbio; passou do limite = punição de grid; a IA também sofre e decide quando
  trocar. **Mercado vivo** durante a temporada: contratos futuros da IA (anunciados nas notícias), rivais fazem proposta
  pelos seus pilotos/técnicos (cobrir, aceitar a multa ou deixar ir no fim do contrato) e pedidos de renovação/aumento
  perto do fim do contrato (recusar baixa a moral). Sem boatos. **Finanças**: patrocínio garantido × bônus por meta,
  prêmio oficial por posição com tabela visível e projeção, compromissos (gastos já assumidos) e gráfico do caixa até o
  fim do ano. Ordem: **mercado vivo primeiro**, depois componentes, depois finanças.
- **2026-11-10 — Componentes: valores aplicados** (PROVISÓRIO): 4 motores e 4 câmbios por carro na temporada; o motor
  gasta 18%/corrida e o câmbio 13%; 5º motor = 10 posições, seguintes = 5; câmbio além do limite = 5; mais de 15
  posições = largada do fundo. Vale só para a corrida principal (não a sprint). Motor/câmbio acima de 80% de desgaste
  quebram mais. A IA troca a 70% de desgaste dentro do limite e, no limite, só perto de 95%. A tela de peças mostra
  "usados X de 4" e avisa a punição; os seus carros punidos viram notícia.
- **2026-11-10 — Cartão do piloto na corrida.** Sem o aviso "falta usar outro composto seco" (a regra continua valendo
  na simulação). "MISSÃO" e "P/ BOX" viraram símbolos (alvo e chave). Ordens de equipe sempre à mostra embaixo, por
  carro e valendo até mudar: **Briga liberada**, **Não defender do companheiro** (abre quando ele encosta atrás) e
  **Não atacar companheiro** (não tenta passá-lo). O piloto às vezes recusa. Ritmo e bateria viraram ícones na linha da
  missão de base.
- **2026-11-10 — Fonte e caixa alta.** O jogo inteiro (menus e corrida) usa a **Kanit** (OFL; escolhida numa comparação
  com Rubik, Russo One, Teko, Oswald e Montserrat — os jogos famosos usam fontes próprias que não podemos incluir) e
  **todo texto fica em caixa alta** (`AllCaps`, ligado no `Session`; um nó com a meta `keep_case` fica como está).
- **2026-11-10 — Cartão do piloto com as cores da equipe.** Na corrida e na classificação o cartão usa vidro tingido
  com a cor da equipe (mais transparente que antes: a pista aparece), faixa lateral e botões na cor de destaque da
  equipe (Haas/Audi/Cadillac, de cor principal cinza ou escura, usam a secundária). A **bandeira do país** fica logo
  depois do sobrenome, num recorte inclinado (mesmo ângulo dos botões), na altura das maiúsculas (`NameFlag`).
- **2026-11-10 — Folhas sempre cabem na tela.** Com a fonte Kanit em caixa alta a folha de missões passou da largura da
  tela, o X de fechar saiu e o fundo escuro bloqueava o toque (o jogo parecia travado). `ScreenKit.sheet` agora reduz o
  painel para caber. **Área segura**: `SafeArea` (recortes do sistema, ex.: furo da câmera do Galaxy S23) encolhe cada
  tela inteira; sem recorte nada muda; `--cutout=44` simula no PC.
- **2026-11-10 — Missões num só OK.** A folha escolhe a missão de base e a curta juntas, com um único botão CONFIRMAR
  (a curta é opcional: "Sem missão curta").
- **2026-11-10 — Pneus estilizados** (`TyreBadge`): borracha com banda de rodagem, faixa lateral na cor do composto com
  brilho, aro e letra, em todo o jogo.
- **2026-11-10 — Resultado entre as partes da classificação** (mockup v28 aprovado): ao fim do Q1/Q2 a sessão para e
  mostra quem passa e, em vermelho, os eliminados (com a distância para o corte); ao fim do Q3, a pole em destaque e o
  grid do 2º ao 10º. Sempre pede CONTINUAR. "Simular o resto" não para nas partes do meio.
- **2026-11-10 — Modo "Campeonato Mundial F1"** (mockup v29 aprovado). Temporada completa de 2026 (22 GPs) com pontos,
  tabelas e estatísticas, **sem desenvolvimento de carro**; pilotos e contratos reais, eventos só do fim de semana,
  controle de motor/câmbio com punição de grid (`WorldParts`, mesmas regras do `CarParts`: limite 4, troca automática).
  Força dos carros por pista = **temporada real** (`data/real_form_2026.json`, gerado por `tools/make_real_form.py` a partir
  de `tools/real_results_2026.json`: top 10 de 19 GPs levantados por busca na web, PARCIAL e sujeito a divergência entre
  fontes), com o grid **~40% mais equilibrado** e ajuste fino calibrado em `tools/world_report.gd`. Rodadas ainda sem
  resultado real usam só a nota base. Bloco próprio no menu inicial e **save separado** (`user://world_championship.json`);
  a Campanha continua intacta. O **campeonato ao vivo da corrida** (pop-ups "se terminar assim" e as animações de campeão de pilotos/construtores) também vale no Mundial (mesmo contrato da campanha; sem a frase do número 1 do ano seguinte). Fica para depois: mais temporadas, controle manual das peças.
- **2026-11-10 — Mundial: tabela, resultado de cada GP e estatísticas** (mockups v30 aprovados). A tabela do painel mostra foto,
  **nome e sobrenome**, equipe, vitórias e pódios (sem a sigla antes do nome). Depois de cada corrida abre o menu de resultado
  (`WorldResult`): aba RESULTADO (pódio, pole com tempo, melhor volta, do 4º em diante com posições ganhas e pontos), CAMPEONATO
  (pilotos e construtores com quem subiu/desceu) e ESTATÍSTICAS (vitórias, poles, pódios e abandonos, por piloto ou por equipe);
  as estatísticas também abrem pelo botão do painel.

- **2026-11-10 — Acabamento (mockups v32 aprovados).** `Settings` (volume geral/efeitos/música, sons de toque, tamanho da letra
  pequena/normal/grande, velocidade inicial da corrida, pausar em decisões, dicas) em `user://settings.json`, com tela de
  Configurações (engrenagem no menu). **3 slots de save** (`SaveSlots`; cada slot guarda uma Campanha OU um Mundial), com
  `save_version` (save de versão futura é recusado) e migração automática do save antigo para o slot 1. **Ajuda** consultável
  (`data/help.json`) e **dicas de primeira vez** por tela (podem ser desligadas). **Sons de menu** originais (toque, confirmar,
  voltar) e música leve nos menus (`UiSound`, gerados por `tools/make_sounds.py`; a música cala na corrida e na classificação).
  **Abertura** com a logo.
- **2026-11-10 — Nova logo** (opção A escolhida): a curva com a linha branca do limite da pista; o carro laranja passa por
  **fora** da linha (zona vermelha) e o azul-marinho por dentro, lembrando o lance Verstappen × Norris em Austin 2024 ("guidelines").
  Carros genéricos, sem patrocínios nem marcas. Gerada por `tools/make_logo_v2.py` (texto em contornos, fonte Kanit).
- **2026-11-10 — Menos texto explicativo.** Como o jogo agora tem Ajuda e dicas, foram removidas as frases explicativas
  espalhadas pelas telas (P&D, Conselho, Fábrica, Finanças, Estúdio, criação de equipe, estratégia, box etc.); ficam só avisos
  necessários (regra do composto, limites, erros). Texto novo nas telas: só o necessário.
- **2026-11-10 — Dados reais (item 11).** `teams_2026.json` ganhou sede, ano da equipe atual, herança e diretor técnico/chefe de
  equipe (`tools/enrich_team_info.py`; chefes de 2026 conferidos por busca: Aston Martin = Newey, Alpine = Steve Nielsen como
  diretor-geral). Resumos curtos de pilotos e técnicos (`Bio`) usam só dados existentes (nada inventado). **Atualização a cada GP:**
  `tools/add_real_round.py <circuito> <p1..p10>` acrescenta o resultado real e regenera `real_form_2026.json` (Mundial).
- **2026-11-10 — Finanças aplicadas (mockups v31 aprovados).** A tela Caixa ganhou abas: **Caixa** (o que já existia), **Receitas**,
  **Prêmio** e **Compromissos**. Patrocínio: a oferta abre a folha "**Garantido × Por meta**" — garantido paga o valor cheio por
  corrida; por meta paga 60% por corrida e, se a equipe terminar entre os N primeiros dos construtores (N = meta da diretoria),
  um bônus igual ao total anual do garantido (cumprida, rende 160%); o bônus é pago no fim da temporada (`Sponsorship.settle_goals`).
  **Prêmio oficial**: tabela por posição com a sua posição, o que vale subir/descer e a distância em pontos. **Compromissos**:
  folha, operação, parcelas de empréstimo, adiantamento e juros até o fim da temporada; **caixa livre = caixa − compromissos**,
  com a projeção do caixa. Obras e peças já saem do caixa na encomenda, então não são compromissos futuros.
- **2026-11-10 — Salvamento automático entre as sessões (todos os modos).** Ao fim de cada sessão do fim de semana (TL1/TL2/TL3,
  classificação, sprint) e também após a corrida (para o painel de resultado) o jogo grava `weekend.sav` no slot ativo
  (`SaveSlots.save_weekend`; Campanha e Mundial por slot, Grande Prêmio avulso em `gp_weekend.sav`). A **corrida em andamento não
  é salva**: se travar, o jogador volta ao painel já na sessão seguinte (grid, previsão, acertos e jogos de pneus preservados; a
  corrida retomada dá o mesmo resultado, pois o estado do sorteio também é salvo). Retomada **automática** ao abrir a Campanha ou o
  Mundial do slot; no Grande Prêmio, a ficha do bloco pergunta CONTINUAR × Novo. O save é descartado ao terminar o fim de semana
  (resultado registrado) ou se pertencer a outra rodada (`ctx_round`). Gravação em arquivo temporário + renomeação (não corrompe se
  o app fechar no meio). Dev: `--worldrace` (corrida do Mundial direto), `--worldresume` (retoma o save do Mundial).
- **2026-11-10 — Voltar do box sem perder a pista.** A pista 3D não é mais movida (`reparent`) para a miniatura do box: a miniatura
  espelha a imagem da pista (`TrackView3D.view_texture()`). Não foi possível reproduzir o sumiço fora do aparelho; precisa de
  validação no S23.
- **2026-11-10 — Largada com sorte e habilidade (`StartModel`).** O grid fica em **duas filas escalonadas** (pole à esquerda, 2º à
  direita, 14 m entre um carro e o seguinte, 4,2 m do eixo; antes 10 m e 3 m) e, depois das luzes, os carros abrem para o eixo da
  pista aos poucos. Cada piloto sorteia um **fator de largada** por corrida (semente determinística): a maioria sai no padrão
  (~70% termina a largada a ±1 posição do grid); uma minoria faz largada **muito boa** (ganha até ~8 posições) ou **muito ruim**
  (perde até ~9). Chances-base 6% / 6%; a **habilidade de largada** de `data/start_skill.json` (PROVISÓRIO, inspirada nas
  largadas reais de 2026 — ex.: Sainz entre os que mais ganham; Hülkenberg, Hadjar e Verstappen entre os que mais perdem) sobe ou
  desce as chances; chuva aumenta a chance de largada ruim. Durante os 10 primeiros segundos os carros **não se bloqueiam** (a
  posição vem só da distância, senão o carro lento virava "rolha" e afundava até o último); ao fim, o espaço mínimo é devolvido.
  Todos arrancam do zero (rampa igual). A tela avisa quem ganhou/perdeu ≥ 2 posições de verdade e o jogador.
- **2026-11-10 — Batidas com consequência.** Antes, um toque entre carros só dava dano leve na asa (e investigação), então
  quase não custava tempo. Agora cada toque sorteia um desfecho para quem foi prejudicado (60% o atacante, 40% o defensor):
  **leve 38%** (perde 0,8–2,2 s e um pouco de asa; o outro carro perde algo em 40% dos casos), **danos 27%** (asa, às vezes
  assoalho, e 1–3 s parado), **rodada 17%** (4–9 s parados e dano), **pneu furado 10%** (volta lenta até o box) e **batida forte
  8%** (abandona; em 20% dos casos o outro carro também; pode vir safety car/VSC). Também há chance de toque nos cruzamentos da
  largada (5× a de uma ultrapassagem comum). A frequência de toques (~5 por corrida) e a investigação seguem como antes;
  `incident_rate = 0` continua sem toques. Em `RaceControl._contact_outcome` (PROVISÓRIO, ajustável).
- **2026-11-10 — Danos por peça e carro no cartão do piloto (mockup v33 aprovado).** O carro tem **5 peças** com dano de 0 a 100%:
  asa dianteira, asa traseira, assoalho, suspensão e motor/câmbio (`CarState.add_damage/part_state/damage_loss_s`). **Só a asa
  dianteira se troca no box**; o resto fica até o fim da prova (o "reparo parcial do assoalho" foi removido). Impacto **médio e que
  soma**: com a peça 100% danificada, asa dianteira −1,0 s/volta, asa traseira −0,8, assoalho −1,0, suspensão −0,9, motor/câmbio
  −0,4 (`RaceControl.PART_PENALTY_S`, PROVISÓRIO; a quebra parcial por problema mecânico continua somando). Quanto mais **dano
  permanente** (tudo menos a asa dianteira), maior a chance de quebra mais tarde (+120% por ponto de dano; suspensão machucada
  passa a poder causar a quebra). Em toque, quem **ataca** danifica a frente (asa dianteira, suspensão) e quem é **atingido**
  danifica a traseira/lateral (asa traseira, assoalho, suspensão). **Cartão do piloto:** sai o desgaste do pneu da parte de cima e
  as ordens de equipe; entra o mini-carro (`CarDiagram`) com **!** amarelo (desgaste) ou vermelho (dano) nas peças, o pneu (barra e
  %) e o que o dano custa por volta; tocar nele (ou no botão do carro) abre a folha com o desenho grande, as peças com problema, o
  pneu, a perda total, o risco de quebra e **TROCAR ASA**. As **ordens de equipe** (briga liberada, não defender, não atacar) viraram
  a aba "Ordens de equipe" da folha de Missões (base e curta continuam juntas na aba "Missões"). **Sem textos explicativos** nessas
  telas: só o carro, números e ícones (pedido do usuário).
- **2026-11-10 — Classificação sem aviso de evolução da pista.** O texto "Pista evoluindo: +x s" saiu da tela (a evolução continua na simulação, de forma implícita); só aparece o aviso quando a pista está molhada.
- **2026-11-10 — Sem ajuste técnico de asa no box.** Saiu a opção de ajustar a asa dianteira (−1…+2: "mais asa, mais rápido, gasta mais
  pneu"): não existe mais `wing_step`, nem o efeito no ritmo e no desgaste do pneu, nem o custo em tempo parado. No box só resta
  **trocar a asa dianteira quando está danificada** (a opção nem aparece sem dano), além do pneu e da punição de tempo.
- **2026-11-10 — Tabelas do Mundial completas, ampliadas e estatísticas clicáveis (mockup v34 aprovado).** A tabela de pilotos/construtores
  do painel mostra **todos** (22 pilotos / 11 equipes) e **rola arrastando** (`DragScroll`); o cartão ganhou o botão de **ampliar**, que abre
  o campeonato em **tela cheia** (`WorldTableScreen`) com abas Pilotos, Construtores e Estatísticas (foto, nome completo, vitórias, poles,
  pódios, pontos e diferença). O botão "Estatísticas" do topo abre a mesma tela já na aba de estatísticas. Lá os quatro quadros
  (vitórias, poles, pódios, abandonos) são **clicáveis**: tocar abre o **ranking completo** daquela estatística (com quem tem zero no fim),
  trocando de estatística pelas abas e de pilotos para equipes pelo seletor. O componente `WorldTables` também serve às abas
  Campeonato/Estatísticas do resultado de cada GP. Dev: `--world --team=<id> --rounds=<n> --ui=wtable|wteams|wstats|wrank`.
- **2026-11-11 — Pista 3D que some (depois do grid ou do box): mitigação.** Sintoma no S23: a corrida começa só com os painéis e o
  fundo da equipe, sem pista nem carros. Não reproduz fora do aparelho. Suspeito: o alvo de renderização do 3D (SubViewport com MSAA no
  GLES/Compatibility) fica vazio ou com tamanho errado ao trocar de tela. Mudanças em `TrackView3D`: no celular o 3D roda **sem MSAA**,
  o alvo **sempre atualiza** e um vigia (`heal_viewport`, a cada 20 quadros) recalcula o tamanho se ele não bater com a área. Precisa
  de validação no aparelho; se voltar a acontecer, o próximo passo é registrar um log no aparelho.
- **2026-11-11 — Duelo de companheiros no Mundial (mockup v35).** Nova aba **Companheiros** na tela cheia do campeonato: um cartão por
  equipe (a sua em destaque) com os dois pilotos (vitórias, pódios, abandonos), o placar de **classificação** (quem ficou à frente),
  de **corrida** (quem chegou à frente; se só um abandona, vence o outro; se os dois abandonam, não conta) e de **pontos**, mais a
  **vantagem média de tempo na classificação**. O histórico de cada GP passou a guardar a melhor volta de classificação de cada piloto
  (`quali`); em GPs de saves antigos, sem esse dado, o placar usa a posição no grid e a média ignora aquele GP
  (`WorldChampionship.teammate_duel`). Dev: `--ui=wmates`.
- **2026-11-11 — Relevo em mais pistas 3D** (escolha do usuário; revisão em lote por capturas). Perfis de altura aproximados, modelados
  à mão (`elevation` no JSON da pista, como já havia em Mônaco e Interlagos): **Spa** (desce da La Source até a Eau Rouge, sobe o
  Raidillon até Les Combes, ~+62 m, e cai até Stavelot, ~−38 m), **Austin** (subida de ~30 m até a curva 1), **Spielberg** (sobe ~62 m
  até a curva 3) e **Suzuka** (desce para a curva 1, sobe nos S e na Spoon). Em Suzuka as duas pistas ficam na **mesma altura no
  cruzamento**: com alturas diferentes o terreno enterra a de baixo, e falta uma ponte no cenário (pendente). Interlagos já tinha relevo.
- **2026-11-11 — Menos verde e biomas por pista** (pedido do usuário: árvores e grama exagerados; variar conforme o lugar real).
  Densidade de árvores cortada quase pela metade em todos os temas e cada pista pode definir `scenery.trees`, `scenery.city` (prédios)
  e `scenery.ground` (cor do terreno): Austin e Barcelona com terreno seco e poucas árvores, Interlagos cercado de cidade, Miami com
  terreno urbano, Madring e Silverstone com terreno próprio, Suzuka com menos floresta e alguma cidade; México e Xangai quase sem
  árvores; Monza continua a mais arborizada (parque). Valores PROVISÓRIOS, revisados por captura em lote.
- **2026-11-11 — Sem prédios dentro do traçado.** Os prédios do cenário só nascem do lado de fora da pista (`Track3D.inside`); nas pistas de rua (`street`) a regra não vale, porque a cidade fica em volta e dentro.
- **2026-11-11 — Marcos em cima do traçado.** Novos marcos que acompanham um trecho da pista (`scenery.spans[chave] = [início, fim]`,
  frações da volta, PROVISÓRIAS): **túnel** de Mônaco, **muro branco** na saída da última chicane de Montreal, **cobertura em asa** sobre
  os boxes de Silverstone, **muralha com torres** em Baku, **arquibancadas dos dois lados** (estádio) no México e **curva inclinada** no
  Madring. Formas genéricas, sem marcas. Ainda falta: ponte de Suzuka e conferir de perto o muro de Montreal.
- **2026-11-12 — Boxes das outras 19 pistas.** A entrada e a saída do pit lane deixaram de ser genéricas (0,95 → 0,05): foram calculadas
  pela geometria de cada traçado (entrada logo depois do fim da última curva, saída pouco antes da primeira), com Monza (0,93) e
  Zandvoort (0,95) ajustadas à mão. PROVISÓRIO: é uma aproximação; pistas com entrada de box antes da última curva na vida real
  ainda podem precisar de ajuste individual, como foi feito em Interlagos, Mônaco e Silverstone.
- **2026-11-12 — Ponte de Suzuka e cobertura de Silverstone.** Em Suzuka a reta de trás volta a passar ~12 m acima da saída da Degner:
  onde dois trechos se cruzam em alturas diferentes o terreno segue o de **baixo** (`Track3D.nearest`), o trecho de cima ganha tabuleiro,
  muretas e pilares (marco `bridge`, `scenery.spans.bridge`) e fica sem gramado lateral para não cobrir a pista de baixo. A cobertura dos
  boxes de Silverstone passou a ter duas abas (uma sobe para trás, outra levanta sobre o pit lane) e pilares.
- **2026-11-12 — Ajustes de cenário depois da validação das 22 pistas.** Montreal virou ilha (água dos dois lados: `scenery.water_sides`
  e `water_gap`); a água do mar/rio subiu para aparecer acima do terreno distante; Albert Park com menos prédios; Zandvoort com areia
  mais escura; México sem o estádio oval solto (fica só o trecho com arquibancadas dos dois lados). Suíte completa: 66 arquivos sem falha.
- **2026-11-12 — Safety car mais imersivo** (pedido do usuário, no lugar da ideia de "corrida mais profunda"). A corrida **desacelera
  para 1× só quando entra SC ou VSC** e volta à velocidade anterior com a bandeira verde (se o jogador não mudou nada). Na volta em que o
  SC recolhe (e nos últimos 20 s do VSC) o selo do topo mostra **"SAFETY CAR · TERMINANDO"** (`RaceControl.neutralization_ending`).
  O carro do SC deixou de ser uma caixa amarela: carro genérico branco com faixas amarelas, para-brisa escuro, rodas e **barra de luzes
  que pisca**, 1,6× maior que o real para ser visto de longe. Na volta de recolher ele **entra no pit lane** ao chegar à entrada dos boxes
  e segue por ele até sumir, mesmo depois da bandeira verde.
- **2026-11-12 — Missões reformuladas: Ritmo e Abordagem na direção (mockup v36 aprovado com ajustes).** As missões de base viraram
  **Ritmo**, com 5 modos e símbolos: **Trazendo pra casa** (era Ritmo seguro), **Conservador** (era Poupar pneus, com a volta-alvo),
  **Ritmo normal**, **Agressivo** (era Atacar) e **Potência máxima** (era Abrir gap/undercut); o comportamento de cada um não mudou.
  "Defender" e as missões curtas saíram da folha do jogador (a IA e o rádio ainda usam as curtas internamente). Nova **Abordagem na
  direção** com 3 níveis: **Sem riscos** (−10 na nota de ultrapassagem e defesa, chance de toque ao atacar ×0,6), **Normal** (a nota do
  piloto) e **Agressivo** (+10, toque ×1,5); vale até o jogador trocar e vale para atacar e para se defender (`RaceSim.racecraft_of`).
  Não foi criado atributo novo de agressividade. Na tela, Ritmo e Abordagem mostram barrinhas amarelas de intensidade, sem números.
  **A corrida começa sempre em Ritmo normal e Abordagem normal** (o plano dos engenheiros deixou de virar "poupar" automático).
- **2026-11-12 — A IA usa a mesma gerência de corrida do jogador** (sem nada na tela). **Ritmo:** Trazendo pra casa com o carro
  machucado ou com folga nas últimas 3 voltas; Potência máxima nas 2 voltas antes da parada (undercut) e na volta de saída com rival
  perto; Agressivo colada no da frente com pneu bom; Conservador se o pneu não chega à parada planejada; senão Ritmo normal.
  **Abordagem:** Sem riscos com dano ou protegendo um pódio com rival atrás no fim; Agressivo só brigando por posição nos 30% finais e
  com ultrapassagem ≥ 80 (aberta demais, os toques quase dobravam); senão Normal. **Ordens de equipe:** com a dupla colada (< 1,2 s), o
  carro da frente recebe "não defender" se o companheiro é bem mais rápido (> 0,25 s/volta ou pneu bem melhor); nas 5 últimas voltas
  com a dupla nos pontos, o de trás recebe "não atacar"; separados, briga liberada. O piloto pode recusar (mesma regra do jogador) e a
  equipe só pede de novo na volta seguinte (`Missions.ai_choose`/`ai_team_orders`). Calibração: média de ~6,7 toques por corrida em 7
  corridas (antes ~5,5).
- **2026-11-12 — Temporada extra 2012: base (pacote de temporada + regulamento).** Cada temporada é uma pasta `data/seasons/<id>/`
  (`season.json` com equipes, pilotos, calendário, forma real e categoria de regras; classe `Season`). O Mundial guarda `season_id` no
  save e passa equipes, pilotos e regras ao fim de semana (nada de chave global); o **Grande Prêmio** também aceita a temporada
  (`Session.gp_season`); a **Campanha não mudou** (pedido do usuário). Regras `F1_2012` (escolhas do usuário): **KERS por volta** — carga
  cheia a cada volta (~6,7 s de uso, +4,5% de velocidade ≈ 0,3 s/volta, +0,12 s na briga para quem está com ele ligado), o piloto decide
  quando gastar conforme o Ritmo (Trazendo pra casa/Conservador guardam para defender; Normal usa antes das zonas de ultrapassagem;
  Agressivo gasta atrás do rival; Potência máxima gasta tudo); no cartão, barra amarela que esvazia a cada uso + bloco **DRS** que fica
  verde com a asa aberta, no lugar da bateria de 2026. Sem a bateria/modo de ultrapassagem de 2026. **DRS** a menos de 1 s. **Dois
  compostos por pista** (par real da Pirelli em cada GP, convertido para os compostos do jogo; 5 jogos do mais macio + 6 do mais duro).
  Motor/câmbio iguais a 2026. **Sem** regra dos 107%. Calendário real de 20 GPs com 6 pistas ainda inexistentes (Sepang, Bahrein,
  Valência, Hockenheim, Coreia, Índia). Ainda faltam: equipes, pilotos e forma real de 2012, as pistas, a escolha da temporada na tela
  (mockup) e as fotos (vão para `game/local/`, fora do git). Dev: `--season=2012`.
- **2026-11-12 — Pistas de 2012: Sepang, Bahrein e Hockenheim** (mesmo acabamento das melhores de 2026, a pedido do usuário):
  traçado aberto (bacinger/f1-circuits, MIT) no comprimento oficial, zonas de ultrapassagem pelas 3 maiores retas, boxes pela
  geometria, perfil, relevo leve, bioma do lugar (Sepang: mata; Bahrein: deserto com palmeiras; Hockenheim: floresta com as
  arquibancadas do Motodrom), zebras, bandeiras (flag-icons, MIT) e arte do cartão (`tools/add_extra_circuits.py`). **No Mundial** cada
  pista só aparece no calendário da sua temporada; **no Grande Prêmio** as pistas extras somam-se às gerais e valem para qualquer
  temporada e categoria (2026, 2012, F2, F3). Valência, Coreia e Índia **não têm traçado aberto** no repositório usado e o OpenStreetMap
  não respondeu daqui: continuam pendentes (`missing` no calendário de 2012). Valores de desempenho PROVISÓRIOS.
- **2026-11-12 — Equipes e pilotos de 2012.** Pacote `data/seasons/2012/` com 12 equipes e 24 pilotos titulares (sem
  substitutos; a foto do d'Ambrosio fica guardada), gerado por `tools/make_season_2012.py`. **Cores da época** (pedido do
  usuário: imersão): McLaren prateada e vermelha, Red Bull azul-marinho, Lotus preta e dourada, Mercedes prata e verde-água,
  Sauber branca, Force India laranja e verde, Williams branca e azul, Toro Rosso azul e vermelha, Caterham verde e amarela,
  Marussia preta e vermelha, HRT branca e vermelha; o carro desenhado e o emblema original usam essas cores (campo `era`).
  Força dos carros pelos pontos finais de construtores de 2012 com equilíbrio 0.48 (2026: 0.40) e desvio por pista pelo
  pódio real de cada GP. Atributos dos pilotos, carreira até 2011 e largada: ESTIMATIVA. Fora da campanha, temporada extra
  usa engenheiros genéricos (não mistura os de 2026). **Fotos e logos oficiais de 2012** enviados pelo usuário ficam só em
  `game/local/drivers/2012/` e `game/local/emblems/2012/` (ignoradas pelo git; `tools/prepare_season_media.py`).
- **2026-11-12 — Seletor de temporada 2026 | 2012 (mockup v37 aprovado).** No Grande Prêmio fica abaixo do título
  (só na F1; em 2012, F2/F3 ficam apagados): o calendário de 2012 vem primeiro (pistas sem traçado aparecem apagadas) e
  depois as pistas de 2026; cada cartão mostra os dois compostos daquele GP. Na escolha de equipe do Mundial fica no canto
  superior direito. **Mundial 2012 pula Valência, Coreia e Índia** até existirem os traçados (17 GPs; escolha do usuário).
- **2026-11-12 — Grande Prêmio 2012 completo.** (1) Telas mostram só os dois compostos secos daquele GP (box, painel do
  fim de semana, classificação). (2) **Regra do pneu do Q2** (`q2_tyre_rule` na F1_2012): quem vai ao Q3 larga com o
  composto da melhor volta do Q2, no jogo usado; o plano dos engenheiros traz esse stint para o início (com as voltas dele)
  e a escolha do pneu de largada fica travada. (3) **Engenheiros reais de 2012** em `data/seasons/2012/staff.json`
  (com fonte: Rocquelin, Stella, Bonnington, Rennie, Joyce; parcerias conhecidas: Smedley, Pilbeam, Ross); os demais
  pilotos usam engenheiro genérico.
- **2026-11-12 — Pistas de Valência, Coreia e Índia.** Traçados do OpenStreetMap (ODbL; o bacinger não tem essas três),
  extraídos por `tools/osm_extract_track.py` (linha de largada pela "Start Line" do OSM em Yeongam, arquibancada principal
  em Buddh, nó de largada da relação em Valência; sentido: Valência e Índia horário, Coreia anti-horário) e gerados por
  `tools/add_extra_circuits.py` como as outras pistas extras. Valência: porto com prédios em volta e a ponte móvel
  (o trecho que cruza o canal); Coreia: costa; Índia: solo seco. **Mundial 2012 volta a ter os 20 GPs.** Valores de
  desempenho PROVISÓRIOS.
- **2026-11-12 — 2012: dois compostos em toda pista.** As pistas do calendário de 2012 usam o par real; as pistas de
  2026 jogadas no Grande Prêmio com o ano 2012 (Baku, Las Vegas, Madri, México, Miami, Áustria: macio/médio; Catar e
  Holanda: médio/duro) ganham um par no estilo da Pirelli de 2012 (`other_tracks` no calendário; ESTIMATIVA).
- **2026-11-12 — Supermacio e pneus exatos de 2012.** Composto novo **supermacio (SS)** (`optional`: só existe onde o GP
  o inclui; 2026 não tem). Cada GP de 2012 usa o par real da Pirelli (`tyres_real` → `compounds`: Mônaco, Canadá,
  Singapura e Coreia supermacio + macio; Barcelona, Silverstone, Suzuka e Índia macio + duro; Sepang, Spa, Monza, Austin e
  Interlagos médio + duro; os demais macio + médio). Cores da época nas corridas de 2012 (supermacio vermelho, macio
  amarelo, médio branco, duro prata). O treino guarda o último jogo novo de cada composto mais duro do par, e a
  estratégia sempre usa os dois compostos. Na estratégia, a largada travada pela regra do Q2 mostra cadeado.
- **2026-11-13 — Pódio e grid centralizados e com fundo novo.** As duas telas usam um palco 1280×720 sempre no centro
  (antes ficavam presas em x=640 e descentralizavam em telas mais largas que 16:9). Pódio: bandeira do país da corrida
  tremulando em tela cheia (`WavingFlag`, shader de onda), véu escuro em degradê, holofotes sobre cada degrau na cor da
  equipe e base do palco. Grid: asfalto com as marcações das posições em perspectiva e zebras (`GridAsphalt`), bandeira
  do país tremulando no alto se fundindo no asfalto, brilho na cor da equipe atrás de cada cartão e bandeira no título.
- **2026-11-13 — Clima: nova tela e previsão por equipe (respostas do usuário; mockup v38 a aprovar).**
  Folha grande aberta pelo selo do clima na barra do topo (sai a aba Clima do DADOS; corrida segue atrás). Conteúdo:
  linha do tempo das próximas voltas (chance + intensidade), opinião do engenheiro da sua equipe e pista/pneu agora
  (estado da pista, pneu mais rápido, momento previsto da troca). Incerteza: faixa de voltas + confiança, que estreita
  conforme a chuva se aproxima. Precisão: **só o pessoal atual** (diretor de engenharia de pista + engenheiros de corrida);
  nenhuma equipe acerta 100%; erro **entre moderado e alto**. **A IA decide pela própria previsão** (mesmo nível de
  informação do jogador). Fora da campanha: pessoal real de 2026 (2012: engenheiros com fonte + nota pela força da
  equipe). O painel do fim de semana também passa a mostrar a previsão da equipe, com faixa e confiança.
- **2026-11-13 — Visual 3D: ordem de trabalho.** (1) uso do solo real do OpenStreetMap por pista (florestas, campos,
  estacionamentos, água e prédios como textura de chão + prédios com altura + árvores só onde há floresta), protótipo em
  Spa, Interlagos, Sepang e Hungaroring; (2) acabamento da pista (asfalto, linhas, zebras por circuito, áreas de escape);
  (3) luz, neblina e pistas noturnas. Menus e animações depois do 3D, com mockup. Nada copiado de outros jogos: tudo
  original, a partir de dados abertos (OSM, ODbL). O vídeo de referência não pôde ser aberto (YouTube bloqueado na nuvem).
- **2026-11-13 — Mapa real em mais 6 pistas (sorteio):** Buddh, Albert Park, Barcelona, Miami, Coreia e Monza (além de Spa,
  Interlagos, Sepang e Hungaroring). Áreas sem dado no OSM viram mosaico de lavouras; contornos incompletos são descartados.
- **2026-11-13 — Escapes e mais pistas com mapa real.** A faixa de grama listrada saiu: nas pistas com mapa real, 12 m de
  grama natural e escapes no estilo de cada circuito (`data/runoff.json`: brita, asfalto com faixa pintada ou asfalto
  todo pintado — Interlagos verde/azul, Miami turquesa, Austin azul/vermelho), mais largos nas curvas fechadas. Mar pela
  linha costeira do OSM (Mônaco, Baku, Valência). Mapa real em 17 pistas: Spa, Interlagos, Sepang, Hungaroring, Buddh,
  Albert Park, Barcelona, Miami, Coreia, Monza, Valência, Austin, Xangai, Singapura, Baku, Madri e Mônaco. As demais
  ficam para depois; próxima etapa: menus e animações.
- **2026-11-13 — Nova direção dos menus (escolhas do usuário):** fundo 3D vivo (voo lento e desfocado sobre a próxima
  pista com o mapa real), animações e transições (faixa diagonal na cor da equipe, cartões em sequência, toque que afunda,
  números contando, vibração leve), carro 3D girando na pintura da equipe e a tela inicial como painel (próxima corrida
  com contagem, posição no campeonato, faixa de notícias). Começa pela tela inicial (mockup v39).
- **2026-11-13 — Tela inicial nova (mockup v39 aprovado):** painel num palco centralizado com fundo vivo (`MenuBackdrop`: arte
  3D da próxima pista, desfocada, em voo lento — imagem, não cena 3D, para poupar o celular), carro 3D girando no
  pedestal (`CarShowcase3D`, modelo original em código), cartão da próxima corrida com contagem (campanha salva ou
  calendário real pela data de hoje), campeonato, modos em lista, faixa de notícias rolando, entrada com faixas diagonais
  na cor da equipe, cartões em sequência, números contando, e vibração leve ao toque em todos os botões.
- **2026-11-13 — Menus: carro 3D na escolha de equipe e transição entre telas.** A escolha de equipe usa o carro 3D
  girando (`CarShowcase3D`) no lugar do desenho 2D. Toda troca de tela passa por `Session._go()`: duas faixas diagonais
  (cor da equipe + escuro) cobrem a tela, a cena troca por baixo e elas saem (`ScreenTransition`); desligada em execuções
  de desenvolvimento (capturas). 3D: neblina de horizonte leve e, à noite, prédios com janelas acesas e brilho suave.
- **2026-11-14 — Carro 3D dos menus saiu.** O usuário não gostou dos carros 3D grandes: a tela inicial e a escolha de
  equipe voltam ao carro ilustrado caricato (`CarHero`). O layout novo da tela inicial (painel, fundo vivo, notícias,
  transições) fica.
- **2026-11-14 — Linguagem nova nas outras telas (mockup v40 aprovado, "as três"):** configuração do Grande Prêmio, painel do
  fim de semana e Início da campanha ganham o fundo vivo (`ScreenKit.live_backdrop` → `MenuBackdrop` da pista escolhida /
  do GP / da próxima corrida; no GP a arte troca com fade ao escolher outro cartão), painéis de vidro (`ScreenKit.glass_box`)
  e entrada em sequência (`ScreenKit.stagger_in`). No fim de semana o cartão "Próxima sessão" vira vidro com o carro
  ilustrado da equipe (`CarHero`) no lugar do traçado. Blocos, botões e conteúdo ficam onde estavam.
- **2026-11-14 — Box mais realista (pedido do usuário):** no double stack o carro de trás também ganha o mini-jogo (fica
  na fila e abre logo depois do primeiro) e perde mais tempo na fila (folga de 1,2 s para a equipe preparar o 2º jogo +
  25% de chance de atraso de 0,3–1,0 s). Mini-jogo: verde escuro −0,4 s, verde claro de 0 a −0,15 s, cinza +1,0 s e deixar
  passar sem tocar +1,6 s. IA erra paradas: ~14% pequeno atraso (+0,5–1,4 s), ~5% parada lenta (+2–4,5 s), ~1% roda presa
  (+5–10 s); paradas lentas/roda presa aparecem como aviso na corrida.
- **2026-11-14 — Mapa real em todas as pistas:** as 11 que faltavam (Suzuka, Silverstone, Montreal, Zandvoort, Spielberg,
  México, Las Vegas, Lusail, Yas Marina, Bahrein, Hockenheim) ganharam o uso do solo do OpenStreetMap (ODbL), prédios em
  3D, árvores pela máscara e escapes no estilo real (`data/runoff.json`). Pistas de tema "desert" (Bahrein, Catar) usam
  areia como fundo em vez do mosaico de lavouras. Arte dos cartões regenerada.
- **2026-11-14 — GP da Malásia em 2026:** Sepang entra como 4ª etapa (12/04, data do Bahrein cancelado), com o nome
  "GP da Malásia". Calendário com 23 etapas; rodadas da F2/F3 deslocadas; a regra de nº de corridas do Conselho vale
  21/23 (ids `cal_20`/`cal_22` mantidos). Saves antigos (sem `calendar_n`) são migrados: quem já passou do Japão segue
  para a mesma próxima corrida (`Campaign.migrate_round`).
- **2026-11-14 — Sorteio interno de pneus e carros (F1; `RaceMeta`, nunca mostrado na tela):**
  - Meta de paradas da corrida principal: na temporada (campanha e Mundial) exatamente 20% das etapas 3 paradas, 35% 2 e
    45% 1, embaralhadas entre as pistas e refeitas a cada temporada (campanha) ou a cada Mundial iniciado; no Grande
    Prêmio avulso, sorteio com essas chances a cada GP. O desgaste da corrida é calibrado para que o plano mais rápido
    tenha esse número de paradas em qualquer duração. A sprint e os treinos usam o desgaste normal da pista.
  - Plano às cegas (escolha do usuário): engenheiros do jogador e IA planejam com o desgaste "médio" (de 2 paradas); a IA
    entende o desgaste real depois de algumas voltas de pneu seco e refaz o plano; o jogador vê o pneu na corrida.
  - Forma dos carros: só sorte em volta da nota (sem resultado real nem afinidade com a pista): 45% das etapas variação
    baixa (~±0,7 ponto), 35% média (±1,5–3), 20% grande (±3,5–6); na temporada cada equipe tem exatamente essa proporção.
    Na campanha continuam valendo as características do carro (P&D) × perfil da pista e a confiabilidade.
  - F1 10% mais desequilibrada nas duas temporadas (2026 e 2012): distância de cada nota até a média ×1,1
    (`GameData.F1_SPREAD`). F2/F3 sem mudança (seguem com `CarForm` e as regras de pneu da categoria).
  - Saves: campanha guarda `meta_salt` (save antigo ganha um ao carregar); Mundial refaz o sorteio de `seed_base`;
    o fim de semana salvo guarda o sorteio da etapa.
- **2026-11-14 — Pista 3D mais detalhada (comparação com o MM3; carros seguem como discos):**
  - Texturas reais do Poly Haven (CC0, `tools/prepare_textures.py`): asfalto com relevo, e "grão" de grama, brita e
    concreto multiplicado pelas cores de cada lugar; o chão do mapa ganha o grão como camada de detalhe de perto.
  - `DetailKit`: arquibancadas com degraus, cadeiras, público (faixas texturizadas, 2 triângulos por fileira: barato no
    celular) e cobertura em balanço; placas de publicidade com 8 marcas FICTÍCIAS desenhadas em código; postos de
    comissário; placas de distância 300/200/100 m; tela de proteção com postes; tendas atrás da reta.
  - Arquibancadas reais do OSM (`building=grandstand` ou comprida/estreita a até 150 m da pista) viram arquibancadas
    3D viradas para a pista, nos lugares verdadeiros.
  - Prédios reais com janelas por andar e base escurecida (shader `Materials3D.building`; à noite parte acende); telhado
    do box com equipamentos; "asa" de Silverstone com corpo envidraçado.
  - Luz: sombra do sol em 4 faixas (nítida de perto), sol um pouco mais baixo, mais contraste.
- **2026-11-17 — Versão de PC (Windows) com gráfico melhor (escolha do usuário):**
  - `scripts/build-exe.sh` gera `build/windows/F1Guidelines.exe` (pacote embutido, ícone do jogo) e o `.zip`; templates por
    `scripts/setup-godot.sh --with-windows-templates`. Sem assinatura digital (o Windows mostra o aviso do SmartScreen).
  - Renderizador: PC usa Forward+ (`rendering_method`), celular continua no Compatibility (`rendering_method.mobile`);
    PC sem Vulkan cai sozinho para OpenGL (`fallback_to_opengl3`).
  - Gráficos "Alto" (padrão no PC): oclusão de ambiente (SSAO), sombra suave pelo tamanho do sol, antisserrilhado 4×,
    sombra direcional 8192. "Leve" desliga SSAO/MSAA 4×. Forward+ calibrado para não ficar lavado (luz ambiente, neblina,
    saturação, contraste e exposição — `TrackView3D.FP_*`).
  - Mouse/teclado: Esc = botão "voltar" do Android (todas as telas), espaço pausa a corrida, F11 tela cheia. Janela inicial
    1600×900 redimensionável; opções "Tela cheia" e "Gráficos" nas Configurações (só no PC).
- **2026-11-18 — Duas versões sempre juntas:** daqui em diante toda mudança pedida vale para o celular (Android) e para o
  PC (Windows). Ao fim de cada entrega: gerar e enviar os dois (`scripts/build-apk.sh` e `scripts/build-exe.sh`), conferir
  as telas novas nos dois visuais (Forward+ e `--rendering-method gl_compatibility`) e, no PC, mouse/teclado.
- **2026-11-18 — Classificação mais fiel à transmissão (pedidos do usuário):**
  - Selo e folha de clima também na classificação (`QualiSim` ganhou `forecasts`/`time_s`/`total_laps`; `WeatherSheet` aceita
    corrida ou classificação; o selo mostra "chuva em ~N min").
  - Atitude padrão da folha de saída: **Buscar o limite**.
  - Fim do tempo: a parte segue até o último em volta lançada cruzar a linha (já era assim na simulação; agora a tela
    mostra "BANDEIRADA · N em volta") e quem cruzou depois do zero ganha a bandeira quadriculada (na coluna do pneu).
  - Velocidade 1× na classificação.
  - Setores: zeram a cada parte (Q1/Q2/Q3): a 1ª volta lançada é verde; amarelo = pior que o melhor do piloto; roxo =
    melhor da parte.
  - Comparativo ao vivo na volta lançada (como na F1): na zona de eliminação (ou sem tempo) contra o tempo de corte (o
    último que passa); dentro da zona e no Q3 contra o pole; o pole contra a própria melhor. Recalculado o tempo todo:
    se o pole ou o corte mudar durante a volta, o alvo muda. Bloco no cartão do piloto (pílula verde/vermelha).
  - Cartão do piloto sem a atitude da volta e sem a barra de progresso; pneu pelo símbolo.
- **2026-11-18 — Estratégia pré-corrida "Estratégias possíveis" (mockup v41 aprovado):** no estilo dos gráficos de
  estratégia da transmissão, em português, sem logos oficiais. Sempre três linhas por piloto — 1, 2 e 3 paradas (sprint:
  0, 1 e 2) — em qualquer pista (`RaceStrategy.plans_by_stops`; a de 2 paradas é o plano inicial, sem etiqueta de
  sugestão: os engenheiros planejam às cegas). Linha na cor de cada composto, pneu na parada com a janela
  ("VOLTA 18 A 24"), legenda com o estoque. A escolhida se ajusta: pneu da parada → volta com − / + (PC: setas ou
  arrastar); trecho da linha → troca o composto. 2012: o primeiro trecho fica travado no pneu do Q2.
- **2026-11-19 — Reformulação de desenvolvimento do carro, fábrica e patrocínios (respostas do usuário; mockup v42 aprovado: "Aprovo os 4"):**
  - **Carro: projetos de peça diretos** (sem árvore de 92 nós nem fabricar/instalar por carro): escolher a área (asa
    dianteira, asa traseira, assoalho, suspensão, motor/confiabilidade) e o tamanho do projeto; mostra custo, prazo, chance
    e o ganho esperado (s/volta e tipo de pista); pronta, entra nos dois carros.
  - **Sorte**: o ganho sempre é positivo, mas real entre ~60% e 120% do esperado; equipe técnica e fábrica estreitam a faixa;
    o valor real aparece na entrega.
  - **Carro do ano seguinte**: controle de quanto do esforço vai para o carro atual × o do próximo ano; o investido no novo
    vira a base na virada.
  - **Fábrica com efeito explícito**: 4 estruturas (túnel de vento/CFD, fábrica de peças, simulador, marketing), cada nível
    com o efeito em números, custo e prazo da obra e antes/depois.
  - **Patrocínio**: 1 principal + 2–3 secundários; no início do ano escolher entre 3 ofertas de cada (fixo por corrida +
    bônus por metas claras, com progresso visível); não cumprir = só perde o bônus.
  - **Mostrar o efeito**: notas do carro por área (reta, lentas, rápidas, confiabilidade) comparadas com rivais e gráfico
    da evolução na temporada.
  - **Implementação (2026-11-19):**
    - Projeto = área (asa dianteira, asa traseira, assoalho, suspensão, motor · potência — só quem fabrica motor —,
      motor · confiabilidade) × tamanho (pequeno, médio, grande; custo, dias e ganho crescem juntos). Ganho real =
      esperado × sorteio entre o piso (60% + equipe técnica + estrutura, até 90%) e 120%; a versão nova soma em cima da
      anterior e entra nos dois carros (e nas reservas) na entrega. Uma área por vez; vagas = fábrica de peças.
    - As unidades físicas continuam por baixo (desgaste, reservas, limite de motor/câmbio), mas a equipe troca as gastas
      sozinha: o jogador não fabrica nem instala mais peça por peça. A árvore de P&D saiu; save antigo: os nós de
      desempenho prontos viram nota do carro (0,5 por ponto), saves de patrocínio viram as vagas novas com marcas fictícias.
    - Esforço: fatia (0–100%) dos projetos que vai para o carro do ano seguinte; rende ×1,3 na virada; confiabilidade fica
      sempre no carro atual. A IA põe 15% no começo do ano e 50% depois de 60% da temporada.
    - Calibração (`tools/parts_report.gd`): a IA ganha ~2,8 pontos de nota por ano, como antes; custos pensados para que
      gastar o teto inteiro renda ~3,5 pontos ao jogador.
    - Fábrica: túnel de vento (dias e faixa da aero), fábrica de peças (vagas, dias e faixa da mecânica), simulador
      (acerto dos treinos), marketing (valor das ofertas e nº de metas por oferta). Cartões com AGORA × PRÓXIMO NÍVEL.
    - Patrocínio: principal (55% do patrocínio base) + bico, halo e asa dianteira (15% cada). Ofertas: Garantido (só fixo),
      Equilibrado (80% do fixo + metas ≈ 45% do ano), Ousado (60% + metas ≈ 90%). Metas: posição no campeonato (paga no
      fim do ano), pódios, chegadas nos pontos, vitórias, melhor resultado (pagas na hora em que cumpre). Contratos de
      um ano; vaga livre na corrida: o diretor comercial assina a equilibrada. Sem bônus por pódio solto.

- **2026-11-29 — Próximas melhorias escolhidas:** IA de estratégia variada, Corrida Caótica, imprensa e rivalidades,
  retrospectiva e premiação (imprensa e retrospectiva na Campanha e no Mundial). Mockup v43 aprovado ("Aprovo os 5").
  **Pista invertida** da Corrida Caótica fica para uma segunda versão.
  - **IA de estratégia variada (implementada):** cada equipe tem um estilo fixo de risco (`StrategyAI.team_risk`, 0..1;
    dado `strategy_risk` da equipe se existir). Na largada cada carro escolhe um plano: padrão (mínimo de paradas),
    esticar (uma a menos, até 12% além da vida esperada) ou atacar (uma a mais); ousados atacam mais, conservadores
    esticam mais. Companheiros com o mesmo plano dividem a aposta em 35% das vezes. Pneus planejados por stint (ousado
    = o mais macio que aguenta; os demais sorteiam entre os que aguentam), sempre com dois compostos. Nenhuma parada
    planejada nas voltas finais (12% da corrida, mínimo 6); se o pneu não chega e a corrida está na reta final, para
    logo. Na chuva a hora de trocar varia mais por equipe (o ganho ainda precisa pagar a parada). Top 10 só larga de
    macio ou médio. Resultado (`tools/strategy_report.gd`, 15 corridas secas): 8,3 → 9,5 estratégias diferentes por
    corrida, a mais usada caiu de até 17 para até 12 carros, 0 paradas absurdas (antes 12); o sorteio de paradas
    (RaceMeta) continua mandando no vencedor.
  - **Imprensa e retrospectiva (implementadas):** `PressRoom` lê o histórico da temporada, igual na Campanha e no Mundial
    (a Campanha passou a gravar por GP o grid, os tempos da classificação, as posições ganhas, os abandonos, os pontos e a
    tabela antes do GP). Depois de cada GP jogado: 3 manchetes por prioridade (título decidido, líder abandona, nova
    liderança, briga pelo título, vitória largando de 6º ou pior, surpresa no pódio — equipe da metade de baixo da
    tabela antes do GP —, dobradinha, primeira vitória, virada de 7+ posições, primeiros pontos da sua equipe; reservas:
    líder do campeonato, pódio, sua equipe) e o duelo de companheiros (classificação, corrida, pontos e tempo médio;
    ← → trocam a equipe). No fim do ano: retrospectiva (maior virada, maior surpresa = vitória largando mais atrás,
    mais vitórias e poles, estreante do ano, sua temporada, destaque de cada equipe) e premiação (pódio de pilotos ou
    construtores com troféu original), antes da tela final do Mundial / relatório da Campanha.
  - **Corrida Caótica (implementada, v1 sem pista invertida):** novo modo no menu inicial. Corrida avulsa (pista,
    10/15/20 voltas, equipe) com `ChaosMode` por cima da RaceSim. Roleta a cada N voltas (Caos total 4; Só chuva e
    Embaralhado 3; corrida de 10 voltas no máximo 3), anunciada 1 volta antes (a faixa gira e para no evento).
    Eventos: tempestade (chuva forte 3 voltas), roleta de pneus (todos recebem o mesmo composto novo), vácuo gigante
    (ultrapassar fácil 3 voltas), pit lane fechado (3 voltas), grid embaralhado (troca as posições de quem está na mesma
    volta), invasão de pista (animais da região do circuito; VSC), volta bônus (líder no fim da volta ganha 5 s;
    desligada no Caos total, como no mockup), troca de pilotos (dois pilotos da IA de equipes diferentes trocam de
    carro). Evento repetido ainda ativo só estende. Cartas: óleo (quem passa na mancha perde ~1,2 s), escudo (ignora o
    próximo evento ruim), turbo de bateria, pneu novo; começa com 3, +1 por ultrapassagem e a cada 5 voltas (máx. 5);
    a IA usa as mesmas cartas com regras simples. Teclas 1–5 no PC. Variantes: Caos total, Só chuva, Embaralhado
    (substitui "Tudo invertido" enquanto a pista invertida não existe) e Personalizada.

- **2026-12-06 — Polimento, campanha e menu (o usuário pediu para decidir tudo sem perguntar):**
  - Entrada animada nas telas v43 (manchetes uma a uma, pódio que sobe do 3º ao campeão, troféu, caos) e som da roleta
    (estalo por evento que passa, toque ao parar).
  - Campanha simulada por 3 temporadas completas (`tools/season_audit.gd`): achado e corrigido o grid quebrado depois de
    acesso/rebaixamento (`Campaign.sanitize_grid`: cada equipe da F1 com exatamente 2 pilotos; sobras viram agentes
    livres; roda na virada e ao carregar o save).
  - Menu inicial em mosaico: modos espalhados em blocos grandes com a arte 3D das pistas ao fundo (Campanha grande com o
    carro da equipe; Grande Prêmio com a próxima corrida; Mundial, Corrida Caótica, História, Nova equipe); no PC o bloco
    cresce sob o mouse.

- **2026-12-10 — Pistas mais detalhadas (skill `3d-modeling`; o usuário pediu para decidir tudo):** tudo gerado por
  código, sem modelo novo e sem chamada de desenho a mais (mesmas malhas e MultiMesh de antes).
  - Chão do mapa real com shader próprio (`Materials3D.LAND_SHADER`): o grão muda pelo tipo de chão lido na cor do mapa
    (grama, concreto em pátios/estacionamentos/ruas, brita/areia), variação larga de tom e grão que some ao longe. Os
    estacionamentos deixaram de ser manchas lisas.
  - Prédios reais: platibanda (parede passa 0,8 m do telhado), casas de máquinas e caixas de ar nos telhados grandes,
    telhado em placas de manta, térreo com vitrines e marquise, reboco em tons de fachada (creme, ocre, rosado).
  - Arquibancadas: cobertura em painéis de telha metálica com junta escura (antes uma tampa branca que estourava ao sol).

- **2026-12-10 — Campanha mais visual (v44, skill `impeccable`; mockup `design/mockups/v44-campanha-visual.html`):**
  princípio "mostrar antes de escrever" (`PRODUCT.md`): cada tela mostra UM número grande por bloco; as frases longas
  foram para folhas abertas por toque (nada de função perdida). Escolhas do usuário: Sede A, Carro "as 3" (A, B e C em
  telas diferentes), Pessoal B, Finanças B (aplicada em Patrocínios; a tela Caixa ficou como estava).
  - **Sede (A · pôsteres):** fichas de pendência no topo (vagas de projeto, peças gastas, vagas de patrocínio, notícias);
    pôsteres do GP, Carro (arte + nota + posição no grid), Pilotos, Sede (campus + nível), Caixa (anel = corridas que o
    caixa cobre, `Campaign.cash_runway`) e Conselho (anel de confiança). `Campaign.car_score/car_grid`.
  - **Carro (A · placas de box + carro de cima):** 3 placas (nota → barras contra o rival; projetos; próxima peça →
    histórico). O carro desenhado visto de cima é o menu: um ponto por peça (amarelo com os dias se há projeto); tocar
    abre a peça e "projetar esta peça" já escolhe a área no Novo projeto (`Session.open_campaign_project(area)`).
  - **Novo projeto (B · antes × depois):** o carro com a peça escolhida brilhando, ganho em s/volta e prazo; barras do
    carro com a parte verde que a peça soma e o risco do melhor rival; peças com ícone, dias e custo; tamanho. Faixa do
    resultado e "quem aperta a faixa" em DETALHES.
  - **Fábrica (C · campus isométrico):** cada estrutura é um prédio (altura = nível; obra = andaime amarelo + contagem);
    tocar mostra à direita AGORA → DEPOIS, os efeitos em números (−15% → −22%), custo, prazo e AMPLIAR.
  - **Pessoal (B · cartões):** pilotos em cartões grandes com os 6 atributos em barras com ícone (legenda no mouse);
    técnicos em cartões com o efeito num selo curto; o mercado é um bloco que abre por cima (Esc fecha).
  - **Patrocínios (B · pista de metas):** a temporada é uma pista; o carro fica no GP atual e cada meta é uma placa no
    ponto em que ela cai no ritmo atual (verde = cumprida, depois da bandeirada = fora do ritmo; metas de fim de ano num
    quadro na chegada). Embaixo, as 4 vagas: assinada (marca + valor por corrida → contrato) ou livre tracejada (→ 3
    ofertas).
  - Dev: `--ui=clean` (captura sem o aviso de projeto entregue), `--ui=market` (abre o mercado).

- **2026-12-10 — Campanha com 3 técnicos em vez de 6 (pedido do usuário: menos contratos e menos negociação repetida na
  virada):** escolha do usuário entre 3 e 4 cargos: **3**.
  - Cargos: **Diretor técnico** (igual), **Chefe de projeto e aerodinâmica** (junta Chefe de aerodinâmica + Projetista-chefe:
    o efeito vale para os 4 departamentos) e **Chefe de estratégia e pista** (junta Diretor de engenharia de pista + os 2
    engenheiros de corrida: acerta os dois carros nos treinos, 35% + 30% = 65% do acerto sorteado). Com os 2 pilotos, a
    equipe tem 5 contratos em vez de 8.
  - Os dados de 2026 continuam com os cargos reais (o Grande Prêmio avulso e o Mundial usam); a campanha converte por
    `Personnel.ROLE_OF`. Cada equipe fica com o melhor técnico de 2026 em cada cargo novo; quem sobra vai para o mercado.
  - Save antigo: cada cargo novo fica com o melhor dos que ele junta; os outros saem livres, sem multa, e as equipes da IA
    passam pela mesma limpeza. O nível de desenvolvimento da IA usa diretor + 2 × projeto (mesma escala de antes).
  - A F2/F3 da campanha (chefe de engenharia + engenheiros) não mudou.

### Box de todas as pistas pelo pit lane real (2026-12-11)
- Pedido do usuário: "conserte o lugar em que o box está localizado… inclusive o lado da pista". Diagnóstico: o campo
  `pit_side` nunca tinha sido preenchido, então as 28 pistas tinham o box à **esquerda**; entrada/saída eram estimadas pela
  geometria (fim da última curva / antes da primeira).
- Fonte: pit lane desenhado no **OpenStreetMap** (ODbL), projetado sobre o traçado com a mesma conta do
  `tools/geojson_to_track.py`; ferramenta `tools/osm_pit_lanes.py` (trechos escolhidos à mão para cada pista, documentados no
  arquivo — fora ficam pit lanes de MotoGP, "National", "Support"). Resultado: 22 pistas com box à direita, 6 à esquerda
  (Austin, Baku, Interlagos, Las Vegas, Montreal); entrada e saída reais (ex.: Barcelona e Lusail com entrada própria antes da
  reta, Interlagos com a saída longa por dentro do S do Senna, Yas Marina com a saída pelo túnel).
- **Largada no lugar real** pelo marcador `raceway=start-finish` do OSM onde o ponto 0 estava longe: **Mônaco** (estava a
  ~900 m, perto do Cassino), **Silverstone** (estava na reta antiga "National"; agora na reta Hamilton, junto ao Wing) e
  **Sepang** (300 m). As zonas de ultrapassagem acompanham o giro; relevo e trechos de cenário (túnel de Mônaco, teto do Wing)
  já estavam nas frações da volta real e agora batem com o traçado.
- Sem pit lane no OSM (Albert Park, Valência) ou sem traçado claro (Xangai): lado pela regra "pit lane do lado de dentro"
  (acerta 22 de 26 com dado real; em Xangai confirmado pelo prédio dos boxes); entrada/saída mantidas (PROVISÓRIO).

### Corrida: ultrapassagem gradual, pneu estourado e novo menu DADOS (2026-12-11)
- Pedido do usuário: (1) carros presos atrás de quem estourou o pneu; (2) "um piloto meio que troca de lugar com o outro" e o
  passado às vezes perdia mais posições; (3) tela de dados "mais bonita, intuitiva e com mais informações".
- **Pneu estourado:** o carro anda fora do traçado (`RaceSim._same_lane_ahead` o ignora para quem vem atrás): ninguém fica
  preso nem precisa disputar a posição; na pista 3D ele anda encostado num lado.
- **Ultrapassagem:** acabou a troca instantânea de distâncias. Quando a tentativa dá certo, o atacante acelera pelo lado até
  ficar à frente (~2,5 s, `RaceSim._start_pass`); o passado perde só o tempo da manobra (0,25 s; 0,4 s ao abrir para o
  companheiro) e fica logo atrás, perdendo **uma** posição. O aviso `overtake` sai quando a passagem termina de fato.
  Número de ultrapassagens por corrida ficou na mesma faixa.
- **Menu DADOS (mockup v45 aprovado: as 3 abas):** a folha ocupa a tela toda abaixo da barra do topo.
  - **Classificação:** números da prova (volta mais rápida, ultrapassagens, paradas, safety car, abandonos) e tabela completa
    (ganho desde o grid, intervalo, diferença para o líder, última volta roxa/verde, melhor, pneu com desgaste, estratégia
    em barras, paradas, estado); filtro Todos / Perto de mim (3 à frente e 3 atrás) / Meus.
  - **Pit wall:** torre tocável + ficha do piloto (posição e ganho, rival à frente e atrás com a tendência por volta, ritmo
    volta a volta, pneus da corrida com o plano do engenheiro tracejado, melhor volta, ultrapassagens feitas/sofridas,
    paradas, punições, dano). Tocar num piloto da tabela abre a ficha dele.
  - **Gráficos:** estratégias de todos e linhas volta a volta (posições / distância para o líder / ritmo) do top 8 + os seus.
  - A simulação guarda por volta a posição e a distância para o líder (`CarState.lap_positions`, `lap_gaps`) e conta
    ultrapassagens feitas/sofridas. Esc/voltar com a folha aberta só fecha a folha.

### Menus com o carro 3D e etiquetas na pista (v46, 2026-12-11)
- Pedido do usuário (comparando com o vídeo do Motorsport Manager): "deixar o jogo pelo menos perto desse nível de
  qualidade"; escolheu começar pelos **menus com imagens**; aprovou os 3 mockups v46 e pediu também as **etiquetas na pista**.
  Na pista os carros continuam **discos** (o usuário corrigiu: no MM também são círculos).
- **`CarShowcase`** (`src/ui/car_showcase.gd`): o `CarModel3D` da equipe num SubViewport com mundo próprio, fundo
  transparente, luz de estúdio e sombra no chão (`shadow_to_opacity`). Enquadramento medido pela projeção real da caixa do
  carro (cabe inteiro em qualquer proporção). Parado = desenha **uma vez** (`UPDATE_ONCE`, sem gastar bateria); na vitrine
  gira por arrasto, roda do mouse e ← →. No celular: sem MSAA no alvo (mesma cautela da pista) e FXAA.
- **Carreiras (slots):** cartão com topo na cor da equipe + carro 3D, pilotos (fotos), 3 números (posição, rodada, caixa ou
  pontos), quando foi salvo, CONTINUAR + lixeira; vazio = silhueta cinza do carro + NOVA CARREIRA.
  `SaveSlots.summary` ganhou `team_data`, `mode`, `drivers` e `stats`.
- **Início da campanha:** o bloco CARRO virou o bloco grande ao lado do próximo GP, com o carro 3D e o selo "N PEÇAS NA
  FÁBRICA"; a fileira de baixo tem 4 blocos (Pilotos com fotos grandes, posição e pontos · Sede · Caixa · Conselho).
- **Carro em vitrine 3D** (`campaign_showcase_screen`, dev `--showcase`): é a entrada do menu CARRO (barra lateral e bloco
  do Início). Pinos com as **notas reais** do carro presas na peça que mais mexe em cada uma: Reta → motor, Curvas rápidas →
  assoalho, Curvas lentas → asa dianteira, Confiabilidade → câmbio (o mockup dizia "Aerodinâmica/Chassi/Motor", mas o jogo
  mede as 4 características). Tocar no pino abre a área na tela de peças (`Session.open_campaign_car(area)`); GIRAR, ZOOM,
  PINTURA e PEÇAS. Pino do lado de trás do carro fica apagado. Esc na tela de peças volta para a vitrine.
- **Etiquetas na pista** (`TrackTags`): pílula acima do disco com a posição na cor da equipe, o sobrenome e, na corrida, a
  distância para o carro da frente (ou LÍDER / BOX); nos carros do jogador e no carro escolhido na torre. Desenhadas em 2D
  por cima do 3D (fonte e escala da letra da interface, nítidas a qualquer distância); se duas se cobrem, a de trás sobe com
  uma haste até o disco.
- **Carro 3D mais detalhado:** pneus torneados (banda reta, ombros arredondados, flanco abaulado, normais suaves) e aro
  metálico escuro no lugar do cilindro reto.

### Cor do menu: azul-noite no lugar do preto (v47, 2026-12-11)
- Pedido: "estou achando esse preto muito morto"; mockup v47 com 4 fundos (azul-noite, verde-box, ardósia, vinho) na tela
  de Início. **Escolha: A · Azul-noite.**
- `UiStyle`: `G_BG` #0c182b, novos `G_CARD` #0f1d33 (cartão sólido) e `G_CARD_2` #172a47 (cartão claro/folha); parede e
  chão da garagem, vidro (`G_GLASS`), barras da campanha (`G_FRAME`) e fundo das estratégias em azul. Os cinzas/pretos
  soltos das telas viraram essas constantes. Cores das equipes e das seções não mudam.

### Cenas animadas (pedido de 2026-12-11, olhando o vídeo do Motorsport Manager)
- O usuário escolheu 3 de 4: **abertura da sessão** (pista 3D como ilha flutuante + título), **carregamento com o carro
  3D** no estúdio e **carro entrando nos menus** (escolha de equipe e vitrine). Ficou de fora o pódio animado.
- Mockup v48 (`design/mockups/v48-cenas-animadas.html`): **"Aprovar as 3"**. Implementado no Godot:
  - **Abertura da sessão** (`SessionIntro`): antes da classificação, da sprint e da corrida jogadas (o treino é sempre
    simulado, então não tem). A câmera da pista sai das nuvens bem alto e desce girando; a malha do chão ganhou laterais de
    terra (`Scenery3D._skirt`, "MapSkirt"), e com o fundo azul-noite o mapa vira uma ilha. Entra o nome do GP com a
    bandeira, depois o nome da sessão (CLASSIFICAÇÃO, SPRINT, CORRIDA) com voltas e chance de chuva. ~3 s; toque, clique,
    Esc, espaço ou Enter pulam. A sessão não anda durante a abertura (a corrida só acende o semáforo no fim). O fundo é cor
    sólida (`UiStyle.G_INTRO_BG_PC/_CEL`: o tonemap muda a cor de modo diferente em cada renderizador; os dois saem ~#10234c)
    e o céu continua iluminando a ilha, então a luz é a da corrida. Dev `--intro=<s>` (parada nesse instante).
  - **Carregamento com o carro** (`LoadingScreen`): fim de semana, classificação e corrida abrem por trás de uma cortina
    com o carro 3D da equipe girando (uma volta a cada 10 s), reflexo no chão (a própria imagem espelhada, sem renderizar de
    novo), "CARREGANDO / GP …", barra na cor da equipe e uma linha da Ajuda (`data/help.json`, texto já revisado). A cena
    carrega em outra thread (`ResourceLoader.load_threaded_request`), então a barra anda de verdade; a abertura espera a
    cortina sair (`LoadingScreen.busy`). Mínimo de 1,1 s na tela. Dev `--loading` (parado em 45%).
  - **Carro entrando nos menus:** a escolha de equipe trocou o carro desenhado pelo `CarShowcase` 3D (arrastar e ← → giram):
    chega pela direita com rastro, freia com um balanço e gira devagar; ao tocar noutra equipe o atual sai pela esquerda e o
    brilho do fundo passa para a nova cor. A vitrine do Carro também abre com o carro chegando (os pinos aparecem quando
    ele para).
  - Tudo desligável em **Configurações → Cenas animadas** (`Settings.scenes_on`). Nunca aparecem nos atalhos de
    desenvolvimento nem sem tela (testes; `SessionIntro.test_force` liga nos testes da v48).

### Escolha de equipe: ano no Grande Prêmio e painel do carro (2026-12-17)
- Pedido: no Mundial F1 e no Grande Prêmio, poder trocar entre **2026 e 2012** na escolha de equipe; em 2012 somem **F2 e F3**
  (não existem no jogo naquele ano). O Mundial já tinha o seletor de ano; o GP ganhou o mesmo, ao lado de F1/F2/F3, e grava
  `Session.gp_season` (a configuração do GP já lê dali). Escolher 2012 estando na F2/F3 volta para a F1. A Campanha continua
  só 2026.
- Os emblemas cobriam o fim do painel do carro (as últimas linhas de dados): o painel subiu para logo abaixo do título e
  agora termina antes da fileira de emblemas, sem cortar dados. O carro fica centrado na largura real da tela (em celulares
  mais largos que 1280 ele ficava deslocado para a esquerda).

### Configuração do Grande Prêmio enxuta, Malásia no lugar real, sprint e clima Dinâmico (2026-12-17)
- Ano, categoria e equipe saem da configuração do GP (já foram escolhidos na tela anterior). Fica só o **emblema da equipe
  escolhida**, maior (84 px), com o nome e "F1 · 2026". Voltar (← ou Esc) leva à escolha de equipe.
- Abas no topo no mesmo estilo do seletor de ano: **[ano] | Circuitos extra**. A aba do ano tem só o calendário real daquele
  ano/categoria, na ordem real (2012: as 20 pistas de 2012; 2026: as 23 da F1; F2 e F3: só as etapas reais de 2026 de cada
  uma). Todas as outras pistas com traçado vão para **Circuitos extra**, sem repetir.
- **Malásia em 2026:** na vida real o GP do Bahrein foi levado para Sepang em **2 a 4 de outubro**, entre Baku e Singapura.
  No jogo fica só o nome "Malásia", nessa posição (16ª etapa). Saves de Campanha/Mundial que já passaram da 4ª etapa terminam
  a temporada na ordem antiga (`cal_rev` 1 → `Campaign.legacy_calendar`) e a temporada seguinte usa a nova. As etapas da
  F2/F3 passaram a ser ids de pista (`round_circuits` em `data/feeder_teams_2026.json`), não posições no calendário.
- Datas e "etapa N" saíram dos cartões das pistas (não importam no GP avulso), em todos os anos e categorias. O ícone de
  clima também saiu dos cartões.
- **Sprint em qualquer GP da F1 2026:** com "Fim de semana" escolhido aparece "Formato do fim de semana: Normal | Sprint".
  Começa no formato real da pista (Miami já vem Sprint). Não aparece em "Só a corrida", em 2012 nem na F2/F3.
- **Clima:** Dinâmico (padrão, substitui o Variável e o antigo Realista) | Seco | Chuva. O Dinâmico sorteia o fim de semana
  pela chance de chuva da pista p: chuva o tempo todo com chance 0,35·p, variável com 0,65·p e seco no resto (pista com
  p = 0 é sempre seca). `WeekendSim.dynamic_weather`.

### Pista sem etiquetas, resultados v51, estratégia por trecho e toque no Mundial (2026-12-17)
- **Pista:** as etiquetas por cima dos discos (posição, nome e distância, v46) saíram a pedido ("não está legal").
  `TrackView3D.SHOW_TAGS = false`; o disco do jogador continua maior e com anel. `TrackTags` fica no código para o caso de voltar.
- **Resultado da corrida (mockup v51, opção A escolhida):** pódio grande à esquerda (foto, equipe e pontos) e a
  classificação à direita, que rola: posição, faixa da equipe, sobrenome, ▲▼ desde o grid, pneus de cada trecho, tempo
  ou diferença (com a punição entre parênteses) e pontos. No topo, pole e melhor volta; embaixo, o resumo dos seus
  pilotos. Os dados saem de `WeekendSim.race_sheet` (folha só de dados, vai no save em `sheets`); a tela é `RaceResultView`.
- **Sessão simulada:** SIMULAR a corrida/sprint abre a mesma folha A no painel do fim de semana (só CONTINUAR). SIMULAR a
  classificação abre a opção C (`QualiSimView`): pole em destaque, seus pilotos e o grid em duas colunas com os cortes
  do Q1/Q2 (F2/F3: sem cortes). Treinos continuam com a folha deles. Esc fecha a folha.
- **Estratégia:** trocar o pneu de cada trecho ficou direto. Tocar num pneu da linha abre a troca do composto daquele
  trecho (antes abria o ajuste da volta, e o composto só mudava tocando na linha fina). Embaixo das linhas, um editor da
  escolhida mostra cada trecho com os três pneus secos (com os jogos novos de cada um) e cada parada com − / +. Voltas e
  chuva foram para o topo. No PC, arrastar o pneu pela linha ainda muda a volta.
- **Mundial:** as abas RESULTADO, CAMPEONATO e ESTATÍSTICAS, o voltar e os botões das tabelas na tela de resultado não
  recebiam o toque: o corpo da tela (um Control vazio do tamanho da tela) ficava por cima. Corrigido, e o teste
  `test_clickable.gd` confere em todas as telas do Mundial, na estratégia e nas folhas novas se algum botão está coberto.

### Cenário das pistas fora do asfalto (2026-12-18)
Pedido: "a parte da arquibancada e a parte externa da pista invade a pista em si". Uma auditoria sem tela
(`tools/scenery_audit.gd`, lógica em `SceneryCheck`) monta o cenário de cada pista e procura qualquer peça na altura do
carro (0,3 a 4,5 m acima do asfalto) dentro da largura da pista. Antes: 19 das 28 pistas com invasão. Depois: nenhuma.
- **Regra geral:** nada à beira da pista pode cair sobre o asfalto ou a zebra de outro trecho na mesma altura
  (`Track3D.clear_at` / `area_clear`, grade espacial do eixo). Vale para muros, telas, placas, postes, postos de
  comissário, tendas, prédio dos boxes, torre de controle, arquibancadas e marcos (muralha de Baku, estádio do México,
  pilares da ponte de Suzuka, paredes do túnel de Mônaco). Peça que não cabe fica de fora; arquibancada tenta se afastar
  até 8 m antes; a torre de controle anda ao longo dos boxes.
- **Arquibancadas e prédios do mapa real (OSM):** antes só o centro da planta era testado; agora o contorno inteiro
  (Barcelona, Hockenheim, Sepang, Xangai, Mônaco, Singapura).
- **Chão:** gramado, calçada e escape de um trecho não cobrem o asfalto de outro (só onde há outro trecho a menos de
  60 m, para não pesar a montagem). O terreno nunca fica acima da pista: onde a grade larga cobria o trecho baixo
  (porto de Mônaco), a célula desce o necessário; a saia da pista esconde o degrau.
- **Yeongam:** o traçado tinha um ponto que ia e voltava perto da chegada (o muro cruzava a pista). Ponto removido; o
  teste `test_scenery_clear.gd` barra traçado que dobra sobre si mesmo e audita Mônaco a cada rodada da suíte.

### Sair da corrida e corrida ao vivo salva (2026-12-18)
Pedido: o voltar saía da corrida do Mundial sem perguntar; e salvar a corrida ao vivo para continuar depois se o app
fechar ou o jogador sair sem querer.
- **Voltar pergunta antes:** na corrida, o botão do topo, o voltar do Android e o Esc abrem a folha "Sair da corrida?"
  (a corrida pausa enquanto ela está aberta). "Continuar correndo" (ou voltar de novo) fecha; "Sair para o menu" sai.
  Com a corrida já terminada, o voltar sai direto.
- **Corrida salva (GP, Mundial e Campanha):** o save guarda o fim de semana do início da corrida, quantos passos a
  simulação andou e cada ordem do jogador (missões, abordagem, ordens de equipe, box, toque no box, respostas do rádio).
  Ao reabrir o modo, a corrida é refeita até o mesmo ponto: como a simulação é determinística (semente fixa e passo
  fixo), dá exatamente a mesma corrida. Por que refazer em vez de gravar o estado de cada carro: o arquivo fica pequeno
  (~80 KB), não precisa de código de save para cada detalhe da corrida (pneus, clima, incidentes, rádio, IA) e não
  quebra quando a simulação ganha campos novos.
- **Quando salva:** a cada ordem do jogador, a cada volta do líder, a cada 20 s e ao sair, minimizar ou fechar o app.
  "Sair para o menu" mantém a corrida salva (decisão de projeto: sair sem querer não perde nada). O save some quando
  o resultado entra no fim de semana ou quando o fim de semana é apagado.
- **Retomada:** uma tela "Retomando a corrida" mostra a barra enquanto refaz (corrida inteira de 52 voltas ≈ 40 s
  neste container; o padrão de 25% da distância bem menos) e a corrida volta **pausada**, com aviso da volta.
- **Fora do save:** corrida rápida e Corrida Caótica (a folha avisa que não é salva).

### Temporada 1986: pacote de dados (2026-12-18)
Pedido: "Quero adicionar a temporada de 1986". O usuário escolheu começar pelos dados (as regras vêm depois).
- **Grid (escolha do usuário):** um piloto fixo por carro, o que fez mais GPs nele (Warwick na Brabham, Danner na Arrows,
  Berg na Osella, Laffite na Ligier), sem substitutos; **sem a AGS** (2 GPs com 1 carro): 13 equipes, 26 carros.
- **Notas (escolha do usuário):** estimadas pelo projeto pelo desempenho de 1986 (Prost 96, Senna 95, Piquet 93,
  Mansell 92…); o usuário ajusta em `TARGET`/`PROFILE` de `tools/make_season_1986.py`.
- **Fontes:** grid, números, calendário, pódios e pontos pela Wikipédia; vencedores e voltas conferidos no formula1.com;
  carreira até 1985 contada nas tabelas de 1972 a 1985 (Prost: 21 vitórias, bate com o oficial); engenheiros Patrick
  Head (Mansell) e Frank Dernie (Piquet) pela coluna do GPTotal enviada pelo usuário. Cores da época pela tabela de
  pinturas da Wikipédia (tons aproximados); emblemas originais.
- **Força dos carros:** pontos de construtores com equilíbrio 0.40 (1986 tinha diferenças grandes; 2012 usa 0.48) e
  desvio por pista pelo pódio real. PROVISÓRIO até as regras de 1986.
- **Pistas:** 8 não existem no jogo (Jacarepaguá, Jerez, Ímola, Detroit, Paul Ricard, Brands Hatch, Estoril, Adelaide:
  `missing`) e 3 existem com o traçado atual (Hockenheim, Österreichring, México: `old_layout`).
- **Ainda fora do jogo:** `ready: false` e fora de `Season.ids()` até existirem as regras `F1_1986` e as pistas.
- **Fotos e logos da época** enviados pelo usuário: só em `game/local/` (fora do git). `prepare_season_media.py` agora lê
  arquivos soltos numerados, recorta pelo rosto e põe fundo claro em logo escuro. Falta a foto do Brundle (sem foto,
  aparecem as iniciais); fotos de substitutos (Alliot, de Angelis, Surer, Caffi, Cheever) ficam guardadas.

### Regras de 1986 (2026-12-18)
Pedido: "Partir para as regras". Escolhas do usuário (múltipla escolha) e mockup v52 aprovado (cartão **B · anel em
voltas**, tabela **C**). Categoria `F1_1986` em `data/categories.json`; valores PROVISÓRIOS.
- **Combustível — barra + pane seca:** tanque de 195 L sem reabastecer (`FuelModel`). O combustível é contado em voltas
  (tanque = 0,985 × voltas da corrida); ritmo mais forte = mais turbo = mais consumo (poupando 0,91, normal 1,0,
  atacando 1,09), chuva e bandeira gastam menos, cada motor tem seu consumo (`fuel_eff`: TAG-Porsche 0,96 … Motori
  Moderni/Alfa 1,05). Tanque seco = abandono por "pane seca". A IA alivia o ritmo quando o computador diz que não chega
  (a que aposta aceita menos sobra e às vezes seca). O jogador recebe no rádio "O computador diz que não chego no fim.
  Aliviar o turbo?" (Conservador até o fim / Seguir atacando; sem resposta, alivia). No cartão do piloto, o anel do tanque
  substitui bateria/KERS: "TANQUE DÁ PARA X VOLTAS · FALTAM Y", verde chega, vermelho não chega.
- **Pneus — corrida + classificação:** pneu de classificação (Q roxo, 2 jogos) muito rápido por 1-2 voltas e só existe na
  classificação (`TyreModel.for_quali`); na corrida um composto seco ("Corrida", C branco) e o de chuva, parada opcional
  (desgaste 0,55×). Sem intermediário.
- **Classificação:** sessão única de 60 min (`quali: "single"`).
- **Pontos:** 9-6-4-3-2-1; no Mundial contam os **11 melhores resultados** do piloto (`WorldChampionship.best_results`,
  construtores somam tudo). A tabela mostra o resultado de cada GP, o descarte apagado e riscado e o total bruto entre
  parênteses.
- **Sem safety car:** batida/carro parado = **bandeira amarela local** (350 m antes e depois do carro, 35-80 s): ninguém
  passa ali e todos tiram um pouco o pé; a corrida segue. Acidente grave = **vermelha** (chance mínima de 5% numa batida)
  e relargada depois de uma "volta de apresentação" (a fila se junta sem safety car).
- **Quebras como em 1986:** 10× mais quebras que 2026 (calibrado em Monza: ~12 de 26 terminam, como a média real de 1986; ~1 pane seca por corrida), a confiabilidade de cada carro (`car_traits.rel`: Minardi,
  Brabham, Benetton e Osella quebram mais) e o turbo: atacando quebra 1,6×, poupando 0,7×. Causas com turbo e elétrica.
- **Ainda fora do jogo:** a temporada segue `ready: false` até as pistas; para testar: `--season=1986` (ex.: `--play --live
  --season=1986 --circuit=monza --team=mclaren --skip=4`). *(Liberada no mesmo dia: ver "Pistas por ano e pistas de 1986".)*

### Pistas por ano e pistas de 1986 (2026-12-18)
Pedido: "Fazer as pistas". Escolhas do usuário (múltipla escolha):
- **Traçado de cada ano:** "quero que as pistas que tem em mais de 1 ano diferente, tenham os traçados especificos de cada
  ano". Cada versão é um arquivo próprio `data/circuits/<base>_<ano>.json` com `layout_of` (pista-base) e `year`; o
  calendário da temporada aponta para a versão. A arte 3D e o mapa caem na pista-base quando a versão não tem os seus
  (`GameData.art_id`, `TrackModel.art_id`). A tela do GP mostra um selo com o ano nas versões.
  - 1986 com traçado redesenhado: **Hockenheim** (retas pela floresta, 6.797 m), **Österreichring** (5.942 m; trechos antigos
    do OSM, comprimento aproximado), **México** (Peraltada inteira, 4.421 m).
  - 1986 com o mesmo desenho e o comprimento da época: Mônaco (3.328 m), Spa (6.940 m), Montreal (4.410 m), Hungaroring
    (4.014 m) e Monza (5.800 m). A diferença de desenho é pequena demais para o mapa (chicanes de poucos metros).
- **Pistas de rua pelas ruas reais:** Detroit (sentido anti-horário, Atwater/Jefferson/Larned/Civic Center) e Adelaide
  (East Terrace, Wakefield, Rundle, Dequetteville/Brabham Straight) encadeadas no OSM.
- **Cenário pelo mapa real:** uso do solo do OSM em volta das 11 pistas novas/redesenhadas; escapes de brita (1986 não
  tinha asfalto pintado); sem a arquibancada "asa" de Xangai.
- Pistas novas: Jacarepaguá, Jerez, Ímola (sem as chicanes de 1995), Detroit, Paul Ricard (curto, 3.813 m), Brands Hatch
  (GP), Estoril e Adelaide.
- **Liberar:** "Sim, liberar". 1986 com `ready: true` e em `Season.ids()` (escolha de equipe e GP mostram 2026 | 2012 | 1986).
- **2012** (pedido "Fazer pistas de 2012", mesmo dia): `yasmarina_2012` (2009–2020, 5.554 m: chicanes das curvas 5–6 e
  11–14, hotel antigo), `singapore_2012` (volta pela baía embaixo da arquibancada, 5.073 m) e `albertpark_2012` (chicane
  das curvas 9–10, 5.303 m), tirados de versões ANTIGAS dos arquivos do bacinger/f1-circuits (histórico do git;
  `tools/make_tracks_2012.py`). A Singapore Sling (até 2012) tem poucos metros e não aparece na escala do jogo. Barcelona já
  tem o desenho de 2007–2022. A pista atual corrida com os carros de 2012 usa o par de pneus do GP da versão.

