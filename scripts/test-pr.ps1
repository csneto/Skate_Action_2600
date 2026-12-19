[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [int]$Pr,
    [ValidateSet('diagnostic','step03','step04','step05','step06','step07','step08','step09')]
    [string]$Step = 'step09',
    [switch]$Debugger,
    [switch]$SkipVerify,
    [switch]$Short
)

# Teste visual de um PR com um comando:
#   powershell -NoProfile -File .\scripts\test-pr.ps1 -Pr 8
# 1. confere que não há alterações locais pendentes;
# 2. baixa o PR do GitHub e faz checkout (HEAD destacado, nada é alterado no PR);
# 3. instala/confere DASM e Stella em .tools\ se faltarem;
# 4. monta todos os alvos duas vezes e confere os hashes (verify-builds.ps1);
# 5. mostra o SHA-256 da ROM escolhida e abre no Stella.
# Para voltar depois: git checkout main

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $root

$dirty = git status --porcelain --untracked-files=no
if ($dirty) { throw "Há alterações locais não salvas. Faça commit ou 'git stash' antes de testar um PR." }

Write-Host "Baixando o PR #$Pr..."
git fetch origin "pull/$Pr/head"
if ($LASTEXITCODE -ne 0) { throw "Não foi possível baixar o PR #$Pr." }
git checkout --detach FETCH_HEAD
if ($LASTEXITCODE -ne 0) { throw 'Checkout falhou.' }
Write-Host "PR #$Pr em $(git rev-parse --short HEAD): $(git log -1 --format=%s)"

$setup = Join-Path $root 'scripts\setup-tools.ps1'
$haveDasm = $env:DASM_PATH -or (Test-Path (Join-Path $root '.tools\dasm\expanded\dasm.exe'))
$haveStella = $env:STELLA_PATH -or (Test-Path (Join-Path $root '.tools\stella\expanded\Stella-7.0c\Stella.exe'))
if ((-not $haveDasm -or -not $haveStella) -and (Test-Path $setup)) {
    Write-Host 'Instalando ferramentas em .tools\ ...'
    & $setup
}

if ($SkipVerify) {
    & (Join-Path $root 'scripts\build.ps1') -Target $Step
} else {
    Write-Host 'Montando e conferindo todos os alvos (verify-builds)...'
    & (Join-Path $root 'scripts\verify-builds.ps1')
}

$dir = if ($Step -eq 'diagnostic') { 'build' } else { "build\$Step" }
$bin = Join-Path $root "$dir\$Step.bin"
$hash = (Get-FileHash -LiteralPath $bin -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Host "ROM: $bin"
Write-Host "SHA-256: $hash"

$run = @{}
if ($Short -and $Step -in 'step08','step09') { $run['Short'] = $true }
if ($Step -ne 'diagnostic') { $run[('Step' + $Step.Substring(4))] = $true }
if ($Debugger) { $run['Debugger'] = $true }
Write-Host 'Abrindo no Stella. Siga o roteiro de teste visual da descrição do PR.'
& (Join-Path $root 'scripts\run.ps1') @run
Write-Host "Fim. Para voltar: git checkout main"
