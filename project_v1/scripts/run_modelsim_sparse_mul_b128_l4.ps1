$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\sparse_mul_b128_l4_work'
$report = Join-Path $root 'reports\modelsim'
$rtl = Join-Path $root 'src\rtl\core\hqc_sparse_mul_b128_l4.sv'
$tb = Join-Path $root 'sim\tb_sparse_mul_b128_l4.sv'

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work

    $sources = @()
    if (Test-Path $rtl) { $sources += $rtl }
    $sources += $tb
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @sources
    if ($LASTEXITCODE -ne 0) { throw 'Sparse multiplier testbench compile failed' }

    $simLog = Join-Path $report 'sparse_mul_b128_l4_simulation.log'
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet -L work `
        work.tb_sparse_mul_b128_l4 -do 'run -all; quit -f' `
        -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Sparse multiplier simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'SPARSE MUL B128 L4 TEST: PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Sparse multiplier simulation did not complete cleanly'
    }

    $checker = Join-Path $root 'sim\check_sparse_mul_b128_l4.c'
    $checkerExe = Join-Path $sim 'check_sparse_mul_b128_l4.exe'
    $cRef = Join-Path $root 'golden\hqc_c_ref\src'
    & 'C:\msys64\mingw64\bin\gcc.exe' -O2 `
        "-I$(Join-Path $cRef 'ref')" `
        "-I$(Join-Path $cRef 'ref\hqc-1')" `
        "-I$(Join-Path $cRef 'common\hqc-1')" `
        $checker (Join-Path $cRef 'ref\gf2x.c') -o $checkerExe
    if ($LASTEXITCODE -ne 0) { throw 'Official C sparse multiplier checker compile failed' }
    & $checkerExe (Join-Path $sim 'sparse_mul_b128_l4_cases.txt')
    if ($LASTEXITCODE -ne 0) { throw 'Official C sparse multiplier comparison failed' }
}
finally { Pop-Location }
