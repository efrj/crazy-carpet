# Sintetiza música + SFX originais do Crazy Carpet (WAV 22050Hz mono 16-bit).
# Determinístico (RNG com seed). Escala Hijaz para o sabor árabe.
param([string]$OutDir = 'C:\Users\User\AppData\LocalLow\muse-shell-sandbox-01a2c1f3-e908-7e53-96a7-dc0185d37bbf\cc-audio')

$ErrorActionPreference = 'Stop'
$SR = 22050
$rng = New-Object System.Random(1234)

function New-Track([double]$seconds) {
    $n = [int]([math]::Ceiling($seconds * $SR))
    return (New-Object double[] $n)
}
function Write-Wav([string]$path, [double[]]$mix, [double]$peakDb) {
    $peak = 0.0
    foreach ($s in $mix) { $a = [math]::Abs($s); if ($a -gt $peak) { $peak = $a } }
    if ($peak -lt 1e-6) { $peak = 1e-6 }
    $target = [math]::Pow(10, $peakDb / 20.0)
    $g = $target / $peak
    $n = $mix.Length
    $ms = New-Object System.IO.MemoryStream
    $bw = New-Object System.IO.BinaryWriter($ms)
    $bw.Write([byte[]][System.Text.Encoding]::ASCII.GetBytes('RIFF'))
    $bw.Write([int](36 + $n * 2))
    $bw.Write([byte[]][System.Text.Encoding]::ASCII.GetBytes('WAVE'))
    $bw.Write([byte[]][System.Text.Encoding]::ASCII.GetBytes('fmt '))
    $bw.Write([int]16); $bw.Write([int16]1); $bw.Write([int16]1)
    $bw.Write([int]$SR); $bw.Write([int]($SR * 2)); $bw.Write([int16]2); $bw.Write([int16]16)
    $bw.Write([byte[]][System.Text.Encoding]::ASCII.GetBytes('data'))
    $bw.Write([int]($n * 2))
    for ($i = 0; $i -lt $n; $i++) {
        $v = [math]::Max(-1.0, [math]::Min(1.0, $mix[$i] * $g))
        $bw.Write([int16][int]([math]::Round($v * 32767)))
    }
    $bw.Close()
    [System.IO.File]::WriteAllBytes($path, $ms.ToArray())
    Write-Host ("WAV {0} {1:N2}s pico={2}dBFS" -f (Split-Path $path -Leaf), ($n / $SR), $peakDb)
}
function Add-Tone([double[]]$mix, [double]$t0, [double]$dur, [double]$f0, [double]$f1, [string]$wave, [double]$vol, [double]$attack = 0.005, [double]$release = 0.03) {
    $i0 = [int]($t0 * $SR); $n = [int]($dur * $SR)
    $phase = 0.0
    for ($i = 0; $i -lt $n; $i++) {
        $idx = $i0 + $i
        if ($idx -lt 0 -or $idx -ge $mix.Length) { continue }
        $k = $i / $n
        $f = $f0 + ($f1 - $f0) * $k
        $phase += 2 * [math]::PI * $f / $SR
        $v = 0.0
        switch ($wave) {
            'sine' { $v = [math]::Sin($phase) }
            'square' { $v = if ([math]::Sin($phase) -ge 0) { 0.8 } else { -0.8 } }
            'saw' { $v = 2 * (($phase / (2 * [math]::PI)) % 1) - 1 }
            'tri' { $v = 2 * [math]::Abs(2 * (($phase / (2 * [math]::PI)) % 1) - 1) - 1 }
        }
        $env = 1.0
        $ta = $i / $SR
        if ($ta -lt $attack) { $env = $ta / $attack }
        $tr = $dur - $ta
        if ($tr -lt $release) { $env = [math]::Min($env, [math]::Max(0, $tr / $release)) }
        $mix[$idx] += $v * $vol * $env
    }
}
function Add-Noise([double[]]$mix, [double]$t0, [double]$dur, [double]$vol, [double]$lp, [double]$attack = 0.002, [double]$release = 0.03) {
    $i0 = [int]($t0 * $SR); $n = [int]($dur * $SR)
    $y = 0.0
    for ($i = 0; $i -lt $n; $i++) {
        $idx = $i0 + $i
        if ($idx -lt 0 -or $idx -ge $mix.Length) { continue }
        $w = $rng.NextDouble() * 2 - 1
        $y += $lp * ($w - $y)
        $env = 1.0
        $ta = $i / $SR
        if ($ta -lt $attack) { $env = $ta / $attack }
        $tr = $dur - $ta
        if ($tr -lt $release) { $env = [math]::Min($env, [math]::Max(0, $tr / $release)) }
        $mix[$idx] += $y * $vol * $env
    }
}
function Midi([int]$m) { return 440.0 * [math]::Pow(2, ($m - 69) / 12.0) }
function Song-Track([double]$bpm, [int]$bars) { return (New-Track (240.0 * $bars / $bpm)) }

