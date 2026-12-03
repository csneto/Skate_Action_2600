[CmdletBinding()]
param(
    [switch]$Debugger,
    [string]$StellaPath = $env:STELLA_PATH
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $root
$rom = Join-Path $root 'build\diagnostic.bin'
if (-not (Test-Path -LiteralPath $rom)) { & (Join-Path $root 'scripts\build.ps1') }
if ([string]::IsNullOrWhiteSpace($StellaPath)) {
    $candidate = Join-Path $root '.tools\stella\expanded\Stella-7.0c\Stella.exe'
    if (Test-Path -LiteralPath $candidate) { $StellaPath = $candidate }
    else { $cmd = Get-Command stella -ErrorAction SilentlyContinue; if ($cmd) { $StellaPath = $cmd.Source } }
}
if ([string]::IsNullOrWhiteSpace($StellaPath) -or -not (Test-Path -LiteralPath $StellaPath)) { throw 'Stella não encontrado.' }
$args = @()
if ($Debugger) { $args += '-debug' }
$args += $rom
Start-Process -FilePath $StellaPath -ArgumentList $args -WorkingDirectory (Split-Path $StellaPath) -Wait
