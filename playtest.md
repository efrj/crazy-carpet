# Playtest — Crazy Carpet

Registro das ondas críticas (small mode) com hash do build jogado.
Play com input real: UNVERIFIED em todas as ondas (W4 — sem input nesta sessão).

## Onda 1 — build `79896af`

- Sistemas/UX: **Overall 5/10** (Presentation 7, UI 6, Systems 5, Balance 6).
  3 blockers, 11 majors, 11 polish. Todos corrigidos no build `7229d93`,
  exceto re-fotografia (feita: tour10) e TTK (HP dos chefes −35%).
- Visual: **Overall 6/10** (Fidelity 7, Environment 7, UI 6, Motion UNVERIFIED).
  8 majors, 4 polish. Todos corrigidos, exceto:
  - corações do boss lábios: WONTFIX (decor fixo do boss, escala distinta do HUD);
  - barra velha/stale: já corrigida antes da onda; re-fotografia provou o fix.

Evidências (fora do repo, sessão local): `cc-logs/tests20.log` (338 verdes),
`cc-logs/tour10.log` (4 fases + 4 chefes, sem erros), `cc-caps/tour_*.png`.

## Onda 2 — build `7229d93`

- Sistemas/UX: **Overall 6/10** (Presentation 8, UI 7, Systems 5, Balance 6).
  1 blocker (pausa cosmética — `_world` herdava ALWAYS), 5 majors, 8 polish.
  Todos corrigidos no build `bd9749b`; continues ilimitados viraram
  5 continues por run (decisão de design documentada).
- Visual: **Overall 7/10** (Fidelity 7, Environment 7, UI 7, Motion UNVERIFIED).
  6 majors, 8 polish. Todos corrigidos ou re-fotografados, exceto:
  - lua sob a placa e espelho do far: WONTFIX (transitório / arte ocupada);
  - grade do título: resolvido pela nova arte (re-fotografia prova).

Evidências: `cc-logs/tests24.log` (350 verdes), `cc-logs/tour11.log`
(4 fases + 4 chefes, 60 fps), `cc-caps/{tour,scr}_*` re-fotografados.

## Onda 3 (ship gate) — build `bd9749b`

Build congelado: `bd9749ba0a1cb591b41362d0f66a5396184fa340`
(`game/` idêntico desde esse commit; só `docs/`, `release-log/`,
`playtest.md` e `README.md` mudaram depois).

(veredito pendente)
