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
$argumentParts = @()
if ($Debugger) { $argumentParts += '-debug' }
# Keep the ROM path as one argument even when the workspace path contains spaces.
$argumentParts += ('"{0}"' -f $rom)
$argumentLine = $argumentParts -join ' '
Start-Process -FilePath $StellaPath -ArgumentList $argumentLine -WorkingDirectory (Split-Path $StellaPath) -Wait
