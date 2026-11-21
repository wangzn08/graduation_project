param(
    [ValidateRange(1,1000)][int]$Cases = 10,
    [ValidateSet(2)][int]$PVal = 2,
    [switch]$Window,
    [switch]$RangePipeline,
    [switch]$FoPipeline,
    [switch]$Profile,
    [switch]$SharedFunnel,
    [switch]$RsConst,
    [switch]$VectorPipeline,
    [switch]$Bitmap,
    [switch]$ResidentProduct,
    [switch]$DirectResidual,
    [switch]$PackResults,
    [switch]$SdpVectors,
    [switch]$StreamFoV,
    [switch]$ResidualQueue,
    [switch]$HostWritePipe,
    [switch]$DenseSupport,
    [switch]$FoldDenseError,
    [switch]$BitmapLookahead,
    [switch]$DecHOverlap,
    [switch]$BramAccum,
    [switch]$HashMulOverlap,
    [switch]$RecoveryRowDecode,
    [switch]$EarlyGroup,
    [switch]$FactoredQuotient,
    [switch]$EntropyReplay,
    [switch]$SharedNibbleRom,
    [switch]$SplitGfMsb,
    [switch]$QualifiedDecoder,
    [switch]$MemoryTrace,
    [switch]$MultiplierTrace,
    [switch]$PackedWindowXor,
    [switch]$NarrowFunnel,
    [switch]$BinaryFunnel,
    [switch]$WindowDelayProbe,
    [switch]$WindowRetireForward,
    [switch]$Fold4Funnel,
    [switch]$PackedWindowRam,
    [switch]$RsBasisFlatOperands,
    [switch]$IndexCommitPipe,
    [switch]$RangeCsa,
    [switch]$VectorWriteOnehot,
    [switch]$HostTailPredecode,
    [switch]$RecoveryAnchorPrefetch,
    [switch]$DirectIndex,
    [switch]$SingleIndexScan,
    [switch]$VendorRam,
    [ValidatePattern('^[a-z0-9_]*$')][string]$RunTag = ''
)
if ($EntropyReplay -and (!$VendorRam -or !$EarlyGroup -or !$FactoredQuotient -or !$DenseSupport -or !$FoldDenseError -or !$PackResults -or !$ResidentProduct -or !$HostWritePipe -or !$RunTag)) {
    throw 'EntropyReplay requires a named vendor SDP early-group run with dense folded support and packed results'
}
if ($RecoveryRowDecode -and !$RunTag) { throw 'Use a separate RunTag with RecoveryRowDecode' }
if ($RecoveryAnchorPrefetch -and (!$RecoveryRowDecode -or !$QualifiedDecoder)) { throw 'RecoveryAnchorPrefetch requires qualified row decode' }
if ($QualifiedDecoder -and (!$EntropyReplay -or $SharedNibbleRom -or $SplitGfMsb)) {
    throw 'QualifiedDecoder requires the named entropy replay control and its own GF implementation'
}
if ($MemoryTrace -and (!$Profile -or !$QualifiedDecoder)) {
    throw 'MemoryTrace requires Profile and QualifiedDecoder'
}
if ($DirectIndex -and (!$QualifiedDecoder -or !$Bitmap -or $MemoryTrace)) {
    throw 'DirectIndex requires QualifiedDecoder and Bitmap, with the copy-control MemoryTrace disabled'
}
if ($SingleIndexScan -and !$DirectIndex) { throw 'SingleIndexScan requires DirectIndex' }
if ($IndexCommitPipe -and !$SingleIndexScan) { throw 'IndexCommitPipe requires SingleIndexScan' }
if ($RangeCsa -and !$RangePipeline) { throw 'RangeCsa requires RangePipeline' }
if ($VectorWriteOnehot -and !$EntropyReplay) { throw 'VectorWriteOnehot requires EntropyReplay' }
if ($HostTailPredecode -and (!$EntropyReplay -or !$PackResults -or !$HostWritePipe)) { throw 'HostTailPredecode requires replay and pipelined packed results' }
if ($RsBasisFlatOperands -and !$QualifiedDecoder) { throw 'RsBasisFlatOperands requires QualifiedDecoder' }
if ($MultiplierTrace -and (!$Profile -or !$SingleIndexScan)) {
    throw 'MultiplierTrace requires Profile and SingleIndexScan'
}
if ($WindowDelayProbe -and (!$EarlyGroup -or !$SingleIndexScan -or !$Profile -or $MultiplierTrace)) {
    throw 'Use WindowDelayProbe on the profiled early-group single-scan control without raw multiplier tracing'
}
if ($WindowRetireForward -and !$WindowDelayProbe) { throw 'WindowRetireForward requires WindowDelayProbe' }
if ($PackedWindowRam -and (!$SingleIndexScan -or !$EarlyGroup -or !$SharedFunnel -or !$Profile -or $Fold4Funnel -or $WindowDelayProbe -or $PackedWindowXor -or $NarrowFunnel -or $BinaryFunnel)) {
    throw 'Isolate PackedWindowRam on the profiled shared early-group single-scan control'
}
if ($Fold4Funnel -and (!$SingleIndexScan -or !$EarlyGroup -or !$SharedFunnel -or !$Profile -or $MultiplierTrace -or $WindowDelayProbe -or $PackedWindowXor -or $NarrowFunnel -or $BinaryFunnel)) {
    throw 'Isolate Fold4Funnel on the profiled shared early-group single-scan control'
}
if ($PackedWindowXor -and !$SingleIndexScan) { throw 'PackedWindowXor requires SingleIndexScan' }
if ($NarrowFunnel -and (!$SharedFunnel -or !$SingleIndexScan -or $PackedWindowXor)) {
    throw 'NarrowFunnel requires the shared-funnel single-scan control without PackedWindowXor'
}
if ($BinaryFunnel -and (!$SharedFunnel -or !$SingleIndexScan -or $PackedWindowXor -or $NarrowFunnel)) {
    throw 'BinaryFunnel requires the shared-funnel single-scan control and no other funnel/window experiment'
}
if ($FactoredQuotient -and (!$RunTag -or ($RecoveryRowDecode -and !$QualifiedDecoder))) { throw 'Name the factored run; combine row decode only on the qualified decoder' }
if ($SharedNibbleRom -and (!$EarlyGroup -or !$FactoredQuotient)) { throw 'SharedNibbleRom requires the factored early-group control' }
if ($SplitGfMsb -and (!$EarlyGroup -or !$FactoredQuotient -or $SharedNibbleRom)) { throw 'Use SplitGfMsb by itself on the factored early-group control' }
if ($EarlyGroup -and (!$RunTag -or !$VendorRam -or !$Window -or !$SdpVectors -or $BramAccum)) {
    throw 'EarlyGroup requires a separate RunTag and the vendor SDP window configuration'
}

