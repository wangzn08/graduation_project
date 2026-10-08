$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$bin = 'E:\modelsim\win64'
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$dir = Join-Path $root 'sim/rs_const_matrix_work'
New-Item -ItemType Directory -Force $dir | Out-Null
Push-Location $dir
try {
    & "$bin/vlib.exe" work
    if ($LASTEXITCODE) { throw 'vlib failed' }
    & "$bin/vlog.exe" -sv -work work "$root/src/rtl/core/gf256_mul.sv" "$root/src/rtl/core/gf256_inv.sv" "$root/src/rtl/codec/hqc_rs_fast.sv" "$root/sim/tb_rs_const_matrix.sv" -l compile.log
    if ($LASTEXITCODE) { throw 'vlog failed' }
    & "$bin/vsim.exe" -c work.tb_rs_const_matrix -do 'run -all; quit -f' -l simulation.log
    if ($LASTEXITCODE) { throw 'vsim failed' }
    $log = Get-Content simulation.log -Raw
    if ($log -notmatch 'RS CONSTANT MATRIX: 65536/65536 PASSED' -or $log -notmatch 'Errors: 0') {
        throw 'RS constant matrix test failed'
    }
}
finally { Pop-Location }
