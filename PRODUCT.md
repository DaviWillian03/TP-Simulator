# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users
Jogador de jogo de gestão de automobilismo (perfil do próprio autor: estudante de Sistemas de Informação, fã de F1).
Joga no celular Android (toque, paisagem 1280×720) e no PC Windows (mouse/teclado). Na campanha, o jogador é o chefe
de equipe: entre um GP e outro decide carro, fábrica, pessoal, patrocínio e dinheiro.

## Product Purpose
"F1 Guidelines": jogo de gestão da temporada 2026 de F1 (com F2/F3), com corrida simulada ao vivo em pista 3D,
fim de semana completo (treino, classificação, sprint) e modos Campanha, Grande Prêmio, Mundial e Corrida Caótica.
Sucesso na campanha = o jogador entende, sem ler parágrafos, o que precisa decidir agora e o efeito de cada decisão.

## Positioning
Simulação própria (RaceSim determinística, IA de estratégia por equipe, meta secreta de corrida) com nomes reais de
pilotos e equipes, e telas montadas em código no Godot com a direção visual "Garagem".

## Operating Context
Sessões curtas no celular entre corridas; o botão CONTINUAR avança o tempo até o próximo evento. Avisos (entregas de
peça, contratos, metas) chegam como folhas por cima da tela. Todas as telas existem nas duas versões (Android e Windows).

## Capabilities and Constraints
- Godot 4.7.2 + GDScript; telas montadas em código (`src/ui/`), cores/fontes/espaços só via `UiStyle`; peças comuns em
  `ScreenKit`, `CampaignFrame` (barra do topo + barra de ícones). Renderizador Compatibility no celular, Forward+ no PC.
- Mínimos: texto 12 px, alvo de toque 44 px (ação principal 56); fonte via `UiStyle.fs()`; listas longas via `DragScroll`.
- PC: Esc = voltar; nada pode depender só de toque ou pinça.
- Tela nova = mockup HTML primeiro (`design/mockups/`), o usuário aprova, depois Godot, depois captura comparando.
- Campanha: Sede/painel, Carro (projetos de peça), Fábrica (4 estruturas), Pessoal (pilotos, técnicos, mercado),
  Patrocínios (principal + 3 secundários, metas), Finanças (caixa, teto de gastos, crédito).

## Brand Commitments
- Direção visual "Garagem" (vidro escuro, cores de seção, `CutButton` com canto cortado), fonte Kanit, tudo em caixa
  alta. Decisão 2026-12-10: evoluir a Garagem, não trocar de identidade.
- Nomes reais de pilotos/equipes; **nunca** fotos oficiais, logos oficiais (equipes/F1/marcas) nem retratos realistas
  de pessoas reais. Patrocinadores são marcas fictícias (`data/sponsors.json`).
- Português do Brasil.

## Evidence on Hand
Dados reais do jogo em `game/data/` (equipes, pilotos, fábrica, peças, patrocinadores); carro ilustrado por equipe
(`CarHero`, `tools/make_car_art.py`), diagrama do carro visto de cima (`CarDiagram`), Sede isométrica (`HqCampus`),
emblemas próprios (`TeamEmblems`), arte 3D das pistas (`assets/tracks/`). Não existem fotos de pilotos (só iniciais
ou fotos pessoais importadas pelo usuário).

## Product Principles
1. Mostrar antes de escrever: estado e efeito em imagem, medidor ou comparação; texto só para o que não dá para desenhar.
2. Uma decisão clara por vez: cada tela responde "o que eu faço aqui agora?".
3. Toda escolha mostra a consequência antes de confirmar (antes × depois).
4. Mesmo jogo no celular e no PC.

## Accessibility & Inclusion
Alvos de toque de 44 px, texto mínimo de 12 px com escala global da letra nas Opções; cor nunca é o único sinal.
