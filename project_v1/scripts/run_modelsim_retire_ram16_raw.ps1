$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/retire_ram16_raw_work'
New-Item -ItemType Directory -Force $work | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try{
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vlog.exe -sv -work work E:/vivado/Vivado/2022.2/data/verilog/src/unisims/RAM32X1S.v "$root/src/rtl/core/hqc_retire_ram16_raw.sv" "$root/sim/tb_retire_ram16.sv"
    if($LASTEXITCODE){throw 'RAM screen compilation failed'}
    $log=Join-Path $root 'reports/modelsim/retire_ram16_raw.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_retire_ram16 -do 'run -all; quit -f' -l $log
    $text=Get-Content -Raw $log
    if($LASTEXITCODE -or $text -notmatch '20000 RMW/retire cases PASSED' -or $text -match '\*\* (Error|Fatal):'){throw 'Single-read RAM screen failed'}
}finally{Pop-Location}
