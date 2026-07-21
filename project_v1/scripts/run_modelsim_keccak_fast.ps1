$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\keccak_fast_work'
$report = Join-Path $root 'reports\modelsim'
$rtlRound = Join-Path $root 'src\rtl\hash\hqc_keccak_round.sv'
$rtlCore = Join-Path $root 'src\rtl\hash\hqc_keccak_f1600_fast.sv'
$tb = Join-Path $root 'sim\tb_keccak_fast.sv'

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work

    $sources = @()
    if (Test-Path $rtlRound) { $sources += $rtlRound }
    if (Test-Path $rtlCore) { $sources += $rtlCore }
    $sources += $tb
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast Keccak testbench compile failed' }

    $simLog = Join-Path $report 'keccak_fast_simulation.log'
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet -L work `
        work.tb_keccak_fast -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast Keccak simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'KECCAK FAST: 103/103 PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast Keccak simulation did not complete cleanly'
    }
}
finally { Pop-Location }
