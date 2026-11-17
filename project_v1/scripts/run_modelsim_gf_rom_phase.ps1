$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$work=Join-Path $root 'sim/gf_rom_phase_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    & E:/modelsim/win64/vlog.exe -sv -work work "$root/src/rtl/core/gf256_mul_rom_phase.sv" "$root/sim/tb_gf_rom_phase.sv"
    if($LASTEXITCODE) {throw 'Phase ROM GF compilation failed'}
    $log=Join-Path $reports 'gf_rom_phase.log'
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_gf_rom_phase -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Phase ROM GF simulation failed'}
    $result=Get-Content -Raw $log
    if($result -notmatch 'GF ROM PHASE: 65536 products PASSED' -or $result -notmatch '# Errors: 0,') {throw 'Phase ROM GF regression incomplete'}
} finally {Pop-Location}
