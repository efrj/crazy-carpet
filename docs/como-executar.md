# Como executar e exportar — Crazy Carpet

O projeto Godot fica em `game/` (`game/project.godot`, cena principal
`game/scenes/main.tscn`). Tudo abaixo assume Godot **4.8** com o renderer
**Compatibility** (já configurado no projeto).

## Rodar do fonte (para jogar ou desenvolver)

1. Instale o Godot 4.8 (qualquer edição desktop 64-bits).
2. No Godot, **Importar** → selecione `game/project.godot`.
3. Aperte **F5** (rodar cena principal). Pronto — sem dependencias,
   sem download, sem build.

Som funciona de primeira (Dummy em headless, driver real com janela).

## Exportar o executável Windows

1. No Godot: **Projeto → Exportar** (instale os templates de exportação
   4.8 uma vez, na mesma janela).
2. Selecione o preset **Windows Desktop** (já incluído em
   `game/export_presets.cfg`; gera `builds/CrazyCarpet.exe`, 64-bits).
3. Clique em **Exportar projeto**. O `.exe` é autocontido (Pck embutido).

Notas:

- O preset exclui `tests/*` do Pck (ferramentas dev não embarcam).
- O export **não** foi executado neste repositório (sem templates offline);
  rode uma vez na sua máquina e guarde o binário fora do git (`builds/`
  está no `.gitignore`).
- Assinatura de código: o preset não assina; o Windows pode exibir o
  SmartScreen na primeira execução — normal para binário não assinado.

## Linha de comando (útil para testes)

```powershell
$godot = '<pasta do Godot>\Godot_v4.8-stable_win64_console.exe'
& $godot --path game --import            # importar assets (1ª vez)
& $godot --path game                     # jogar
& $godot --headless --path game --script res://tests/test_runner.gd  # testes
```

Ver [testes](testes.md) para a suíte completa e as ferramentas de captura.

## Solução de problemas

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| Janela preta com som | GPU sem OpenGL 3.3 | Atualize o driver de vídeo |
| Sem som | Dispositivo de áudio ocupado | Reinicie o jogo com o fone/caixa ligado |
| `InputMap` sem ações | Projeto aberto sem importar | Rode uma vez com `--import` |
| Recorde zerado | `user://crazy_carpet.cfg` apagado | Normal — o jogo recria o arquivo |
| Antivírus reclama do `.exe` | Binário não assinado | Libere exceção ou assine o binário |
| `.exe` do Godot com 1 byte | Download incompleto/placeholder | Baixe o `.zip` oficial 4.8 e extraia os dois `.exe` |
