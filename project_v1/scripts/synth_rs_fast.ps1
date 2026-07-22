$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vivado = 'E:\vivado\Vivado\2022.2\bin\vivado.bat'

$env:PROCESSOR_ARCHITECTURE = 'AMD64'
Push-Location $root
try {
    & $vivado -mode batch -source scripts\synth_rs_fast.tcl `
        -log reports\task9_rs_fast_synth.log `
        -journal reports\task9_rs_fast_synth.jou
    if ($LASTEXITCODE -ne 0) { throw 'Fast RS synthesis/timing failed' }
    Get-Content reports\task9_rs_fast_gate.txt
}
finally { Pop-Location }
