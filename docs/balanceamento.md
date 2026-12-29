# Balanceamento — Crazy Carpet

Alvo: **shmup casual** — zerar é factível, pontuar alto exige perícia.
Todos os números abaixo vivem em `enemy_defs.gd`, `stage_defs.gd`,
`feedback.json` e `game.gd` (constantes no topo).

## Dano e sobrevivência

- Tiro do jogador: 3 de dano a cada 0,16 s (18,75 DPS/via), até 3 vias.
- Tiros inimigos: 180–340 px/s contra herói a 420 px/s (dá para desviar).
- Movimento 1:1, sem inércia: posição += direção × 420 px/s a cada frame físico.
- Herói: hitbox de 14 px (generosa ante o sprite), 3 corações/vida,
  3 vidas/run, 1,5 s de invencibilidade por dano (2 s no respawn,
  1 s ao trocar de fase), 5 continues por run (placar volta ao início
  da fase, poder volta a 1).
- Teto silencioso de **60 tiros inimigos** por fase (válvula de densidade).

## Inimigos (HP / pontos)

Abutre 1/100 · papagaio 1/150 · gênio 2/250 · escaravelho 3/200 ·
autômato 6/400 · mini-caveira 1/100. Um P cai a cada 6 abates
(~5 por fase).

## Chefes (HP / TTK aproximado)

| Chefão | HP | Poder 1 | Poder 3 |
|---|---|---|---|
| Bruxa da Areia | 90 | ~14 s | ~5 s |
| Serpente do Jarro | 100 | ~16 s | ~6 s |
| Caveira das Nuvens | 115 | ~18 s | ~6 s |
| Beijo Cósmico | 130 | ~21 s | ~7 s |

(TTK com mira perfeita; as vias laterais do poder 3 abrem ±9° e podem
errar chefes pequenos de longe — chegar perto aumenta o dano.)

## Ritmo

F1 sem atiradores até t=14 (só contato); primeiro P por volta de t=10–14;
~31 inimigos/70 s na F1 subindo até a F4. Chefão sempre com aviso de
2,5 s + música própria. Densidade real sob jogo humano: não medida aqui
(play UNVERIFIED) — ajustar `timeline` das fases se F4 pesar.
