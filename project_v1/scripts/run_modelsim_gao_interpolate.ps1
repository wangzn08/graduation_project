$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$vectors=Join-Path $root 'reports/wb_anchor_vectors'
$work=Join-Path $root 'sim/gao_interpolate_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $vectors,$work,$reports | Out-Null
$oldDirectory=$env:HQC_WB_EXPORT_DIR; $oldAll=$env:HQC_WB_EXPORT_ALL
try {
    $env:HQC_WB_EXPORT_DIR=$vectors; $env:HQC_WB_EXPORT_ALL=$null
    & (Join-Path $PSScriptRoot 'run_rs_gao_model.ps1') -Online
} finally {$env:HQC_WB_EXPORT_DIR=$oldDirectory; $env:HQC_WB_EXPORT_ALL=$oldAll}
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) {& E:/modelsim/win64/vdel.exe -lib work -all}
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    & E:/modelsim/win64/vlog.exe -sv -work work "$root/src/rtl/core/gf256_mul.sv" `
        "$root/src/rtl/codec/hqc_gao_interpolate.sv" "$root/sim/tb_gao_interpolate.sv"
    if($LASTEXITCODE) {throw 'Gao interpolation compilation failed'}
    $log=Join-Path $reports 'gao_interpolate.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_gao_interpolate -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Gao interpolation simulation failed'}
    $text=Get-Content -Raw $log
    if($text -notmatch 'GAO INTERPOLATION: 128 C-checked frames PASSED' -or $text -notmatch '# Errors: 0,') {
        throw 'Gao interpolation regression incomplete'
    }
} finally {Pop-Location}
