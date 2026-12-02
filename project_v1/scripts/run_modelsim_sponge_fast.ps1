param([switch]$VendorLogic,[switch]$WideSqueeze,[switch]$PairRounds)
$ErrorActionPreference = 'Stop'
if ($PairRounds -and !$WideSqueeze) { throw 'PairRounds requires WideSqueeze' }
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\sponge_fast_work'
if ($VendorLogic) { $sim = Join-Path $root 'sim\sponge_fast_vendor_work' }
$logName = if ($VendorLogic) { 'sponge_fast_vendor_simulation.log' } else { 'sponge_fast_simulation.log' }
$top = if ($WideSqueeze) { 'tb_sponge_fast_wide' } else { 'tb_sponge_fast' }
$pass = if ($WideSqueeze) { 'SPONGE WIDE: 12/12 PASSED' } else { 'SPONGE FAST: 200/200 PASSED' }
if ($WideSqueeze) {
    $sim = Join-Path $root "reports\modelsim\wide_sponge_$VendorLogic"
    $logName = 'wide_' + $logName
}
if ($PairRounds) { $sim += '_pair_rounds'; $logName = 'paired_' + $logName }
$report = Join-Path $root 'reports\modelsim'
$pkg = Join-Path $root 'src\rtl\common\hqc_kem_pkg.sv'
$round = Join-Path $root 'src\rtl\hash\hqc_keccak_round.sv'
$sponge = Join-Path $root 'src\rtl\hash\hqc_sponge_fast.sv'
$tb = Join-Path $root "sim\$top.sv"

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work

    $sources = @($pkg, $round)
    if (Test-Path $sponge) { $sources += $sponge }
    $sources += $tb
    $defines = @()
    if ($PairRounds) { $defines += '+define+HQC_TEST_PAIR_ROUNDS' }
    if ($VendorLogic) {
        $defines += '+define+HQC_VIVADO'
        & 'E:\modelsim\win64\vlog.exe' -work work 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6.v' `
            'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6_2.v'
        if ($LASTEXITCODE -ne 0) { throw 'LUT6 model compile failed' }
    }
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @defines @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast Sponge testbench compile failed' }

    $simLog = Join-Path $report $logName
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet -L work `
        "work.$top" -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast Sponge simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch $pass -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast Sponge simulation did not complete cleanly'
    }
}
finally { Pop-Location }
