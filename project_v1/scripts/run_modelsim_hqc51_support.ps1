param([switch]$BitmapLocal, [switch]$BitmapMask, [switch]$BitmapLowPipe)
if ($BitmapMask -and $BitmapLowPipe) { throw 'Select one low bitmap implementation' }
if ($BitmapMask -or $BitmapLowPipe) { $BitmapLocal = $true }
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$vectors = (Resolve-Path (Join-Path $root 'reports/thesis_v51/kat_ref/rtl_vectors')).Path -replace '\\','/'
$out = Join-Path $root 'reports/thesis_v51/modelsim_support'
if ($BitmapLocal) { $out = Join-Path $root 'reports/thesis_v51/modelsim_support_bitmaplocal' }
$defines = @('+define+HQC_KEM_DIRECT_INDEX','+define+HQC_BITMAP_LOOKAHEAD','+define+HQC_RANGE_CSA')
if ($BitmapLocal) { $defines += @('+define+HQC_DENSE_SUPPORT','+define+HQC_BITMAP_LOCAL_WRITE') }
if ($BitmapMask) {
    $defines += '+define+HQC_BITMAP_LOW_MASK'
    $out = Join-Path $root 'reports/thesis_v51/modelsim_support_bitmapmask'
}
if ($BitmapLowPipe) {
    $defines += '+define+HQC_BITMAP_LOW_QUERY_PIPE'
    $out = Join-Path $root 'reports/thesis_v51/modelsim_support_bitmaplowpipe'
}
New-Item -ItemType Directory -Force $out | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$files = @('src/rtl/common/hqc_kem_pkg.sv','src/rtl/sampler/hqc_fast_range_const.sv',
           'src/rtl/sampler/hqc_sampler_fast.sv','src/rtl/sampler/hqc_rand_replay128.sv',
           'sim/tb_hqc51_support_replay.sv') | ForEach-Object { Join-Path $root $_ }
Push-Location $out
try {
    if (!(Test-Path work)) { & E:/modelsim/win64/vlib.exe work }
    & E:/modelsim/win64/vlog.exe -sv @defines @files
    if ($LASTEXITCODE) { throw 'Support RTL compile failed' }
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_hqc51_support_replay "+vectors=$vectors" `
        -do 'run -all; quit -f' -l support.log
    $result = Get-Content support.log -Raw
    if ($LASTEXITCODE -or $result -notmatch 'HQC51 SUPPORT REPLAY PASS: 300 sets' -or
        $result -notmatch '# Errors: 0, Warnings: 0') { throw 'Support RTL regression failed' }
} finally { Pop-Location }
