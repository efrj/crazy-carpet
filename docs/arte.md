# Arte — Crazy Carpet

Estilo **cartoon HD** (contorno escuro, formas arredondadas), tema
Mil e Uma Noites, uma paleta por fase: deserto dia (ciano/areia),
palácio pôr-do-sol (laranja/roxo), nuvens noite (índigo), espaço (violeta).

## Os arquivos (`game/assets/art/`)

Atores em **PNG com alfa** (fundo removido por chroma-key, teto 512 px):

| Arquivo | Ator |
|---|---|
| `hero.png` | Menino no tapete voador |
| `enemy_vulture.png` / `enemy_scarab.png` / `enemy_genie.png` / `enemy_parrot.png` / `enemy_automaton.png` | Os 5 inimigos |
| `boss_witch.png` / `boss_snake.png` | Bruxa, serpente |
| `boss_skull.png` / `boss_lips.png` | Caveira, beijo cósmico |
| `pickup_p.png` | Medalha P |

Fundos em **JPG opaco** (8 arquivos, ~2,3 MB total):

| Fase | Distante (`far`, tela cheia, scroll lento) | Perto (`near`, faixa 1536×512, scroll rápido) |
|---|---|---|
| 1 Deserto | `bg_f1_far.jpg` (cidade) | `bg_f1_near.jpg` (dunas) |
| 2 Palácio | `bg_f2_far.jpg` (palácio) | `bg_f2_near.jpg` (jardins) |
| 3 Nuvens | `bg_f3_far.jpg` (lua) | `bg_f3_near.jpg` (nuvens) |
| 4 Espaço | `bg_f4_far.jpg` (planetas) | `bg_f4_near.jpg` (asteroides) |

## Como o fundo funciona (`stage.gd`)

- Cada camada usa **tiling espelhado** (sprites alternados com `flip_h`),
  que emenda qualquer arte sem costura de UV — ao custo de simetria
  visível em sombreamento direcional (por isso as faixas `near` foram
  refeitas com **luz difusa**).
- A faixa `near` tem **fade no topo** (`fade_top.gdshader`, dissolve de
  28%) para fundir com a camada distante, e as bordas laterais têm
  **crossfade com sobreposição** para esconder a junta do espelho.
- Scroll trava na chegada do chefão (`scroll_locked`).
- A camada `far` leva um tingimento atmosférico (`Color(0.88, 0.86, 0.92)`)
  para unificar o fundo painterly com os atores cartoon.

## Efeitos procedurais (sem PNG)

Tiros, orbes e clarões são `GradientTexture2D` gerados em `shot.gd`/
`explosion.gd` com cache: núcleo branco quente + anel escuro
(a borda escura é regra da direção de arte para legibilidade).

## Pipeline (como refazer)

1. Gerar a arte sobre fundo magenta chapado (ver prompts em
   [ferramentas-dev](ferramentas-dev.md)).
2. `tools/chroma-key.ps1`: remove o magenta (chave pela mediana dos
   cantos + piso rígido), `tools/crop-art.ps1`: recorta e limita a 512 px.
3. Faixas de fundo: `tools/strip-near.ps1` (banda central 3:1 → 1536×512).
4. Importar no Godot (`--import`) e rodar os testes de arte
   (`test_art_assets`: alfa, cantos transparentes, tamanhos).

Toda a arte deste repositório é original e feita para o jogo.
