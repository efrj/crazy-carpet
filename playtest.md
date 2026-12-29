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

- Sistemas: **GO CONDICIONAL** (`fidelity=8 playability=7 look=9 polish=7
  overall=8`). 11/11 fatos do brief ok (3 parcialmente: fps com picos do
  harness, i3-2gen e áudio UNVERIFIED). 2 majors, 4 polish, nenhum blocker.
- Visual: **NÃO EMBARCA** (Overall 7, fidelity 7, environment 8, UI 8).
  3 majors, 6 polish.

Destino de cada achado (verificado pelo autor; sem 4ª onda — teto gasto):

- Picos de ~600 ms no tour: **encenação** (readback das capturas + salto
  de relógio que despeja a timeline). Jogo real não tem nenhum dos dois.
- Vitória fora do fluxo real: **corrigido com teste** (`f4_kill_wins`:
  matar o boss F4 → `WIN` → tela → recomeço).
- Caveira cortada: **corrigido** (`anchor_x` por chefe: 1000/1050/990/970
  + teste `boss_inside`; tour12 prova os 4 enquadrados).
- Corações do lábio vs "projéteis-coração": **rejeitado** — não existem
  projéteis em forma de coração no jogo (só orbes); confusão com o HUD
  já julgada improvável (escala/contexto distintos).
- Herói sob inimigos: **corrigido** (`z_index = 10` no herói; tour12 prova).
- HP negativo na barra: **corrigido** (`maxi(0, ...)` + teste).
- Tiros vindos de fora da tela: **corrigido** (só atiram com x < 1260).
- Dica atrás do dim da pausa: **corrigido** (esconde; restaura só no guia).
- Anel dos orbes/dardos: **endurecido** (0.75/0.8; tour12 prova).
- Pilha F4 / still F3 vazio: **encenação do tour** (salto de relógio).
- Vazamentos no log de teste: **só do harness** (jogo puro sai limpo).
- Navegação gamepad no pausa, input real, áudio ouvido, HD 3000:
  **UNVERIFIED** (limite da sessão, waivers W4/W6).

**Waiver W7**: os fixes acima entraram após o teto de 3 ondas, então
nenhum crítico fresco os julgou — cada um foi verificado pelo autor com
teste automatizado e/ou captura (`tests25.log`: 362 verdes; `tour12.log`
limpo). O build exato embarcado é o commit deste playtest, não `bd9749b`.
