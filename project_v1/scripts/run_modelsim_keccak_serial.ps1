$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\keccak_serial_work'
$report = Join-Path $root 'reports\modelsim'
New-Item -ItemType Directory -Force -Path $sim, $report | Out-Null

$vlib = 'E:\modelsim\win64\vlib.exe'
$vmap = 'E:\modelsim\win64\vmap.exe'
$vlog = 'E:\modelsim\win64\vlog.exe'
$vsim = 'E:\modelsim\win64\vsim.exe'
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path 'work')) { & $vlib work }
    & $vmap work work
    if ($LASTEXITCODE -ne 0) { throw 'vmap failed' }
    & $vlog -sv -work work `
        (Join-Path $root 'src\rtl\hash\keccak_f1600.sv') `
        (Join-Path $root 'src\rtl\hash\hqc_keccak_lane_ram.sv') `
        (Join-Path $root 'src\rtl\hash\keccak_f1600_serial.sv') `
        (Join-Path $root 'sim\tb_keccak_serial_equiv.sv') `
        -l (Join-Path $report 'keccak_serial_compile.log')
    if ($LASTEXITCODE -ne 0) { throw 'Keccak serial compile failed' }
    & $vsim -c -quiet -L work work.tb_keccak_serial_equiv `
        -do 'run -all; quit -f' `
        -l (Join-Path $report 'keccak_serial_simulation.log')
    if ($LASTEXITCODE -ne 0) { throw 'Keccak serial simulation failed' }
}
finally {
    Pop-Location
}
