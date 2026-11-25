$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$raw = Join-Path $root 'reports/thesis_v51/kat_ref'
if ((Get-Content (Join-Path $raw 'reference_gate.txt') -Raw) -notmatch '(?m)^STATUS=PASS\r?$') {
    throw 'Run the pinned software/vector gate before RTL simulation'
}
$vectors = (Resolve-Path (Join-Path $raw 'rtl_vectors')).Path -replace '\\','/'
$out = Join-Path $root 'reports/thesis_v51/modelsim_encode'
New-Item -ItemType Directory -Force $out | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$files = @('src/rtl/codec/hqc_codec_encode_only.sv','sim/tb_hqc51_encode.sv') |
    ForEach-Object { Join-Path $root $_ }
Push-Location $out
try {
    if (!(Test-Path work)) { & E:/modelsim/win64/vlib.exe work }
    & E:/modelsim/win64/vlog.exe -sv @files
    if ($LASTEXITCODE) { throw 'Encoder RTL compile failed' }
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_hqc51_encode "+vectors=$vectors" `
        -do 'run -all; quit -f' -l encode.log
    $result = Get-Content encode.log -Raw
    if ($LASTEXITCODE -or $result -notmatch 'HQC51 CODE ENCODE PASS: 100 cases' -or
        $result -notmatch '# Errors: 0, Warnings: 0') { throw 'Encoder RTL regression failed' }
} finally { Pop-Location }
