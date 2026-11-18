$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/gf_pair_lut_ff_work'
New-Item -ItemType Directory -Force $work | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vlog.exe -sv -work work "$root/src/rtl/core/gf256_mul.sv" "$root/src/rtl/core/gf256_mul_pair_lut_ff.sv" "$root/sim/tb_gf256_pair_lut_ff.sv"
    if($LASTEXITCODE){throw 'GF compile failed'}
    $log=Join-Path $root 'reports/modelsim/gf_pair_lut_ff.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_gf256_pair_lut_ff -do 'run -all; quit -f' -l $log
    $text=Get-Content -Raw $log
    if($LASTEXITCODE -or $text -notmatch '65536 GF falling-edge products PASSED' -or $text -match '\*\* (Error|Fatal):'){throw 'GF exhaustive test failed'}
} finally {Pop-Location}
