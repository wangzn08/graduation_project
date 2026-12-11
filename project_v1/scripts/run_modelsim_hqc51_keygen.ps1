param([ValidateRange(1,100)][int]$Cases = 100, [switch]$Encaps, [switch]$Decaps,
      [switch]$Profile, [switch]$SameCiphertext, [switch]$RequireSameCycles, [switch]$InjectLateCommit,
      [switch]$SameEncapsKey, [switch]$SeedWitness, [switch]$DelayY,[switch]$DelayX,
      [switch]$Stream, [switch]$Overlap, [switch]$WriteLocal, [switch]$MulRetire,
      [switch]$FixedHandoff, [switch]$PeakPipe, [switch]$WrapDecode, [switch]$SplitCapture,
      [switch]$BitmapLocal, [switch]$BitmapFast, [switch]$BitmapMask, [switch]$PairFunnel,
      [switch]$Rephase, [switch]$TailCarry, [switch]$RawHigh, [switch]$RephaseRetire,
      [switch]$RootGrid, [switch]$EarlyRejectHash, [switch]$PairH, [switch]$DirectWord, [switch]$EarlyFold,
      [switch]$QueryFold, [ValidateSet(76,77,82,83,96,97,125,126,130,131,134,135,140,141,202,203)][int]$ProbeYAttempts,
      [switch]$DirectX, [switch]$PublicRelease, [switch]$StressSupport2, [switch]$DecoderStress, [int]$ProbeXAttempts,
      [ValidateSet('OnTime','MissX','YAtRelease','YAfterRelease','BothAtRelease','BothLateX')][string]$SupportJoinProbe,
      [switch]$S1Lookahead,[switch]$CommitOverlap,[ValidateRange(0,8000)][int]$KeygenStallY,
      [switch]$ExpectKeygenStallMiss,[switch]$SharedJoin,
      [ValidateSet('control','mul','decode','joint','joint_split_bram','joint_radix4','joint_fo_retire','joint_fo_retire_r2','joint_fo_tap','joint_s1_word','joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul','joint_enc_deadline','joint_lowpipe','joint_output_isolation','joint_public_r2','joint_public_support2','joint_public_support2_trim')][string]$Ablation)
