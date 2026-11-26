param([switch]$FastRead,[switch]$StreamRetire,[switch]$SinglePrefetch)
$ErrorActionPreference='Stop'
if ($SinglePrefetch) { $StreamRetire=$true }
if ($FastRead -and $StreamRetire) { throw 'Select one retirement architecture' }
$root=Split-Path $PSScriptRoot
$reports=Join-Path $root 'reports/thesis_v51'
$receipt=Get-Content (Join-Path $reports 'kat_ref/reference_gate.txt') -Raw
if ($receipt -notmatch '(?m)^UPSTREAM_REVISION=06567ccbad10580d78dd7863b15d23f41076d57f\r?$' -or
    $receipt -notmatch '(?m)^STATUS=PASS\r?$') { throw 'Run the pinned C gate first' }
$vectors=(Resolve-Path (Join-Path $reports 'kat_ref/rtl_vectors')).Path -replace '\\','/'
$tag=if ($SinglePrefetch) { 'modelsim_support2_public_single' } elseif ($StreamRetire) { 'modelsim_support2_public_stream' } elseif ($FastRead) { 'modelsim_support2_public_fast' } else { 'modelsim_support2_public' }
$out=Join-Path $reports $tag
$tools='E:/modelsim/win64'
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$files=@('src/rtl/sampler/hqc_fast_range_const.sv','src/rtl/sampler/hqc_support2_public_scan.sv',
         'sim/tb_hqc51_support2_public_scan.sv') | ForEach-Object { Join-Path $root $_ }
New-Item -ItemType Directory -Force $out | Out-Null
Push-Location $out
try {
    if (!(Test-Path work)) {
        & "$tools/vlib.exe" work
        if ($LASTEXITCODE) { throw 'Cannot create public Support2 library' }
    }
    & "$tools/vlog.exe" -sv '+define+HQC_RANGE_CSA' @files
    if ($LASTEXITCODE) { throw 'Public Support2 compile failed' }
    & "$tools/vsim.exe" -c -quiet "-gFAST_READ=$([int][bool]$FastRead)" "-gSTREAM_RETIRE=$([int][bool]$StreamRetire)" `
        "-gSINGLE_PREFETCH=$([int][bool]$SinglePrefetch)" work.tb_hqc51_support2_public_scan "+vectors=$vectors" `
        -do 'run -all; quit -f' -l support2.log
    $text=Get-Content support2.log -Raw
    $cycles=if($StreamRetire){157}elseif($FastRead){231}else{307}
    if ($LASTEXITCODE -or $text -notmatch "HQC51 PUBLIC SUPPORT2 PASS: 300 pinned \+ 3 directed sets, cycles=$cycles" -or
        $text -notmatch 'HQC51 PUBLIC SUPPORT2 TRACE PASS:' -or
        $text -notmatch '# Errors: 0, Warnings: 0') { throw 'Public Support2 test failed' }
} finally { Pop-Location }
