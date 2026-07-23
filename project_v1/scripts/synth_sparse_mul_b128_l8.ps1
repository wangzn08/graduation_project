param(
    [ValidateRange(1,100000)][int]$DutLutLimit = 19930
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vivado = 'E:\vivado\Vivado\2022.2\bin\vivado.bat'
$core = Join-Path $root 'src\rtl\core\hqc_sparse_mul_b128_l8.sv'
$memory = Join-Path $root 'src\rtl\mem\hqc_vec128_interleaved8.sv'

$forbidden = Select-String -Path $core,$memory `
    -Pattern 'g_mul_image|hqc_sparse_mul_b128_l4|selected_ext_addr|req_ext_addr|EXT_WORDS'
if ($forbidden) {
    throw 'Legacy operand replication or L4 structure found in L8 sources'
}

$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$env:HQC_L8_DUT_LUT_LIMIT = $DutLutLimit
Push-Location $root
try {
    & $vivado -mode batch -source scripts\synth_sparse_mul_b128_l8.tcl `
        -log reports\l8_sparse_mul_synth.log `
        -journal reports\l8_sparse_mul_synth.jou
    if ($LASTEXITCODE -ne 0) { throw 'L8 sparse multiplier synthesis failed' }
    Get-Content reports\l8_sparse_mul_gate.txt
}
finally {
    Pop-Location
}
