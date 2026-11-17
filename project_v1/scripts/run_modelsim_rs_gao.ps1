param([switch]$FullCorpus)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
& (Join-Path $PSScriptRoot 'run_modelsim_gao_recover.ps1') -FullCorpus:$FullCorpus
$frames=128
if($FullCorpus) {$frames=4900}
$work=Join-Path $root 'sim/rs_gao_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work,$reports | Out-Null
Push-Location $work
try {
    if(Test-Path work) {& E:/modelsim/win64/vdel.exe -lib work -all}
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $sources=@('core/gf256_mul.sv','core/gf256_inv.sv','codec/hqc_gao_interpolate.sv',
        'codec/hqc_gao_eea.sv','codec/hqc_gao_recover.sv','codec/hqc_rs_gao.sv') |
        ForEach-Object {Join-Path $root "src/rtl/$_"}
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work +define+HQC_GAO_CONTROL @sources "$root/sim/tb_rs_online.sv"
    if($LASTEXITCODE) {throw 'Complete Gao RS compilation failed'}
    $log=Join-Path $reports 'rs_gao.log'
    if($FullCorpus) {$log=$log.Replace('.log','_full.log')}
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_rs_online "-gFRAME_COUNT=$frames" `
        "-gFIXED_GAP_ALL=$([int][bool]$FullCorpus)" -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) {throw 'Complete Gao RS simulation failed'}
    $text=Get-Content -Raw $log
    if($text -notmatch "RS GAO: $frames bounded C/Gao-checked frames PASSED" -or $text -notmatch '# Errors: 0,') {throw 'Complete Gao RS regression incomplete'}
} finally {Pop-Location}