$ErrorActionPreference = 'Stop'
if ($SharedJoin -and !($PairH -and $CommitOverlap -and $PublicRelease)) { throw 'SharedJoin requires the paired release/commit baseline' }
if ($KeygenStallY -and ($Decaps -or $Encaps -or !$PublicRelease -or $InjectLateCommit)) {
    throw 'KeygenStallY requires KeyGen with PublicRelease and no late-commit injection'
}
if ($ExpectKeygenStallMiss -and !$KeygenStallY) { throw 'ExpectKeygenStallMiss requires KeygenStallY' }
if ($CommitOverlap -and !$S1Lookahead) {
    throw 'CommitOverlap requires S1Lookahead'
}
if ($PairH -and $Ablation -ne 'joint_early_r2_mul') { throw 'PairH requires joint_early_r2_mul' }
if ($DirectWord -and !$PairH) { throw 'DirectWord requires PairH' }
if ($EarlyFold -and !$DirectWord) { throw 'EarlyFold requires DirectWord' }
if ($QueryFold -and !$EarlyFold) { throw 'QueryFold requires EarlyFold' }
if ($DirectX -and !$QueryFold) { throw 'DirectX requires QueryFold' }
if ($S1Lookahead -and (!$DirectX -or $DelayX -or $DelayY -or
    ($SupportJoinProbe -and !($CommitOverlap -and $SupportJoinProbe -in 'YAtRelease','YAfterRelease','BothAtRelease','BothLateX','MissX')))) {
    throw 'S1Lookahead requires DirectX and does not use the unbuffered timing probes'
}
if ($PublicRelease -and (!$DirectX -or $DelayX -or $DelayY -or $ProbeXAttempts -or $ProbeYAttempts)) {
    throw 'PublicRelease requires DirectX without sampler injections'
}
if ($StressSupport2 -and (!$PublicRelease -or !$Encaps -or !$Profile -or $Cases -ne 2 -or
                         $SameEncapsKey -or $InjectLateCommit)) {
    throw 'StressSupport2 requires PublicRelease, Encaps, Profile and Cases 2 without other injections'
}
if ($DecoderStress -and (!$PublicRelease -or !$Decaps -or !$Profile -or $Cases -ne 6 -or
                         $SameCiphertext -or $InjectLateCommit)) {
    throw 'DecoderStress requires PublicRelease, Decaps, Profile and Cases 6 without other injections'
}
if (($ProbeYAttempts -or $ProbeXAttempts) -and (!$PairH -or !$Decaps -or !$Profile -or $Cases -ne 1 -or $SameCiphertext)) {
    throw 'Sampler probes require -PairH -Decaps -Profile -Cases 1 without -SameCiphertext'
}
if ($ProbeXAttempts -and (!$QueryFold -or $ProbeYAttempts)) {
    throw 'ProbeXAttempts requires -QueryFold without -ProbeYAttempts'
}
if ($ProbeXAttempts) {
    $xLimit = if ($CommitOverlap) { 552 } elseif ($S1Lookahead) { 382 } elseif ($DirectX) { 341 } else { 301 }
    if ($ProbeXAttempts -notin $xLimit,($xLimit+1)) { throw "Probe X at $xLimit/$($xLimit+1)" }
}
if ($ProbeYAttempts) {
    $probeLimit = if ($QueryFold) { 125 } elseif ($EarlyFold) { 96 } elseif ($DirectWord) { 82 } else { 76 }
    if ($CommitOverlap) {
        if ($ProbeYAttempts -notin 202,203) { throw 'Probe CommitOverlap at 202/203' }
    } elseif ($S1Lookahead) {
        if ($ProbeYAttempts -notin 134,135,140,141) { throw 'Probe S1Lookahead at 134/135 or 140/141' }
    } elseif (($ProbeYAttempts -notin $probeLimit,($probeLimit+1)) -and !($DirectX -and $ProbeYAttempts -in 130,131)) {
        throw "Probe this configuration at $probeLimit/$($probeLimit+1), or use DirectX for 130/131"
    }
}
if ($Encaps -and $Decaps) { throw 'Select only one operation' }
if ($Profile -and !($Decaps -or $Encaps)) { throw 'Phase profiling requires Encaps or Decaps' }
if ($SameCiphertext -and (!$Decaps -or $Cases -ne 2)) { throw 'Use -Decaps -Cases 2 with -SameCiphertext' }
if ($RequireSameCycles -and !$SameCiphertext) { throw 'Use -SameCiphertext with -RequireSameCycles' }
if ($DelayX -and (!$DirectX -or !$SameCiphertext -or !$Profile -or $DelayY -or $RequireSameCycles)) {
    throw 'DelayX requires DirectX, SameCiphertext and Profile without other timing injections'
}
$joinMeetsDeadline = $SupportJoinProbe -in 'OnTime','YAtRelease','BothAtRelease','BothLateX'
if ($SupportJoinProbe -eq 'BothLateX' -and !$CommitOverlap) { throw 'BothLateX requires CommitOverlap' }
if ($SupportJoinProbe -and (!$DirectX -or !$SameCiphertext -or !$SeedWitness -or !$Profile -or
    $DelayX -or $DelayY -or ([bool]$PublicRelease -ne $joinMeetsDeadline) -or
    ($RequireSameCycles -and !$joinMeetsDeadline))) {
    throw 'SupportJoinProbe requires DirectX, SameCiphertext, SeedWitness and Profile; enable PublicRelease for the on-time probes'
}
if ($SeedWitness -and ($Encaps -or $Cases -ne 2 -or ($Decaps -and !$SameCiphertext))) {
    throw 'Use -Cases 2 with -SeedWitness for KeyGen, or add -Decaps -SameCiphertext'
}
if ($DelayY -and (!$SameCiphertext -or ($Ablation -notin 'joint_parallel_h','joint_wide_h' -and !$PairH) -or $RequireSameCycles)) {
    throw 'Use -Decaps -Cases 2 -SameCiphertext and a parallel H ablation with -DelayY'
}
if ($InjectLateCommit -and ($Cases -ne 1 -or !($PublicRelease -or ($Encaps -and $Ablation -eq 'joint_enc_deadline')))) {
    throw 'Use -Cases 1 with -PublicRelease or the standalone Encaps deadline preset'
}
if ($SameEncapsKey -and (!$Encaps -or $Cases -ne 2 -or !($PublicRelease -or $Ablation -eq 'joint_enc_deadline'))) {
    throw 'Use -Encaps -Cases 2 with -PublicRelease or the standalone Encaps deadline preset'
}
$root = Split-Path $PSScriptRoot
$raw = Join-Path $root 'reports/thesis_v51/kat_ref'
$reference = Get-Content (Join-Path $raw 'reference_gate.txt') -Raw
if ($reference -notmatch '(?m)^STATUS=PASS\r?$') {
    throw 'Run the pinned software/vector gate first'
}
if ($SameCiphertext -and $reference -notmatch '(?m)^SHARED_CIPHERTEXT_ORACLE_CASES=100\r?$') {
    throw 'Regenerate the pinned vectors with the shared ciphertext oracle'
}
if ($SameEncapsKey -and $reference -notmatch '(?m)^SHARED_PUBLIC_KEY_ENCAPS_CASES=2\r?$') {
    throw 'Regenerate the pinned vectors with the twin Encaps oracle'
}
if ($SeedWitness -and $reference -notmatch '(?m)^SUPPORT1_DEADLINE_WITNESS_CASES=2\r?$') {
    throw 'Regenerate pinned vectors with the Support1 deadline witnesses'
}
$fixture = if ($DecoderStress) { 'decoder_stress_vectors' } elseif ($SeedWitness) { 'support1_witness_vectors' } else { 'rtl_vectors' }
if ($DecoderStress) {
    $stressReceipt = Get-Content (Join-Path $raw "$fixture/decoder_stress_gate.txt") -Raw
    if ($stressReceipt -notmatch '(?m)^UPSTREAM_REVISION=06567ccbad10580d78dd7863b15d23f41076d57f\r?$' -or
        $stressReceipt -notmatch '(?m)^DECODER_STRESS_CASES=6\r?$' -or $stressReceipt -notmatch '(?m)^STATUS=PASS\r?$') {
        throw 'Run the pinned C decoder stress vector exporter first'
    }
    $vectorHashes = [regex]::Matches($stressReceipt, '(?m)^([0-9a-f]{64})  (case_\d{3}_[a-z_]+\.mem)\r?$')
    if ($vectorHashes.Count -ne 49) { throw 'Incomplete decoder stress manifest' }
    foreach ($entry in $vectorHashes) {
        $path = Join-Path $raw "$fixture/$($entry.Groups[2].Value)"
        if ((Get-FileHash -LiteralPath $path).Hash -ne $entry.Groups[1].Value) { throw "Decoder stress hash mismatch: $path" }
    }
}
$vectors = (Resolve-Path (Join-Path $raw $fixture)).Path -replace '\\','/'
$out = Join-Path $root 'reports/thesis_v51/modelsim_keygen'
if ($Ablation) {
    if ($Stream -or $Overlap -or $WriteLocal -or $MulRetire -or $FixedHandoff -or
        $PeakPipe -or $WrapDecode -or $SplitCapture -or $BitmapLocal -or $BitmapFast -or
        $BitmapMask -or $PairFunnel -or $Rephase -or $TailCarry -or $RawHigh -or
        $RephaseRetire -or $RootGrid -or $EarlyRejectHash) {
        throw 'Ablation presets cannot be combined with architecture overrides'
    }
    $BitmapFast = $true
    $EarlyRejectHash = $true
    $Rephase = $Ablation -in 'mul','joint','joint_split_bram','joint_radix4','joint_fo_retire','joint_fo_retire_r2','joint_fo_tap','joint_s1_word','joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul','joint_enc_deadline','joint_lowpipe','joint_output_isolation','joint_public_r2','joint_public_support2','joint_public_support2_trim'
    $RootGrid = $Ablation -in 'decode','joint','joint_split_bram','joint_radix4','joint_fo_retire','joint_fo_retire_r2','joint_fo_tap','joint_s1_word','joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul','joint_enc_deadline','joint_lowpipe','joint_output_isolation','joint_public_r2','joint_public_support2','joint_public_support2_trim'
}
if ($PeakPipe -and $MulRetire) { throw 'Isolate the peak pipeline from multiplier tail masking' }
if ($TailCarry -and $RawHigh) { throw 'Isolate TailCarry from RawHigh' }
if ($RephaseRetire -and ($TailCarry -or $RawHigh -or $MulRetire)) {
    throw 'Select only one rephase extension'
}
if ($TailCarry -or $RawHigh -or $RephaseRetire) { $Rephase = $true }
if (($BitmapMask -and ($PairFunnel -or $Rephase)) -or ($PairFunnel -and $Rephase)) {
    throw 'Select only one variant on the BitmapFast control'
}
if ($BitmapMask -or $PairFunnel -or $Rephase) { $BitmapFast = $true }
if ($BitmapFast) { $BitmapLocal = $true }
if ($BitmapLocal) { $SplitCapture = $true }
if ($SplitCapture) { $WrapDecode = $true }
if ($WrapDecode -and ($PeakPipe -or $MulRetire)) { throw 'Isolate WrapDecode on the handoff control' }
if ($WrapDecode) { $FixedHandoff = $true }
if ($PeakPipe) { $FixedHandoff = $true }
if ($FixedHandoff) { $WriteLocal = $true }
if ($WriteLocal -and $MulRetire -and !$FixedHandoff) { throw 'Isolate WriteLocal and MulRetire unless testing their handoff combination' }
if ($WriteLocal -or $MulRetire) { $Overlap = $true }
if ($Overlap) { $Stream = $true }
if ($Stream) { $out = Join-Path $root 'reports/thesis_v51/modelsim_stream' }
if ($Overlap) { $out = Join-Path $root 'reports/thesis_v51/modelsim_overlap' }
if ($WriteLocal) { $out = Join-Path $root 'reports/thesis_v51/modelsim_writelocal' }
if ($MulRetire) { $out = Join-Path $root 'reports/thesis_v51/modelsim_mulretire' }
if ($FixedHandoff) { $out = Join-Path $root 'reports/thesis_v51/modelsim_handoff' }
if ($FixedHandoff -and $MulRetire) { $out = Join-Path $root 'reports/thesis_v51/modelsim_handoffretire' }
if ($PeakPipe) { $out = Join-Path $root 'reports/thesis_v51/modelsim_rmpeak' }
if ($WrapDecode) { $out = Join-Path $root 'reports/thesis_v51/modelsim_wrapdecode' }
if ($SplitCapture) { $out = Join-Path $root 'reports/thesis_v51/modelsim_splitcapture' }
if ($BitmapLocal) { $out = Join-Path $root 'reports/thesis_v51/modelsim_bitmaplocal' }
if ($BitmapFast) { $out = Join-Path $root 'reports/thesis_v51/modelsim_bitmapfast' }
if ($BitmapMask) { $out = Join-Path $root 'reports/thesis_v51/modelsim_bitmapmask' }
if ($PairFunnel) { $out = Join-Path $root 'reports/thesis_v51/modelsim_pairfunnel' }
if ($Rephase) { $out = Join-Path $root 'reports/thesis_v51/modelsim_rephase' }
if ($TailCarry) { $out = Join-Path $root 'reports/thesis_v51/modelsim_tailcarry' }
if ($RawHigh) { $out = Join-Path $root 'reports/thesis_v51/modelsim_rawhigh' }
if ($RephaseRetire) { $out = Join-Path $root 'reports/thesis_v51/modelsim_rephaseretire' }
$library = if ($Profile) { 'hqc51profile' } else { 'hqc51kg' }
if ($RephaseRetire) { $library += 'rephaseretire' }
elseif ($RawHigh) { $library += 'rawhigh' }
elseif ($TailCarry) { $library += 'tailcarry' }
elseif ($Rephase) { $library += 'rephase' }
elseif ($PairFunnel) { $library += 'pairfunnel' }
elseif ($BitmapMask) { $library += 'bitmapmask' }
elseif ($BitmapFast) { $library += 'bitmapfast' }
elseif ($BitmapLocal) { $library += 'bitmaplocal' }
elseif ($SplitCapture) { $library += 'splitcapture' }
elseif ($WrapDecode) { $library += 'wrapdecode' }
elseif ($PeakPipe) { $library += 'rmpeak' }
elseif ($FixedHandoff -and $MulRetire) { $library += 'handoffretire' }
elseif ($FixedHandoff) { $library += 'handoff' }
elseif ($WriteLocal) { $library += 'writelocal' } elseif ($MulRetire) { $library += 'mulretire' }
elseif ($Overlap) { $library += 'overlap' } elseif ($Stream) { $library += 'stream' }
if ($RootGrid) {
    if ($PeakPipe) { throw 'Isolate RootGrid from PeakPipe' }
    $out += '_root_grid'
    $library += 'rootgrid'
}
if ($EarlyRejectHash) {
    if (!$Overlap) { throw 'EarlyRejectHash requires the v5.1 copy-overlap path' }
    $out += '_early_reject'
    $library += 'earlyreject'
}
if ($Ablation) {
    $reportAblation = $Ablation + $(if ($PairH) { '_pair_h' })
    if ($DirectWord) { $reportAblation += '_direct_word' }
    if ($EarlyFold) { $reportAblation += '_early_fold' }
    if ($QueryFold) { $reportAblation += '_query_fold' }
    if ($DirectX) { $reportAblation += '_direct_x' }
    if ($PublicRelease) { $reportAblation += '_release' }
    if ($S1Lookahead) { $reportAblation += '_s1fifo' }
    if ($CommitOverlap) { $reportAblation += '_commit' }
    if ($SharedJoin) { $reportAblation += '_join' }
    $out = Join-Path $root "reports/thesis_v51/modelsim_ablation_$reportAblation"
    # ModelSim also appends internal database paths to the library directory.
    $library = $(if ($S1Lookahead) { 'hqc51s1fifo' } elseif ($PublicRelease) { 'hqc51release' } elseif ($DirectX) { 'hqc51dx' }
                 elseif ($QueryFold) { 'hqc51s1queryfold' } else { "hqc51ablation$reportAblation" }) +
               $(if ($Profile) { 'profile' })
    $revision = & git -C $root rev-parse HEAD
    if ($LASTEXITCODE) { throw 'Cannot identify the ablation RTL revision' }
    $dirty = [int][bool](& git -C $root status --porcelain --untracked-files=no)
    if ($LASTEXITCODE) { throw 'Cannot check the ablation RTL revision' }
}
New-Item -ItemType Directory -Force $out | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$tools = 'E:/modelsim/win64'
$verilog = 'E:/vivado/Vivado/2022.2/data/verilog/src'
$defines = @(Get-Content (Join-Path $PSScriptRoot 'hqc51_baseline_defines.txt')) +
             @(Get-Content (Join-Path $PSScriptRoot 'kem_qualified_decoder_defines.txt'))
