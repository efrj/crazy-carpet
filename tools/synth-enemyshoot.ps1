# SFX do tiro inimigo: zap curto descendente, distinto do tiro do jogador.
$ErrorActionPreference = 'Stop'
$out = 'C:\devel\games\crazy-carpet\game\assets\audio'
$SR = 22050
$n = [int]($SR * 0.16)
$s = New-Object double[] $n
$phase = 0.0
for ($i = 0; $i -lt $n; $i++) {
    $t = $i / $SR
    $f = 900.0 - 3800.0 * $t
    $phase += 6.2831 * $f / $SR
    $env = [Math]::Exp(-$t * 22.0)
    $sq = 1.0
    if ([Math]::Sin($phase) -lt 0) { $sq = -1.0 }
    $s[$i] = 0.32 * $env * (0.6 * $sq + 0.4 * [Math]::Sin($phase))
}
$fs = [System.IO.File]::Create((Join-Path $out 'sfx_enemy_shoot.wav'))
$bw = New-Object System.IO.BinaryWriter($fs)
$bw.Write([System.Text.Encoding]::ASCII.GetBytes('RIFF'))
$bw.Write([int](36 + $n * 2))
$bw.Write([System.Text.Encoding]::ASCII.GetBytes('WAVE'))
$bw.Write([System.Text.Encoding]::ASCII.GetBytes('fmt '))
$bw.Write([int]16); $bw.Write([int16]1); $bw.Write([int16]1)
$bw.Write([int]$SR); $bw.Write([int]($SR * 2))
$bw.Write([int16]2); $bw.Write([int16]16)
$bw.Write([System.Text.Encoding]::ASCII.GetBytes('data'))
$bw.Write([int]($n * 2))
foreach ($v in $s) {
    $c = [Math]::Max(-1.0, [Math]::Min(1.0, $v))
    $bw.Write([int16]([int]($c * 32767)))
}
$bw.Close(); $fs.Close()
Write-Host 'ENEMYSHOOT-OK'
