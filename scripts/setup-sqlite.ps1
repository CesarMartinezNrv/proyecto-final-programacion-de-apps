# Compile the official worker with the project's lockfile, without a separate
# webdev dependency graph. Keep the reviewed wasm binary in source control.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $projectRoot
try {
    $configPath = Join-Path $projectRoot '.dart_tool/package_config.json'
    if (-not (Test-Path -LiteralPath $configPath)) { throw 'Ejecuta flutter pub get primero.' }
    $config = Get-Content -Raw -LiteralPath $configPath | ConvertFrom-Json
    $package = $config.packages | Where-Object name -eq 'sqflite_common_ffi_web'
    $configUri = [Uri]::new($configPath)
    $packageUri = [Uri]::new($configUri, $package.rootUri.TrimEnd('/') + '/')
    $source = [Uri]::new($packageUri, 'web/sqflite_sw.dart').LocalPath
    & (Join-Path $PSScriptRoot 'dart.ps1') compile js --packages=.dart_tool/package_config.json -O2 --no-source-maps $source --output=web/sqflite_sw.js
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo compilar el worker SQLite.' }
    $wasmPath = Join-Path $projectRoot 'web/sqlite3.wasm'
    $expectedHash = '13D3F11D05B39BA0618A7115FB41640A5D48B6300F5D3F325F554B42BD6688A4'
    if ((Get-FileHash -LiteralPath $wasmPath -Algorithm SHA256).Hash -ne $expectedHash) {
        throw 'El binario SQLite no coincide con la versión revisada.'
    }
} finally { Pop-Location }