if ($Stream) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_stream_defines.txt')) }
if ($Overlap) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_overlap_defines.txt')) }
if ($WriteLocal) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_writelocal_defines.txt')) }
if ($MulRetire) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_mulretire_defines.txt')) }
if ($FixedHandoff) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_handoff_defines.txt')) }
if ($PeakPipe) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_rmpeak_defines.txt')) }
if ($WrapDecode) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_wrapdecode_defines.txt')) }
if ($SplitCapture) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_splitcapture_defines.txt')) }
if ($BitmapLocal) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_bitmaplocal_defines.txt')) }
if ($BitmapFast) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_bitmapfast_defines.txt')) }
if ($BitmapMask) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_bitmapmask_defines.txt')) }
if ($PairFunnel) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_pairfunnel_defines.txt')) }
if ($Rephase) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_rephase_defines.txt')) }
if ($TailCarry) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_tailcarry_defines.txt')) }
if ($RawHigh) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_rawhigh_defines.txt')) }
if ($RephaseRetire) { $defines += @(Get-Content (Join-Path $PSScriptRoot 'hqc51_mulretire_defines.txt')) }
if ($RootGrid) { $defines += 'HQC_DECODE_ROOT_GRID' }
if ($EarlyRejectHash) { $defines += 'HQC51_EARLY_REJECT_HASH' }
if ($Ablation) { $defines += 'HQC_DECODE_LOCAL_PREFIX' }
if ($Ablation -eq 'joint_lowpipe') { $defines += 'HQC_BITMAP_LOW_QUERY_PIPE' }
if ($Ablation -eq 'joint_output_isolation') { $defines += 'HQC51_OUTPUT_ISOLATION' }
if ($Ablation -in 'joint_fo_retire_r2','joint_fo_tap','joint_s1_word','joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul','joint_public_r2','joint_public_support2','joint_public_support2_trim') { $defines += 'HQC51_PUBLIC_R2' }
if ($Ablation -in 'joint_public_support2','joint_public_support2_trim') {
    $defines += 'HQC51_PUBLIC_SUPPORT2','HQC_SUPPORT2_RETAIN_SLOTS','HQC_SUPPORT2_RETAIN_FLAGS'
}
if ($Ablation -eq 'joint_public_support2_trim') { $defines += 'HQC51_SUPPORT1_SPECIALIZE' }
if ($Ablation -eq 'joint_split_bram') { $defines += 'HQC_VECTOR_SPLIT_BRAM' }
if ($Ablation -eq 'joint_radix4') { $defines += 'HQC_MUL_RADIX4_FUNNEL' }
if ($Ablation -in 'joint_fo_retire','joint_fo_retire_r2','joint_fo_tap','joint_s1_word','joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul') { $defines += 'HQC51_FO_RETIRE' }
if ($Ablation -in 'joint_fo_tap','joint_s1_word','joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul') { $defines += 'HQC51_R2_CAPTURE_TAP' }
if ($Ablation -in 'joint_s1_word','joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul') { $defines += 'HQC51_S1_WORD_ASSEMBLY' }
if ($Ablation -in 'joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul') { $defines += 'HQC51_S1_FIXED_SERVICE' }
if ($Ablation -in 'joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul') { $defines += 'HQC51_S1_FOLD_REDUCE' }
if ($Ablation -in 'joint_parallel_h','joint_wide_h','joint_early_r2_mul') { $defines += 'HQC51_PARALLEL_H' }
if ($Ablation -in 'joint_wide_h','joint_early_r2_mul') { $defines += 'HQC51_WIDE_H' }
if ($Ablation -eq 'joint_early_r2_mul') { $defines += 'HQC51_EARLY_R2_MUL' }
if ($PairH) { $defines += 'HQC51_PAIR_H','HQC51_OUTPUT_ISOLATION' }
if ($DirectWord) { $defines += 'HQC51_S1_DIRECT_WORD' }
if ($EarlyFold) { $defines += 'HQC51_S1_EARLY_FOLD' }
if ($QueryFold) { $defines += 'HQC51_S1_QUERY_FOLD' }
if ($DirectX) { $defines += 'HQC51_DIRECT_X' }
if ($PublicRelease) { $defines += 'HQC51_ENCAPS_DEADLINE','HQC51_KEM_RELEASE' }
if ($S1Lookahead) { $defines += 'HQC51_S1_LOOKAHEAD' }
if ($CommitOverlap) { $defines += 'HQC51_S1_COMMIT_OVERLAP' }
if ($SharedJoin) { $defines += 'HQC51_JOIN_INTEGRATED' }
if ($Ablation -eq 'joint_enc_deadline') { $defines += 'HQC51_ENCAPS_DEADLINE','HQC51_OUTPUT_ISOLATION' }
$defines = $defines | ForEach-Object { "+define+$_" }
$files = foreach ($line in Get-Content (Join-Path $root 'sim/modelsim_filelist_kem_entropy.f')) {
    if ($line -match '^\.\./\.\./project_v1/src/(.+)$') {
        Join-Path $root ("src/$($Matches[1])" -replace '/gf256_mul_rom_pair\.sv$','/gf256_mul_decode_bilinear_exp.sv')
    }
}
if ($RootGrid) { $files += Join-Path $root 'src/rtl/codec/hqc_wb_recover_root_grid.sv' }
if ($SharedJoin) { $files += Join-Path $root 'sim/hqc51_join_core.sv' }
if ($Ablation -in 'joint_fo_retire_r2','joint_fo_tap','joint_s1_word','joint_s1_fixed','joint_s1_fold','joint_parallel_h','joint_wide_h','joint_early_r2_mul','joint_public_r2','joint_public_support2','joint_public_support2_trim') {
    $files += 'hqc_fast_range_const.sv','hqc_support2_public_scan.sv' |
        ForEach-Object { Join-Path $root "src/rtl/sampler/$_" }
}
if ($Ablation -in 'joint_public_support2','joint_public_support2_trim') { $files += Join-Path $root 'src/rtl/sampler/hqc51_dense_support_public.sv' }
$extra = @('src/rtl/hash/hqc51_seed_expand.sv','src/rtl/mem/hqc_bram_sdpram.sv',
           'src/rtl/mem/hqc_sdp_clock.sv','src/rtl/mem/hqc_vec128_sdp_phase.sv',
           'src/rtl/mem/hqc_vec128_sdp_bridge.sv','sim/tb_hqc51_keygen.sv','sim/tb_hqc51_encaps.sv',
           'sim/tb_hqc51_decaps.sv') |
           ForEach-Object { Join-Path $root $_ }
