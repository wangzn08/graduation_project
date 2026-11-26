param([ValidateRange(1,100)][int]$Cases=100, [string]$ReferenceDir, [switch]$PeakPipe,
      [switch]$RootGrid, [switch]$LocalPrefix, [switch]$PeakRank, [switch]$LiveRecovery,
      [switch]$FullCycleGF, [switch]$DrainPrefetch)
$ErrorActionPreference='Stop'
if ($DrainPrefetch -and ($PeakRank -or $LiveRecovery -or $FullCycleGF -or $PeakPipe)) {
    throw 'Isolate basis drain prefetch from the other decoder screens'
}
if ($DrainPrefetch) { $RootGrid=$true }
if ($FullCycleGF) { $PeakRank=$true }
if ($PeakRank -and $LiveRecovery) { throw 'Isolate peak rank from live recovery' }
if ($PeakRank -or $LiveRecovery) { $RootGrid=$true }
$root=Split-Path $PSScriptRoot
if (!$ReferenceDir) { $ReferenceDir=Join-Path $root 'reports/thesis_v51/kat_ref' }
if ((Get-Content (Join-Path $ReferenceDir 'reference_gate.txt') -Raw) -notmatch '(?m)^STATUS=PASS\r?$') {
    throw 'Run the pinned reference gate first'
}
$vectors=(Resolve-Path (Join-Path $ReferenceDir 'rtl_vectors')).Path -replace '\\','/'
$tables=Join-Path $root 'reports/wb_anchor_vectors'
foreach ($name in 'anchor_matrix.mem','point_metadata.mem','anchor_polynomial.mem','output_metadata.mem') {
    if (!(Test-Path (Join-Path $tables $name) -PathType Leaf)) {
        throw "Missing $name. Generate the frozen internal RS tables with run_rs_gao_model.ps1 -Online and HQC_WB_EXPORT_DIR=$tables"
    }
}
$out=Join-Path $root 'reports/thesis_v51/modelsim_decode'
$library='hqc51dec'
if ($PeakPipe) {
    $out=Join-Path $root 'reports/thesis_v51/modelsim_decode_rmpeak'
    $library='hqc51rmpeak'
}
if (($RootGrid -or $LocalPrefix) -and $PeakPipe) { throw 'Isolate recovery/prefix variants from PeakPipe' }
if ($RootGrid -or $LocalPrefix) {
    $tag=if ($DrainPrefetch) { 'root_grid_drain_prefetch' } elseif ($FullCycleGF) { 'root_grid_rank_full_gf' } elseif ($PeakRank) { 'root_grid_peak_rank' } elseif ($LiveRecovery) { 'root_grid_live' } elseif ($RootGrid) { 'root_grid' } else { 'local_prefix' }
    $out=Join-Path $root "reports/thesis_v51/modelsim_decode_$tag"
    $library="hqc51_$tag"
}
New-Item -ItemType Directory -Force $out | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$tools='E:/modelsim/win64'
$models='E:/vivado/Vivado/2022.2/data/verilog/src'
$defines=@('HQC_RANK_BUDGET','HQC_DIRECT_RECOVERY') + @(Get-Content (Join-Path $PSScriptRoot 'kem_qualified_decoder_defines.txt'))
if ($RootGrid -or $LocalPrefix) { $defines+='HQC_DECODE_LOCAL_PREFIX' }
if ($RootGrid) { $defines+='HQC_DECODE_ROOT_GRID' }
if ($PeakRank) { $defines+='HQC_DECODE_RM_PEAK_RANK' }
if ($LiveRecovery) { $defines+='HQC_DECODE_ROOT_GRID_LIVE' }
if ($FullCycleGF) { $defines+='HQC_DECODE_GF_FULL_CYCLE' }
if ($DrainPrefetch) { $defines+='HQC_DECODE_WB_DRAIN_PREFETCH' }
if ($PeakPipe) { $defines+=@(Get-Content (Join-Path $PSScriptRoot 'hqc51_rmpeak_defines.txt')) }
$defines=$defines | ForEach-Object { "+define+$_" }
$files=foreach ($line in Get-Content (Join-Path $root 'sim/modelsim_filelist_kem_entropy.f')) {
    if ($line -match '^\.\./\.\./project_v1/(src/rtl/(codec/.*|core/gf256.*|mem/hqc_rs_coeff_rf)\.sv)$') {
        Join-Path $root ($Matches[1] -replace '/gf256_mul_rom_pair\.sv$','/gf256_mul_decode_bilinear_exp.sv')
    }
}
if ($RootGrid) { $files+=Join-Path $root 'src/rtl/codec/hqc_wb_recover_root_grid.sv' }
$lib=Join-Path $out work
Push-Location (Join-Path $root sim)
try {
    if (!(Test-Path $lib)) { & "$tools/vlib.exe" $lib }
    & "$tools/vmap.exe" $library $lib
    if ($LASTEXITCODE) { throw 'vmap failed' }
    & "$tools/vlog.exe" -work $library "$models/glbl.v" "$models/unisims/RAMB18E1.v"
    if ($LASTEXITCODE) { throw 'RAM model compile failed' }
    & "$tools/vlog.exe" -sv -work $library @defines @files 'tb_hqc51_decode.sv' 'tb_rm_stream8_table.sv'
    if ($LASTEXITCODE) { throw 'Decoder RTL compile failed' }
    $log=Join-Path $out "decode_$Cases.log"
    & "$tools/vsim.exe" -c -quiet -L $library "$library.tb_hqc51_decode" "$library.glbl" `
        "+vectors=$vectors" "+cases=$Cases" -do 'run -all; quit -f' -l $log
    $result=Get-Content $log -Raw
    if ($LASTEXITCODE -or $result -notmatch "HQC51 DECODE PASS: cases=$Cases " -or
        $result -match 'Failed to open readmem|\*\* Fatal:' -or $result -notmatch '# Errors: 0,') {
        throw 'HQC v5.1 decoder regression failed'
    }
    if ($PeakPipe -or $PeakRank) {
        $marker=if ($PeakRank) { '100803 cases PASSED; reset positions=23' } else { '100804 cases PASSED; reset positions=24' }
        $rmLog=Join-Path $out 'rm_peak.log'
        & "$tools/vsim.exe" -c -quiet -L $library "$library.tb_rm_stream8_table" `
            -do 'run -all; quit -f' -l $rmLog
        $rmResult=Get-Content $rmLog -Raw
        if ($LASTEXITCODE -or $rmResult -notmatch '# Errors: 0,' -or
            $rmResult -notmatch $marker -or
            $rmResult -notmatch 'RM PEAK TIES: 4 directed cases PASSED' -or
            $rmResult -notmatch '64 ordered frames including idle gaps PASSED') {
            throw 'RM peak pipeline regression failed'
        }
    }
    if ($FullCycleGF) {
        & "$tools/vlog.exe" -sv -work $library @defines 'tb_gf256_pair_lut_ff.sv'
        if ($LASTEXITCODE) { throw 'GF product test compile failed' }
        $gfLog=Join-Path $out 'gf_full_cycle.log'
        & "$tools/vsim.exe" -c -quiet -L $library "$library.tb_gf256_pair_lut_ff" `
            -do 'run -all; quit -f' -l $gfLog
        $gfResult=Get-Content $gfLog -Raw
        if ($LASTEXITCODE -or $gfResult -notmatch '# Errors: 0,' -or
            $gfResult -notmatch '65536 GF combinational products PASSED') {
            throw 'GF full-cycle product regression failed'
        }
    }
} finally { Pop-Location }
