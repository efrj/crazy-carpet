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
