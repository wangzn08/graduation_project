param([switch]$RsConst)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\codec_fast_work'
$report = Join-Path $root 'reports\modelsim'
if ($RsConst) { $sim = Join-Path $root 'sim/codec_fast_rsconst_work' }

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

$sources = @(
    (Join-Path $root 'src\rtl\core\gf256_mul.sv'),
    (Join-Path $root 'src\rtl\core\gf256_inv.sv'),
    (Join-Path $root 'src\rtl\codec\hqc_rs_fast.sv'),
    (Join-Path $root 'src\rtl\mem\hqc_rs_coeff_rf.sv'),
    (Join-Path $root 'src\rtl\codec\hqc_rs_bram.sv'),
    (Join-Path $root 'src\rtl\codec\hqc_rm_fast.sv'),
    (Join-Path $root 'src\rtl\codec\hqc_codec_fast.sv'),
    (Join-Path $root 'sim\tb_codec_fast.sv')
)

Push-Location $sim
try {
    if (Test-Path work) { & 'E:\modelsim\win64\vdel.exe' -lib work -all }
    & 'E:\modelsim\win64\vlib.exe' work
    & 'E:\modelsim\win64\vmap.exe' work work
    $defines = @()
    if ($RsConst) { $defines += '+define+HQC_RS_CONST' }
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @defines @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast codec testbench compile failed' }

    $simLog = Join-Path $report 'codec_fast_simulation.log'
    if ($RsConst) { $simLog = Join-Path $report 'codec_fast_rsconst_simulation.log' }
    & 'E:\modelsim\win64\vsim.exe' -c -quiet -L work work.tb_codec_fast `
        -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast codec simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'CODEC FAST: 200/200 PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast codec simulation did not complete cleanly'
    }
}
finally { Pop-Location }
