param([switch]$Stress)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. (Join-Path $PSScriptRoot 'codec_aligned_hybrid_sources.ps1')
$vectors=Join-Path $root 'reports/wb_anchor_vectors'
$work=Join-Path $root 'sim/rs_aligned_hybrid_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $vectors,$work,$reports | Out-Null
$oldDirectory=$env:HQC_WB_EXPORT_DIR; $oldAll=$env:HQC_WB_EXPORT_ALL; $oldCodec=$env:HQC_WB_CODEC_DIR
try {
    $env:HQC_WB_EXPORT_DIR=$vectors; $env:HQC_WB_CODEC_DIR=$null
    $env:HQC_WB_EXPORT_ALL=if($Stress) {$null} else {'1'}
    & (Join-Path $PSScriptRoot 'run_rs_gao_model.ps1') -Online
} finally { $env:HQC_WB_EXPORT_DIR=$oldDirectory; $env:HQC_WB_EXPORT_ALL=$oldAll; $env:HQC_WB_CODEC_DIR=$oldCodec }
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $sources=@(Get-CodecAlignedHybridSources $root)
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work +define+HQC_RANK_BUDGET +define+HQC_DIRECT_RECOVERY @sources "$root/sim/tb_rs_aligned.sv"
    if($LASTEXITCODE) {throw 'Final RS compilation failed'}
    $count=if($Stress) {128} else {4900}
    $gap=if($Stress) {0} else {1}
    $log=Join-Path $reports $(if($Stress) {'rs_aligned_hybrid_stress.log'} else {'rs_aligned_hybrid_full.log'})
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_rs_aligned "-gFRAME_COUNT=$count" "-gFIXED_GAP_ALL=$gap" -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Final RS simulation failed'}
    $result=Get-Content -Raw $log
    if($result -notmatch "RS ONLINE: $count bounded C/Gao-checked frames PASSED" -or
       $result -notmatch '# Errors: 0,' -or $result -match '\*\* Fatal:') {throw 'Final RS regression incomplete'}
    if(!$Stress -and ($result -notmatch 'N=151900 F=78400 R=73500 PASSED' -or
        $result -notmatch 'RS DIRECT DEGREE COVERAGE: ffff')) {throw 'Final RS intermediate coverage incomplete'}
} finally {Pop-Location}
