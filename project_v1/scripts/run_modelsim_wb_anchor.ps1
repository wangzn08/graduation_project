$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$vectors=Join-Path $root 'reports/wb_anchor_vectors'
$work=Join-Path $root 'sim/wb_anchor_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $vectors,$work,$reports | Out-Null
$previous=$env:HQC_WB_EXPORT_DIR
try {
    $env:HQC_WB_EXPORT_DIR=$vectors
    & (Join-Path $PSScriptRoot 'run_rs_gao_model.ps1') -Online
} finally { $env:HQC_WB_EXPORT_DIR=$previous }
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work `
        "$root/src/rtl/core/gf256_mul.sv" "$root/src/rtl/codec/hqc_wb_anchor.sv" `
        "$root/sim/tb_wb_anchor.sv"
    if($LASTEXITCODE) { throw 'Anchor compilation failed' }
    $log=Join-Path $reports 'wb_anchor.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_wb_anchor -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) { throw 'Anchor simulation failed' }
    $text=Get-Content -Raw $log
    if($text -notmatch 'WB ANCHOR: 128 C-checked frames / 2048 symbols PASSED' -or
       $text -notmatch '# Errors: 0,') { throw 'Anchor regression incomplete' }
} finally { Pop-Location }
