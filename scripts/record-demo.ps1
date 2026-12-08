param(
    [Parameter(Mandatory = $true)][string]$PythonExecutable,
    [int]$Port = 8774,
    [string]$WebDirectory = 'build/web',
    [string]$EvidenceDirectory = 'evidencias/cumplimiento_20261207'
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $projectRoot
$serverProcess = $null
$previousUrl = $env:AIRELIBRE_URL
$previousEvidence = $env:AIRELIBRE_EVIDENCE_DIR
try {
    if (-not (Test-Path -LiteralPath (Join-Path $WebDirectory 'index.html'))) { throw 'No se encontró index.html en la carpeta web.' }
    New-Item -ItemType Directory -Force 'build/demo-server' | Out-Null
    $serverProcess = Start-Process -FilePath $PythonExecutable -ArgumentList @('-m', 'http.server', "$Port", '--bind', '127.0.0.1') -WorkingDirectory (Resolve-Path -LiteralPath $WebDirectory).Path -WindowStyle Hidden -PassThru -RedirectStandardOutput 'build/demo-server/stdout.txt' -RedirectStandardError 'build/demo-server/stderr.txt'
    $env:AIRELIBRE_URL = "http://127.0.0.1:$Port"
    $env:AIRELIBRE_EVIDENCE_DIR = $EvidenceDirectory
    $ready = $false
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
        if ($serverProcess.HasExited) { throw 'El servidor de demo terminó antes de iniciar.' }
        try {
            $response = Invoke-WebRequest -Uri "$($env:AIRELIBRE_URL)/index.html" -TimeoutSec 1
            if ($response.StatusCode -eq 200) { $ready = $true; break }
        } catch { Start-Sleep -Milliseconds 250 }
    }
    if (-not $ready) { throw 'El servidor local no responde; no se acredita el video.' }
    & node tool/web_ui_smoke.cjs
    if ($LASTEXITCODE -ne 0) { throw 'El recorrido de producción falló; revisar evidencia de fallo.' }
    Write-Host "Demo comprobada en $EvidenceDirectory/demo.webm"
} finally {
    if ($null -ne $serverProcess -and -not $serverProcess.HasExited) { Stop-Process -Id $serverProcess.Id }
    $env:AIRELIBRE_URL = $previousUrl
    $env:AIRELIBRE_EVIDENCE_DIR = $previousEvidence
    Pop-Location
}
