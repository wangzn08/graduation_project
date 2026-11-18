$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/quad_ready_work'
New-Item -ItemType Directory -Force $work | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$v='E:/vivado/Vivado/2022.2/data/verilog/src'
Push-Location $work
try {
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vlog.exe -work work "$v/unisims/BUFG.v" "$v/unisims/MMCME2_BASE.v" "$v/unisims/MMCME2_ADV.v" "$v/glbl.v"
    if($LASTEXITCODE){throw 'Clock primitive compile failed'}
    & E:/modelsim/win64/vlog.exe -sv -work work "$root/src/rtl/mem/hqc_sdp_clock_quad_ready.sv" "$root/sim/tb_quad_ready.sv"
    if($LASTEXITCODE){throw 'Readiness test compile failed'}
    $log=Join-Path $root 'reports/modelsim/quad_ready.log'
    & E:/modelsim/win64/vsim.exe -c -quiet -L work work.tb_quad_ready work.glbl -do 'run -all; quit -f' -l $log
    $text=Get-Content -Raw $log
    if($LASTEXITCODE -or $text -notmatch '32 asynchronous quad readiness restarts PASSED' -or $text -match '\*\* (Error|Fatal):'){throw 'Quad readiness test failed'}
} finally {Pop-Location}
