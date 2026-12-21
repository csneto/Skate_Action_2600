$ErrorActionPreference = 'Stop'
$expected = @{
    diagnostic = 'b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5'
    step03 = 'aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa'
    step04 = 'ccf99088476ea5361dc1543e3daceb518fe1dbc484e5020cff222c27ec53b22a'
    step05 = 'de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d'
    # Atualizado a cada subetapa da Etapa 06 (06.3: vidas, GAME OVER, RESET).
    step06 = '6dec2e46c3ec0d36ee3b862502dfdd58ec78b31005ebb9f1425f247111f89151'
    step07 = '30fa0e67e1bc34b8d6499aa92e6a5dcbad39a9c5cccff343dcd2f34ea0c5b076'
    step08 = 'f125b7e4eececed437c633af10a9a10a1de437c9facfe410fb59c553d071bfde'
    step09 = 'a049db8fc0db71b5873d0528b5ae2e637b97cdbe127abef8bfbb4422154a82d1'
}
foreach ($target in 'diagnostic','step03','step04','step05','step06','step07','step08','step09') {
    $dir = if ($target -eq 'diagnostic') { 'build' } else { "build/$target" }
    $first = $null
    foreach ($pass in 1..2) {
        & "$PSScriptRoot/build.ps1" -Target $target
        $report = Get-Content "$dir/build-report.json" -Raw | ConvertFrom-Json
        if (-not $report.dasm_identity_verified) { throw 'DASM 2.20.16 requerido' }
        $hash = $report.binary_sha256
        if ($expected.ContainsKey($target) -and $expected[$target] -ne $hash) { throw "Regressão em $target" }
        if ($pass -eq 2 -and $hash -ne $first) { throw "Build divergente em $target" }
        $first = $hash
    }
}
