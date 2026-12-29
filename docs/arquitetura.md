# Arquitetura — Crazy Carpet

## Mapa do projeto (`game/`)

```text
game/
  project.godot          engine 4.8, renderer Compatibility, InputMap, janela 1280x720
  export_presets.cfg     preset Windows x86_64 (exclui tests/*)
  scenes/main.tscn       cena principal: um Node "Game" com game.gd
  scripts/               todo o código (GDScript, sem autoloads)
    game.gd              diretor: estados, placar, vidas, spawns, guia, save
    stage.gd + stage_defs.gd    fase: parallax, timeline de inimigos, progresso
    player.gd            herói: movimento, tiro automático, dano, poder
    enemy.gd + enemy_defs.gd    5 inimigos + 4 chefes (boss.gd) e seus dados
    shot.gd              tiros amigo/inimigo (texturas procedurais com cache)
    pickup.gd            medalha P (bob, ímã, tempo de vida)
    explosion.gd         explosão: clarão + partículas + som (tier do perfil)
    hud.gd               placar, fase+progresso, vidas/poder, barra do chefe, pausa
    screens.gd           título, ajuda, fim/vitória
    audio_bank.gd        buses, músicas com crossfade, pool de SFX, stings, mudo
    feel.gd              perfil de game-feel (JSON): shake, hit-stop, tiers
    fade_top.gdshader    dissolve da borda superior/das juntas das faixas
  assets/art/            PNG com alfa (atores) + JPG (fundos)
  assets/audio/          WAV 22050 Hz mono: 2 músicas, 3 stings, 9 SFX
  fonts/                 TTF/OTF + font_loader.gd + FONT_LICENSES.txt
  feel/feedback.json     números do game-feel (editável sem recompilar)
  tests/                 suíte headless + capturas (não embarca no export)
```

Sem autoloads de propósito: `game.gd` monta tudo no `_ready`
(mundo → feel → banco de áudio → HUD → telas) e injeta as referências
via `setup(...)`. Cada ator recebe o `game` e fala com o resto por
chamada direta (spawns, dano) ou sinais (HUD/placas).

## Máquina de estados (`game.gd`)

```text
TITLE → PLAY ⇄ BOSS_WARN → BOSS → STAGE_CLEAR ⇄ (próxima fase ou WIN)
  ↓ R/T (pausa)                    ↓ vidas = 0
  PLAY (recomeça)                  GAME_OVER → CONTINUE → PLAY
```

- `TITLE`: só telas + música; HUD escondido.
- `PLAY`: fase ativa (timeline + guia de onboarding na fase 1).
- `BOSS_WARN`: 2,5 s de aviso (música do chefe) → `_spawn_boss()`.
- `BOSS`: chefe + invocações; matar o chefe limpa o campo e dá bônus.
- `STAGE_CLEAR`: 3 s de comemoração → próxima fase ou `WIN`.
- `GAME_OVER`/`WIN`: campo congelado (`_freeze_field`: fase inativa,
  tiros limpos, árvore pausada) + modal com recorde.

Pausa (`set_paused`) congela a árvore; o `game` e o HUD rodam em
`PROCESS_MODE_ALWAYS` para o menu funcionar. Timers de fluxo pulam
quando pausado.

## Colisões (camadas)

| Valor (camada) | Quem está | Máscara (o que detecta) |
|---|---|---|
| 1 (player) | herói | 28: inimigos, tiros inimigos, medalhas |
| 2 (player_shot) | tiros do jogador | 4: inimigos e chefes |
| 4 (enemy) | inimigos, chefes | 2: tiros do jogador |
| 8 (enemy_shot) | tiros inimigos | 1: herói |
| 16 (pickup) | medalhas P | 1: herói |

Cada lado trata a colisão no próprio `_on_area` (o tiro some e aplica
dano; a medalha emite `collected`; o herói trata o contato direto).

Tiros e explosões usam `despawn()` diferido (fora do flush da física);
nós mortos saem do caminho imediatamente (teleporte para fora da tela).

## Dados, não código

- `stage_defs.gd`: 4 fases (fundos, scrolls, duração, timeline, cor do tiro).
- `enemy_defs.gd`: atributos, comportamentos, escalas, flips, chefes.
- `feedback.json`: shake/hit-stop/partículas por tier + movimento do herói.
- `audio_bank.gd`: streams, buses (Master/Music/SFX + limiter), volumes.

Balancear = editar esses arquivos (ver [balanceamento](balanceamento.md)).

## Renderização e desempenho

- Renderer Compatibility (OpenGL 3.3): roda em Intel HD 3000.
- Sem pós-processamento, sem sombras, sem shaders por pixel caros
  (só o fade das faixas, 1 shader trivial).
- Fundos: 2–3 faixas com tiling espelhado (8–12 sprites por fase).
- Partículas: contadas (teto ~64/explosão, vida curta, timer próprio —
  `finished` não dispara no Compatibility).
- Teto de 60 tiros inimigos por fase (válvula silenciosa de densidade).
- Medido: 60 fps com ≤ 65 draw calls nas cenas mais cheias (ver
  [testes](testes.md)).
