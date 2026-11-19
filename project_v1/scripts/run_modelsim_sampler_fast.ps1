param([switch]$RangePipeline, [switch]$Bitmap, [switch]$PrimeResidue)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim\sampler_fast_work'
$report = Join-Path $root 'reports\modelsim'
$pkg = Join-Path $root 'src\rtl\common\hqc_kem_pkg.sv'
$sampler = Join-Path $root 'src\rtl\sampler\hqc_sampler_fast.sv'
$tb = Join-Path $root 'sim\tb_sampler_fast.sv'
$variant = if ($RangePipeline) { 'sampler_range' } else { 'sampler_fast' }
$rangeValue = if ($RangePipeline) { 1 } else { 0 }
if ($RangePipeline) { $sim = Join-Path $root 'sim/sampler_range_work' }
if ($Bitmap) {
    $variant += '_bitmap'
    $sim = Join-Path $root "sim/${variant}_work"
}
if ($PrimeResidue) {
    $variant += '_prime'
    $sim = Join-Path $root "sim/${variant}_work"
}

New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'
$env:MGLS_LICENSE_FILE = 'E:\modelsim\LICENSE.TXT'

Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:\modelsim\win64\vlib.exe' work }
    & 'E:\modelsim\win64\vmap.exe' work work
    $sources = @($pkg)
    $sources += Join-Path $root 'src/rtl/sampler/hqc_fast_range_const.sv'
    if (Test-Path $sampler) { $sources += $sampler }
    $sources += $tb
    $defines = @()
    if ($Bitmap) { $defines += '+define+HQC_SAMPLER_BITMAP' }
    if ($PrimeResidue) { $defines += '+define+HQC_S1_PRIME_RESIDUE' }
    & 'E:\modelsim\win64\vlog.exe' -sv -svinputport=compat -work work @defines @sources
    if ($LASTEXITCODE -ne 0) { throw 'Fast Sampler testbench compile failed' }

    $simLog = Join-Path $report "${variant}_simulation.log"
    & 'E:\modelsim\win64\vsim.exe' -c -novopt -suppress 12110 -quiet -L work `
        work.tb_sampler_fast "-gRANGE_PIPELINE=$rangeValue" -do 'run -all; quit -f' -l $simLog
    if ($LASTEXITCODE -ne 0) { throw 'Fast Sampler simulation failed' }
    $simText = Get-Content -Raw $simLog
    if ($simText -notmatch 'SAMPLER FAST: 300/300 PASSED' -or
        $simText -notmatch '# Errors: 0,') {
        throw 'Fast Sampler simulation did not complete cleanly'
    }
}
finally { Pop-Location }
