$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/vec128_quad_registered_work'
New-Item -ItemType Directory -Force $work | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$v='E:/vivado/Vivado/2022.2/data/verilog/src'
Push-Location $work
try {
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vlog.exe -sv -work work 'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' 'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
    if($LASTEXITCODE){throw 'XPM compile failed'}
    & E:/modelsim/win64/vlog.exe -work work "$v/unisims/BUFG.v" "$v/unisims/MMCME2_BASE.v" "$v/unisims/MMCME2_ADV.v" "$v/glbl.v"
    if($LASTEXITCODE){throw 'Clock compile failed'}
    & E:/modelsim/win64/vlog.exe -sv -work work "$root/src/rtl/mem/hqc_sdp_clock_quad.sv" "$root/src/rtl/mem/hqc_vec128_sdp_quad_registered.sv" "$root/sim/tb_vec128_quad.sv"
    if($LASTEXITCODE){throw 'Quad memory compile failed'}
    $log=Join-Path $root 'reports/modelsim/vec128_quad_registered.log'
    & E:/modelsim/win64/vsim.exe -c -quiet -L work work.tb_vec128_quad work.glbl -do 'run -all; quit -f' -l $log
    $text=Get-Content -Raw $log
    if($LASTEXITCODE -or $text -notmatch '20000 continuous requests PASSED' -or $text -match '\*\* (Error|Fatal):'){throw 'Quad memory screen failed'}
} finally {Pop-Location}
