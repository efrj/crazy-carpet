# CRAZY CARPET — direction.md

## Brief

Jogo **Crazy Carpet** no **Godot 4.8** (binário fornecido pelo usuário), inspirado no
**Magic Carpet 1001** (NES 8-bits, Mega Soft/Gluk Video, 1991): shoot'em up horizontal
com cavaleiro em tapete voador, cenário das Mil e Uma Noites, 4 fases
(3 árabes + 1 espacial), inimigos em formações com padrões, power-ups
empilháveis (tiro até 3 vias) e 4 chefes (bruxa, cobra no jarro voador,
caveira gigante, lábios espaciais gigantes).

Requisitos do usuário:
- Gráficos atuais (modernos), mas o jogo **deve rodar de Intel Core i3 2ª geração em diante**.
- Criar diretórios **`docs`** e **`release-log`**, documentar o jogo perfeitamente.
- Ao concluir: `git add`, `git commit` (quantos forem necessários) e `git push`.
- Idioma do usuário e da documentação: **PT-BR**.

Decisões de setup (stack fixado pelo usuário):
- Engine: Godot 4.8-stable (`Godot_v4.8-stable_win64.exe`, renderer **Compatibility / OpenGL 3.3**),
  projeto Godot em `game/` (raiz do repositório carrega `docs/`, `release-log/`, `direction.md`, `playtest.md`).
- Gênero/dimensão a confirmar na direção: shmup 2D HD (cartoon moderno) é o candidato natural
  pelo hardware-alvo (Intel HD 2000/3000, OpenGL 3.1–3.3) e pelo original NES.
- Alvo: Windows 64-bits, 1280x720, 60 fps; teclado (+ gamepad básico se couber).
- Fatia completa (small mode): título, core loop (voar, atirar, power-ups, 4 fases, chefes,
  placar, vidas), final + restart, música + SFX, fontes OFL embutidas, instruções locais.

## Pesquisa (passada curta)

- Magic Carpet 1001: shmup horizontal, cavaleiro Aladdin-like no tapete, P power-ups que
  empilham até 3 tiros rápidos, 6 vidas/continues, chefes por fase, fase 4 no espaço.
  (Fontes: retroexplore.com, gamesdatabase.org, bootleggames.fandom.com, GameFAQs.)
- Técnica: índice `gamedev-skills` lido por inteiro; skills Godot aplicáveis:
  `scenario-godot-expert` (lida), `scenario-godot-performance-export` (lida),
  `agds-godot-gdscript-headless-testing` (lida); a ler no build: `scenario-godot-2d`,
  `gds-sprites-2d`, `gds-godot-gamecraft/ui`, `gds-core-game-feel`, `scenario-godot-audio`,
  `scenario-godot-vfx`. Tipografia (`typography.md`) lida; fontes OFL decodificadas do
  pacote offline (sem Python: decodificador próprio em PowerShell, formato base64+zlib).

## Probes (modo full)

| Probe | Resultado |
|---|---|
| Spawn de subagentes + geração de imagens | PASS (ferramentas disponíveis) |
| Dirigir engine após 1 tentativa | PASS sem instalação: `--version` 4.8-stable, `--import` headless OK, script SceneTree headless OK, run com janela OpenGL 3.3 (Intel UHD) OK + screenshot com pixels reais |
| Um download de asset funciona | **FAIL**: `curl --max-time 10 https://github.com` → exit 35, http=000 em 0,04 s (rede do sandbox bloqueada); `Invoke-WebRequest` também travou além do timeout |
| Tempo declarado cobre o orçamento | PASS (sem limite declarado) |

Diagnóstico: pesquisa web model-side funciona; downloads binários para o workspace, não.
Sem Python no Windows (`python3` é stub quebrado da Loja) → `fonts.py`/`music` do pacote
não executam; reimplementado o necessário em PowerShell/.NET.

## Modo: SMALL

Download falhou → small mode. Escopo da fatia completa acima; quotas do full mode
dispensadas pelo próprio modo (ver Waivers). Sem limite de tempo declarado.

## Waivers:

- **W1 — quotas do full mode dispensadas pelo small mode**: crawl quotas, 8 concept sheets,
  waves por estágio, vídeos de cobertura, trailer e auditoria da taxonomia. Em vez disso:
  2 crianças de direção (UX/onboarding, direção de arte) + 2–3 waves críticas no build.
- **W2 — downloads bloqueados**: assets via geração de imagens + procedural/PowerShell +
  pacote offline de fontes OFL; nada baixado da internet para o workspace.
- **W3 — sem Python**: decode das fontes e síntese de áudio reimplementados em
  PowerShell/.NET (código próprio); `fonts.py specimen/music` não executados. Espécime das
  fontes renderizado em cena Godot própria + screenshots.
- **W4 — play com input real NÃO VERIFICADO**: sem sessão interativa; verificação por
  playthroughs roteirizados (SceneTree/testes headless) + capturas com janela. Críticos
  marcam play `UNVERIFIED`.
- **W5 — skills miram Godot 4.7.2/macOS, aqui é 4.8-stable/Windows**: deltas aceitos só
  com verificação em CLI nesta máquina.
