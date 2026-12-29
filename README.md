# Crazy Carpet

Um shmup (jogo de tiro com rolagem) 2D para PC, tributo ao **Magic Carpet 1001**
do NES 8-bits: voe num tapete mágico, sobreviva a 4 fases e derrote 4 chefes.
Feito em **Godot 4.8**, com arte cartoon em HD e música/SFX 100% originais,
otimizado para rodar desde um **Intel Core i3 de 2ª geração**.

![Tela de título](docs/img/titulo.jpg)
![Gameplay na fase 2](docs/img/gameplay.jpg)

## Requisitos

- Windows 10/11 64-bits (o jogo exportado não precisa instalar nada).
- Qualquer GPU com OpenGL 3.3 (gráficos integrados Intel HD 3000 já bastam).
- Teclado; gamepad opcional (direcional/analógico + A + Select).
- Para editar o projeto: [Godot 4.8](https://godotengine.org) (renderer Compatibility).

## Como jogar

1. Baixe a última release em [release-log](release-log/) (ou exporte do fonte).
2. Execute `CrazyCarpet.exe`.
3. Na tela de título, aperte **Enter** (ou clique em **Jogar**).

| Controle | Teclado | Gamepad |
|---|---|---|
| Mover | Setas ou WASD | Direcional/analógico |
| Tiro | Automático | Automático |
| Confirmar | Enter/Espaço | A |
| Pausa | Esc | Start |
| Ajuda | F1 | Select |
| Mudo | M | — |
| Recomeçar fase (na pausa) | R | Menu da pausa |
| Voltar ao título (na pausa) | T | Menu da pausa |

Sobreviva à fase, pegue medalhas **P** para fortalecer o tiro (até 3 vias),
desvie dos tiros coloridos e vença o chefão no fim de cada fase.
Você tem 3 corações por vida e 3 vidas por tentativa; dá para continuar
na mesma fase quantas vezes quiser (o bônus da tentativa é zerado).

Detalhes de regras, fases e chefes: [manual do jogador](docs/manual-do-jogador.md).

## Desenvolver

- [Como executar do fonte e exportar](docs/como-executar.md)
- [Arquitetura do código](docs/arquitetura.md)
- [Áudio: música, SFX e buses](docs/audio.md)
- [Arte: assets e pipeline](docs/arte.md)
- [Tipografia](docs/fontes.md)
- [Testes automatizados](docs/testes.md)
- [Balanceamento](docs/balanceamento.md)
- [Ferramentas de desenvolvimento](docs/ferramentas-dev.md)
- [Direção do jogo](direction.md) e [playtests](playtest.md)

## Créditos

- Código, arte, música e efeitos: originais deste repositório.
- Fontes: Almendra, Alegreya Sans e JetBrains Mono (licença OFL 1.1),
  mais uma fonte de símbolos gerada para o projeto — ver
  [game/fonts/FONT_LICENSES.txt](game/fonts/FONT_LICENSES.txt).
- Engine: Godot 4.8 (MIT). Inspirado em Magic Carpet 1001 (NES).
