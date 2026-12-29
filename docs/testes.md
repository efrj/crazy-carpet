# Testes — Crazy Carpet

Suíte headless em GDScript (`game/tests/test_runner.gd`, 367 asserts),
sem frameworks: cada teste é uma função que conta `passed/failed` e o
runner sai com código 1 se algo falhar (inclui um "teste vermelho" que
prova que falha conta como falha).

## Como rodar

```powershell
$godot = '<pasta do Godot>\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path game --script res://tests/bootstrap_input.gd  # InputMap
& $godot --headless --path game --import                                  # assets
& $godot --headless --path game --script res://tests/test_runner.gd      # suíte
```

## O que é coberto

- Projeto: nome, renderer Compatibility, cena principal, interpolação off.
- InputMap: 10 ações com eventos (teclado + gamepad), `fire` removida.
- Fontes: 6 ids carregam; licenças empacotadas.
- Arte: JPGs opacos existem; PNGs têm alfa e cantos transparentes;
  faixas `near` com 1536×512 exatos.
- Áudio: buses Music/SFX + limiter, loops, 9 SFX + 3 stings tocam,
  players `ALWAYS`, pool de 12 vozes, throttle do tiro inimigo.
- Design: 4 fases, timelines ordenadas, TTK dos chefes em 4–15 s.
- Feel: perfil JSON carrega, tiers cobrem todos os atores, hit-stop congela.
- Gameplay integrado: tiro automático mata e pontua, P fortalece, dano
  funciona, chefe morre → `STAGE_CLEAR`, respawn sem duplicar (geração),
  genio/teleporte/divers, pausa congela relógio e jogador, continues.
- Telas: título → ajuda → run → pausa → fim → continuar → título →
  vitória; placar zerado no continue/restart; recorde no empate;
  dicas e beats do onboarding.

- Movimento: 1:1 exato (7,0 px por tick a 60 Hz), inclinação pela direção.
- Pausa: R pede 2 toques em 1 s; botão Recomeçar tem teste de regressão.
- Save: recorde/mudo com SKIP honesto se `user://` estiver sem escrita.

## Capturas e bench (ferramentas dev, com janela)

```powershell
& $godot --path game res://tests/tour_capture.tscn --quit-after 7000 --resolution 1280x720
& $godot --path game res://tests/screens_capture.tscn --quit-after 900 --resolution 1280x720
```

- `tour_capture`: piloto automático pelas 4 fases + 4 chefes com `BENCH`
  (fps, draws, primitivas, atores, tiros) — 60 fps com ≤ 65 draws.
- `screens_capture`: título, ajuda, pausa, fim e vitória.
- As capturas saem em `game/tests/*.png` (não commitar — mover para fora).

Limite conhecido: headless não renderiza pixels, então arte em tela é
julgada nas capturas com janela; play com input real não foi executado
neste ambiente (ver [playtest](../playtest.md)).
