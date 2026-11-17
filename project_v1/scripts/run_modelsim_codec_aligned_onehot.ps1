$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. (Join-Path $PSScriptRoot 'codec_aligned_onehot_sources.ps1')
& (Join-Path $PSScriptRoot 'generate_module_vectors.ps1') -Mode codec -Cases 100
$vectors=Join-Path $root 'reports/wb_anchor_vectors'
$work=Join-Path $root 'sim/codec_aligned_onehot_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $vectors,$work,$reports | Out-Null
$oldDirectory=$env:HQC_WB_EXPORT_DIR; $oldCodec=$env:HQC_WB_CODEC_DIR; $oldAll=$env:HQC_WB_EXPORT_ALL
try {
    $env:HQC_WB_EXPORT_DIR=$vectors; $env:HQC_WB_CODEC_DIR=Join-Path $root 'sim/module_vectors/codec'; $env:HQC_WB_EXPORT_ALL=$null
    & (Join-Path $PSScriptRoot 'run_rs_gao_model.ps1') -Online
} finally { $env:HQC_WB_EXPORT_DIR=$oldDirectory; $env:HQC_WB_CODEC_DIR=$oldCodec; $env:HQC_WB_EXPORT_ALL=$oldAll }
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $sources=@(Get-CodecAlignedOnehotSources $root)
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work +define+HQC_RANK_BUDGET +define+HQC_DIRECT_RECOVERY @sources "$root/sim/tb_codec_aligned.sv"
    if($LASTEXITCODE) {throw 'Table codec compilation failed'}
    $log=Join-Path $reports 'codec_aligned_onehot.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_codec_aligned -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Table codec simulation failed'}
    $result=Get-Content -Raw $log
    if($result -notmatch 'CODEC ALIGNED EXPERIMENT: 100 encode / 100 bounded decode cases PASSED' -or
       $result -notmatch '# Errors: 0,' -or $result -match '\*\* Fatal:') {throw 'Table codec regression incomplete'}
} finally {Pop-Location}