New-Item -ItemType Directory $OutDir -Force | Out-Null

# ---------- Música principal: Hijaz em Lá, 132 BPM, 8 compassos ----------
$bpm = 132.0; $beat = 60.0 / $bpm
$main = Song-Track $bpm 8
$roots = @(45, 45, 41, 43, 45, 45, 41, 43)  # A A F G ...
for ($bar = 0; $bar -lt 8; $bar++) {
    $bt = $bar * 4 * $beat
    for ($e = 0; $e -lt 8; $e++) {
        $note = $roots[$bar]
        if ($e % 4 -eq 3) { $note += 7 }
        Add-Tone $main ($bt + $e * $beat / 2) ($beat * 0.45) (Midi $note) (Midi $note) 'tri' 0.30
    }
    for ($q = 0; $q -lt 4; $q++) {
        Add-Tone $main ($bt + $q * $beat) 0.12 120 40 'sine' 0.50 0.002 0.10
    }
    Add-Noise $main ($bt + 1 * $beat) 0.09 0.25 0.5
    Add-Noise $main ($bt + 3 * $beat) 0.09 0.25 0.5
    for ($s = 0; $s -lt 16; $s++) {
        $v = 0.10
        if ($s % 4 -eq 2) { $v = 0.16 }
        Add-Noise $main ($bt + $s * $beat / 4) 0.03 $v 0.9 0.001 0.02
    }
}
$lead = @(
    @(69, 0.0), @(70, 0.5), @(73, 1.0), @(74, 1.5), @(76, 2.0), @(74, 2.5), @(73, 3.0), @(70, 3.5),
    @(69, 4.0), @(70, 4.5), @(73, 5.0), @(76, 5.5), @(79, 6.0), @(76, 6.5), @(74, 7.0), @(73, 7.5),
    @(74, 8.0), @(76, 8.5), @(79, 9.0), @(81, 9.5), @(79, 10.0), @(76, 10.5), @(74, 11.0), @(73, 11.5),
    @(70, 12.0), @(73, 12.5), @(70, 13.0), @(69, 13.5), @(70, 14.0), @(69, 14.5), @(70, 15.0), @(69, 15.5),
    @(69, 16.0), @(70, 16.5), @(73, 17.0), @(74, 17.5), @(76, 18.0), @(74, 18.5), @(73, 19.0), @(70, 19.5),
    @(69, 20.0), @(73, 20.5), @(76, 21.0), @(79, 21.5), @(81, 22.0), @(79, 22.5), @(76, 23.0), @(74, 23.5),
    @(76, 24.0), @(74, 24.5), @(73, 25.0), @(70, 25.5), @(73, 26.0), @(70, 26.5), @(69, 27.0), @(70, 27.5),
    @(69, 28.0), @(0, 28.5), @(69, 29.0), @(0, 29.5), @(70, 30.0), @(69, 30.5), @(65, 31.0), @(69, 31.5)
)
foreach ($ev in $lead) {
    if ($ev[0] -eq 0) { continue }
    Add-Tone $main ($ev[1] * $beat) ($beat * 0.48) (Midi $ev[0]) (Midi $ev[0]) 'square' 0.16 0.008 0.05
}
Write-Wav (Join-Path $OutDir 'music_main.wav') $main -6.0

# ---------- Música do chefe: Mi dirigido, 150 BPM, 8 compassos ----------
$bpmB = 150.0; $beatB = 60.0 / $bpmB
$boss = Song-Track $bpmB 8
for ($bar = 0; $bar -lt 8; $bar++) {
    $bt = $bar * 4 * $beatB
    $root = 40
    if ($bar -ge 4 -and $bar -lt 6) { $root = 36 }
    if ($bar -ge 6) { $root = 38 }
    for ($s = 0; $s -lt 16; $s++) {
        $n2 = $root
        if ($s -eq 14) { $n2 = $root + 3 }
        Add-Tone $boss ($bt + $s * $beatB / 4) ($beatB * 0.22) (Midi $n2) (Midi $n2) 'saw' 0.14 0.004 0.03
    }
    Add-Tone $boss $bt 0.12 130 40 'sine' 0.55 0.002 0.10
    Add-Tone $boss ($bt + 1.5 * $beatB) 0.10 130 40 'sine' 0.45 0.002 0.08
    Add-Tone $boss ($bt + 2 * $beatB) 0.12 130 40 'sine' 0.55 0.002 0.10
    Add-Noise $boss ($bt + 1 * $beatB) 0.10 0.30 0.5
    Add-Noise $boss ($bt + 3 * $beatB) 0.10 0.30 0.5
}
$stabs = @(@(76, 0), @(76, 3), @(79, 4), @(78, 7), @(76, 8), @(74, 11), @(76, 12), @(83, 14), @(81, 16), @(79, 19), @(78, 20), @(76, 23), @(74, 24), @(76, 27), @(64, 28), @(76, 30))
foreach ($ev in $stabs) {
    Add-Tone $boss ($ev[1] * $beatB) ($beatB * 0.5) (Midi $ev[0]) (Midi $ev[0]) 'square' 0.15 0.006 0.06
    Add-Tone $boss ($ev[1] * $beatB) ($beatB * 0.5) (Midi ($ev[0] - 12)) (Midi ($ev[0] - 12)) 'tri' 0.10 0.006 0.06
}
Write-Wav (Join-Path $OutDir 'music_boss.wav') $boss -6.0

