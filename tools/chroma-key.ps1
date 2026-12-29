# Chroma-key cor-sólida -> alfa (LockBits, rapido). Uso: chroma-key.ps1 -In a.png -Out b.png [-Tol 70]
# A cor-chave sai dos cantos da imagem (o gerador não entrega magenta puro).
param([string]$In, [string]$Out, [int]$Tol = 70, [int]$TolHard = 25)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$raw = [System.Drawing.Bitmap]::FromFile($In)
$bmp = New-Object System.Drawing.Bitmap($raw.Width, $raw.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$gr = [System.Drawing.Graphics]::FromImage($bmp)
$gr.DrawImage($raw, 0, 0)
$gr.Dispose()
$raw.Dispose()
try {
    $w1 = $bmp.Width - 9
    $h1 = $bmp.Height - 9
    $hm = [int]($bmp.Width / 2)
    $c1 = $bmp.GetPixel(8, 8)
    $c2 = $bmp.GetPixel($w1, 8)
    $c3 = $bmp.GetPixel(8, $h1)
    $c4 = $bmp.GetPixel($w1, $h1)
    $c5 = $bmp.GetPixel($hm, 8)
    $KeyR = (@($c1.R, $c2.R, $c3.R, $c4.R, $c5.R) | Sort-Object)[2]
    $KeyG = (@($c1.G, $c2.G, $c3.G, $c4.G, $c5.G) | Sort-Object)[2]
    $KeyB = (@($c1.B, $c2.B, $c3.B, $c4.B, $c5.B) | Sort-Object)[2]
    $rect = New-Object System.Drawing.Rectangle(0, 0, $bmp.Width, $bmp.Height)
    $data = $bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadWrite, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        $len = $data.Stride * $data.Height
        $bytes = New-Object byte[] $len
        [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $len)
        $keyed = 0
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            $row = $y * $data.Stride
            for ($x = 0; $x -lt $bmp.Width; $x++) {
                $o = $row + $x * 4
                $dr = $bytes[$o + 2] - $KeyR; $dg = $bytes[$o + 1] - $KeyG; $db = $bytes[$o] - $KeyB
                $d = [math]::Sqrt($dr * $dr + $dg * $dg + $db * $db)
                if ($d -lt $TolHard) {
                    $bytes[$o + 3] = [byte]0
                } elseif ($d -lt $Tol) {
                    $a = [int](255 * (($d - $TolHard) / ($Tol - $TolHard)))
                    $bytes[$o + 3] = [byte]$a
                }
            }
        }
        [System.Runtime.InteropServices.Marshal]::Copy($bytes, 0, $data.Scan0, $len)
    } finally { $bmp.UnlockBits($data) }
    $bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Host ("CHROMA {0} -> {1} ({2}x{3}) key=({4},{5},{6})" -f (Split-Path $In -Leaf), (Split-Path $Out -Leaf), $bmp.Width, $bmp.Height, $KeyR, $KeyG, $KeyB)
} finally { $bmp.Dispose() }
