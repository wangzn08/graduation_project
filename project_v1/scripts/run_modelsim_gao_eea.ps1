param([switch]$FullCorpus,[switch]$ExternalArithmetic)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$frames=128
if($FullCorpus) {
    $frames=4900
    $oldDirectory=$env:HQC_WB_EXPORT_DIR; $oldAll=$env:HQC_WB_EXPORT_ALL
    try {
        $env:HQC_WB_EXPORT_DIR=Join-Path $root 'reports/wb_anchor_vectors'; $env:HQC_WB_EXPORT_ALL='1'
        & (Join-Path $PSScriptRoot 'run_rs_gao_model.ps1') -Online
    } finally {$env:HQC_WB_EXPORT_DIR=$oldDirectory; $env:HQC_WB_EXPORT_ALL=$oldAll}
} else {& (Join-Path $PSScriptRoot 'run_modelsim_gao_interpolate.ps1')}
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$work=Join-Path $root 'sim/gao_eea_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
Push-Location $work
try {
    if(Test-Path work) {& E:/modelsim/win64/vdel.exe -lib work -all}
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work `
        "$root/src/rtl/core/gf256_mul.sv" "$root/src/rtl/core/gf256_inv.sv" `
        "$root/src/rtl/codec/hqc_gao_eea.sv" "$root/sim/tb_gao_eea.sv"
    if($LASTEXITCODE) {throw 'Gao EEA compilation failed'}
    $log=Join-Path $reports 'gao_eea.log'
    if($FullCorpus) {$log=$log.Replace('.log','_full.log')}
    if($ExternalArithmetic) {$log=$log.Replace('.log','_external.log')}
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_gao_eea "-gFRAME_COUNT=$frames" `
        "-gEXTERNAL_ARITH=$([int][bool]$ExternalArithmetic)" -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Gao EEA simulation failed'}
    $text=Get-Content -Raw $log
    if($text -notmatch "GAO EEA: $frames C-checked rows PASSED" -or $text -notmatch '# Errors: 0,') {throw 'Gao EEA regression incomplete'}
} finally {Pop-Location}
