[CmdletBinding()]
param(
    [switch]$Debugger,
    [switch]$Step03,
    [switch]$Step04,
    [switch]$Step05,
    [switch]$Step06,
    [switch]$Step07,
    [switch]$Step08,
    [switch]$Step09,
    [switch]$Short,      # with -Step08/-Step09: rebuilds and runs the 200-unit test ROM
    [string]$StellaPath = $env:STELLA_PATH
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $root
$romRelativePath = 'build\diagnostic.bin'
if ($Step03) { $romRelativePath = 'build\step03\step03.bin' }
if ($Step04) { $romRelativePath = 'build\step04\step04.bin' }
if ($Step05) { $romRelativePath = 'build\step05\step05.bin' }
if ($Step06) { $romRelativePath = 'build\step06\step06.bin' }
if ($Step07) { $romRelativePath = 'build\step07\step07.bin' }
if ($Step08) { $romRelativePath = 'build\step08\step08.bin' }
if ($Step08 -and $Short) { $romRelativePath = 'build\step08\short\step08.bin' }
if ($Step09) { $romRelativePath = 'build\step09\step09.bin' }
if ($Step09 -and $Short) { $romRelativePath = 'build\step09\short\step09.bin' }
$rom = Join-Path $root $romRelativePath
if ($Step08) { & (Join-Path $root 'scripts\build.ps1') -Target step08 -Short:$Short }
if ($Step09) { & (Join-Path $root 'scripts\build.ps1') -Target step09 -Short:$Short }
if (-not (Test-Path -LiteralPath $rom)) {
    if ($Step07) { & (Join-Path $root 'scripts\build.ps1') -Target step07 }
    elseif ($Step06) { & (Join-Path $root 'scripts\build.ps1') -Target step06 }
    elseif ($Step05) { & (Join-Path $root 'scripts\build.ps1') -Target step05 }
    elseif ($Step04) { & (Join-Path $root 'scripts\build.ps1') -Target step04 }
    elseif ($Step03) { & (Join-Path $root 'scripts\build.ps1') -Target step03 }
    else { & (Join-Path $root 'scripts\build.ps1') -Target diagnostic }
}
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
