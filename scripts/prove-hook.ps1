# Prueba el hook real en una copia descartable. No contacta ningún remoto Git.
param([string]$ShellPath = 'C:/Program Files/Git/bin/bash.exe')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (-not (Test-Path -LiteralPath $ShellPath)) { throw 'Indica -ShellPath con una shell POSIX instalada.' }
$projectRoot = Split-Path -Parent $PSScriptRoot
$proofRoot = [IO.Path]::GetFullPath((Join-Path $projectRoot ('build/hook-proof-' + [guid]::NewGuid().ToString('N'))))
$buildRoot = [IO.Path]::GetFullPath((Join-Path $projectRoot 'build')) + [IO.Path]::DirectorySeparatorChar
if (-not $proofRoot.StartsWith($buildRoot, [StringComparison]::OrdinalIgnoreCase)) { throw 'Ruta fuera de build.' }
New-Item -ItemType Directory -Path $proofRoot -Force | Out-Null
foreach ($name in @('lib', 'test', 'tool', 'assets', 'scripts', '.githooks', 'pubspec.yaml', 'pubspec.lock', 'analysis_options.yaml')) {
    Copy-Item -LiteralPath (Join-Path $projectRoot $name) -Destination $proofRoot -Recurse
}
function Invoke-ProofHook {
    param([string]$RemoteRef, [string]$LogName)
    $start = [Diagnostics.ProcessStartInfo]::new()
    $start.FileName = $ShellPath
    $start.ArgumentList.Add('.githooks/pre-push')
    $start.WorkingDirectory = $proofRoot
    $start.UseShellExecute = $false
    $start.RedirectStandardInput = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $process = [Diagnostics.Process]::new()
    $process.StartInfo = $start
    [void]$process.Start()
    $process.StandardInput.WriteLine("refs/heads/codex/probe 1111111111111111111111111111111111111111 $RemoteRef 0000000000000000000000000000000000000000")
    $process.StandardInput.Close()
    $out = $process.StandardOutput.ReadToEndAsync()
    $err = $process.StandardError.ReadToEndAsync()
    $process.WaitForExit()
    $log = $out.GetAwaiter().GetResult() + $err.GetAwaiter().GetResult()
    [IO.File]::WriteAllText((Join-Path $proofRoot $LogName), $log)
    Write-Host "$LogName`: salida $($process.ExitCode)"
    return $process.ExitCode
}
$mainExit = Invoke-ProofHook 'refs/heads/main' 'main-blocked.txt'
if ($mainExit -eq 0) { throw 'El hook permitió main.' }
$probe = Join-Path $proofRoot 'test/quality_gate_probe_test.dart'
@'
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('una prueba fallida bloquea el envío', () {
    expect(1, 2);
  });
}
'@ | Set-Content -LiteralPath $probe -Encoding utf8NoBOM
& (Join-Path $PSScriptRoot 'dart.ps1') format $probe
if ($LASTEXITCODE -ne 0) { throw 'No se pudo preparar la prueba de bloqueo.' }
$redExit = Invoke-ProofHook 'refs/heads/codex/probe' 'test-blocked.txt'
if ($redExit -eq 0) { throw 'El hook permitió una prueba fallida.' }
$redLog = Get-Content -Raw -LiteralPath (Join-Path $proofRoot 'test-blocked.txt')
if ($redLog -notmatch 'Expected: <2>' -or $redLog -notmatch 'Actual: <1>') {
    throw 'El fallo no fue la aserción prevista; revisa el log antes de atribuir evidencia.'
}
# Eliminar únicamente el archivo de prueba creado arriba, dentro de la copia verificada.
Remove-Item -LiteralPath $probe
$greenExit = Invoke-ProofHook 'refs/heads/codex/probe' 'test-corrected.txt'
if ($greenExit -ne 0) { throw 'El hook no aprobó la copia corregida; revisa el log.' }
Write-Host "Prueba completa. Logs en $proofRoot"
