$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/retire_ram16_packed_work'
New-Item -ItemType Directory -Force $work | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vlog.exe -sv -work work E:/vivado/Vivado/2022.2/data/verilog/src/unisims/RAM32M.v "$root/src/rtl/core/hqc_retire_ram16_packed.sv" "$root/sim/tb_retire_ram16_packed.sv"
    if($LASTEXITCODE){throw 'Packed RAM compile failed'}
    $log=Join-Path $root 'reports/modelsim/retire_ram16_packed.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_retire_ram16_packed -do 'run -all; quit -f' -l $log
    $text=Get-Content $log -Raw
    if($LASTEXITCODE -or $text -notmatch '20000 RMW/retire cases PASSED' -or $text -match '\*\* (Error|Fatal):'){throw 'Packed RAM screen failed'}
} finally {Pop-Location}
