param([string]$OutputDirectory = 'build/release')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $projectRoot
try {
    & (Join-Path $PSScriptRoot 'check.ps1') -Build
    if ($LASTEXITCODE -ne 0) { throw 'No se empaqueta una verificación fallida.' }
    foreach ($required in @('index.html', 'main.dart.js', 'flutter_bootstrap.js', 'sqflite_sw.js', 'sqlite3.wasm', 'assets/NOTICES')) {
        if (-not (Test-Path -LiteralPath (Join-Path 'build/web' $required))) { throw "Falta $required en el build." }
    }
    $head = (& git rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo leer HEAD.' }
    $dirty = [bool](& git status --porcelain)
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
    $staging = Join-Path 'build' ('release-staging-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $staging | Out-Null
    Copy-Item -Path 'build/web/*' -Destination $staging -Recurse
    Copy-Item -LiteralPath 'LICENSE' -Destination (Join-Path $staging 'LICENSE')
    @'
AireLibre Ecuador 1.0.0 - candidato de entrega web

Extraer TODO el ZIP en una carpeta. Abrir una terminal dentro de esa carpeta:
python -m http.server 8080 --bind 127.0.0.1
Abrir http://127.0.0.1:8080 en Chrome. No abrir index.html directamente.

Se requiere un servidor HTTP local (Python 3 sirve como ejemplo). La app usa
datos NASA incluidos y SQLite en el navegador. Conservar origen, puerto y perfil.
Borrar datos del sitio borra los planes. No hay sincronización ni backup.
Los históricos no son pronóstico ni garantía de seguridad.

RELEASE_MANIFEST.json identifica HEAD y si existen cambios locales. Un paquete
con cambios locales es un candidato de revisión, no prueba de release publicado.
Para v1.0 final: integrar con revisión humana y CI verde, ejecutar este script
desde ese commit limpio y adjuntar el ZIP al release con tag v1.0.
'@ | Set-Content -LiteralPath (Join-Path $staging 'LEEME.txt') -Encoding utf8
    $stagingRoot = (Resolve-Path -LiteralPath $staging).Path
    $files = @(Get-ChildItem -LiteralPath $staging -File -Recurse | Sort-Object FullName | ForEach-Object {
        @{ path = [IO.Path]::GetRelativePath($stagingRoot, $_.FullName).Replace('\', '/'); sha256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant() }
    })
    @{ version = '1.0.0+1'; head = $head; workingTreeDirty = $dirty; generatedAt = [DateTime]::UtcNow.ToString('o'); releasePublished = $false; files = $files } |
        ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $staging 'RELEASE_MANIFEST.json') -Encoding utf8
    $archive = Join-Path $OutputDirectory "airelibre-web-1.0.0-$($head.Substring(0,7))-$stamp.zip"
    if (Test-Path -LiteralPath $archive) { throw 'El archivo de salida ya existe.' }
    Compress-Archive -Path (Join-Path $staging '*') -DestinationPath $archive
    $hash = Get-FileHash -LiteralPath $archive -Algorithm SHA256
    @{ path = (Resolve-Path -LiteralPath $archive).Path; sha256 = $hash.Hash.ToLowerInvariant(); head = $head; workingTreeDirty = $dirty; files = $files.Count + 1 } |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $OutputDirectory 'latest.json') -Encoding utf8
    Write-Host "Candidato comprobado: $archive"
    Write-Host "SHA-256: $($hash.Hash)"
} finally { Pop-Location }
