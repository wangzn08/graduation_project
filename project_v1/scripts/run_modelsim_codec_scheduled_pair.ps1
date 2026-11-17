param([switch]$ConservativeDivision,[switch]$RankBudget,[switch]$GaoControl,[switch]$DirectRecovery,[switch]$PairCarry)
$ErrorActionPreference='Stop'
if($GaoControl -and ($RankBudget -or $ConservativeDivision -or $DirectRecovery)) {throw 'Gao control cannot select online-kernel options'}
if($DirectRecovery -and $ConservativeDivision) {throw 'Direct recovery has its own fixed division schedule'}
if($DirectRecovery) {$RankBudget=$true}
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
& (Join-Path $PSScriptRoot 'generate_module_vectors.ps1') -Mode codec -Cases 100
$vectors=Join-Path $root 'reports/wb_anchor_vectors'
$work=Join-Path $root 'sim/codec_scheduled_pair_work'
$reports=Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force $vectors,$work,$reports | Out-Null
$oldDirectory=$env:HQC_WB_EXPORT_DIR; $oldCodec=$env:HQC_WB_CODEC_DIR; $oldAll=$env:HQC_WB_EXPORT_ALL
try {
    $env:HQC_WB_EXPORT_DIR=$vectors; $env:HQC_WB_CODEC_DIR=Join-Path $root 'sim/module_vectors/codec'
    $env:HQC_WB_EXPORT_ALL=$null
    & (Join-Path $PSScriptRoot 'run_rs_gao_model.ps1') -Online
} finally { $env:HQC_WB_EXPORT_DIR=$oldDirectory; $env:HQC_WB_CODEC_DIR=$oldCodec; $env:HQC_WB_EXPORT_ALL=$oldAll }
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(Test-Path work) { & E:/modelsim/win64/vdel.exe -lib work -all }
    & E:/modelsim/win64/vlib.exe work
    & E:/modelsim/win64/vmap.exe work work
    $sources=@('core/gf256_mul.sv','core/gf256_inv.sv',
        'codec/hqc_rm_stream8.sv','codec/hqc_codec_encode_only.sv','codec/hqc_wb_anchor.sv',
        'codec/hqc_wb_basis_retire.sv','codec/hqc_wb_basis_ranked.sv','codec/hqc_wb_stream_front.sv','codec/hqc_wb_recover.sv','codec/hqc_wb_direct_recover.sv',
        'codec/hqc_rs_online.sv','codec/hqc_gao_interpolate.sv','codec/hqc_gao_eea.sv',
        'codec/hqc_gao_recover.sv','codec/hqc_rs_gao.sv','codec/hqc_codec_scheduled_pair.sv') | ForEach-Object { Join-Path $root "src/rtl/$_" }
    $sources+=@("$root/src/rtl/codec/hqc_rm_paircarry.sv","$root/src/rtl/codec/hqc_addsub9.sv")
    $sources+="$root/src/rtl/codec/hqc_rm_stream8_prefill.sv"
    $sources+=@("$root/src/rtl/core/gf256_mul_rom_phase.sv","$root/src/rtl/codec/hqc_rs_romphase.sv")
    $sources+="$root/src/rtl/codec/hqc_wb_recover_romphase.sv"
    $sources+=@("$root/src/rtl/codec/hqc_rm_stream8_compact.sv","$root/src/rtl/codec/hqc_rm_sdf8_bram.sv")
    $sources+=@('hqc_wb_basis_bramcache','hqc_wb_front_bramcache','hqc_wb_recover_bramcache','hqc_rs_bramphase') | ForEach-Object {Join-Path $root "src/rtl/codec/$_.sv"}
    $sources+=@("$root/src/rtl/core/gf256_mul_rom_prescaled.sv","$root/src/rtl/codec/hqc_wb_recover_balanced.sv","$root/src/rtl/codec/hqc_rs_balanced.sv")
    $sources+=@('hqc_wb_basis_prefetch','hqc_wb_anchor_prefetch','hqc_wb_front_prefetch','hqc_rs_prefetch','hqc_rm_stream8_prefetch') | ForEach-Object {Join-Path $root "src/rtl/codec/$_.sv"}
    $sources+="$root/src/rtl/codec/hqc_rm_sdf8_bram.sv"
    $sources+=@("$root/src/rtl/codec/hqc_rm_sdf8_registered.sv","$root/src/rtl/codec/hqc_rm_stream8_registered.sv")
    $sources+=@("$root/src/rtl/codec/hqc_recovery_schedule.sv","$root/src/rtl/codec/hqc_wb_recover_scheduled.sv","$root/src/rtl/codec/hqc_rs_scheduled.sv")
    $sources+=@("$root/src/rtl/core/gf256_mul_rom_pair.sv","$root/src/rtl/codec/hqc_wb_basis_scheduled.sv","$root/src/rtl/codec/hqc_wb_front_scheduled.sv","$root/src/rtl/codec/hqc_rs_scheduled_pair.sv")
    $defines=@()
    if($RankBudget) {$defines=@('+define+HQC_RANK_BUDGET')}
    if($GaoControl) {$defines=@('+define+HQC_GAO_CONTROL')}
    if($DirectRecovery) {$defines+='+define+HQC_DIRECT_RECOVERY'}
    if($PairCarry) {$defines+='+define+HQC_RM_PAIRCARRY'}
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work @defines @sources "$root/sim/tb_codec_scheduled_pair.sv"
    if($LASTEXITCODE) { throw 'Online codec compilation failed' }
    $log=Join-Path $reports 'codec_scheduled_pair.log'
    if($ConservativeDivision) {$log=$log.Replace('.log','_conservative.log')}
    if($RankBudget) {$log=$log.Replace('.log','_ranked.log')}
    if($GaoControl) {$log=Join-Path $reports 'codec_scheduled_pair_gao.log'}
    if($DirectRecovery) {$log=$log.Replace('.log','_direct.log')}
    if($PairCarry) {$log=$log.Replace('.log','_paircarry.log')}
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_codec_scheduled_pair `
        "-gPIPELINED_DIVISION=$([int](!$ConservativeDivision))" -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) { throw 'Online codec simulation failed' }
    $text=Get-Content -Raw $log
    $banner='CODEC ONLINE EXPERIMENT'
    if($GaoControl) {$banner='CODEC GAO CONTROL'}
    if($text -notmatch "${banner}: 100 encode / 100 bounded decode cases PASSED" -or
       $text -notmatch '# Errors: 0,') { throw 'Online codec regression incomplete' }
} finally { Pop-Location }
