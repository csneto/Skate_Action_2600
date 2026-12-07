[CmdletBinding()]
param(
    [ValidateSet('all','dasm','stella')]
    [string]$Tool = 'all',
    [switch]$Force
)

# Baixa e confere as ferramentas locais (DASM 2.20.16 e Stella 7.0c) em .tools\.
# .tools\ é ignorado pelo Git: nenhum executável entra no repositório.
# Cada ZIP é conferido por SHA-256 antes da extração e cada executável depois dela.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

$tools = @(
    [pscustomobject]@{
        Name       = 'dasm'
        Url        = 'https://github.com/dasm-assembler/dasm/releases/download/v2.20.16/dasm-v2.20.16-windows.zip'
        ZipSha256  = '5ffaba02afb2fda824d13a4f680c8105aad8297a6d40df647fb4beabb0270202'  # digest publicado no GitHub
        Exe        = 'dasm.exe'
        ExeSha256  = '9847e978380ccc856c38c5add3b2a6b991b47148f1eed2d852d0967dd995bb99'  # igual a build.ps1
    },
    [pscustomobject]@{
        Name       = 'stella'
        Url        = 'https://github.com/stella-emu/stella/releases/download/7.0/Stella-7.0c-windows.zip'
        ZipSha256  = '44102ccf8af74b021cf143db346e561c5d6ed2a2e91d79ee6d3c99d7c42f4653'  # registrado localmente; release não publica digest
        Exe        = 'Stella-7.0c\Stella.exe'
        ExeSha256  = '79388a8cd5c651f849ad693e069120268ff622e0b09349303935d4081e81e46b'
    }
)

function Get-Sha256([string]$Path) {
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

foreach ($t in $tools) {
    if ($Tool -ne 'all' -and $Tool -ne $t.Name) { continue }

    $dir = Join-Path $root ".tools\$($t.Name)"
    $zip = Join-Path $dir ([IO.Path]::GetFileName($t.Url))
    $expanded = Join-Path $dir 'expanded'
    $exe = Join-Path $expanded $t.Exe

    if (-not $Force -and (Test-Path -LiteralPath $exe) -and (Get-Sha256 $exe) -eq $t.ExeSha256) {
        Write-Output "$($t.Name): já instalado e conferido em $exe"
        continue
    }

    New-Item -ItemType Directory -Force -Path $dir | Out-Null

    if ($Force -or -not (Test-Path -LiteralPath $zip) -or (Get-Sha256 $zip) -ne $t.ZipSha256) {
        Write-Output "$($t.Name): baixando $($t.Url)"
        $partial = "$zip.download"
        Invoke-WebRequest -Uri $t.Url -OutFile $partial -UseBasicParsing
        Move-Item -LiteralPath $partial -Destination $zip -Force
    }

    $zipHash = Get-Sha256 $zip
    if ($zipHash -ne $t.ZipSha256) {
        Remove-Item -LiteralPath $zip -Force
        throw "$($t.Name): SHA-256 do ZIP divergente ($zipHash, esperado $($t.ZipSha256)). Arquivo removido."
    }

    if (Test-Path -LiteralPath $expanded) { Remove-Item -LiteralPath $expanded -Recurse -Force }
    Expand-Archive -LiteralPath $zip -DestinationPath $expanded

    if (-not (Test-Path -LiteralPath $exe)) { throw "$($t.Name): executável ausente após extração: $exe" }
    $exeHash = Get-Sha256 $exe
    if ($exeHash -ne $t.ExeSha256) {
        throw "$($t.Name): SHA-256 do executável divergente ($exeHash, esperado $($t.ExeSha256))."
    }
    Write-Output "$($t.Name): instalado e conferido em $exe"
}

$dasm = Join-Path $root '.tools\dasm\expanded\dasm.exe'
if (($Tool -eq 'all' -or $Tool -eq 'dasm') -and (Test-Path -LiteralPath $dasm)) {
    $banner = (& $dasm 2>&1 | Select-Object -First 1 | Out-String).Trim()
    if ($banner -ne 'DASM 2.20.16') { throw "dasm: banner inesperado '$banner'." }
    Write-Output "dasm: banner '$banner'"
}
