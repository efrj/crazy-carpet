# Decodifica faces do pacote de fontes offline (catalogo + packs materializados).
# Formato: linhas 'id<TAB>parte<TAB>base64(zlib(bytes-da-fonte))' concatenadas por parte.
param(
    [string[]]$Ids,
    [string]$Catalog = 'C:\Users\User\AppData\LocalLow\muse-shell-sandbox-01a2c1f3-e908-7e53-96a7-dc0185d37bbf\cc-skill\ui\catalog.json',
    [string]$PackDir = 'C:\Users\User\AppData\LocalLow\muse-shell-sandbox-01a2c1f3-e908-7e53-96a7-dc0185d37bbf\cc-skill\ui\fontpack',
    [string]$Dest = 'C:\Users\User\AppData\LocalLow\muse-shell-sandbox-01a2c1f3-e908-7e53-96a7-dc0185d37bbf\cc-fonts\files'
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression

$catalogJson = Get-Content $Catalog -Raw -Encoding UTF8 | ConvertFrom-Json
$faces = @{}
foreach ($f in $catalogJson.faces) { $faces[$f.id] = $f }
$packCache = @{}

function Get-FontBytes($face) {
    $chunks = @{}
    foreach ($pack in $face.packs) {
        if (-not $packCache.ContainsKey($pack)) {
            $table = @{}
            foreach ($line in [System.IO.File]::ReadLines((Join-Path $PackDir $pack))) {
                if ([string]::IsNullOrWhiteSpace($line)) { continue }
                $parts = $line.Split("`t", 3)
                $fid = $parts[0]; $part = [int]$parts[1]; $blob = $parts[2]
                if (-not $table.ContainsKey($fid)) { $table[$fid] = @{} }
                $table[$fid][$part] = $blob
            }
            $packCache[$pack] = $table
        }
        $mine = $packCache[$pack][$face.id]
        if ($null -eq $mine) { throw "face $($face.id) sem dados em $pack" }
        foreach ($kv in $mine.GetEnumerator()) { $chunks[$kv.Key] = $kv.Value }
    }
    $joined = (($chunks.Keys | Sort-Object | ForEach-Object { $chunks[$_] }) -join '')
    $raw = [Convert]::FromBase64String($joined)
    if ($raw.Length -lt 8) { throw "blob curto demais para $($face.id)" }
    $deflateLen = $raw.Length - 6
    $deflate = New-Object byte[] $deflateLen
    [Array]::Copy($raw, 2, $deflate, 0, $deflateLen)
    $ms = New-Object System.IO.MemoryStream(,$deflate)
    try {
        $ds = New-Object System.IO.Compression.DeflateStream($ms, [System.IO.Compression.CompressionMode]::Decompress)
        try {
            $out = New-Object System.IO.MemoryStream
            try {
                $ds.CopyTo($out)
                return $out.ToArray()
            } finally { $out.Close() }
        } finally { $ds.Close() }
    } finally { $ms.Close() }
}

New-Item -ItemType Directory $Dest -Force | Out-Null
foreach ($id in $Ids) {
    if (-not $faces.ContainsKey($id)) { throw "id desconhecido: $id" }
    $face = $faces[$id]
    $bytes = Get-FontBytes $face
    $magic = ('{0:X2}{1:X2}{2:X2}{3:X2}' -f $bytes[0], $bytes[1], $bytes[2], $bytes[3])
    $outPath = Join-Path $Dest $face.file
    [System.IO.File]::WriteAllBytes($outPath, $bytes)
    Write-Host "OK $id -> $($face.file) $($bytes.Length)B magic=$magic glyphs=$($face.glyphs)"
}
Copy-Item (Join-Path $PackDir 'LICENSES.txt') (Join-Path (Split-Path $Dest -Parent) 'FONT_LICENSES.txt') -Force
Write-Host 'Licencas copiadas.'
