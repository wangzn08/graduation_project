$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$bin = 'E:\modelsim\win64'
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
$dir = Join-Path $root 'sim/s2_pipeline'
New-Item -ItemType Directory -Force $dir | Out-Null
Push-Location $dir
try {
    & "$bin/vlib.exe" work
    if ($LASTEXITCODE) { throw 'vlib failed' }
    & "$bin/vlog.exe" -sv -work work "$root/src/rtl/core/hqc_shift128_pipeline.sv" "$root/src/rtl/core/hqc_bank_rotate8_pipeline.sv" "$root/sim/tb_shift128_pipeline.sv" -l compile.log
    if ($LASTEXITCODE) { throw 'vlog failed' }
    & "$bin/vsim.exe" -c work.tb_shift128_pipeline -do 'run -all; quit -f' -l simulation.log
    if ($LASTEXITCODE) { throw 'vsim failed' }
    $log = Get-Content simulation.log -Raw
    if ($log -notmatch 'S2 PIPELINE TEST PASSED' -or $log -notmatch 'Errors: 0') { throw 'S2 test failed' }
}
finally { Pop-Location }
