# Stings de derrota e fase limpa — mesmo motor do synth-audio.ps1.
$ErrorActionPreference = 'Stop'
$out = 'C:\devel\games\crazy-carpet\game\assets\audio'
$SR = 22050

function New-Wav([string]$path, [double[]]$s) {
    $n = $s.Length
    $fs = [System.IO.File]::Create($path)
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
}

function Tone([double]$f, [double]$dur, [double]$vol, [double]$decay, [double]$vib, [double]$vibRate) {
    $n = [int]($SR * $dur)
    $s = New-Object double[] $n
    for ($i = 0; $i -lt $n; $i++) {
        $t = $i / $SR
        $fr = $f * (1 + $vib * [Math]::Sin(6.2831 * $vibRate * $t))
        $env = [Math]::Exp(-$t * $decay) * [Math]::Min(1.0, $t * 60)
        $s[$i] = $vol * $env * ([Math]::Sin(6.2831 * $fr * $t) + 0.3 * [Math]::Sin(12.566 * $fr * $t))
    }
    return $s
}

function Phrase([double[]]$notes, [double]$step, [double]$vol, [double]$decay) {
    $total = [int]($SR * ($step * $notes.Length + 0.6))
    $s = New-Object double[] $total
    for ($k = 0; $k -lt $notes.Length; $k++) {
        $tone = Tone $notes[$k] ($step + 0.6) $vol $decay 0.004 5.0
        $off = [int]($k * $step * $SR)
        for ($i = 0; $i -lt $tone.Length; $i++) { $s[$off + $i] += $tone[$i] }
    }
    return $s
}

# Derrota: frase descendente em lá menor (A4 E5 C5 B4 A3).
$lose = Phrase @(440.0, 329.63, 261.63, 246.94, 220.0) 0.28 0.5 2.2
New-Wav (Join-Path $out 'sting_lose.wav') $lose

# Fase limpa: jingle subindo em Hijaz sobre lá (A B C# D E F# G# A — versão curta).
$clear = Phrase @(220.0, 246.94, 277.18, 293.66, 329.63, 440.0) 0.12 0.5 3.0
New-Wav (Join-Path $out 'sting_clear.wav') $clear

foreach ($f in @('sting_lose.wav', 'sting_clear.wav')) {
    $p = Join-Path $out $f
    $kb = [int]((Get-Item $p).Length / 1KB)
    Write-Host ("STING {0} {1}KB" -f $f, $kb)
}
Write-Host 'STINGS-OK'
