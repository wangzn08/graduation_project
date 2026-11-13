# Compare the BRAM RS prototype against C vectors, optionally using actual XPM.
param([switch]$VendorRam, [switch]$PairDen, [switch]$Compact, [switch]$ActiveSpan)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$variant = if ($VendorRam) { 'rs_bram_vendor' } else { 'rs_bram' }
if ($PairDen) { $variant += '_pair' }
if ($ActiveSpan) { $variant += '_span' }
if ($Compact) {
    if (!$PairDen) { throw 'Compact requires PairDen' }
    $variant += '_compact'
}
$sim = Join-Path $root "sim/${variant}_work"
$report = Join-Path $root "reports/modelsim/${variant}_simulation.log"
New-Item -ItemType Directory -Force $sim | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:/modelsim/win64/vlib.exe' work }
    & 'E:/modelsim/win64/vmap.exe' work work
    $defines = @()
    if ($ActiveSpan) { $defines += '+define+HQC_RS_ACTIVE_SPAN' }
    if ($PairDen) { $defines += '+define+HQC_RS_PAIR_DEN' }
    if ($Compact) { $defines += '+define+HQC_RS_PAIR_COMPACT' }
    if ($VendorRam) {
        $defines += '+define+HQC_VIVADO'
        & 'E:/modelsim/win64/vlog.exe' -sv -work work `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
        if ($LASTEXITCODE -ne 0) { throw 'XPM compile failed' }
    }
    & 'E:/modelsim/win64/vlog.exe' -sv -svinputport=compat -work work @defines `
        (Join-Path $root 'src/rtl/core/gf256_mul.sv') `
        (Join-Path $root 'src/rtl/core/gf256_inv.sv') `
        (Join-Path $root 'src/rtl/mem/hqc_rs_coeff_rf.sv') `
        (Join-Path $root 'src/rtl/codec/hqc_rs_bram.sv') `
        (Join-Path $root 'sim/tb_rs_bram.sv')
    if ($LASTEXITCODE -ne 0) { throw 'BRAM RS compile failed' }
    & 'E:/modelsim/win64/vsim.exe' -c -quiet -L work work.tb_rs_bram -do 'run -all; quit -f' -l $report
    if ($LASTEXITCODE -ne 0) { throw 'BRAM RS simulation failed' }
    $log = Get-Content -Raw $report
    if ($log -notmatch 'RS BRAM: 200/200 PASSED' -or $log -notmatch '# Errors: 0,') {
        throw 'BRAM RS regression failed'
    }
    if (([regex]::Matches($log, 'RS BRAM ABORT RESET PASSED')).Count -ne 4) {
        throw 'BRAM RS abort/reset coverage incomplete'
    }
} finally { Pop-Location }
