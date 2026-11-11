param([switch]$FastCapture, [switch]$PackedRows, [ValidateSet(8,16)][int]$Lanes = 8)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$variant = if ($FastCapture) { 'mul_wide_linear_fast' } else { 'mul_wide_linear' }
if ($PackedRows) {
    if (!$FastCapture) { throw 'PackedRows requires FastCapture' }
    $variant += '_packed'
}
if ($Lanes -ne 8) { $variant += "_l$Lanes" }
$out = Join-Path $root "sim/${variant}_work"
$report = Join-Path $root "reports/modelsim/$variant.log"
$ms = 'E:/modelsim/win64'
$xpm = 'E:/vivado/Vivado/2022.2/data/ip/xpm'
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
New-Item -ItemType Directory -Force $out,(Split-Path $report) | Out-Null
Push-Location $out
try {
    if (!(Test-Path work)) { & "$ms/vlib.exe" work }
    & "$ms/vlog.exe" -sv -svinputport=compat -work work +define+HQC_VIVADO `
        "$xpm/xpm_cdc/hdl/xpm_cdc.sv" "$xpm/xpm_memory/hdl/xpm_memory.sv" `
        "$root/src/rtl/mem/hqc_bram_sdpram.sv" "$root/src/rtl/mem/hqc_mul_wide_linear_banks.sv" `
        "$root/src/rtl/core/hqc_mul_wide_linear.sv" "$root/sim/hqc_wide_linear_timing_top.sv" `
        "$root/sim/tb_mul_wide_linear.sv"
    if ($LASTEXITCODE) { throw 'Wide multiplier compilation failed' }
    & "$ms/vsim.exe" -c -quiet work.tb_mul_wide_linear "-gFAST_CAPTURE=$([int][bool]$FastCapture)" `
        "-gPACKED_ROWS=$([int][bool]$PackedRows)" "-gLANES=$Lanes" -do 'run -all; quit -f' -l $report
    if ($LASTEXITCODE) { throw 'Wide multiplier simulation failed' }
    $log = Get-Content $report -Raw
    if ($log -notmatch 'WIDE 169/169 PASSED' -or $log -notmatch '# Errors: 0,') { throw 'Wide RTL gate failed' }
    if ($PackedRows -and $log -notmatch 'WIDE concurrent shadow writes: 139/139 PASSED') {
        throw 'Wide packed concurrent-write readback failed'
    }
    $c = "$root/golden/hqc_c_ref/src"
    & 'C:/msys64/mingw64/bin/gcc.exe' -O2 -DEXPECTED_CASES=169 "-I$c/ref" "-I$c/ref/hqc-1" "-I$c/common/hqc-1" `
        "$root/sim/check_sparse_mul_b128_l8.c" "$c/ref/gf2x.c" -o wide_check.exe
    if ($LASTEXITCODE) { throw 'C checker compilation failed' }
    & ./wide_check.exe wide_cases.txt
    if ($LASTEXITCODE) { throw 'Wide multiplier does not match C' }
} finally { Pop-Location }
