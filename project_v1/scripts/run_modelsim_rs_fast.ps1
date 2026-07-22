$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\rs_fast_work'
$report = Join-Path $root 'reports\modelsim'
$gfMul = Join-Path $root 'src\rtl\core\gf256_mul.sv'
$gfInv = Join-Path $root 'src\rtl\core\gf256_inv.sv'
$dut = Join-Path $root 'src\rtl\codec\hqc_rs_fast.sv'
$tb = Join-Path $root 'sim\tb_rs_fast.sv'

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (Test-Path work) { & 'E:\modelsim\win64\vdel.exe' -lib work -all }
    & 'E:\modelsim\win64\vlib.exe' work
    & 'E:\modelsim\win64\vmap.exe' work work
    $sources = @($gfMul,$gfInv)
    if (Test-Path $dut) { $sources += $dut }
    $sources += $tb
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast RS testbench compile failed' }

    $simLog = Join-Path $report 'rs_fast_simulation.log'
    & 'E:\modelsim\win64\vsim.exe' -c -quiet -L work work.tb_rs_fast `
        -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast RS simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'RS FAST: 200/200 PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast RS simulation did not complete cleanly'
    }
}
finally { Pop-Location }
