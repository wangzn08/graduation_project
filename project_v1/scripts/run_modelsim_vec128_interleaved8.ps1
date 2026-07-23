$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\vec128_interleaved8_work'
$report = Join-Path $root 'reports\modelsim'
New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work `
        (Join-Path $root 'src\rtl\common\hqc_kem_pkg.sv') `
        (Join-Path $root 'src\rtl\mem\hqc_vec128_interleaved8.sv') `
        (Join-Path $root 'sim\tb_vec128_interleaved8.sv')
    if ($LASTEXITCODE -ne 0) {
        throw 'Interleaved vector memory testbench compile failed'
    }

    $simLog = Join-Path $report 'vec128_interleaved8_simulation.log'
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet `
        -L work work.tb_vec128_interleaved8 `
        -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) {
        throw 'Interleaved vector memory simulation failed'
    }
    $text = Get-Content -Raw $simLog
    if ($text -notmatch 'VEC128 INTERLEAVED8 TEST: PASSED' -or
        $text -notmatch '(?m)^# Errors: 0,') {
        throw 'Interleaved vector memory simulation did not pass cleanly'
    }
}
finally {
    Pop-Location
}