$ErrorActionPreference = "Stop"
$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$SimDir = Join-Path $ProjectRoot "sim"
$Filelist = Join-Path $ProjectRoot "sim\modelsim_filelist_kem_compact.f"
if ($EntropyReplay) { $Filelist = Join-Path $ProjectRoot "sim\modelsim_filelist_kem_entropy.f" }
$VectorRoot = Join-Path $ProjectRoot "sim\multikem_vectors"
$LogDir = Join-Path $ProjectRoot "reports\modelsim"
$Summary = Join-Path $LogDir "multikem_summary.txt"
$Library = "work_multikem_hybrid"
if ($Window) {
    $Library = 'work_multikem_window'
    $LogDir = Join-Path $LogDir 'l8_window'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($RangePipeline) {
    $variant = if ($Window) { 'l8_window_range' } else { 'range_pipeline' }
    $Library = "work_multikem_$variant"
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/$variant"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($FoPipeline) {
    $Library += '_fo'
    $LogDir = Join-Path $LogDir 'fo_pipeline'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($SharedFunnel) {
    $Library += '_shared'
    $LogDir = Join-Path $LogDir 'shared_funnel'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($RsConst) {
    $Library += '_rsconst'
    $LogDir = Join-Path $LogDir 'rs_const'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($VectorPipeline) {
    $Library += '_vector'
    $LogDir = Join-Path $LogDir 'vector_pipeline'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($Bitmap) {
    $Library += '_bitmap'
    $LogDir = Join-Path $LogDir 'bitmap'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($ResidentProduct) {
    if (!$Window -or $BramAccum) { throw 'ResidentProduct requires the window accumulator' }
    $Library += '_resident'
    $LogDir = Join-Path $LogDir 'resident_product'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($DirectResidual) {
    if (!$ResidentProduct -or $HashMulOverlap) { throw 'DirectResidual requires ResidentProduct without HashMulOverlap' }
    $Library += '_directres'
    $LogDir = Join-Path $LogDir 'direct_residual'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($PackResults) {
    $Library += '_packresults'
    $LogDir = Join-Path $LogDir 'pack_results'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($SdpVectors) {
    if (!$PackResults -or !$DirectResidual -or !$VendorRam) {
        throw 'SdpVectors requires PackResults, DirectResidual and VendorRam'
    }
    $Library += '_sdp'
    # ModelSim's native Windows log writer still has a MAX_PATH limit.
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/sdp/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($StreamFoV) {
    if (!$SdpVectors -or !$VectorPipeline -or !$FoPipeline) {
        throw 'StreamFoV requires SdpVectors, VectorPipeline and FoPipeline'
    }
    $Library += '_fov'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/sdp/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($ResidualQueue) {
    if (!$SdpVectors) { throw 'ResidualQueue requires SdpVectors' }
    $Library += '_rq'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/sdp/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($HostWritePipe) {
    if (!$PackResults) { throw 'HostWritePipe requires PackResults' }
    $Library += '_hwp'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/hostpipe/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($DenseSupport) {
    if (!$Bitmap) { throw 'DenseSupport requires Bitmap' }
    $Library += '_ds'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/dense/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($FoldDenseError) {
    if (!$DenseSupport -or !$HostWritePipe -or !$StreamFoV) {
        throw 'FoldDenseError requires DenseSupport, HostWritePipe and StreamFoV'
    }
    $Library += '_fde'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/dense/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($BitmapLookahead) {
    if (!$Bitmap) { throw 'BitmapLookahead requires Bitmap' }
    $Library += '_bla'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/dense/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($DecHOverlap) {
    if (!$ResidualQueue) { throw 'DecHOverlap requires ResidualQueue' }
    $Library += '_dho'
    $LogDir = Join-Path $ProjectRoot ("reports/modelsim/dho/" + ($Library -replace '^work_multikem_', ''))
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($HashMulOverlap) {
    $Library += '_overlap'
    $LogDir = Join-Path $LogDir 'hash_mul_overlap'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($BramAccum) {
    $Library += '_bramacc'
    $LogDir = Join-Path $LogDir 'bram_accum'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($Profile) {
    $Library += '_profile'
    $LogDir = Join-Path $LogDir 'profile'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($VendorRam) {
    $Library += '_vendor'
    $LogDir = Join-Path $LogDir 'vendor_ram'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($RunTag) {
    $Library += "_$RunTag"
    $LogDir = Join-Path $LogDir "run_$RunTag"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
$ModelSimBin = "E:\modelsim\win64"
$LicenseFile = "E:\modelsim\LICENSE.TXT"

if ($RunTag) { $VectorRoot = Join-Path $VectorRoot "run_$RunTag" }
& (Join-Path $PSScriptRoot "generate_multikem_vectors.ps1") -Cases $Cases -RunTag $RunTag
if ($LASTEXITCODE -ne 0) { throw "multi-KEM vector generation failed" }

$env:LM_LICENSE_FILE = $LicenseFile
$env:MGLS_LICENSE_FILE = $LicenseFile
$env:PATH = "$ModelSimBin;$env:PATH"
New-Item -ItemType Directory -Force $LogDir | Out-Null
$sourceRoot = Join-Path $ProjectRoot 'src/rtl'
Get-ChildItem -LiteralPath $sourceRoot -Recurse -Filter '*.sv' |
    Sort-Object FullName | ForEach-Object {
        $hash = Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256
        '{0} {1}' -f $hash.Hash,$_.FullName
    } | Set-Content -LiteralPath (Join-Path $LogDir 'rtl_sha256.txt') -Encoding ascii

$summaryLines = @(
    "HQC PROJECT-LOCAL MULTI-KEM REGRESSION",
    "CASES=$Cases",
    "P=$PVal"
    "WINDOW_MODE=$([int][bool]$Window)"
    "RANGE_PIPELINE=$([int][bool]$RangePipeline)"
    "FO_PIPELINE=$([int][bool]$FoPipeline)"
    "SHARED_FUNNEL=$([int][bool]$SharedFunnel)"
    "RS_CONST=$([int][bool]$RsConst)"
    "VECTOR_PIPELINE=$([int][bool]$VectorPipeline)"
    "SAMPLER_BITMAP=$([int][bool]$Bitmap)"
    "BRAM_ACCUM=$([int][bool]$BramAccum)"
    "HASH_MUL_OVERLAP=$([int][bool]$HashMulOverlap)"
    "RS_RECOVERY_ROW_DECODE=$([int][bool]$RecoveryRowDecode)"
    "QUALIFIED_DECODER=$([int][bool]$QualifiedDecoder)"
    "MEMORY_TRACE=$([int][bool]$MemoryTrace)"
    "DIRECT_INDEX=$([int][bool]$DirectIndex)"
    "SINGLE_INDEX_SCAN=$([int][bool]$SingleIndexScan)"
    "L8_EARLY_GROUP=$([int][bool]$EarlyGroup)"
    "RS_QUOTIENT_FACTORED=$([int][bool]$FactoredQuotient)"
    "ENTROPY_REPLAY=$([int][bool]$EntropyReplay)"
    "GF_SHARED_NIBBLE=$([int][bool]$SharedNibbleRom)"
    "GF_SPLIT_MSB=$([int][bool]$SplitGfMsb)"
    "SDP_VECTORS=$([int][bool]$SdpVectors)"
    "STREAM_FO_V=$([int][bool]$StreamFoV)"
    "RESIDUAL_QUEUE=$([int][bool]$ResidualQueue)"
    "HOST_WRITE_PIPE=$([int][bool]$HostWritePipe)"
    "DENSE_SUPPORT=$([int][bool]$DenseSupport)"
    "FOLD_DENSE_ERROR=$([int][bool]$FoldDenseError)"
    "BITMAP_LOOKAHEAD=$([int][bool]$BitmapLookahead)"
    "DEC_H_OVERLAP=$([int][bool]$DecHOverlap)"
)
$mutationNames = @()

Push-Location $SimDir
try {
    $libraryPath = [IO.Path]::GetFullPath((Join-Path $SimDir $Library))
    $simPath = [IO.Path]::GetFullPath([string]$SimDir).TrimEnd('\') + '\'
    if (-not $libraryPath.StartsWith($simPath, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Library path outside simulation directory: $libraryPath"
    }
    if (Test-Path -LiteralPath $libraryPath) {
        Remove-Item -LiteralPath $libraryPath -Recurse -Force
    }
    & vlib $Library
    if ($LASTEXITCODE -ne 0) { throw "vlib failed" }
    & vmap $Library $Library
    if ($LASTEXITCODE -ne 0) { throw "vmap failed" }
    $variantDefines = @('+define+HQC_CODEC_HYBRID','+define+HQC_RANK_BUDGET','+define+HQC_DIRECT_RECOVERY')
    $compileInputs = @('-f', $Filelist)
    if ($QualifiedDecoder) {
        $variantDefines += @(Get-Content -LiteralPath (Join-Path $PSScriptRoot 'kem_qualified_decoder_defines.txt') |
            ForEach-Object { "+define+$_" })
        $compileInputs = @(Get-Content -LiteralPath $Filelist | ForEach-Object {
            if ($_ -like '*/core/gf256_mul_rom_pair.sv') {
                Join-Path $ProjectRoot 'src/rtl/core/gf256_mul_decode_bilinear_exp.sv'
            } else {
                $_
            }
        })
        & vlog -work $Library 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/RAMB18E1.v'
        if ($LASTEXITCODE -ne 0) { throw 'RAMB18E1 model compile failed' }
    }
    if ($RecoveryRowDecode) { $variantDefines += '+define+HQC_RS_RECOVERY_ROW_DECODE' }
    if ($RecoveryAnchorPrefetch) { $variantDefines += '+define+HQC_RS_RECOVERY_ANCHOR_PREFETCH' }
    if ($EarlyGroup) { $variantDefines += '+define+HQC_L8_EARLY_GROUP' }
    if ($FactoredQuotient) { $variantDefines += '+define+HQC_QUOTIENT_FACTORED' }
    if ($SharedNibbleRom) { $variantDefines += '+define+HQC_GF_SHARED_NIBBLE' }
    if ($SplitGfMsb) { $variantDefines += '+define+HQC_GF_SPLIT_MSB' }
    if ($VendorRam) {
        $variantDefines += '+define+HQC_VIVADO'
        & vlog -sv -work $Library `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
        if ($LASTEXITCODE -ne 0) { throw 'XPM model compile failed' }
        & vlog -work $Library 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6.v' `
            'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6_2.v'
        if ($LASTEXITCODE -ne 0) { throw 'LUT6 model compile failed' }
    }
    if ($Profile) { $variantDefines += '+define+HQC_PROFILE' }
    if ($RsBasisFlatOperands) { $variantDefines += '+define+HQC_RS_BASIS_FLAT_OPERANDS' }
    if ($IndexCommitPipe) { $variantDefines += '+define+HQC_KEM_INDEX_COMMIT_PIPE' }
    if ($RangeCsa) { $variantDefines += '+define+HQC_RANGE_CSA' }
    if ($VectorWriteOnehot) { $variantDefines += '+define+HQC_VECTOR_WRITE_ONEHOT' }
    if ($HostTailPredecode) { $variantDefines += '+define+HQC_HOST_TAIL_PREDECODE' }
    if ($MemoryTrace) { $variantDefines += '+define+HQC_MEM_TRACE' }
    if ($MultiplierTrace) { $variantDefines += '+define+HQC_MUL_TRACE' }
    if ($WindowDelayProbe) { $variantDefines += '+define+HQC_WINDOW_DELAY_PROBE' }
    if ($WindowRetireForward) { $variantDefines += '+define+HQC_WINDOW_RETIRE_FORWARD' }
    if ($Fold4Funnel) { $variantDefines += '+define+HQC_FOLD4_FUNNEL','+define+HQC_WINDOW_RETIRE_FORWARD' }
    if ($PackedWindowRam) {
        $variantDefines += '+define+HQC_PACKED_WINDOW_RAM'
        & vlog -work $Library 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/RAM32M.v'
        if ($LASTEXITCODE -ne 0) { throw 'RAM32M model compile failed' }
    }
    if ($PackedWindowXor) { $variantDefines += '+define+HQC_PACKED_WINDOW_XOR' }
    if ($NarrowFunnel) { $variantDefines += '+define+HQC_NARROW_FUNNEL' }
    if ($BinaryFunnel) { $variantDefines += '+define+HQC_BINARY_FUNNEL' }
    if ($DirectIndex) { $variantDefines += '+define+HQC_KEM_DIRECT_INDEX' }
    if ($SingleIndexScan) { $variantDefines += '+define+HQC_KEM_SINGLE_INDEX_SCAN' }
    if ($SharedFunnel) { $variantDefines += '+define+HQC_SHARED_FUNNEL' }
    if ($RsConst) { $variantDefines += '+define+HQC_RS_CONST' }
    if ($VectorPipeline) { $variantDefines += '+define+HQC_VECTOR_PIPELINE' }
    if ($Bitmap) { $variantDefines += '+define+HQC_SAMPLER_BITMAP' }
    if ($ResidentProduct) { $variantDefines += '+define+HQC_RESIDENT_PRODUCT' }
    if ($DirectResidual) { $variantDefines += '+define+HQC_DIRECT_RESIDUAL' }
    if ($PackResults) { $variantDefines += '+define+HQC_PACK_RESULTS' }
    if ($StreamFoV) { $variantDefines += '+define+HQC_STREAM_FO_V' }
    if ($ResidualQueue) { $variantDefines += '+define+HQC_RESIDUAL_QUEUE' }
    if ($HostWritePipe) { $variantDefines += '+define+HQC_HOST_WRITE_PIPE' }
    if ($EntropyReplay) { $variantDefines += @('+define+HQC_HOST_TAIL_PIPE','+define+HQC_VECTOR_TAIL_PIPE','+define+HQC_VECTOR_PAGE_LAYOUT','+define+HQC_S1_PRIME_RESIDUE') }
    if ($DenseSupport) { $variantDefines += '+define+HQC_DENSE_SUPPORT' }
    if ($FoldDenseError) { $variantDefines += '+define+HQC_FOLD_DENSE_ERROR' }
    if ($BitmapLookahead) { $variantDefines += '+define+HQC_BITMAP_LOOKAHEAD' }
    if ($DecHOverlap) { $variantDefines += '+define+HQC_DEC_H_OVERLAP' }
    if ($BramAccum) { $variantDefines += '+define+HQC_BRAM_ACCUM' }
    if ($HashMulOverlap) { $variantDefines += '+define+HQC_HASH_MUL_OVERLAP' }
    if ($Window) { $variantDefines += '+define+HQC_L8_WINDOW' }
    if ($FoPipeline) { $variantDefines += '+define+HQC_FO_PIPELINE' }
    $variantSources = @()
    $simExtra = @()
    if ($SdpVectors) {
        $variantDefines += '+define+HQC_SDP_VECTORS'
        $verilog = 'E:/vivado/Vivado/2022.2/data/verilog/src'
        & vlog -work $Library "$verilog/unisims/BUFG.v" "$verilog/unisims/MMCME2_BASE.v" `
            "$verilog/unisims/MMCME2_ADV.v" "$verilog/glbl.v"
        if ($LASTEXITCODE -ne 0) { throw 'MMCM model compile failed' }
        foreach ($name in @('hqc_bram_sdpram','hqc_sdp_clock','hqc_vec128_sdp_phase','hqc_vec128_sdp_bridge')) {
            $variantSources += Join-Path $ProjectRoot "src/rtl/mem/$name.sv"
        }
        $simExtra += "$Library.glbl"
    }
    if ($RangePipeline) {
        $variantDefines += '+define+HQC_RANGE_PIPELINE'
        $variantSources += Join-Path $ProjectRoot 'src/rtl/sampler/hqc_fast_range_const.sv'
    }
    & vlog -sv -work $Library "+define+PVAL=$PVal" "+define+VARIANT=1" "+define+WB=64" @variantDefines @variantSources @compileInputs -l (Join-Path $LogDir "multikem_compile.log")
    if ($LASTEXITCODE -ne 0) { throw "vlog failed" }

    for ($case = 0; $case -lt $Cases; $case++) {
        $caseName = "case_{0:D2}" -f $case
        $caseDir = (Join-Path $VectorRoot $caseName).Replace('\','/')
        $caseLog = Join-Path $LogDir ("multikem_{0}.log" -f $caseName)
        $profileArgs = @()
        if ($Profile) {
            $profileArgs += "+PROFILE_CSV=$($LogDir.Replace('\','/'))/profile_$caseName.csv"
        }
        if ($MemoryTrace) {
            $profileArgs += "+MEMORY_TRACE_CSV=$($LogDir.Replace('\','/'))/memory_$caseName.csv"
        }
        if ($MultiplierTrace) {
            $profileArgs += "+MULTIPLIER_TRACE_CSV=$($LogDir.Replace('\','/'))/multiply_$caseName.csv"
        }
        & vsim -c -quiet -L $Library "$Library.tb_hqc_kem" @simExtra "+VEC_DIR=$caseDir" "+RUN_REJECT" "+USE_SERIALIZED_CT" @profileArgs -do "run -all; quit -f" -l $caseLog
        if ($LASTEXITCODE -ne 0) { throw "vsim failed for $caseName" }

        $logText = Get-Content $caseLog -Raw
        if ($QualifiedDecoder -and $logText -notmatch 'QUALIFIED KEM DECODER ACTIVE') {
            throw "$caseName did not instantiate the qualified decoder"
        }
        if ($DirectIndex) {
            $handoffs = [regex]::Matches($logText, 'DIRECT INDEX HANDOFF (\d+)') |
                ForEach-Object { $_.Groups[1].Value }
            if ($logText -notmatch 'DIRECT INDEX WRITES ACTIVE' -or ($handoffs -join ',') -ne '66,75,66,75,66,75') {
                throw "$caseName did not complete all six direct index handoffs"
            }
        }
        if ($SingleIndexScan -and $logText -notmatch 'SINGLE SAMPLER INDEX SCAN ACTIVE') {
            throw "$caseName did not instantiate the single scan reader"
        }
        if ($RecoveryRowDecode -and $logText -notmatch 'RS RECOVERY ROW DECODE ACTIVE') {
            throw "$caseName did not instantiate the row-decode recovery logic"
        }
        $normalPasses = ([regex]::Matches($logText, "SIM RESULT: ALL TESTS PASSED")).Count
        $rejectPasses = ([regex]::Matches($logText, "SIM RESULT: FO REJECT PASSED")).Count
        if ($normalPasses -ne 3 -or $rejectPasses -ne 1 -or
            $logText -notmatch '# Errors: 0,') {
            throw "$caseName failed: normal=$normalPasses reject=$rejectPasses (see $caseLog)"
        }
        $metadata = @{}
        foreach ($line in Get-Content -LiteralPath (Join-Path $VectorRoot "$caseName\reject_mutation.txt")) {
            $parts = $line -split '=', 2
            if ($parts.Count -eq 2) { $metadata[$parts[0]] = $parts[1] }
        }
        if (-not $metadata.NAME -or -not $metadata.BYTE_OFFSET -or -not $metadata.MASK) {
            throw "$caseName has incomplete FO-reject mutation metadata"
        }
        $mutationNames += $metadata.NAME
        $summaryLines += ("{0}=PASS normal={1} reject={2} mutation={3} byte={4} mask={5}" -f
            $caseName,$normalPasses,$rejectPasses,$metadata.NAME,$metadata.BYTE_OFFSET,$metadata.MASK)
        Write-Host "PASS $caseName (normal=$normalPasses, FO-reject=$rejectPasses, mutation=$($metadata.NAME))"
    }
}
finally {
    Pop-Location
}

$summaryLines += "FO_REJECT_CASES=$Cases"
$summaryLines += "FO_REJECT_MUTATIONS=$($mutationNames -join ',')"
$summaryLines += "STATUS=PASS"
Set-Content -Path $Summary -Value $summaryLines -Encoding ascii
Write-Host "PASS $Cases project-local C KEM vector sets; summary: $Summary"
