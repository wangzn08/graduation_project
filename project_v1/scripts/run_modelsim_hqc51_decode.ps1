param([ValidateRange(1,100)][int]$Cases=100, [string]$ReferenceDir)
$ErrorActionPreference='Stop'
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
New-Item -ItemType Directory -Force $out | Out-Null
$env:LM_LICENSE_FILE='E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE=$env:LM_LICENSE_FILE
$tools='E:/modelsim/win64'
$models='E:/vivado/Vivado/2022.2/data/verilog/src'
$defines=@('HQC_RANK_BUDGET','HQC_DIRECT_RECOVERY') + @(Get-Content (Join-Path $PSScriptRoot 'kem_qualified_decoder_defines.txt'))
$defines=$defines | ForEach-Object { "+define+$_" }
$files=foreach ($line in Get-Content (Join-Path $root 'sim/modelsim_filelist_kem_entropy.f')) {
    if ($line -match '^\.\./\.\./project_v1/(src/rtl/(codec/.*|core/gf256.*|mem/hqc_rs_coeff_rf)\.sv)$') {
        Join-Path $root ($Matches[1] -replace '/gf256_mul_rom_pair\.sv$','/gf256_mul_decode_bilinear_exp.sv')
    }
}
$lib=Join-Path $out work
Push-Location (Join-Path $root sim)
try {
    if (!(Test-Path $lib)) { & "$tools/vlib.exe" $lib }
    & "$tools/vmap.exe" hqc51dec $lib
    if ($LASTEXITCODE) { throw 'vmap failed' }
    & "$tools/vlog.exe" -work hqc51dec "$models/glbl.v" "$models/unisims/RAMB18E1.v"
    if ($LASTEXITCODE) { throw 'RAM model compile failed' }
    & "$tools/vlog.exe" -sv -work hqc51dec @defines @files 'tb_hqc51_decode.sv'
    if ($LASTEXITCODE) { throw 'Decoder RTL compile failed' }
    $log=Join-Path $out "decode_$Cases.log"
    & "$tools/vsim.exe" -c -quiet -L hqc51dec hqc51dec.tb_hqc51_decode hqc51dec.glbl `
        "+vectors=$vectors" "+cases=$Cases" -do 'run -all; quit -f' -l $log
    $result=Get-Content $log -Raw
    if ($LASTEXITCODE -or $result -notmatch "HQC51 DECODE PASS: cases=$Cases " -or
        $result -match 'Failed to open readmem|\*\* Fatal:' -or $result -notmatch '# Errors: 0,') {
        throw 'HQC v5.1 decoder regression failed'
    }
} finally { Pop-Location }
