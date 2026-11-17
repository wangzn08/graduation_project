param([switch]$FullCorpus)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
& (Join-Path $PSScriptRoot 'run_modelsim_gao_eea.ps1') -FullCorpus:$FullCorpus -ExternalArithmetic
$frames=128
if($FullCorpus) {$frames=4900}
$work=Join-Path $root 'sim/gao_recover_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
Push-Location $work
try {
    if(Test-Path work) {& E:/modelsim/win64/vdel.exe -lib work -all}
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work `
        "$root/src/rtl/core/gf256_mul.sv" "$root/src/rtl/core/gf256_inv.sv" `
        "$root/src/rtl/codec/hqc_gao_recover.sv" "$root/sim/tb_gao_recover.sv"
    if($LASTEXITCODE) {throw 'Gao recovery compilation failed'}
    $log=Join-Path $reports 'gao_recover.log'
    if($FullCorpus) {$log=$log.Replace('.log','_full.log')}
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_gao_recover "-gFRAME_COUNT=$frames" -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Gao recovery simulation failed'}
    $text=Get-Content -Raw $log
    if($text -notmatch "GAO RECOVERY: $frames C/Gao bounded cases PASSED" -or $text -notmatch '# Errors: 0,') {throw 'Gao recovery regression incomplete'}
} finally {Pop-Location}
