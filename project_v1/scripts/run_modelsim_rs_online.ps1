$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
& (Join-Path $PSScriptRoot 'run_modelsim_wb_stream.ps1')
$work=Join-Path $root 'sim/rs_online_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work | Out-Null
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $sources=@('core/gf256_mul.sv','core/gf256_inv.sv','codec/hqc_wb_anchor.sv',
        'codec/hqc_wb_basis_retire.sv','codec/hqc_wb_stream_front.sv','codec/hqc_wb_recover.sv','codec/hqc_rs_online.sv') |
        ForEach-Object { Join-Path $root "src/rtl/$_" }
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work @sources "$root/sim/tb_rs_online.sv"
    if($LASTEXITCODE) { throw 'Online RS compilation failed' }
    $log=Join-Path $reports 'rs_online.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_rs_online -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) { throw 'Online RS simulation failed' }
    $text=Get-Content -Raw $log
    if($text -notmatch 'RS ONLINE: 128 bounded C/Gao-checked frames PASSED' -or
       $text -notmatch '# Errors: 0,') { throw 'Online RS regression incomplete' }
} finally { Pop-Location }