# ---------- Fanfarra de vitória: 2.2 s ----------
$win = New-Track 2.2
$arp = @(69, 73, 76, 81, 76, 81, 88)
for ($i = 0; $i -lt $arp.Length; $i++) {
    Add-Tone $win ($i * 0.14) 0.30 (Midi $arp[$i]) (Midi $arp[$i]) 'square' 0.20 0.005 0.12
    Add-Tone $win ($i * 0.14) 0.30 (Midi ($arp[$i] - 12)) (Midi ($arp[$i] - 12)) 'tri' 0.12 0.005 0.12
}
Add-Tone $win 1.0 1.0 (Midi 81) (Midi 81) 'tri' 0.18 0.01 0.5
Add-Tone $win 1.0 1.0 (Midi 88) (Midi 88) 'sine' 0.12 0.01 0.5
Write-Wav (Join-Path $OutDir 'sting_win.wav') $win -4.0

# ---------- SFX ----------
$s = New-Track 0.12; Add-Tone $s 0 0.10 880 220 'square' 0.5 0.002 0.02; Write-Wav (Join-Path $OutDir 'sfx_shoot.wav') $s -3.0
$s = New-Track 0.30; Add-Noise $s 0 0.25 0.6 0.35 0.002 0.15; Add-Tone $s 0 0.22 300 60 'sine' 0.6 0.002 0.1; Write-Wav (Join-Path $OutDir 'sfx_enemy_die.wav') $s -3.0
$s = New-Track 0.45; Add-Tone $s 0 0.4 200 40 'saw' 0.5 0.002 0.2; Add-Noise $s 0 0.3 0.4 0.4 0.002 0.2; Write-Wav (Join-Path $OutDir 'sfx_player_hit.wav') $s -3.0
$s = New-Track 0.30; Add-Tone $s 0 0.07 660 660 'sine' 0.5 0.003 0.02; Add-Tone $s 0.07 0.07 880 880 'sine' 0.5 0.003 0.02; Add-Tone $s 0.14 0.12 1320 1320 'sine' 0.5 0.003 0.06; Write-Wav (Join-Path $OutDir 'sfx_pickup.wav') $s -3.0
$s = New-Track 0.55; $pn = @(523, 659, 784, 1046, 1318); for ($i = 0; $i -lt 5; $i++) { Add-Tone $s ($i * 0.08) 0.16 $pn[$i] $pn[$i] 'square' 0.3 0.004 0.08 }; Write-Wav (Join-Path $OutDir 'sfx_powerup.wav') $s -3.0
$s = New-Track 1.30; Add-Noise $s 0 1.2 0.7 0.25 0.005 0.7; Add-Tone $s 0 1.1 120 30 'sine' 0.7 0.005 0.6; Add-Noise $s 0.1 0.3 0.3 0.8 0.002 0.2; Write-Wav (Join-Path $OutDir 'sfx_boss_die.wav') $s -3.0
$s = New-Track 0.16; Add-Tone $s 0 0.06 880 880 'sine' 0.5 0.003 0.03; Add-Tone $s 0.06 0.08 1174 1174 'sine' 0.5 0.003 0.05; Write-Wav (Join-Path $OutDir 'sfx_ui_confirm.wav') $s -3.0
$s = New-Track 0.60; Add-Tone $s 0 0.15 440 440 'square' 0.35 0.004 0.03; Add-Tone $s 0.2 0.15 620 620 'square' 0.35 0.004 0.03; Add-Tone $s 0.4 0.15 440 440 'square' 0.35 0.004 0.03; Write-Wav (Join-Path $OutDir 'sfx_warning.wav') $s -3.0
Write-Host 'AUDIO-OK'
