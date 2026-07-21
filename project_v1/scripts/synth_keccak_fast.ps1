$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vivado = 'E:\vivado\Vivado\2022.2\bin\vivado.bat'
$round = Join-Path $root 'src\rtl\hash\hqc_keccak_round.sv'

$variableShift = Select-String -Path $round -Pattern '<<|>>'
if ($variableShift) { throw 'Variable shift operator found in fixed-wiring Keccak round' }

$env:PROCESSOR_ARCHITECTURE = 'AMD64'
Push-Location $root
try {
    & $vivado -mode batch -source scripts\synth_keccak_fast.tcl `
        -log reports\task3_keccak_fast_synth.log `
        -journal reports\task3_keccak_fast_synth.jou
    if ($LASTEXITCODE -ne 0) { throw 'Fast Keccak synthesis/timing failed' }
    Get-Content reports\task3_keccak_fast_gate.txt
}
finally { Pop-Location }