- **W6 — hardware-alvo real (i3 2ª gen / HD 3000) indisponível**: medição nesta máquina
  (Intel UHD, OpenGL 3.3) + orçamento conservador (Compatibility, sem pós-processamento
  pesado, partículas com teto); mínimo documentado como OpenGL 3.3.
- **W7 — fixes pós-teto sem 4ª onda**: os ajustes da onda 3 entraram após o teto de ondas
  e foram verificados pelo autor (testes + capturas), não por críticos frescos; ver
  `playtest.md`.

## Direção (par)

1. UX/onboarding: comparar esquemas de controle e de ensino (teclado/gamepad/mouse,
   tutorial vs dicas contextuais) para shmup casual em PC fraco.
2. Direção de arte: comparar leituras visuais modernas do tema Mil e Uma Noites dentro do
   orçamento Compatibility/OpenGL 3.3 (2D HD cartoon vs 2.5D vs pixel moderno), paleta e
   identidade; sem presumir dimensão antes de comparar.

## Escolha do pai (pós-direção)

- **Engine/dimensão**: Godot 4.8 + **2D HD cartoon** (leitura A da arte): parallax em 4–5 camadas,
  CanvasModulate + até 3 PointLight2D **sem sombra**, glow fake aditivo, zero pós-processamento.
  2.5D rejeitado (custo fill-rate, leitura pior); pixel moderno de reserva.
- **Controles (UX)**: setas+WASD, **tiro automático**, imã de itens (~48 px), pausa ESC/P +
  auto-pausa no focus-out, gamepad básico, onboarding em 6 dicas contextuais + ajuda F1/H.
- **Conflito tiro resolvido**: jogador = dardo **amarelo/branco** quente; inimigo = orbe
  **magenta** (F1/F2) / **ciano** (F3/F4) com núcleo branco + contorno escuro (forma, não só cor).
- **Fontes (a confirmar no espécime)**: display almendra-bold, corpo alegreya-sans,
  números jetbrainsmono-bold (só placar/contadores).

## Run 2 — reverificação em nova sessão (2026-12-29)

Pedido repetido com o jogo já pronto, commitado e com push em dia
(`main` sincronizada com `origin/main`). Escopo desta run: verificar o
jogo contra o brief, corrigir gaps reais, atualizar docs/release-log,
depois `git add` + commits + `git push`.

Setup desta run (antes de todos/crianças/código):
- Lidos: `direction.md`, `playtest.md`, `README.md`, `game/project.godot`,
  `docs/*.md` (9), `release-log/*`, `game/tests/test_runner.gd` (parcial),
  `game/scripts/player.gd`, `game/feel/feedback.json`, `game/export_presets.cfg`.
- Índice `gamedev-skills` lido por inteiro (154 linhas, pacote no disco);
  fontes já vendidas em `game/fonts/` (OFL) — sem mudanças de fonte.
- Máquina: Windows 11, CPU Intel Family 6 Model 142 (Kaby Lake); Godot
  nomeado `Godot_v4.8-stable_win64.exe` está QUEBRADO (1 byte!) — o binário
  real (159 MB + console 205 KB) veio do `.zip` ao lado, extraído para o
  temp da sessão (tentativa única de "instalação").

Probes desta run:
- Spawn de subagentes + geração de imagens: PASS (ferramentas disponíveis).
- Dirigir a engine: CONDICIONAL — rodar o Godot no shell sandboxado
  derruba o próprio shell (STATUS_DLL_INIT_FAILED, 2 ocorrências);
  versão/import/testes/capturas só via execução escalada (W8).
- Download de asset: BANIDO (sandbox bloqueia rede direta; SSH negado
  nesta sessão) — dispensado sem tentativa, sourcing só do repo (W2 mantido).
- Tempo declarado cobre o orçamento: PASS (sem limite declarado).

Modo: SMALL (mantido — download banido). Entregáveis do modo já existem;
esta run verifica cada um. Direção: o par UX/onboarding + arte da run 1
está registrado acima; nesta run o par volta como AUDITORIA do jogo
prontos (achados ranqueados, sem código). Ondas críticas: teto de 3 já
gasto na run 1 — esta run não abre onda nova; edits em `game/` (se
houver) serão verificados pelo autor (testes + capturas) sob W9.

Waivers novos:
- **W8 — engine só via execução escalada**: cada rodada Godot
  (versão/import/testes/capturas) precisa de aprovação do usuário para
  rodar fora do sandbox; ver seção Waivers da run 1 para W1–W7.
- **W9 — sem onda crítica nova**: teto de 3 ondas gasto na run 1; gaps
  desta run corrigidos com verificação do autor (suíte headless +
  capturas com janela) e registrados aqui e no `playtest.md`.

## Decisões pós-auditoria (run 2)

- Movimento 1:1 imediato (troca M1 aceita: padrão shmup, custo zero).
- Restart com 2 toques (M4) em vez de tirar o atalho; ajuda F1 corrigida
  na doc, não no código (M3); sem R/T no gamepad (M5 rejeitado: menu cobre).
- Visuais de baixo custo aceitos (A2/A3/A4/A6/A8/A10); repinturas
  recusadas (A1/A7) ou aceitas como sutis (A5); 2D cartoon mantido.
- Testes ganham SKIP honesto sem escrita em `user://`; capturas com
  caminho temporário absoluto (revertido após uso); versão 0.1.1.
