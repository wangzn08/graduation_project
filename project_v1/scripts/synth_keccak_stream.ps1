$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vivado = 'E:\vivado\Vivado\2022.2\bin\vivado.bat'
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
Push-Location $root
try {
    & $vivado -mode batch -source scripts\synth_keccak_stream.tcl `
        -log reports\synth_keccak_stream.log -journal reports\synth_keccak_stream.jou
    if ($LASTEXITCODE -ne 0) { throw 'Keccak stream leaf synthesis failed' }
    Get-Content reports\keccak_stream_leaf_gate.txt
} finally { Pop-Location }
