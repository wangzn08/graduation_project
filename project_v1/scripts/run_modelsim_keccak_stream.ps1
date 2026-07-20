$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\keccak_stream_work'
$report = Join-Path $root 'reports\modelsim'
New-Item -ItemType Directory -Force -Path $sim, $report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work
    & 'E:\modelsim\win64\vlog.exe' -sv -work work `
        (Join-Path $root 'src\rtl\hash\keccak_f1600.sv') `
        (Join-Path $root 'src\rtl\hash\hqc_keccak_lane_ram.sv') `
        (Join-Path $root 'src\rtl\hash\hqc_keccak_stream_core.sv') `
        (Join-Path $root 'sim\tb_keccak_stream_equiv.sv')
    if ($LASTEXITCODE -ne 0) { throw 'Keccak stream compile failed' }
    & 'E:\modelsim\win64\vsim.exe' -c -quiet -L work work.tb_keccak_stream_equiv `
        -do 'run -all; quit -f' -l (Join-Path $report 'keccak_stream_simulation.log')
    if ($LASTEXITCODE -ne 0) { throw 'Keccak stream simulation failed' }
} finally { Pop-Location }
