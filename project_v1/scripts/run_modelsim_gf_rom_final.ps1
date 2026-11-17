$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/gf_rom_final_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $sources=@('gf256_inv','gf256_mul_rom_phase','gf256_mul_rom_prescaled','gf256_mul_rom_pair') | ForEach-Object {Join-Path $root "src/rtl/core/$_.sv"}
    & E:/modelsim/win64/vlog.exe -sv -work work @sources "$root/sim/tb_gf_rom_final.sv"
    if($LASTEXITCODE) {throw 'Final GF ROM compilation failed'}
    $log=Join-Path $reports 'gf_rom_final.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_gf_rom_final -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Final GF ROM simulation failed'}
    $result=Get-Content -Raw $log
    if($result -notmatch '65536 products x 3 variants and 256 inverses PASSED' -or $result -notmatch '# Errors: 0,') {throw 'Final GF ROM regression incomplete'}
} finally {Pop-Location}
