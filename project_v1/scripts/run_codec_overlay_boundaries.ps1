param(
    [ValidateSet('compact_shared_prefix_rom','compact_shared_prefix_rom_tdp','compact_shared_prefix_rom_rem','compact_shared_prefix_rom_rem_early','compact_shared_prefix_rom_rem_early_area','compact_shared_prefix_rom_rem_early_pulse')]
    [string]$Variant='compact_shared_prefix_rom'
)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$out=Join-Path $root "reports/codec_decode_${Variant}_v1"
$work=Join-Path $root "sim/decode_only_${Variant}_work"
$simGlobals=@()
if($Variant -ne 'compact_shared_prefix_rom'){ $simGlobals=@('work.glbl','-gROC_WIDTH=0') }
$inputsFile=Join-Path $out 'inputs_sha256.csv'
$inputs=@(Import-Csv -LiteralPath $inputsFile)
if(!$inputs.Count) {throw 'Build and simulate compact_shared_prefix_rom first'}
foreach($inputRecord in $inputs) {
    if((Get-FileHash -LiteralPath $inputRecord.Path).Hash -ne $inputRecord.Hash) {
        throw "RTL build input drift: $($inputRecord.Path)"
    }
}
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$defines=@('+define+HQC_DECODE_PREFIX_OVERLAY_TEST','+define+HQC_DECODE_RM_PAIR_PEAK','+define+HQC_DIRECT_RECOVERY')
if($Variant -like 'compact_shared_prefix_rom_rem*'){ $defines+='+define+HQC_DECODE_OVERLAY_REMAINDER' }
if($Variant -like 'compact_shared_prefix_rom_rem_early*'){ $defines+='+define+HQC_DECODE_OVERLAY_EARLY_READ' }
$tbRm=Join-Path $root 'sim/tb_rm_stream8_table.sv'
$tbRs=Join-Path $root 'sim/tb_rs_aligned.sv'
$logRm=Join-Path $out 'rm_overlay_boundary.log'
$logRs=Join-Path $out 'rs_overlay_boundary.log'
function Check-Simulation($Log,$Expected) {
    $s=Get-Content -LiteralPath $Log -Raw
    if($s -notmatch '(?m)^# Errors: 0,' -or $s -match '\*\* Fatal:') {throw "Simulation failed: $Log"}
    foreach($line in $Expected) {
        if(!$s.Contains($line)) {throw "Missing result '$line' in $Log"}
    }
}
Push-Location $work
try {
    & E:/modelsim/win64/vlog.exe -sv -svinputport=compat -work work @defines $tbRm $tbRs
    if($LASTEXITCODE) {throw 'Overlay boundary compilation failed'}
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_rm_stream8_table @simGlobals -do 'run -all; quit -f' -l $logRm
    if($LASTEXITCODE) {throw 'RM overlay simulation failed'}
    Check-Simulation $logRm @('37249 exact pairs PASSED','100799 cases PASSED; reset positions=23',
        '64 ordered frames including idle gaps PASSED')
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_rs_aligned @simGlobals -gFRAME_COUNT=128 -gFIXED_GAP_ALL=0 -do 'run -all; quit -f' -l $logRs
    if($LASTEXITCODE) {throw 'RS overlay simulation failed'}
    Check-Simulation $logRs @('128 bounded C/Gao-checked frames PASSED','N=3968 F=2048 R=1920 PASSED',
        'DEGREE COVERAGE: ffff')
} finally {Pop-Location}
$receipt=@($PSCommandPath,$inputsFile,$tbRm,$tbRs,$logRm,$logRs)
foreach($name in 'input_symbols.mem','expected_message.mem','expected_status.mem','expected_direct_n.mem',
    'expected_direct_f.mem','expected_direct_r.mem') {
    $receipt+=Join-Path $root "reports/wb_anchor_vectors/$name"
}
Get-FileHash -LiteralPath $receipt | Select-Object Path,Hash |
    Export-Csv (Join-Path $out 'overlay_boundary_sha256.csv') -NoTypeInformation
'OVERLAY_BOUNDARIES=PASS'
