param([switch]$ConservativeDivision,[switch]$FullCorpus,[switch]$RankBudget,[switch]$DirectRecovery)
$ErrorActionPreference='Stop'
if($DirectRecovery -and $ConservativeDivision) {throw 'Direct recovery has its own fixed division schedule'}
if($DirectRecovery) {$RankBudget=$true}
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$frames=128
if($FullCorpus) {
    $frames=4900
    $vectors=Join-Path $root 'reports/wb_anchor_vectors'
    New-Item -ItemType Directory -Force $vectors | Out-Null
    $previousDirectory=$env:HQC_WB_EXPORT_DIR
    $previousAll=$env:HQC_WB_EXPORT_ALL
    try {
        $env:HQC_WB_EXPORT_DIR=$vectors; $env:HQC_WB_EXPORT_ALL='1'
        & (Join-Path $PSScriptRoot 'run_rs_gao_model.ps1') -Online
    } finally { $env:HQC_WB_EXPORT_DIR=$previousDirectory; $env:HQC_WB_EXPORT_ALL=$previousAll }
} else { & (Join-Path $PSScriptRoot 'run_modelsim_wb_stream.ps1') }
$work=Join-Path $root 'sim/rs_scheduled_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $work | Out-Null
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $sources=@('core/gf256_mul.sv','core/gf256_inv.sv','codec/hqc_wb_anchor.sv',
        'codec/hqc_wb_basis_retire.sv','codec/hqc_wb_basis_ranked.sv','codec/hqc_wb_stream_front.sv','codec/hqc_wb_recover.sv','codec/hqc_wb_direct_recover.sv','codec/hqc_rs_online.sv') |
        ForEach-Object { Join-Path $root "src/rtl/$_" }
    $sources+=@("$root/src/rtl/core/gf256_mul_rom_phase.sv","$root/src/rtl/codec/hqc_rs_romphase.sv")
    $sources+="$root/src/rtl/codec/hqc_wb_recover_romphase.sv"
    $sources+=@('hqc_wb_basis_bramcache','hqc_wb_front_bramcache','hqc_wb_recover_bramcache','hqc_rs_bramphase') | ForEach-Object {Join-Path $root "src/rtl/codec/$_.sv"}
    $sources+=@("$root/src/rtl/core/gf256_mul_rom_prescaled.sv","$root/src/rtl/codec/hqc_wb_recover_balanced.sv","$root/src/rtl/codec/hqc_rs_balanced.sv")
    $sources+=@('hqc_wb_basis_prefetch','hqc_wb_anchor_prefetch','hqc_wb_front_prefetch','hqc_rs_prefetch','hqc_rm_stream8_prefetch') | ForEach-Object {Join-Path $root "src/rtl/codec/$_.sv"}
    $sources+="$root/src/rtl/codec/hqc_rm_sdf8_bram.sv"
    $sources+=@("$root/src/rtl/codec/hqc_recovery_schedule.sv","$root/src/rtl/codec/hqc_wb_recover_scheduled.sv","$root/src/rtl/codec/hqc_rs_scheduled.sv")
    $defines=@()
    if($RankBudget) {$defines=@('+define+HQC_RANK_BUDGET')}
    if($DirectRecovery) {$defines+='+define+HQC_DIRECT_RECOVERY'}
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work @defines @sources "$root/sim/tb_rs_scheduled.sv"
    if($LASTEXITCODE) { throw 'Online RS compilation failed' }
    $log=Join-Path $reports 'rs_scheduled.log'
    if($ConservativeDivision) { $log=$log.Replace('.log','_conservative.log') }
    if($FullCorpus) { $log=$log.Replace('.log','_full.log') }
    if($RankBudget) {$log=$log.Replace('.log','_ranked.log')}
    if($DirectRecovery) {$log=$log.Replace('.log','_direct.log')}
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_rs_scheduled `
        "-gPIPELINED_DIVISION=$([int](!$ConservativeDivision))" "-gFRAME_COUNT=$frames" `
        "-gFIXED_GAP_ALL=$([int][bool]$FullCorpus)" -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) { throw 'Online RS simulation failed' }
    $text=Get-Content -Raw $log
    if($text -notmatch "RS ONLINE: $frames bounded C/Gao-checked frames PASSED" -or
       $text -notmatch '# Errors: 0,') { throw 'Online RS regression incomplete' }
} finally { Pop-Location }
