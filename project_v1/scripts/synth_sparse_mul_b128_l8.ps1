param(
    [ValidateRange(1,100000)][int]$DutLutLimit = 19626,
    [switch]$Window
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
$env:HQC_L8_WINDOW = if ($Window) { '1' } else { '0' }
$reportDir = if ($Window) { 'reports/l8_window' } else { 'reports' }
New-Item -ItemType Directory -Force (Join-Path $root $reportDir) | Out-Null
Push-Location $root
try {
    & $vivado -mode batch -source scripts\synth_sparse_mul_b128_l8.tcl `
        -log "$reportDir/l8_sparse_mul_synth.log" `
        -journal "$reportDir/l8_sparse_mul_synth.jou"
    if ($LASTEXITCODE -ne 0) { throw 'L8 sparse multiplier synthesis failed' }
    Get-Content "$reportDir/l8_sparse_mul_gate.txt"
}
finally {
    Pop-Location
}
