param(
    [ValidateSet('compact','compact_lut','compact_lut_pair','compact_bilinear','compact_bilinear_ctl','compact_bilinear_anchor','compact_bilinear_joint','compact_shared_rotation','compact_rm_pair_peak','compact_rm_resident','compact_rs_operands','compact_rm_prefix_factored','compact_rm_prefix_packed','compact_shared_prefix_rom','compact_shared_prefix_rom_tdp','compact_shared_prefix_rom_rem','compact_shared_prefix_rom_rem_early','compact_shared_prefix_rom_rem_early_area','compact_shared_prefix_rom_rem_early_pulse','hybrid')][string]$Variant='compact',
    [switch]$SimOnly
)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$list=if($Variant -eq 'hybrid') {'codec_aligned_hybrid_sources.f'} else {'codec_decode_compact_sources.f'}
$defines=@('+define+HQC_RANK_BUDGET','+define+HQC_DIRECT_RECOVERY','+define+HQC_DECODE_ONLY_TEST')
if($Variant -ne 'hybrid') { $defines += '+define+HQC_QUOTIENT_FACTORED' }
$factoredPrefix=$Variant -in 'compact_rm_prefix_factored','compact_rm_prefix_packed'
$packedPrefix=$Variant -eq 'compact_rm_prefix_packed'
$earlyOverlay=$Variant -like 'compact_shared_prefix_rom_rem_early*'
$overlayRemainder=$earlyOverlay -or $Variant -eq 'compact_shared_prefix_rom_rem'
$explicitTdp=$overlayRemainder -or $Variant -eq 'compact_shared_prefix_rom_tdp'
$sharedPrefix=$explicitTdp -or $Variant -eq 'compact_shared_prefix_rom'
$rsOperands=$factoredPrefix -or $sharedPrefix -or $Variant -eq 'compact_rs_operands'
$rmPairPeak=$rsOperands -or $Variant -in 'compact_rm_pair_peak','compact_rm_resident'
$sharedRotation=$rmPairPeak -or $Variant -eq 'compact_shared_rotation'
if($sharedRotation -or $Variant -in 'compact_bilinear_ctl','compact_bilinear_joint') { $defines += '+define+HQC_DECODE_PREFETCH_CONTROL' }
if($sharedRotation -or $Variant -in 'compact_bilinear_anchor','compact_bilinear_joint') { $defines += '+define+HQC_DECODE_ANCHOR_BRAM' }
if($sharedRotation -or $Variant -eq 'compact_bilinear_joint') { $defines += '+define+HQC_DECODE_GF_ENABLE' }
if($sharedRotation) { $defines += '+define+HQC_DECODE_SHARE_ROTATION' }
if($rmPairPeak) { $defines += '+define+HQC_DECODE_RM_PAIR_PEAK' }
if($Variant -eq 'compact_rm_resident') { $defines += '+define+HQC_DECODE_RM_STATIONARY_SOURCE' }
if($rsOperands) { $defines += '+define+HQC_DECODE_RS_OPERAND_SHARE' }
if($packedPrefix) { $defines += '+define+HQC_DECODE_PREFIX_PACKED' }
if($sharedPrefix) { $defines += '+define+HQC_DECODE_SHARE_PREFIX_ROM' }
if($explicitTdp) { $defines += '+define+HQC_DECODE_EXPLICIT_TDP' }
if($overlayRemainder) { $defines += '+define+HQC_DECODE_OVERLAY_REMAINDER' }
if($earlyOverlay) { $defines += '+define+HQC_DECODE_OVERLAY_EARLY_READ' }
if($Variant -eq 'compact_shared_prefix_rom_rem_early_pulse') { $defines += '+define+HQC_DECODE_MAC_PULSE' }
$sources=@(foreach($entry in Get-Content (Join-Path $PSScriptRoot $list)) {
    if($Variant -like 'compact_lut*' -and $entry -eq 'core/gf256_mul_rom_pair.sv') { $entry='core/gf256_mul_pair_lut_ff.sv' }
    if(($Variant -like 'compact_bilinear*' -or $sharedRotation) -and $entry -eq 'core/gf256_mul_rom_pair.sv') { $entry='core/gf256_mul_decode_bilinear_exp.sv' }
    if($Variant -eq 'compact_lut_pair' -and $entry -eq 'codec/hqc_rm_prefix_rom8_compact.sv') { $entry='codec/hqc_rm_prefix_pair8_decode_exp.sv' }
    if($factoredPrefix -and $entry -eq 'codec/hqc_rm_prefix_rom8_compact.sv') { $entry='codec/hqc_rm_prefix_factored_decode_exp.sv' }
    Join-Path $root "src/rtl/$entry"
})
$sources+=Join-Path $root 'src/rtl/codec/hqc_decode_only.sv'
if($packedPrefix) {
    $unisim='E:/vivado/Vivado/2022.2/data/verilog/src/unisims'
    $sources=@("$unisim/LUT6.v","$unisim/LUT6_2.v")+$sources
}
$simTop=@('work.tb_codec_aligned')
if($explicitTdp) {
    $vendor='E:/vivado/Vivado/2022.2/data/verilog/src'
    $sources=@("$vendor/unisims/RAMB18E1.v","$vendor/glbl.v")+$sources
    $simTop+=@('work.glbl','-gROC_WIDTH=0')
}
$out=Join-Path $root "reports/codec_decode_${Variant}_v1"
$work=Join-Path $root "sim/decode_only_${Variant}_work"
$tb=Join-Path $root 'sim/tb_codec_aligned.sv'
$rom=Join-Path $root 'reports/wb_anchor_vectors'
$inputs=@($sources)+@($tb,$PSCommandPath,(Join-Path $PSScriptRoot $list),
    (Join-Path $PSScriptRoot 'synth_codec_decode_only.tcl'))
