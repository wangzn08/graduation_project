$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$vectors = Join-Path $root 'reports/thesis_v51/root_grid_vectors'
foreach ($name in 'root_grid_coefficients.mem','root_grid_h.mem','root_grid_received.mem',
                   'root_grid_pairs.mem','root_grid_quads.mem','expected_message.mem','expected_status.mem') {
    if (!(Test-Path (Join-Path $vectors $name))) { throw "Missing root-grid fixture: $name" }
}
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$tools = 'E:/modelsim/win64'
$sources = @('src/rtl/core/gf256_mul_decode_bilinear_exp.sv','src/rtl/core/gf256_inv.sv',
             'src/rtl/codec/hqc_wb_recover_root_grid.sv','sim/hqc_root_grid_ooc.sv','sim/tb_hqc_root_grid.sv') |
    ForEach-Object { Join-Path $root $_ }
Push-Location $vectors
try {
    if (!(Test-Path work)) {
        & "$tools/vlib.exe" work
        if ($LASTEXITCODE) { throw 'vlib failed' }
    }
    & "$tools/vlog.exe" -sv -work work @sources
    if ($LASTEXITCODE) { throw 'Root-grid compile failed' }
    & "$tools/vsim.exe" -c -quiet work.tb_hqc_root_grid -do 'run -all; quit -f' -l root_grid_rtl.log
    if ($LASTEXITCODE -or !(Select-String '^# ROOT GRID RTL PASS cases=4900 accepted=1700 clocks=226$' root_grid_rtl.log -Quiet)) {
        throw 'Root-grid regression failed'
    }
} finally { Pop-Location }
