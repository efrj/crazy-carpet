# Ferramentas de desenvolvimento — Crazy Carpet

Scripts PowerShell em `tools/` (Windows; `Set-ExecutionPolicy` pode pedir
`RemoteSigned`). Eles **reproduzem** os assets — os arquivos gerados já
estão commitados em `game/assets/`, então só rode se for refazer algo.

| Script | O quê |
|---|---|
| `synth-audio.ps1` | Gera `music_*.wav` + 8 SFX via .NET (ondas + RIFF manual) |
| `synth-stings.ps1` | Gera `sting_lose.wav` + `sting_clear.wav` |
| `synth-enemyshoot.ps1` | Gera `sfx_enemy_shoot.wav` (zap descendente) |
| `chroma-key.ps1` | Remove fundo magenta de 1 PNG (chave pela mediana dos cantos) |
| `chroma-all.ps1` | Lote do chroma para todos os atores |
| `crop-art.ps1` | Recorta alfa e limita atores a 512 px |
| `strip-near.ps1` | Banda central 3:1 → faixa `near` 1536×512 JPG |
| `decode-fonts.ps1` | Decodifica as fontes OFL (uso do mantenedor) |

Prompts de arte (atores sobre **fundo magenta chapado**, sem texto/marca):

- Herói: "menino cartoon num tapete voador vermelho, óculos de aviador,
  lenço, estilo cartoon HD com contorno escuro, voando para a direita".
- Inimigos/chefes: mesma frase de estilo + descrição
  (abutre roxo, escaravelho verde, gênio azul, papagaio, autômato de
  bronze, bruxa na vassoura, cobra na jarra, caveira flamejante,
  lábios cósmicos rosa).
- Fundos: paisagem por fase + "luz difusa, sem sombreamento direcional,
  sem sombras fortes, sem personagens, sem texto".

Depois de gerar: `--import` no Godot e a suíte de testes
(`test_art_assets` valida alfa, cantos e tamanhos).
