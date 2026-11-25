param([ValidateRange(1,100)][int]$Cases = 100, [switch]$Encaps)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$raw = Join-Path $root 'reports/thesis_v51/kat_ref'
if ((Get-Content (Join-Path $raw 'reference_gate.txt') -Raw) -notmatch '(?m)^STATUS=PASS\r?$') {
    throw 'Run the pinned software/vector gate first'
}
$vectors = (Resolve-Path (Join-Path $raw 'rtl_vectors')).Path -replace '\\','/'
$out = Join-Path $root 'reports/thesis_v51/modelsim_keygen'
New-Item -ItemType Directory -Force $out | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$tools = 'E:/modelsim/win64'
$verilog = 'E:/vivado/Vivado/2022.2/data/verilog/src'
$defines = @('HQC51_KEYGEN','HQC_VIVADO','HQC_L8_WINDOW','HQC_L8_EARLY_GROUP',
             'HQC_SHARED_FUNNEL','HQC_SDP_VECTORS','HQC_VECTOR_PIPELINE',
             'HQC_SAMPLER_BITMAP','HQC_DENSE_SUPPORT','HQC_FOLD_DENSE_ERROR','HQC_S1_PRIME_RESIDUE',
             'HQC_KEM_DIRECT_INDEX','HQC_KEM_SINGLE_INDEX_SCAN','HQC_KEM_INDEX_COMMIT_PIPE',
             'HQC_RESIDENT_PRODUCT','HQC_PACKED_WINDOW_RAM','HQC_PACK_RESULTS',
             'HQC_HOST_WRITE_PIPE','HQC_HOST_TAIL_PIPE','HQC_VECTOR_TAIL_PIPE',
             'HQC_VECTOR_PAGE_LAYOUT') | ForEach-Object { "+define+$_" }
$files = foreach ($line in Get-Content (Join-Path $root 'sim/modelsim_filelist_kem_entropy.f')) {
    if ($line -match '^\.\./\.\./project_v1/src/(.+)$') { Join-Path $root "src/$($Matches[1])" }
}
$extra = @('src/rtl/hash/hqc51_seed_expand.sv','src/rtl/mem/hqc_bram_sdpram.sv',
           'src/rtl/mem/hqc_sdp_clock.sv','src/rtl/mem/hqc_vec128_sdp_phase.sv',
           'src/rtl/mem/hqc_vec128_sdp_bridge.sv','sim/tb_hqc51_keygen.sv','sim/tb_hqc51_encaps.sv') |
           ForEach-Object { Join-Path $root $_ }
Push-Location (Join-Path $root sim)
try {
    $lib = Join-Path $out work
    if (!(Test-Path $lib)) { & "$tools/vlib.exe" $lib }
    & "$tools/vmap.exe" hqc51kg $lib
    if ($LASTEXITCODE) { throw 'vmap failed' }
    & "$tools/vlog.exe" -work hqc51kg "$verilog/glbl.v" "$verilog/unisims/LUT6.v" `
        "$verilog/unisims/LUT6_2.v" "$verilog/unisims/RAM32M.v" "$verilog/unisims/BUFG.v" `
        "$verilog/unisims/MMCME2_BASE.v" "$verilog/unisims/MMCME2_ADV.v"
    if ($LASTEXITCODE) { throw 'UNISIM compile failed' }
    & "$tools/vlog.exe" -sv -work hqc51kg `
        'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
        'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
    if ($LASTEXITCODE) { throw 'XPM compile failed' }
    & "$tools/vlog.exe" -sv -work hqc51kg @defines @files @extra
    if ($LASTEXITCODE) { throw 'HQC v5.1 RTL compile failed' }
    $operation = if ($Encaps) { 'encaps' } else { 'keygen' }
    $log = Join-Path $out "${operation}_$Cases.log"
    & "$tools/vsim.exe" -c -quiet -L hqc51kg "hqc51kg.tb_hqc51_$operation" hqc51kg.glbl `
        "+vectors=$vectors" "+cases=$Cases" -do 'run -all; quit -f' -l $log
    $result = Get-Content $log -Raw
    if ($LASTEXITCODE -or $result -notmatch "HQC51 $operation PASS: cases=$Cases " -or
        $result -match 'Failed to open readmem|\*\* Fatal:' -or $result -notmatch '# Errors: 0,') {
        throw "HQC v5.1 $operation regression failed"
    }
} finally { Pop-Location }
