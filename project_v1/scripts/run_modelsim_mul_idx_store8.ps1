$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\mul_idx_store8_work'
$report = Join-Path $root 'reports\modelsim'
New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work `
        (Join-Path $root 'src\rtl\mem\hqc_mul_idx_store8.sv') `
        (Join-Path $root 'sim\tb_mul_idx_store8.sv')
    if ($LASTEXITCODE -ne 0) { throw 'Multiplier index store testbench compile failed' }

    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet `
        -L work work.tb_mul_idx_store8 `
        -do 'run -all; quit -f' `
        -l (Join-Path $report 'mul_idx_store8_simulation.log')
    if ($LASTEXITCODE -ne 0) { throw 'Multiplier index store simulation failed' }

    $text = Get-Content (Join-Path $report 'mul_idx_store8_simulation.log') -Raw
    if (-not $text.Contains('MUL INDEX STORE8 TEST: PASSED')) {
        throw 'Multiplier index store pass signature was not emitted'
    }
    if ($text -notmatch '(?m)^# Errors: 0,') {
        throw 'Multiplier index store simulation reported errors'
    }
}
finally {
    Pop-Location
}
