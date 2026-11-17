$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/addsub9_work'
$reports=Join-Path $root 'reports/modelsim'
$unisim='E:/vivado/Vivado/2022.2/data/verilog/src/unisims'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    & E:/modelsim/win64/vlog.exe -sv +define+SYNTHESIS+XIL_XECLIB -work work "$unisim/CARRY4.v" "$unisim/LUT6_2.v" "$root/src/rtl/codec/hqc_addsub9.sv" "$root/sim/tb_addsub9.sv"
    if($LASTEXITCODE) {throw 'Carry-pair UNISIM compilation failed'}
    $log=Join-Path $reports 'addsub9_unisim.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_addsub9 -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Carry-pair UNISIM simulation failed'}
    $result=Get-Content -Raw $log
    if($result -notmatch 'ADDSUB9 UNISIM: 262144 operand pairs PASSED' -or
       $result -notmatch '# Errors: 0,') {throw 'Carry-pair UNISIM regression incomplete'}
} finally {Pop-Location}
