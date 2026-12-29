# Tipografia — Crazy Carpet

Três famílias OFL 1.1 (gratuitas, embarcáveis) + uma fonte de símbolos
gerada para o jogo. Todas em `game/fonts/`, carregadas por
`game/fonts/font_loader.gd` (cache + `LabelSettings` com contorno).

| Uso | Fonte | Por quê |
|---|---|---|
| Títulos (CRAZY CARPET, chefes) | **Almendra Bold** | Serifada fantástica, cara de conto árabe |
| Textos e botões | **Alegreya Sans** (regular/bold) | Altamente legível em PT-BR, combina com a Almendra |
| Placar e números | **JetBrains Mono Bold** | Monoespaçada: o placar não "dança" ao contar |
| Corações ♥ e ícones | **symbols** (gerada) | Glifos exatos do HUD, sem depender do SO |

Regras da direção: todo texto de HUD tem **contorno escuro de 4 px**
(legível sobre qualquer fundo); títulos grandes ganham sombra dura
deslocada. Detalhes e textos completos das licenças:
[game/fonts/FONT_LICENSES.txt](../game/fonts/FONT_LICENSES.txt).
