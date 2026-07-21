$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vivado = 'E:\vivado\Vivado\2022.2\bin\vivado.bat'
$rtl = Join-Path $root 'src\rtl\core\hqc_sparse_mul_b128_l4.sv'

$forbidden = Select-String -Path $rtl -Pattern '\[(\s*)17668:0\]|\[(\s*)35337:0\]|\[0:277\]|\[0:278\]|S_FOLD|S_REDUCE'
if ($forbidden) { throw 'Forbidden flat or double-length product/fold structure found' }

$env:PROCESSOR_ARCHITECTURE = 'AMD64'
Push-Location $root
try {
    & $vivado -mode batch -source scripts\synth_sparse_mul_b128_l4.tcl `
        -log reports\task7_sparse_mul_synth.log `
        -journal reports\task7_sparse_mul_synth.jou
    if ($LASTEXITCODE -ne 0) { throw 'Sparse multiplier synthesis/timing failed' }
    Get-Content reports\task7_sparse_mul_gate.txt
}
finally { Pop-Location }
