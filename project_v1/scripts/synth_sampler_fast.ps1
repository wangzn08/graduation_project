$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vivado = 'E:\vivado\Vivado\2022.2\bin\vivado.bat'

$env:PROCESSOR_ARCHITECTURE = 'AMD64'
Push-Location $root
try {
    & $vivado -mode batch -source scripts\synth_sampler_fast.tcl `
        -log reports\task5_sampler_fast_synth.log `
        -journal reports\task5_sampler_fast_synth.jou
    if ($LASTEXITCODE -ne 0) { throw 'Fast Sampler synthesis/timing failed' }
    Get-Content reports\task5_sampler_fast_gate.txt
}
finally { Pop-Location }
