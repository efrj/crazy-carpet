# Recorta a banda central 3:1 e redimensiona para 1536x512 (faixas perto v2).
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$gen = 'C:\devel\games\crazy-carpet\generated_images'
$art = 'C:\devel\games\crazy-carpet\game\assets\art'
$jobs = @(
    'call_01a2c2714a3f770d9231b93e993d99e2.png|bg_f1_near.jpg',
    'call_01a2c271b52f753d8052913c57a229a8.jpg|bg_f2_near.jpg',
    'call_01a2c2724d4675f5ab45fbb4f00af612.png|bg_f3_near.jpg',
    'call_01a2c272d85d70e4b38c9f346f03b9e7.jpg|bg_f4_near.jpg'
)
$enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$par = New-Object System.Drawing.Imaging.EncoderParameters(1)
$par.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, 90)
foreach ($j in $jobs) {
    $pair = $j.Split('|')
    $src = [System.Drawing.Bitmap]::FromFile((Join-Path $gen $pair[0]))
    try {
        $bandH = [int]($src.Width / 3.0)
        $y0 = [int](($src.Height - $bandH) / 2)
        $dst = New-Object System.Drawing.Bitmap(1536, 512)
        $g = [System.Drawing.Graphics]::FromImage($dst)
        try {
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.DrawImage($src, (New-Object System.Drawing.Rectangle(0, 0, 1536, 512)), (New-Object System.Drawing.Rectangle(0, $y0, $src.Width, $bandH)), [System.Drawing.GraphicsUnit]::Pixel)
        } finally { $g.Dispose() }
        try {
            $outp = Join-Path $art $pair[1]
            $dst.Save($outp, $enc, $par)
            Write-Host ("STRIP {0} {1}KB" -f $pair[1], ([int]((Get-Item $outp).Length / 1KB)))
        } finally { $dst.Dispose() }
    } finally { $src.Dispose() }
}
Write-Host 'STRIPS-OK'
