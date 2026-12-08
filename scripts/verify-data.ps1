$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$dataRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'assets/nasa'
$manifest = Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'manifest.json') | ConvertFrom-Json
foreach ($city in @('quito', 'guayaquil', 'cuenca')) {
    $file = Join-Path $dataRoot "$city.json"
    $metadata = $manifest.$city
    $actualHash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualHash -ne $metadata.sha256) { throw "Cambió la respuesta original de $city." }
    $uri = [uri]$metadata.url
    if ($uri.Scheme -ne 'https' -or $uri.Host -ne 'power.larc.nasa.gov') { throw 'Fuente no permitida.' }
    $data = Get-Content -Raw -LiteralPath $file | ConvertFrom-Json
    if ($data.header.start -ne '20010101' -or $data.header.end -ne '20241231') { throw 'Período inesperado.' }
    foreach ($parameter in @('T2M', 'PRECTOTCORR', 'WS2M')) {
        $series = $data.properties.parameter.$parameter
        $count = @($series.PSObject.Properties | Where-Object { $_.Name -match '^\d{4}(0[1-9]|1[0-2])$' }).Count
        if ($count -ne 288) { throw "Cobertura inesperada: $city/$parameter ($count)." }
    }
    Write-Host "$city`: SHA-256 correcto; 288 meses por variable."
}
exit 0
