# DESIGN.md — F1 Guidelines (direção "Garagem")

Fonte da verdade do código: `game/src/ui/ui_style.gd` (cores, fontes, raios, `fs()`), peças em `ScreenKit`.
Este arquivo resume o sistema para quem desenha tela nova (mockup em `design/mockups/` antes do Godot).

## Mundo visual
- Box de equipe à noite: fundo escuro com brilho da cor da seção (`GarageBackdrop.set_glow`), vidro escuro
  (`ScreenKit.glass_box`), arte 3D das pistas e carros ilustrados (`CarArt`), nunca fotos ou logos oficiais.
- Fonte Kanit, tudo em caixa alta; números grandes em Kanit Black Italic (`UiStyle.italic_black()`).
- Cor por seção (`UiStyle.SECTION`): campeonato #E10600, pilotos #4C8DFF, carro #FF8A1F, sede #2FD38A, agenda #ff4d4d,
  pessoal #A66BFF, patrocínio #22C7E8, caixa #F5C542, conselho #FF5C8A. Estados: G_UP #7fe0b1 (ganho/feito),
  G_DOWN #ff8a80 (perda), G_WARN #ffb020 (em andamento), G_DIRECTOR #ffd24a (obra/atenção).

## Regra da campanha (v44): mostrar antes de escrever
1. Um bloco = uma legenda pequena + UM número grande + uma linha curta.
2. Frase longa, tabela e explicação vão para uma folha (`ScreenKit.sheet`) aberta por toque no bloco.
3. Escolha mostra a consequência antes de confirmar (antes → depois em verde, risco branco do melhor rival).
4. Desenho no lugar de lista quando o objeto tem forma: carro de cima (peças), campus isométrico (fábrica),
   pista da temporada (metas).
5. Vaga livre = contorno tracejado na cor da seção com "+".

## Mínimos
- Texto ≥ 12 px, alvo de toque ≥ 44 px (ação principal 56, `CutButton`), tamanho sempre por `UiStyle.fs()`.
- Todo bloco tocável é `Button` com foco visível (borda branca 50%) para teclado; Esc fecha folha/mercado e volta.
- Listas longas: `DragScroll`. Área útil da campanha: `CampaignFrame.CONTENT` (100, 92, 1164×612).
