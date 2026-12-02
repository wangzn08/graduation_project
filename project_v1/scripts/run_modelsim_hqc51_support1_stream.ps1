param([switch]$FixedService,[switch]$FoldReduce,[switch]$DirectWord,[switch]$EarlyFold,[switch]$QueryFold,[switch]$CommitOverlap)
$ErrorActionPreference='Stop'
if ($CommitOverlap -and !$QueryFold) { throw 'CommitOverlap requires QueryFold' }
if ($EarlyFold -and !($FoldReduce -and $DirectWord)) { throw 'EarlyFold requires FoldReduce and DirectWord' }
if ($QueryFold -and !$EarlyFold) { throw 'QueryFold requires EarlyFold' }
if ($FoldReduce) { $FixedService=$true }
$root=Split-Path $PSScriptRoot -Parent
$out=Join-Path $root 'reports/thesis_v51/modelsim_support1_stream'
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$files=@('src/rtl/common/hqc_kem_pkg.sv', 'src/rtl/sampler/hqc_sampler_fast.sv',
         'sim/tb_hqc51_support1_stream.sv') | ForEach-Object { Join-Path $root $_ }
$defines=@('+define+HQC51_S1_WORD_ASSEMBLY','+define+HQC_S1_PRIME_RESIDUE',
           '+define+HQC_BITMAP_LOCAL_WRITE','+define+HQC_BITMAP_LOOKAHEAD',
           '+define+HQC_KEM_DIRECT_INDEX')
if ($FixedService) {
    $out += '_fixed'
    $defines += '+define+HQC51_S1_FIXED_SERVICE'
}
if ($FoldReduce) {
    $out += '_fold'
    $defines += '+define+HQC51_S1_FOLD_REDUCE'
    $files += Join-Path $root 'sim/tb_hqc51_support1_fold_reduce.sv'
}
if ($DirectWord) {
    $out += '_direct_word'
    $defines += '+define+HQC51_S1_DIRECT_WORD'
}
if ($EarlyFold) {
    $out += '_early_fold'
    $defines += '+define+HQC51_S1_EARLY_FOLD'
}
if ($QueryFold) {
    $out += '_query_fold'
    $defines += '+define+HQC51_S1_QUERY_FOLD'
}
if ($CommitOverlap) {
    $out += '_overlap'
    $defines += '+define+HQC51_S1_COMMIT_OVERLAP','+define+HQC_DENSE_SUPPORT'
}
New-Item -ItemType Directory -Force $out | Out-Null
Push-Location $out
try {
    if (!(Test-Path work)) {
        & E:/modelsim/win64/vlib.exe work
        if ($LASTEXITCODE) { throw 'Support1 library setup failed' }
    }
    & E:/modelsim/win64/vlog.exe -sv @defines @files
    if ($LASTEXITCODE) { throw 'Support1 compile failed' }
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_hqc51_support1_stream -l support1.log -do 'run -all; quit -f'
    $log=Get-Content support1.log -Raw
    if ($LASTEXITCODE -or $log -notmatch 'HQC51 SUPPORT1 STREAM PASS' -or
        $log -notmatch '# Errors: 0,') { throw 'Support1 stream regression failed' }
    if ($CommitOverlap -and ($log -notmatch 'FLUSH BRAM PASS: row=41 half=0' -or
                             $log -notmatch 'FLUSH BRAM PASS: row=41 half=1')) {
        throw 'Support1 early read did not verify both BRAM halves'
    }
    if ($FoldReduce) {
        & E:/modelsim/win64/vsim.exe -c -quiet work.tb_hqc51_support1_fold_reduce -l fold.log -do 'run -all; quit -f'
        $log=Get-Content fold.log -Raw
        if ($LASTEXITCODE -or $log -notmatch 'HQC51 SUPPORT1 FOLD PASS: 16777216 candidates' -or
            $log -notmatch '# Errors: 0,') { throw 'Folded remainder exhaustive regression failed' }
    }
} finally { Pop-Location }
