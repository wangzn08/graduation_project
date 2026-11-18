$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/funnel_fold2_balanced_work'
New-Item -ItemType Directory -Force $work | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$v='E:/vivado/Vivado/2022.2/data/verilog/src'
Push-Location $work
try {
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vlog.exe -work work "$v/unisims/BUFG.v" "$v/unisims/MMCME2_BASE.v" "$v/unisims/MMCME2_ADV.v" "$v/glbl.v"
    if($LASTEXITCODE){throw 'Funnel clock compile failed'}
    & E:/modelsim/win64/vlog.exe -sv -work work "$root/src/rtl/mem/hqc_funnel_clock_balanced.sv" "$root/src/rtl/core/hqc_funnel8_fold2_piped.sv" "$root/sim/hqc_funnel8_parallel_ff.sv" "$root/sim/tb_funnel8_compare.sv"
    if($LASTEXITCODE){throw 'Fold2 compile failed'}
    $log=Join-Path $root 'reports/modelsim/funnel_fold2_balanced.log'
    & E:/modelsim/win64/vsim.exe -c -quiet -L work work.tb_funnel8_fold2 work.glbl -do 'run -all; quit -f' -l $log
    $text=Get-Content -Raw $log
    if($LASTEXITCODE -or $text -notmatch 'FOLD2 10400 core beats / 8 restarts PASSED' -or $text -notmatch '# Errors: 0,'){throw 'Fold2 simulation failed'}
} finally {Pop-Location}
