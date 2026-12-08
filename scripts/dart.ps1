# Usa el Dart del mismo Flutter que ejecuta el proyecto, nunca otro SDK del PATH.
param([Parameter(ValueFromRemainingArguments = $true)][string[]]$DartArguments)
$ErrorActionPreference = 'Stop'
$flutterExecutable = (Get-Command flutter -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$dartName = if ($IsWindows) { 'dart.exe' } else { 'dart' }
$dartExecutable = Join-Path (Split-Path -Parent $flutterExecutable) "cache/dart-sdk/bin/$dartName"
if (-not (Test-Path -LiteralPath $dartExecutable)) {
    throw 'No se encontró el Dart del SDK Flutter. Ejecuta scripts/flutter.ps1 --version primero.'
}
& $dartExecutable @DartArguments
exit $LASTEXITCODE