$inputs+=@(Get-ChildItem $rom -File -Filter '*.mem' | Where-Object Name -in @(
    'anchor_matrix.mem','point_metadata.mem','anchor_polynomial.mem','output_metadata.mem',
    'codec_bounded_message.mem','codec_bounded_status.mem','codec_raw_c_message.mem') | ForEach-Object FullName)
$fixtures=@(Get-ChildItem (Join-Path $root 'sim/module_vectors/codec') -File -Filter '*_codec_received.mem')
if($fixtures.Count -ne 100 -or $inputs.Count -ne ($sources.Count+11)) {
    throw 'Missing frozen codec vectors or ROMs; generate with run_modelsim_codec_aligned.ps1 first'
}
$inputs+=@($fixtures.FullName)
New-Item -ItemType Directory -Force $out,$work | Out-Null
Get-FileHash -LiteralPath $inputs | Select-Object Path,Hash | Export-Csv (Join-Path $out inputs_sha256.csv) -NoTypeInformation
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'; $env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
Push-Location $work
try {
    if(!(Test-Path work)) { & E:/modelsim/win64/vlib.exe work; if($LASTEXITCODE) { throw 'vlib failed' } }
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work @defines @sources $tb
    if($LASTEXITCODE) { throw 'Decode-only compilation failed' }
    $log=Join-Path $out 'modelsim.log'
    & E:/modelsim/win64/vsim.exe -c -quiet @simTop -do 'run -all; quit -f' -l $log
    if($LASTEXITCODE) { throw 'Decode-only simulation failed' }
    $result=Get-Content -Raw $log
    if($result -notmatch 'DECODE ONLY: 100 bounded decode cases PASSED' -or
        $result -notmatch '# Errors: 0,' -or $result -match '\*\* Fatal:') {
        throw 'Incomplete decode-only regression'
    }
} finally { Pop-Location }
if(!$SimOnly) {
    & E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source (Join-Path $PSScriptRoot 'synth_codec_decode_only.tcl') `
        -log (Join-Path $out 'implementation.log') -journal (Join-Path $out 'implementation.jou') -tclargs $Variant
    if($LASTEXITCODE) { throw 'Decode-only implementation failed' }
}
foreach($record in Import-Csv (Join-Path $out inputs_sha256.csv)) {
    if((Get-FileHash -LiteralPath $record.Path).Hash -ne $record.Hash) { throw "Input drift: $($record.Path)" }
}
$separateReceipts=@('reports_sha256.csv','overlay_boundary_sha256.csv','rm_overlay_boundary.log','rs_overlay_boundary.log')
Get-ChildItem $out -File | Where-Object { $_.Name -notin $separateReceipts } | Get-FileHash |
    Select-Object Path,Hash | Export-Csv (Join-Path $out reports_sha256.csv) -NoTypeInformation
