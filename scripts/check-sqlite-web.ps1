$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $projectRoot
try {
    & (Join-Path $PSScriptRoot 'setup-sqlite.ps1')
    New-Item -ItemType Directory -Force build/sqlite-web-probe | Out-Null
    $runner = Join-Path $PSScriptRoot 'dart.ps1'
    & $runner compile js -O2 --no-source-maps tool/sqlite_web_probe.dart --output=build/sqlite-web-probe/probe.js
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo compilar la prueba de SQLite web.' }
    & $runner run tool/verify_sqlite_web.dart
    if ($LASTEXITCODE -ne 0) { throw 'La prueba de persistencia SQLite web falló.' }
} finally { Pop-Location }
