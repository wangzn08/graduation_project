param(
    [ValidateSet(6)][int]$Lanes = 6,
    [switch]$Window,
    [switch]$SharedFunnel,
    [switch]$NarrowFunnel,
    [switch]$BramAccum,
    [switch]$VendorRam,
    [switch]$ReadAhead,
    [switch]$SdpOperand,
    [switch]$FastStage,
    [ValidateRange(1,10000)][int]$RandomCases = 100
)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$variant = if ($Window) { 'sparse_mul_b128_sixpacked_window' } else { 'sparse_mul_b128_sixpacked' }
if ($SharedFunnel) { $variant += '_shared' }
if ($NarrowFunnel) {
    if (!$SharedFunnel) { throw 'NarrowFunnel requires SharedFunnel' }
    $variant += '_narrow'
}
if ($BramAccum) { $variant += '_bramacc' }
if ($VendorRam) { $variant += '_vendor' }
if ($ReadAhead) {
    if (!$Window -or $BramAccum) { throw 'ReadAhead requires the window accumulator' }
    $variant += '_ahead'
}
if ($SdpOperand) {
    if (!$ReadAhead -or !$VendorRam) { throw 'SdpOperand requires ReadAhead and VendorRam' }
    $variant += '_sdp'
}
if ($FastStage) {
    if (!$ReadAhead) { throw 'FastStage requires ReadAhead' }
    $variant += '_faststage'
}
$variant += "_l$Lanes"
if ($SdpOperand) { throw 'Non-power-of-two leaf screen uses a canonical behavioral operand model' }
$readLatency = if ($FastStage) { 2 } else { [int][bool]$ReadAhead }
$windowValue = if ($Window) { 1 } else { 0 }
$sim = Join-Path $root "sim\${variant}_work"
$report = Join-Path $root 'reports\modelsim'
New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work
    $defines = @()
    if($Lanes -eq 3){$defines += '+define+HQC_MUL_LANES3'}
    if ($VendorRam) {
        if (!$BramAccum -and !$SdpOperand) { throw 'VendorRam requires BramAccum or SdpOperand' }
        $defines += '+define+HQC_VIVADO'
        & 'E:\modelsim\win64\vlog.exe' -sv -work work `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
        if ($LASTEXITCODE -ne 0) { throw 'XPM model compile failed' }
    }
    if ($SharedFunnel) { $defines += '+define+HQC_SHARED_FUNNEL' }
    if ($NarrowFunnel) { $defines += '+define+HQC_NARROW_FUNNEL' }
    $operandSources = @()
    if ($SdpOperand) {
        $operandSources = @('hqc_bram_sdpram.sv','hqc_vec128_sdp_phase.sv','hqc_l8_sdp_operand.sv') |
            ForEach-Object { Join-Path $root "src/rtl/mem/$_" }
    }
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @defines `
        @operandSources `
        (Join-Path $root 'src\rtl\mem\hqc_mul_idx_store8.sv') `
        'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/RAM32X1S.v' `
        'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/RAM32M.v' `
        (Join-Path $root 'src/rtl/core/hqc_retire_ram16_packed.sv') `
        (Join-Path $root 'src\rtl\core\hqc_sparse_mul_b128_sixpacked.sv') `
        (Join-Path $root 'sim\tb_sparse_mul_b128_sixpacked.sv')
    if ($LASTEXITCODE -ne 0) { throw 'L8 sparse multiplier testbench compile failed' }

    $simLog = Join-Path $report "${variant}_simulation.log"
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet `
        -L work work.tb_sparse_mul_b128_l8 `
        "-gWINDOW_MODE=$windowValue" "-gBRAM_ACCUM=$([int][bool]$BramAccum)" "-gRANDOM_CASES=$RandomCases" `
        "-gREAD_AHEAD=$readLatency" `
        "-gSDP_OPERAND=$([int][bool]$SdpOperand)" `
        -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'L8 sparse multiplier simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'SPARSE MUL B128 L8 TEST: PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'L8 sparse multiplier simulation did not complete cleanly'
    }

    $checker = Join-Path $root 'sim\check_sparse_mul_b128_l8.c'
    $checkerExe = Join-Path $sim 'check_sparse_mul_b128_l8.exe'
    $cRef = Join-Path $root 'golden\hqc_c_ref\src'
    & 'C:\msys64\mingw64\bin\gcc.exe' -O2 `
        "-DEXPECTED_CASES=$($RandomCases + 20)" `
        "-I$(Join-Path $cRef 'ref')" `
        "-I$(Join-Path $cRef 'ref\hqc-1')" `
        "-I$(Join-Path $cRef 'common\hqc-1')" `
        $checker (Join-Path $cRef 'ref\gf2x.c') -o $checkerExe
    if ($LASTEXITCODE -ne 0) { throw 'Official C L8 checker compile failed' }
    & $checkerExe (Join-Path $sim 'sparse_mul_b128_l8_cases.txt')
    if ($LASTEXITCODE -ne 0) { throw 'Official C L8 comparison failed' }
}
finally {
    Pop-Location
}
