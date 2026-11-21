param(
    [switch]$Window, [switch]$RangePipeline, [switch]$FoPipeline,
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
    [switch]$DirectIndex,
    [switch]$SingleIndexScan,
    [switch]$PackedWindowXor,
    [switch]$NarrowFunnel,
    [switch]$BinaryFunnel,
    [switch]$Fold4Funnel,
    [switch]$PackedWindowRam,
    [switch]$RsBasisFlatOperands,
    [switch]$IndexCommitPipe,
    [switch]$RangeCsa,
    [switch]$VectorWriteOnehot,
    [switch]$HostTailPredecode,
    [switch]$RecoveryAnchorPrefetch,
    [switch]$PreserveHierarchy,
    [switch]$AreaOptimized,
    [ValidatePattern('^[a-z0-9_]*$')][string]$RunTag = ''
)
if ($EntropyReplay -and (!$EarlyGroup -or !$FactoredQuotient -or !$DenseSupport -or !$FoldDenseError -or !$PackResults -or !$ResidentProduct -or !$HostWritePipe -or !$RunTag)) {
    throw 'EntropyReplay requires a named SDP early-group run with dense folded support and packed results'
}
if ($RecoveryRowDecode -and !$RunTag) { throw 'Use a separate RunTag with RecoveryRowDecode' }
if ($RecoveryAnchorPrefetch -and (!$RecoveryRowDecode -or !$QualifiedDecoder)) { throw 'RecoveryAnchorPrefetch requires qualified row decode' }
if ($QualifiedDecoder -and (!$EntropyReplay -or $SharedNibbleRom -or $SplitGfMsb)) {
    throw 'QualifiedDecoder requires the named entropy replay control and its own GF implementation'
}
if ($DirectIndex -and (!$QualifiedDecoder -or !$Bitmap)) {
    throw 'DirectIndex requires QualifiedDecoder and Bitmap'
}
if ($SingleIndexScan -and !$DirectIndex) { throw 'SingleIndexScan requires DirectIndex' }
if ($PackedWindowXor -and !$SingleIndexScan) { throw 'PackedWindowXor requires SingleIndexScan' }
if ($NarrowFunnel -and (!$SharedFunnel -or !$SingleIndexScan -or $PackedWindowXor)) {
    throw 'NarrowFunnel requires the shared-funnel single-scan control without PackedWindowXor'
}
if ($BinaryFunnel -and (!$SharedFunnel -or !$SingleIndexScan -or $PackedWindowXor -or $NarrowFunnel)) {
    throw 'BinaryFunnel requires the shared-funnel single-scan control and no other funnel/window experiment'
}
if ($Fold4Funnel -and (!$SingleIndexScan -or !$EarlyGroup -or !$SharedFunnel -or $PackedWindowXor -or $NarrowFunnel -or $BinaryFunnel)) {
    throw 'Isolate Fold4Funnel on the shared early-group single-scan control'
}
if ($PackedWindowRam -and (!$SingleIndexScan -or !$EarlyGroup -or !$SharedFunnel -or $Fold4Funnel -or $PackedWindowXor -or $NarrowFunnel -or $BinaryFunnel)) {
    throw 'Isolate PackedWindowRam on the shared early-group single-scan control'
}
if ($FactoredQuotient -and (!$RunTag -or ($RecoveryRowDecode -and !$QualifiedDecoder))) { throw 'Name the factored run; combine row decode only on the qualified decoder' }
if ($HostTailPredecode -and (!$EntropyReplay -or !$PackResults -or !$HostWritePipe)) { throw 'HostTailPredecode requires replay and pipelined packed results' }
if ($SharedNibbleRom -and (!$EarlyGroup -or !$FactoredQuotient)) { throw 'SharedNibbleRom requires the factored early-group control' }
if ($SplitGfMsb -and (!$EarlyGroup -or !$FactoredQuotient -or $SharedNibbleRom)) { throw 'Use SplitGfMsb by itself on the factored early-group control' }
if ($EarlyGroup -and (!$RunTag -or !$Window -or !$SdpVectors -or $BramAccum)) {
    throw 'EarlyGroup requires a separate RunTag and the SDP window configuration'
}
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$variant = if ($Window) { 'window' } else { 'baseline' }
if ($RangePipeline) { $variant = if ($Window) { 'window_range' } else { 'range' } }
if ($FoPipeline) { $variant += '_fo' }
if ($SharedFunnel) { $variant += '_shared' }
if ($RsConst) { $variant += '_rsconst' }
if ($VectorPipeline) { $variant += '_vector' }
if ($Bitmap) { $variant += '_bitmap' }
if ($ResidentProduct) {
    if (!$Window -or $BramAccum) { throw 'ResidentProduct requires the window accumulator' }
    $variant += '_resident'
}
if ($DirectResidual) {
    if (!$ResidentProduct -or $HashMulOverlap) { throw 'DirectResidual requires ResidentProduct without HashMulOverlap' }
    $variant += '_directres'
}
if ($PackResults) { $variant += '_packresults' }
if ($SdpVectors) {
    if (!$PackResults -or !$DirectResidual) { throw 'SdpVectors requires PackResults and DirectResidual' }
    $variant += '_sdp'
}
if ($StreamFoV) {
    if (!$SdpVectors -or !$VectorPipeline -or !$FoPipeline) {
        throw 'StreamFoV requires SdpVectors, VectorPipeline and FoPipeline'
    }
    $variant += '_fov'
}
if ($ResidualQueue) {
    if (!$SdpVectors) { throw 'ResidualQueue requires SdpVectors' }
    $variant += '_rq'
}
if ($HostWritePipe) {
    if (!$PackResults) { throw 'HostWritePipe requires PackResults' }
    $variant += '_hwp'
}
if ($DenseSupport) {
    if (!$Bitmap) { throw 'DenseSupport requires Bitmap' }
    $variant += '_ds'
}
if ($FoldDenseError) {
    if (!$DenseSupport -or !$HostWritePipe -or !$StreamFoV) {
        throw 'FoldDenseError requires DenseSupport, HostWritePipe and StreamFoV'
    }
    $variant += '_fde'
}
if ($BitmapLookahead) {
    if (!$Bitmap) { throw 'BitmapLookahead requires Bitmap' }
    $variant += '_bla'
}
if ($DecHOverlap) {
    if (!$ResidualQueue) { throw 'DecHOverlap requires ResidualQueue' }
    $variant += '_dho'
}
if ($BramAccum) { $variant += '_bramacc' }
if ($HashMulOverlap) { $variant += '_overlap' }
if ($PreserveHierarchy) { $variant += '_preserve' }
if ($AreaOptimized) { $variant += '_areaopt' }
if ($RunTag) { $variant += "_$RunTag" }
$reports = Join-Path $root "reports/l8_window/kem_$variant"
New-Item -ItemType Directory -Force -Path $reports | Out-Null
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$env:HQC_L8_WINDOW = if ($Window) { '1' } else { '0' }
$env:HQC_RANGE_PIPELINE = if ($RangePipeline) { '1' } else { '0' }
$env:HQC_FO_PIPELINE = if ($FoPipeline) { '1' } else { '0' }
$env:HQC_SHARED_FUNNEL = if ($SharedFunnel) { '1' } else { '0' }
$env:HQC_RS_CONST = if ($RsConst) { '1' } else { '0' }
$env:HQC_VECTOR_PIPELINE = if ($VectorPipeline) { '1' } else { '0' }
$env:HQC_SAMPLER_BITMAP = if ($Bitmap) { '1' } else { '0' }
$env:HQC_RESIDENT_PRODUCT = if ($ResidentProduct) { '1' } else { '0' }
$env:HQC_DIRECT_RESIDUAL = if ($DirectResidual) { '1' } else { '0' }
$env:HQC_PACK_RESULTS = if ($PackResults) { '1' } else { '0' }
$env:HQC_SDP_VECTORS = if ($SdpVectors) { '1' } else { '0' }
$env:HQC_STREAM_FO_V = if ($StreamFoV) { '1' } else { '0' }
$env:HQC_RESIDUAL_QUEUE = if ($ResidualQueue) { '1' } else { '0' }
$env:HQC_HOST_WRITE_PIPE = if ($HostWritePipe) { '1' } else { '0' }
$env:HQC_DENSE_SUPPORT = if ($DenseSupport) { '1' } else { '0' }
$env:HQC_FOLD_DENSE_ERROR = if ($FoldDenseError) { '1' } else { '0' }
$env:HQC_BITMAP_LOOKAHEAD = if ($BitmapLookahead) { '1' } else { '0' }
$env:HQC_DEC_H_OVERLAP = if ($DecHOverlap) { '1' } else { '0' }
$env:HQC_BRAM_ACCUM = if ($BramAccum) { '1' } else { '0' }
$env:HQC_HASH_MUL_OVERLAP = if ($HashMulOverlap) { '1' } else { '0' }
$env:HQC_RS_RECOVERY_ROW_DECODE = if ($RecoveryRowDecode) { '1' } else { '0' }
$env:HQC_RS_RECOVERY_ANCHOR_PREFETCH = if ($RecoveryAnchorPrefetch) { '1' } else { '0' }
$env:HQC_L8_EARLY_GROUP = if ($EarlyGroup) { '1' } else { '0' }
$env:HQC_QUOTIENT_FACTORED = if ($FactoredQuotient) { '1' } else { '0' }
$env:HQC_ENTROPY_REPLAY = if ($EntropyReplay) { '1' } else { '0' }
$env:HQC_GF_SHARED_NIBBLE = if ($SharedNibbleRom) { '1' } else { '0' }
$env:HQC_GF_SPLIT_MSB = if ($SplitGfMsb) { '1' } else { '0' }
$env:HQC_KEM_QUALIFIED_DECODER = if ($QualifiedDecoder) { '1' } else { '0' }
$env:HQC_KEM_DIRECT_INDEX = if ($DirectIndex) { '1' } else { '0' }
$env:HQC_KEM_SINGLE_INDEX_SCAN = if ($SingleIndexScan) { '1' } else { '0' }
$env:HQC_PACKED_WINDOW_XOR = if ($PackedWindowXor) { '1' } else { '0' }
$env:HQC_NARROW_FUNNEL = if ($NarrowFunnel) { '1' } else { '0' }
$env:HQC_BINARY_FUNNEL = if ($BinaryFunnel) { '1' } else { '0' }
$env:HQC_FOLD4_FUNNEL = if ($Fold4Funnel) { '1' } else { '0' }
$env:HQC_PACKED_WINDOW_RAM = if ($PackedWindowRam) { '1' } else { '0' }
$env:HQC_RS_BASIS_FLAT_OPERANDS = if ($RsBasisFlatOperands) { '1' } else { '0' }
$env:HQC_KEM_INDEX_COMMIT_PIPE = if ($IndexCommitPipe) { '1' } else { '0' }
$env:HQC_RANGE_CSA = if ($RangeCsa) { '1' } else { '0' }
$env:HQC_VECTOR_WRITE_ONEHOT = if ($VectorWriteOnehot) { '1' } else { '0' }
$env:HQC_HOST_TAIL_PREDECODE = if ($HostTailPredecode) { '1' } else { '0' }
$env:HQC_PRESERVE_HIERARCHY = if ($PreserveHierarchy) { '1' } else { '0' }
$env:HQC_AREA_OPTIMIZED = if ($AreaOptimized) { '1' } else { '0' }
$env:HQC_SYNTH_TAG = $RunTag
$sourceRoot = Join-Path $root 'src/rtl'
$manifest = Get-ChildItem -LiteralPath $sourceRoot -Recurse -Filter '*.sv' |
    Sort-Object FullName | ForEach-Object {
        $hash = Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256
        '{0} {1}' -f $hash.Hash,$_.FullName
    }
$manifest | Set-Content -LiteralPath (Join-Path $reports 'rtl_sha256.txt') -Encoding ascii
Push-Location $root
try {
    & 'E:/vivado/Vivado/2022.2/bin/vivado.bat' -mode batch `
        -source scripts/synth_compact_kem.tcl `
        -log "$reports/synthesis.log" -journal "$reports/synthesis.jou"
    if ($LASTEXITCODE -ne 0) { throw "KEM $variant synthesis failed" }
} finally { Pop-Location }
