# Recorta bordas transparentes e limita atores a 512px (economia de VRAM p/ GPU fraca).
param([string]$ArtDir = 'C:\devel\games\crazy-carpet\game\assets\art', [int]$ActorMax = 512, [int]$Pad = 6)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function Crop-Image([string]$path, [int]$maxDim) {
    $fh = [System.Drawing.Bitmap]::FromFile($path)
    $src = New-Object System.Drawing.Bitmap($fh)
    $fh.Dispose()
    try {
        $rect = New-Object System.Drawing.Rectangle(0, 0, $src.Width, $src.Height)
        $data = $src.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        try {
            $len = $data.Stride * $data.Height
            $bytes = New-Object byte[] $len
            [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $len)
            $x0 = $src.Width; $y0 = $src.Height; $x1 = -1; $y1 = -1
            for ($y = 0; $y -lt $src.Height; $y++) {
                $row = $y * $data.Stride
                for ($x = 0; $x -lt $src.Width; $x++) {
                    if ($bytes[$row + $x * 4 + 3] -gt 8) {
                        if ($x -lt $x0) { $x0 = $x }
                        if ($x -gt $x1) { $x1 = $x }
                        if ($y -lt $y0) { $y0 = $y }
                        if ($y -gt $y1) { $y1 = $y }
                    }
                }
            }
        } finally { $src.UnlockBits($data) }
        if ($x1 -lt 0) { Write-Host ("VAZIA " + (Split-Path $path -Leaf)); return }
        $x0 = [math]::Max(0, $x0 - $Pad); $y0 = [math]::Max(0, $y0 - $Pad)
        $x1 = [math]::Min($src.Width - 1, $x1 + $Pad); $y1 = [math]::Min($src.Height - 1, $y1 + $Pad)
        $cw = $x1 - $x0 + 1; $ch = $y1 - $y0 + 1
        $crop = $src.Clone((New-Object System.Drawing.Rectangle($x0, $y0, $cw, $ch)), $src.PixelFormat)
        try {
            $ow = $crop.Width; $oh = $crop.Height
            $scale = 1.0
            if ($maxDim -gt 0 -and [math]::Max($ow, $oh) -gt $maxDim) { $scale = $maxDim / [math]::Max($ow, $oh) }
            $nw = [int]($ow * $scale); $nh = [int]($oh * $scale)
            $dst = New-Object System.Drawing.Bitmap($nw, $nh)
            try {
                $g = [System.Drawing.Graphics]::FromImage($dst)
                try {
                    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                    $g.DrawImage($crop, 0, 0, $nw, $nh)
                } finally { $g.Dispose() }
                $tmp = $path + '.tmp.png'
                $dst.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
            } finally { $dst.Dispose() }
        } finally { $crop.Dispose() }
        Move-Item $tmp $path -Force
        $kb = [int]((Get-Item $path).Length / 1KB)
        Write-Host ("CROP {0}: {1}x{2} -> {3}x{4} ({5}KB)" -f (Split-Path $path -Leaf), $src.Width, $src.Height, $nw, $nh, $kb)
    } finally { $src.Dispose() }
}

Get-ChildItem $ArtDir -Filter 'bg_*_near.png' | ForEach-Object { Crop-Image $_.FullName 0 }
Get-ChildItem (Join-Path $ArtDir '*') -Include 'hero.png', 'enemy_*.png', 'boss_*.png', 'pickup_*.png' | ForEach-Object { Crop-Image $_.FullName $ActorMax }
Write-Host 'CROP-OK'
