$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$raw = Join-Path $root 'reports/thesis_v51/kat_ref'
if ((Get-Content (Join-Path $raw 'reference_gate.txt') -Raw) -notmatch '(?m)^STATUS=PASS\r?$') {
    throw 'Run the pinned software/vector gate before RTL simulation'
}
$vectors = (Resolve-Path (Join-Path $raw 'rtl_vectors')).Path -replace '\\', '/'
$work = Join-Path $root 'reports/thesis_v51/modelsim_seed'
New-Item -ItemType Directory -Force $work | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$files = @('src/rtl/common/hqc_kem_pkg.sv', 'src/rtl/hash/hqc_keccak_round.sv',
           'src/rtl/hash/hqc_sponge_fast.sv', 'src/rtl/hash/hqc51_seed_expand.sv',
           'sim/tb_hqc51_seed_expand.sv') | ForEach-Object { Join-Path $root $_ }
Push-Location $work
try {
    if (!(Test-Path work)) { & E:/modelsim/win64/vlib.exe work }
    & E:/modelsim/win64/vmap.exe work work
    if ($LASTEXITCODE) { throw 'vmap failed' }
    $unisims = 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims'
    & E:/modelsim/win64/vlog.exe "$unisims/LUT6.v" "$unisims/LUT6_2.v"
    if ($LASTEXITCODE) { throw 'UNISIM compile failed' }
    & E:/modelsim/win64/vlog.exe -sv +define+HQC_VIVADO @files
    if ($LASTEXITCODE) { throw 'Seed RTL compile failed' }
    & E:/modelsim/win64/vsim.exe -c -quiet work.tb_hqc51_seed_expand "+vectors=$vectors" -do 'run -all; quit -f' -l seed.log
    $result = Get-Content seed.log -Raw
    if ($LASTEXITCODE -or $result -notmatch 'HQC51 SEED EXPANSION PASS: 100 cases' -or
        $result -notmatch '# Errors: 0, Warnings: 0') { throw 'Seed RTL regression failed' }
} finally { Pop-Location }
