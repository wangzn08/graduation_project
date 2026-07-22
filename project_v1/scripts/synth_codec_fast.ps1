$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vivado = 'E:\vivado\Vivado\2022.2\bin\vivado.bat'

$env:PROCESSOR_ARCHITECTURE = 'AMD64'
Push-Location $root
try {
    & $vivado -mode batch -source scripts\synth_codec_fast.tcl `
        -log reports\task9_codec_fast_synth.log `
        -journal reports\task9_codec_fast_synth.jou
    if ($LASTEXITCODE -ne 0) { throw 'Fast codec synthesis/timing failed' }
    Get-Content reports\task9_codec_fast_gate.txt
}
finally { Pop-Location }
