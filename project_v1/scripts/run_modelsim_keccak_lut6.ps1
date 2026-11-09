$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim/keccak_lut6_work'
$report = Join-Path $root 'reports/modelsim/keccak_lut6_equivalence.log'
New-Item -ItemType Directory -Force $sim | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:/modelsim/win64/vlib.exe' work }
    & 'E:/modelsim/win64/vmap.exe' work work
    & 'E:/modelsim/win64/vlog.exe' -work work 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6.v' `
        'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6_2.v'
    if ($LASTEXITCODE -ne 0) { throw 'LUT6 compile failed' }
    & 'E:/modelsim/win64/vlog.exe' -sv -work work `
        (Join-Path $root 'src/rtl/hash/hqc_keccak_round.sv') `
        (Join-Path $root 'sim/tb_keccak_lut6_equiv.sv')
    if ($LASTEXITCODE -ne 0) { throw 'Keccak equivalence compile failed' }
    & 'E:/modelsim/win64/vsim.exe' -c -quiet -L work work.tb_keccak_lut6_equiv `
        -do 'run -all; quit -f' -l $report
    if ($LASTEXITCODE -ne 0) { throw 'Keccak equivalence simulation failed' }
    $log = Get-Content -Raw $report
    if ($log -notmatch 'KECCAK LUT6 EQUIVALENCE: PASSED' -or $log -notmatch '# Errors: 0,') {
        throw 'Keccak equivalence gate failed'
    }
} finally { Pop-Location }
