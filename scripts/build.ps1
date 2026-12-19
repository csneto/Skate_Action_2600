[CmdletBinding()]
param(
    [string]$DasmPath = $env:DASM_PATH,
    [ValidateSet('diagnostic','step03','step04','step05','step06','step07','step08','step09')]
    [string]$Target = 'diagnostic',
    [string]$Source,
    [string]$OutDir,
    [switch]$Short      # step08/09 visual test build: 200 units per day
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $root

if ([string]::IsNullOrWhiteSpace($DasmPath)) {
    $candidate = Join-Path $root '.tools\dasm\expanded\dasm.exe'
    if (Test-Path -LiteralPath $candidate) { $DasmPath = $candidate }
    else {
        $cmd = Get-Command dasm -ErrorAction SilentlyContinue
        if ($cmd) { $DasmPath = $cmd.Source }
    }
}
if ([string]::IsNullOrWhiteSpace($DasmPath) -or -not (Test-Path -LiteralPath $DasmPath)) {
    throw 'DASM não encontrado. Defina DASM_PATH ou coloque o executável em .tools\dasm\expanded\dasm.exe.'
}

if ([string]::IsNullOrWhiteSpace($Source)) {
    $Source = switch ($Target) {
        'step03' { 'src\step03_multicolor.asm' }
        'step05' { 'src\step05_jump_obstacles.asm' }
        'step06' { 'src\step06_coins_score_hud.asm' }
        'step07' { 'src\step07_world_motion.asm' }
        'step08' { 'src\step08_house_days.asm' }
        'step09' { 'src\step09_intro_sound.asm' }
        'step04' { 'src\step04_character_movement.asm' }
        default { 'src\diagnostic.asm' }
    }
}
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = switch ($Target) {
        'step03' { 'build\step03' }
        'step05' { 'build\step05' }
        'step06' { 'build\step06' }
        'step07' { 'build\step07' }
        'step08' { if ($Short) { 'build\step08\short' } else { 'build\step08' } }
        'step09' { if ($Short) { 'build\step09\short' } else { 'build\step09' } }
        'step04' { 'build\step04' }
        default { 'build' }
    }
}
$artifact = switch ($Target) {
    'step03' { 'step03' }
    'step05' { 'step05' }
    'step06' { 'step06' }
    'step07' { 'step07' }
    'step08' { 'step08' }
    'step09' { 'step09' }
    'step04' { 'step04' }
    default { 'diagnostic' }
}
$sourcePath = Join-Path $root $Source
if (-not (Test-Path -LiteralPath $sourcePath)) { throw "Fonte não encontrada: $Source" }
$outPath = Join-Path $root $OutDir
New-Item -ItemType Directory -Force -Path $outPath | Out-Null
foreach ($name in @("$artifact.bin","$artifact.lst","$artifact.sym",'build-report.json')) {
    $p = Join-Path $outPath $name
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force }
}

$args = @($sourcePath, '-f3', "-o$(Join-Path $outPath "$artifact.bin")", "-l$(Join-Path $outPath "$artifact.lst")", "-s$(Join-Path $outPath "$artifact.sym")")
if ($Short) { $args += '-DSHORT_DAY=1' }
$dasmOutput = (& $DasmPath @args 2>&1 | Out-String)
$dasmOutput.TrimEnd() | Write-Output
$exitCode = $LASTEXITCODE
if ($exitCode -ne 0) { throw "DASM falhou com código $exitCode." }

$required = @("$artifact.bin","$artifact.lst","$artifact.sym") | ForEach-Object { Join-Path $outPath $_ }
foreach ($p in $required) { if (-not (Test-Path -LiteralPath $p)) { throw "Saída ausente: $p" } }
$bin = Get-Item -LiteralPath (Join-Path $outPath "$artifact.bin")
if ($bin.Length -ne 4096) { throw "BIN deve ter 4096 bytes; encontrado $($bin.Length)." }
$bytes = [System.IO.File]::ReadAllBytes($bin.FullName)
$vectors = $bytes[4090..4095]
$resetLine = Select-String -LiteralPath (Join-Path $outPath "$artifact.sym") -Pattern '^Reset\s+([0-9a-fA-F]{4})\s'
if (-not $resetLine) { throw 'Reset ausente no SYM' }
$reset = [Convert]::ToUInt16($resetLine.Matches[0].Groups[1].Value, 16)
$expectedVectors = @(($reset -band 255), ($reset -shr 8)) * 3
if (-not [System.Linq.Enumerable]::SequenceEqual([byte[]]$vectors, [byte[]]$expectedVectors)) {
    throw "Vetores inválidos; esperado Reset nos três vetores, encontrado $([BitConverter]::ToString($vectors))"
}
$hash = (Get-FileHash -LiteralPath $bin.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
$dasmHash = (Get-FileHash -LiteralPath $DasmPath -Algorithm SHA256).Hash.ToLowerInvariant()
$dasmIdentity = (& $DasmPath 2>&1 | Select-Object -First 1 | Out-String).Trim()
$knownDasmExecutableSha256 = '9847e978380ccc856c38c5add3b2a6b991b47148f1eed2d852d0967dd995bb99'
if ($dasmHash -eq $knownDasmExecutableSha256 -and $dasmIdentity -eq 'DASM 2.20.16') {
    $dasmVersion = '2.20.16 (identity verified by executable SHA-256 and banner)'
    $dasmIdentityVerified = $true
} else {
    $dasmVersion = 'unknown (identity not verified)'
    $dasmIdentityVerified = $false
}
$report = [ordered]@{
    source = (Resolve-Path $sourcePath).Path
    target = $Target
    source_sha256 = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
    binary = $bin.FullName
    binary_size = $bin.Length
    binary_sha256 = $hash
    dasm_path = (Resolve-Path $DasmPath).Path
    dasm_sha256 = $dasmHash
    dasm_version = $dasmVersion
    dasm_identity_verified = $dasmIdentityVerified
    dasm_identity_banner = $dasmIdentity
    arguments = ($args -join ' ')
    generated_utc = [DateTime]::UtcNow.ToString('o')
}
$report | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $outPath 'build-report.json') -Encoding UTF8
Write-Output "Build OK: $($bin.Length) bytes, SHA-256 $hash"
