param(
    [switch]$Window,
    [switch]$SharedFunnel,
    [switch]$NarrowFunnel,
    [switch]$BinaryFunnel,
    [switch]$BramAccum,
    [switch]$VendorRam,
    [switch]$ReadAhead,
    [switch]$SdpOperand,
    [switch]$FastStage,
    [switch]$EarlyGroup,
    [switch]$WindowDelayProbe,
    [switch]$WindowRetireForward,
    [switch]$Fold4Funnel,
    [switch]$PackedWindowRam,
    [switch]$PackedWindowXor,
    [switch]$RetireMask,
    [switch]$FixedHandoff,
    [switch]$WrapDecode,
    [switch]$PairFunnel,
    [switch]$Rephase,
    [switch]$TailCarry,
    [switch]$RawHigh,
    [switch]$AllWeights,
    [switch]$SeamSweep,
    [switch]$PinnedV51,
    [ValidateRange(1,10000)][int]$RandomCases = 100
)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$cRef = Join-Path $root 'golden/hqc_c_ref/src'
if ($PinnedV51) {
    $upstream = Join-Path $root 'reports/thesis_v51/upstream'
    $revision = & git -C $upstream rev-parse HEAD
    if ($LASTEXITCODE -or $revision -ne '06567ccbad10580d78dd7863b15d23f41076d57f') {
        throw 'Run the pinned HQC v5.1 reference setup first'
    }
    if (& git -C $upstream status --porcelain -- src/ref src/common) {
        throw 'Pinned HQC v5.1 C sources are modified'
    }
    if ($LASTEXITCODE) { throw 'Cannot verify the pinned HQC v5.1 C sources' }
    $cRef = Join-Path $upstream 'src'
}
$variant = if ($Window) { 'sparse_mul_b128_l8_window' } else { 'sparse_mul_b128_l8' }
if ($SharedFunnel) { $variant += '_shared' }
if ($NarrowFunnel) {
    if (!$SharedFunnel) { throw 'NarrowFunnel requires SharedFunnel' }
    $variant += '_narrow'
}
if ($BinaryFunnel) {
    if (!$SharedFunnel -or $NarrowFunnel -or $PackedWindowXor) { throw 'Isolate BinaryFunnel on the shared-funnel control' }
    $variant += '_binary'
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
$readLatency = if ($FastStage) { 2 } else { [int][bool]$ReadAhead }
if ($EarlyGroup) {
    if (!$FastStage -or !$SdpOperand) { throw 'EarlyGroup requires FastStage and SdpOperand' }
    $variant += '_earlygroup'
}
if ($WindowDelayProbe) {
    if (!$EarlyGroup) { throw 'WindowDelayProbe requires EarlyGroup' }
    $variant += '_delay_probe'
}
if ($WindowRetireForward) {
    if (!$WindowDelayProbe) { throw 'WindowRetireForward requires WindowDelayProbe' }
    $variant += '_forward'
}
if ($Fold4Funnel) {
    if (!$EarlyGroup -or !$SharedFunnel -or $WindowDelayProbe -or $PackedWindowXor -or $NarrowFunnel -or $BinaryFunnel) {
        throw 'Isolate Fold4Funnel on the shared early-group SDP configuration'
    }
    $variant += '_fold4'
}
$windowValue = if ($Window) { 1 } else { 0 }
if ($PackedWindowRam) {
    if (!$EarlyGroup -or $Fold4Funnel -or $WindowDelayProbe -or $PackedWindowXor -or $NarrowFunnel -or $BinaryFunnel) {
        throw 'Isolate PackedWindowRam on the early-group SDP configuration'
    }
    $variant += '_packedram'
}
if ($PackedWindowXor) {
    if (!$Window -or $BramAccum) { throw 'PackedWindowXor requires the distributed window' }
    $variant += '_packedxor'
}
if ($RetireMask) {
    if (!$PackedWindowRam -or !$SharedFunnel) { throw 'RetireMask requires the packed shared-funnel control' }
    $variant += '_retiremask'
}
if ($FixedHandoff) {
    if (!$EarlyGroup) { throw 'FixedHandoff requires EarlyGroup' }
    $variant += '_fixedhandoff'
}
if ($WrapDecode) {
    if (!$ReadAhead) { throw 'WrapDecode requires ReadAhead' }
    $variant += '_wrapdecode'
}
if ($PairFunnel) {
    if (!$SharedFunnel -or $BinaryFunnel -or $NarrowFunnel -or $Fold4Funnel) {
        throw 'PairFunnel requires SharedFunnel and excludes other funnel implementations'
    }
    $variant += '_pairfunnel'
}
if ($TailCarry -and $RawHigh) { throw 'Isolate TailCarry from RawHigh' }
if ($TailCarry -or $RawHigh) { $Rephase = $true }
if ($Rephase) {
    if (!$SharedFunnel -or !$PackedWindowRam -or !$FixedHandoff -or $PairFunnel) {
        throw 'Rephase requires the fixed packed shared window and excludes PairFunnel'
    }
    $variant += '_rephase'
}
if ($TailCarry) { $variant += '_tailcarry' }
if ($RawHigh) { $variant += '_rawhigh' }
if ($AllWeights) { $variant += '_allweights' }
if ($SeamSweep) { $variant += '_seamsweep' }
$caseCount = $RandomCases + 22 + $(if ($AllWeights) { 76 } else { 0 }) +
    $(if ($SeamSweep) { 133 } else { 0 })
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
    if ($PackedWindowRam) {
        $defines += '+define+HQC_PACKED_WINDOW_RAM'
        & 'E:\modelsim\win64\vlog.exe' -work work 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/RAM32M.v'
        if ($LASTEXITCODE) { throw 'RAM32M model compile failed' }
    }
    if ($PackedWindowXor -or $PairFunnel) {
        & 'E:\modelsim\win64\vlog.exe' -work work 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6_2.v'
        if ($LASTEXITCODE) { throw 'LUT6_2 model compile failed' }
    }
    if ($PackedWindowXor) { $defines += '+define+HQC_PACKED_WINDOW_XOR' }
    if ($PairFunnel) { $defines += '+define+HQC_MUL_PAIR_FUNNEL' }
    if ($Rephase) { $defines += '+define+HQC_MUL_PHYSICAL_REPHASE' }
    if ($TailCarry) { $defines += '+define+HQC_MUL_REPHASE_TAIL_CARRY' }
    if ($RawHigh) { $defines += '+define+HQC_MUL_REPHASE_RAW_HIGH' }
    if ($VendorRam) {
        if (!$BramAccum -and !$SdpOperand) { throw 'VendorRam requires BramAccum or SdpOperand' }
        $defines += '+define+HQC_VIVADO'
        & 'E:\modelsim\win64\vlog.exe' -sv -work work `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
        if ($LASTEXITCODE -ne 0) { throw 'XPM model compile failed' }
    }
    if ($SharedFunnel) { $defines += '+define+HQC_SHARED_FUNNEL' }
    if ($RetireMask) { $defines += '+define+HQC_MUL_RETIRE_MASK' }
    if ($FixedHandoff) { $defines += '+define+HQC_MUL_FIXED_HANDOFF' }
    if ($WrapDecode) { $defines += '+define+HQC_MUL_WRAP_DECODE' }
    if ($NarrowFunnel) { $defines += '+define+HQC_NARROW_FUNNEL' }
    if ($BinaryFunnel) { $defines += '+define+HQC_BINARY_FUNNEL' }
    if ($EarlyGroup) { $defines += '+define+HQC_L8_EARLY_GROUP' }
    if ($WindowDelayProbe) { $defines += '+define+HQC_WINDOW_DELAY_PROBE' }
    if ($WindowRetireForward) { $defines += '+define+HQC_WINDOW_RETIRE_FORWARD' }
    if ($Fold4Funnel) { $defines += '+define+HQC_FOLD4_FUNNEL','+define+HQC_WINDOW_RETIRE_FORWARD' }
    $operandSources = @()
    if ($SdpOperand) {
        $operandSources = @('hqc_bram_sdpram.sv','hqc_vec128_sdp_phase.sv','hqc_l8_sdp_operand.sv') |
            ForEach-Object { Join-Path $root "src/rtl/mem/$_" }
    }
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @defines `
        @operandSources `
        (Join-Path $root 'src\rtl\mem\hqc_mul_idx_store8.sv') `
        (Join-Path $root 'src\rtl\core\hqc_sparse_mul_b128_l8.sv') `
        (Join-Path $root 'sim\tb_sparse_mul_b128_l8.sv')
    if ($LASTEXITCODE -ne 0) { throw 'L8 sparse multiplier testbench compile failed' }

    $simLog = Join-Path $report "${variant}_simulation.log"
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet `
        -L work work.tb_sparse_mul_b128_l8 `
        "-gWINDOW_MODE=$windowValue" "-gBRAM_ACCUM=$([int][bool]$BramAccum)" "-gRANDOM_CASES=$RandomCases" `
        "-gREAD_AHEAD=$readLatency" `
        "-gSDP_OPERAND=$([int][bool]$SdpOperand)" `
        "-gALL_WEIGHTS=$([int][bool]$AllWeights)" `
        "-gSEAM_SWEEP=$([int][bool]$SeamSweep)" `
        -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'L8 sparse multiplier simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'SPARSE MUL B128 L8 TEST: PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'L8 sparse multiplier simulation did not complete cleanly'
    }

    $checker = Join-Path $root 'sim\check_sparse_mul_b128_l8.c'
    $checkerExe = Join-Path $sim 'check_sparse_mul_b128_l8.exe'
    & 'C:\msys64\mingw64\bin\gcc.exe' -O2 `
        "-DEXPECTED_CASES=$caseCount" `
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

& (Join-Path $PSScriptRoot 'check_l8_shared_storage.ps1')
