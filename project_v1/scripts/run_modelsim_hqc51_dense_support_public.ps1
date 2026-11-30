param([switch]$Compose,[switch]$Retained,[switch]$RepairFlags,[switch]$Packed)
$ErrorActionPreference='Stop'
if ($Packed) { $RepairFlags=$true }
if ($RepairFlags) { $Retained=$true }
if ($Retained) { $Compose=$true }
$root=Split-Path $PSScriptRoot
$reports=Join-Path $root 'reports/thesis_v51'
$receipt=Get-Content (Join-Path $reports 'kat_ref/reference_gate.txt') -Raw
if ($receipt -notmatch '(?m)^UPSTREAM_REVISION=06567ccbad10580d78dd7863b15d23f41076d57f\r?$' -or
    $receipt -notmatch '(?m)^STATUS=PASS\r?$') { throw 'Run the pinned C gate first' }
$vectors=(Resolve-Path (Join-Path $reports 'kat_ref/rtl_vectors')).Path -replace '\\','/'
$tag=if ($Packed) { 'modelsim_dense_support_packed' } elseif ($RepairFlags) { 'modelsim_dense_support_flags' } elseif ($Retained) { 'modelsim_dense_support_retained' } elseif ($Compose) { 'modelsim_dense_support_composed' } else { 'modelsim_dense_support_public' }
$out=Join-Path $reports $tag
$tools='E:/modelsim/win64'
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$files=@((Join-Path $root 'src/rtl/sampler/hqc51_dense_support_public.sv'),
         (Join-Path $root 'sim/tb_hqc51_dense_support_public.sv'))
if ($Compose) {
    $files += 'hqc_fast_range_const.sv','hqc_support2_public_scan.sv' |
        ForEach-Object { Join-Path $root "src/rtl/sampler/$_" }
}
New-Item -ItemType Directory -Force $out | Out-Null
Push-Location $out
try {
    if (!(Test-Path work)) {
        & "$tools/vlib.exe" work
        if ($LASTEXITCODE) { throw 'Cannot create dense Support library' }
    }
    $defines=@()
    if ($Retained) { $defines+='+define+HQC_SUPPORT2_RETAIN_SLOTS' }
    if ($RepairFlags) { $defines+='+define+HQC_SUPPORT2_RETAIN_FLAGS' }
    if ($Packed) {
        $defines+='+define+HQC_DENSE_LUT6_REDUCE'
        $files+='E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6.v'
    }
    & "$tools/vlog.exe" -sv @defines @files
    if ($LASTEXITCODE) { throw 'Public dense Support compile failed' }
    & "$tools/vsim.exe" -c -quiet "-gCOMPOSE=$([int][bool]$Compose)" "-gRETAINED=$([int][bool]$Retained)" `
        work.tb_hqc51_dense_support_public "+vectors=$vectors" `
        -do 'run -all; quit -f' -l dense.log
    $text=Get-Content dense.log -Raw
    $cycles=if ($Retained) {712} elseif ($Compose) {711} else {630}
    if ($LASTEXITCODE -or $text -notmatch "HQC51 PUBLIC DENSE SUPPORT PASS: 200 sets, 553 words, cycles=$cycles" -or
        $text -notmatch '# Errors: 0, Warnings: 0') { throw 'Public dense Support test failed' }
} finally { Pop-Location }
