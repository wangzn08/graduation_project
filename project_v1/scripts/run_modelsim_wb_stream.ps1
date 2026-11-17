$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
# Also regenerates/validates all C constants and the selected basis vectors.
& (Join-Path $PSScriptRoot 'run_modelsim_wb_anchor.ps1')
$work=Join-Path $root 'sim/wb_stream_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work | Out-Null
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work `
        "$root/src/rtl/core/gf256_mul.sv" "$root/src/rtl/core/gf256_inv.sv" `
        "$root/src/rtl/codec/hqc_wb_anchor.sv" "$root/src/rtl/codec/hqc_wb_basis_retire.sv" `
        "$root/src/rtl/codec/hqc_wb_stream_front.sv" "$root/sim/tb_wb_stream_front.sv"
    if($LASTEXITCODE) { throw 'Stream frontend compilation failed' }
    $log=Join-Path $reports 'wb_stream_front.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_wb_stream_front -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) { throw 'Stream frontend simulation failed' }
    $text=Get-Content -Raw $log
    if($text -notmatch 'WB STREAM FRONT: 128 C-checked frames PASSED' -or
       $text -notmatch '# Errors: 0,') { throw 'Stream frontend regression incomplete' }
} finally { Pop-Location }
