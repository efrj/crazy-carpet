# Áudio — Crazy Carpet

Todo o áudio é **original e sintetizado por código** (sem samples de
terceiros): 2 músicas em loop, 3 stings e 9 efeitos, em WAV 22050 Hz mono.

## Os arquivos (`game/assets/audio/`)

| Arquivo | O quê | Duração |
|---|---|---|
| `music_main.wav` | Tema das fases (Hijaz sobre lá, oud+flauta+percussão) | ~32 s loop |
| `music_boss.wav` | Tema dos chefes (mesma escala, mais rápido e tenso) | ~24 s loop |
| `sting_win.wav` | Vitória (fanfarra ascendente) | ~2 s |
| `sting_lose.wav` | Derrota (frase descendente em lá menor) | ~1,7 s |
| `sting_clear.wav` | Fase limpa (jingle curto) | ~1,3 s |
| `sfx_shoot.wav` | Tiro do jogador (curto, não cansa) | 0,12 s |
| `sfx_enemy_shoot.wav` | Tiro inimigo/chefe (zap grave, com throttle) | 0,16 s |
| `sfx_enemy_die.wav` | Inimigo destruído | 0,3 s |
| `sfx_boss_die.wav` | Chefão destruído (explosão longa) | 0,9 s |
| `sfx_player_hit.wav` | Herói atingido | 0,25 s |
| `sfx_pickup.wav` | Pegou P | 0,3 s |
| `sfx_powerup.wav` | Subiu de poder / respawn | 0,4 s |
| `sfx_warning.wav` | Aviso de chefão | 0,8 s |
| `sfx_ui_confirm.wav` | Clique de botão | 0,08 s |

## O banco (`audio_bank.gd`)

- **Buses**: `Master` (com limiter, teto −2 dB) → `Music` (−8 dB) e `SFX` (−4 dB).
- **Músicas**: 2 players com **crossfade de 1,5 s** ao trocar
  (fase ⇄ chefe ⇄ título); loops perfeitos (fase da onda alinhada no corte).
- **SFX**: pool de 12 vozes com round-robin (o tiro a cada 0,16 s nunca
  corta outro efeito); contadores de reprodução para os testes.
- **Stings**: player dedicado (win/lose/clear); param a música antes.
- **Mudo**: tecla M alterna o Master e persiste em `user://crazy_carpet.cfg`;
  o HUD mostra `MUDO (M)` no canto.
- Todos os players rodam em `PROCESS_MODE_ALWAYS` (cliques e stings tocam
  mesmo com o jogo pausado/congelado).

## Regenerar ou editar

Os scripts `tools/synth-audio.ps1` (músicas + SFX) e `tools/synth-stings.ps1`
recriam todos os WAVs do zero via .NET (`System.Media` + escrita manual
de RIFF). Ver [ferramentas-dev](ferramentas-dev.md). Ajuste volumes e
crossfade direto no `audio_bank.gd` (constantes no topo).