Push-Location (Join-Path $root sim)
try {
    $lib = Join-Path $out $library
    if (!(Test-Path $lib)) { & "$tools/vlib.exe" $lib }
    & "$tools/vmap.exe" $library $lib
    if ($LASTEXITCODE) { throw 'vmap failed' }
    & "$tools/vlog.exe" -work $library "$verilog/glbl.v" "$verilog/unisims/LUT6.v" `
        "$verilog/unisims/LUT6_2.v" "$verilog/unisims/RAM32M.v" "$verilog/unisims/BUFG.v" `
        "$verilog/unisims/MMCME2_BASE.v" "$verilog/unisims/MMCME2_ADV.v" "$verilog/unisims/RAMB18E1.v"
    if ($LASTEXITCODE) { throw 'UNISIM compile failed' }
    & "$tools/vlog.exe" -sv -work $library `
        'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
        'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
    if ($LASTEXITCODE) { throw 'XPM compile failed' }
    & "$tools/vlog.exe" -sv -work $library @defines @files @extra
    if ($LASTEXITCODE) { throw 'HQC v5.1 RTL compile failed' }
    $operation = if ($Encaps) { 'encaps' } elseif ($Decaps) { 'decaps' } else { 'keygen' }
    $suffix = if ($Profile) { '_profile' } else { '' }
    if ($SameCiphertext) { $suffix += '_shared_ct' }
    if ($InjectLateCommit) { $suffix += '_late_commit' }
    if ($SameEncapsKey) { $suffix += '_same_key' }
    if ($StressSupport2) { $suffix += '_support2_stress' }
    if ($DecoderStress) { $suffix += '_decoder_stress' }
    if ($SeedWitness) { $suffix += '_seed_witness' }
    if ($KeygenStallY) { $suffix += "_stall_y_$KeygenStallY" }
    if ($DelayY) { $suffix += '_late_y' }
    if ($DelayX) { $suffix += '_late_x' }
    if ($SupportJoinProbe) { $suffix += "_join_$SupportJoinProbe" }
    if ($ProbeYAttempts) { $suffix += "_y_attempts_$ProbeYAttempts" }
    if ($ProbeXAttempts) { $suffix += "_x_attempts_$ProbeXAttempts" }
    $log = Join-Path $out "${operation}_${Cases}${suffix}.log"
    $plusargs = @("+vectors=$vectors", "+cases=$Cases")
    if ($KeygenStallY) { $plusargs += "+keygen_stall_y=$KeygenStallY" }
    if ($Profile) { $plusargs += '+profile' }
    if ($SameCiphertext) { $plusargs += '+shared_ct' }
    if ($InjectLateCommit) { $plusargs += '+late_commit' }
    if ($DelayY) { $plusargs += '+delay_y' }
    if ($DelayX) { $plusargs += '+delay_x' }
    if ($SupportJoinProbe) { $plusargs += '+support_join_probe' }
    if ($SupportJoinProbe -in 'MissX','BothLateX') { $plusargs += '+miss_support_x' }
    if ($SupportJoinProbe -in 'YAtRelease','YAfterRelease','BothAtRelease','BothLateX') { $plusargs += '+y_release_probe' }
    if ($SupportJoinProbe -eq 'YAfterRelease') { $plusargs += '+miss_support_y' }
    if ($SupportJoinProbe -in 'BothAtRelease','BothLateX') { $plusargs += '+joint_release_probe' }
    if ($ProbeYAttempts) { $plusargs += "+y_budget_probe=$ProbeYAttempts" }
    if ($ProbeXAttempts) { $plusargs += "+x_budget_probe=$ProbeXAttempts" }
    if ($SameEncapsKey) { $plusargs += '+same_public_key' }
    if ($StressSupport2) { $plusargs += '+stress_support2' }
    if ($DecoderStress) { $plusargs += '+decoder_stress' }
    & "$tools/vsim.exe" -c -quiet -L $library "$library.tb_hqc51_$operation" "$library.glbl" `
        @plusargs -do 'run -all; quit -f' -l $log
    $result = Get-Content $log -Raw
    if ($DecoderStress -and ($LASTEXITCODE -or
        $result -notmatch '(?m)^# HQC51 DECAPS DECODER STRESS PASS: cases=6 correctable=\d+ uncorrectable=\d+\r?$' -or
        $result -notmatch '# Errors: 0,' -or $result -match '\*\* Fatal:|HQC51 DECAPS PASS')) {
        throw 'Pinned C decoder stress failed'
    }
    if ($DecoderStress) { return }
    if ($StressSupport2) {
        if ($LASTEXITCODE -or $result -notmatch '(?m)^# HQC51 ENCAPS SUPPORT2 STRESS PASS: cases=2\r?$' -or
            $result -notmatch '# Errors: 0,' -or $result -match '\*\* Fatal:|HQC51 ENCAPS PASS') {
            throw 'Synthetic Support2 stress failed'
        }
        return
    }
    if ($ProbeYAttempts -or $ProbeXAttempts) {
        $probe = if ($ProbeXAttempts) { "X BUDGET PROBE PASS: attempts=$ProbeXAttempts" } else { "Y BUDGET PROBE PASS: attempts=$ProbeYAttempts" }
        if ($LASTEXITCODE -or $result -notmatch "(?m)^# HQC51 $probe\r?$" -or
            $result -notmatch '# Errors: 0,' -or $result -match '\*\* Fatal:|HQC51 DECAPS PASS') {
            throw 'Synthetic sampler budget boundary check failed'
        }
        return
    }
    if ($InjectLateCommit) {
        $tag = if ($Encaps) { 'ENC' } elseif ($Decaps) { 'DEC' } else { 'KG' }
        if ($result -notmatch "(?m)^# ${tag}_DEADLINE_TEST injected pending write before release\r?$" -or
            $result -notmatch "(?m)^# \*\* Fatal: $operation missed the fixed release edge\r?$" -or
            $result -match "HQC51 $operation PASS" -or
            [regex]::Matches($result, '(?m)^# \*\* (?:Error|Fatal):').Count -ne 1) {
            throw 'Late-commit test did not trigger exactly the intended deadline assertion'
        }
        Write-Output 'PASS: injected late commit was rejected by the deadline assertion'
        return
    }
    if ($ExpectKeygenStallMiss) {
        if ($result -notmatch '(?m)^# KG_STALL_Y applied=\d+\r?$' -or
            $result -notmatch '(?m)^# \*\* Fatal: KeyGen missed the fixed release edge\r?$' -or
            $result -match 'Failed to open readmem|HQC51 KEYGEN PASS' -or
            [regex]::Matches($result, '(?m)^# \*\* (?:Error|Fatal):').Count -ne 1) {
            throw 'KeyGen stall did not trigger exactly the intended deadline assertion'
        }
        Write-Output 'PASS: injected KeyGen Y stall missed the fixed release as expected'
        return
    }
    $pass = if ($SameCiphertext) { 'HQC51 SHARED_CT PASS: cases=2 deadline_equal=[01]' } else { "HQC51 $operation PASS: cases=$Cases " }
    if ($LASTEXITCODE -or $result -notmatch $pass -or
        $result -match 'Failed to open readmem|\*\* Fatal:' -or $result -notmatch '# Errors: 0,') {
        throw "HQC v5.1 $operation regression failed"
    }
    if ($SameEncapsKey -and $result -notmatch '(?m)^# ENC_TWIN_TRACE control_equal=1 ') {
        throw 'Missing twin Encaps trace result'
    }
    if ($DelayY -and ($result -notmatch '(?m)^# HQC51 TEST injected 400 clocks of Y source backpressure' -or
                      $result -notmatch '(?m)^# HQC51 SHARED_CT PASS: cases=2 deadline_equal=0')) {
        throw 'Injected Y lateness did not preserve functional output with late completion'
    }
    if ($DelayX -and ($result -notmatch '(?m)^# HQC51 TEST injected 1100 clocks of X source backpressure' -or
                     $result -notmatch '(?m)^# DECAPS PROFILE .* ST_XOR_ISSUE' -or
                     $result -notmatch '(?m)^# HQC51 SHARED_CT PASS: cases=2 deadline_equal=0')) {
        throw 'Injected X lateness did not exercise the golden fallback'
    }
    if ($SupportJoinProbe -eq 'OnTime' -and (
        $result -notmatch '(?m)^# HQC51 SUPPORT JOIN PROBE y_done=554 x_done=1800 bitmap_edge=1800 direct_x=1\r?$' -or
        [regex]::Matches($result, '(?m)^# DEC_DEADLINE_TEST reject=1 commit=7981 release=8000\r?$').Count -ne 2)) {
        throw 'On-time join probe did not preserve commit and release'
    }
    $missXEdge = if ($CommitOverlap) { 1802 } else { 1801 }
    if ($SupportJoinProbe -eq 'MissX' -and (
        $result -notmatch "(?m)^# HQC51 SUPPORT JOIN PROBE y_done=554 x_done=$missXEdge bitmap_edge=1800 direct_x=0\r?$" -or
        $result -notmatch '(?m)^# DECAPS PROFILE .* ST_XOR_ISSUE' -or
        $result -notmatch '(?m)^# HQC51 SHARED_CT PASS: cases=2 deadline_equal=0')) {
        throw 'X join miss did not exercise the golden fallback'
    }
    if ($SupportJoinProbe -eq 'YAtRelease' -and (
        $result -notmatch '(?m)^# HQC51 SUPPORT Y RELEASE PROBE y_done=573 preview=1817\r?$' -or
        $result -notmatch '(?m)^# DEC_DEADLINE_TEST reject=1 commit=8000 release=8000\r?$' -or
        $result -notmatch '(?m)^# HQC51 SHARED_CT PASS: cases=2 deadline_equal=1\r?$')) {
        throw 'Y-at-release probe did not publish the committed result at the deadline'
    }
    if ($SupportJoinProbe -eq 'YAfterRelease' -and (
        $result -notmatch '(?m)^# HQC51 SUPPORT Y RELEASE PROBE y_done=574 preview=1818\r?$' -or
        $result -notmatch '(?m)^# HQC51 SHARED_CT case=0 cycles=8001 ' -or
        $result -notmatch '(?m)^# HQC51 SHARED_CT PASS: cases=2 deadline_equal=0\r?$')) {
        throw 'Y-after-release probe did not demonstrate the one-clock deadline miss'
    }
    if ($SupportJoinProbe -eq 'BothAtRelease' -and (
        $result -notmatch '(?m)^# HQC51 SUPPORT JOIN PROBE y_done=573 x_done=1819 bitmap_edge=1819 direct_x=1\r?$' -or
        $result -notmatch '(?m)^# DEC_DEADLINE_TEST reject=1 commit=8000 release=8000\r?$' -or
        $result -notmatch '(?m)^# HQC51 SHARED_CT PASS: cases=2 deadline_equal=1\r?$')) {
        throw 'Composed Y/X release probe did not meet the deadline'
    }
    if ($SupportJoinProbe -eq 'BothLateX' -and (
        $result -notmatch '(?m)^# HQC51 SUPPORT JOIN PROBE y_done=573 x_done=1820 bitmap_edge=1819 direct_x=1\r?$' -or
        $result -notmatch '(?m)^# DEC_DEADLINE_TEST reject=1 commit=8000 release=8000\r?$' -or
        $result -notmatch '(?m)^# HQC51 SHARED_CT PASS: cases=2 deadline_equal=1\r?$')) {
        throw 'Composed late-X probe did not preserve direct retirement'
    }
    if ($Ablation) {
        $config = @{
            variant = "ablation_$reportAblation"; operation = $operation; cases = $Cases
            revision = $revision; dirty = $dirty
            defines = @($defines -replace '^\+define\+', '')
            log_sha256 = (Get-FileHash -LiteralPath $log).Hash
            reference_sha256 = (Get-FileHash -LiteralPath (Join-Path $raw 'reference_gate.txt')).Hash
            shared_ciphertext = [bool]$SameCiphertext
            shared_encaps_key = [bool]$SameEncapsKey
            support1_seed_witness = [bool]$SeedWitness
            injected_y_delay = [bool]$DelayY
            injected_x_delay = [bool]$DelayX
            support_join_probe = $SupportJoinProbe
            observed_deadline_equal = if ($SameCiphertext) { $result -match 'deadline_equal=1' } else { $null }
            shared_ct_sha256 = if ($SameCiphertext) { (Get-FileHash (Join-Path $vectors 'cross_ct.mem')).Hash }
            shared_pair_sha256 = if ($SameCiphertext) { (Get-FileHash (Join-Path $vectors 'cross_pair.mem')).Hash }
        }
        $config | ConvertTo-Json | Set-Content -LiteralPath "$log.json" -Encoding ASCII
    }
    if ($RequireSameCycles -and $result -notmatch 'deadline_equal=1') {
        throw 'Fixed-cycle counterexample: same ciphertext, different secret seeds and completion cycles'
    }
} finally { Pop-Location }
