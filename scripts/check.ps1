param([switch]$Build)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $projectRoot
try {
    function Invoke-Check {
        param([string]$Label, [scriptblock]$Command)
        Write-Host "`n$Label" -ForegroundColor Cyan
        & $Command
        if ($LASTEXITCODE -ne 0) { throw "$Label falló (código $LASTEXITCODE)." }
    }
    $runner = Join-Path $PSScriptRoot 'flutter.ps1'
    $dartRunner = Join-Path $PSScriptRoot 'dart.ps1'
    Invoke-Check 'Versión del SDK' {
        $version = & $runner --version --machine | ConvertFrom-Json
        if ($version.frameworkVersion -ne '3.47.1' -or $version.dartSdkVersion -notmatch '^3\.13\.1(\s|$)') {
            throw 'Usa Flutter 3.47.1 con Dart 3.13.1 como la CI.'
        }
    }
    Invoke-Check 'Integridad de datos NASA' { & (Join-Path $PSScriptRoot 'verify-data.ps1') }
    Invoke-Check 'Dependencias' { & $runner pub get --enforce-lockfile }
    Invoke-Check 'Formato' { & $dartRunner format --output=none --set-exit-if-changed lib test tool }
    Invoke-Check 'Análisis' { & $runner analyze --fatal-infos }
    Invoke-Check 'Pruebas y cobertura' { & $runner test --coverage }
    if ($Build) {
        Invoke-Check 'Worker SQLite y binario revisado' { & (Join-Path $PSScriptRoot 'setup-sqlite.ps1') }
        Invoke-Check 'Compilación web' { & $runner build web --release --no-web-resources-cdn }
    }
    Write-Host "`nVerificación completa." -ForegroundColor Green
} finally { Pop-Location }
