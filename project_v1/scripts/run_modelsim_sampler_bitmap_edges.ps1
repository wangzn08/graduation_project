param([switch]$DenseSupport, [switch]$BitmapLookahead, [switch]$PrimeResidue)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim/sampler_bitmap_edges_work'
$log = Join-Path $root 'reports/modelsim/sampler_bitmap_edges.log'
$defines = @()
if ($DenseSupport) {
    $sim = Join-Path $root 'sim/sampler_bitmap_edges_dense_work'
    $log = Join-Path $root 'reports/modelsim/sampler_bitmap_edges_dense.log'
    $defines += '+define+HQC_DENSE_SUPPORT'
}
if ($BitmapLookahead) {
    $defines += '+define+HQC_BITMAP_LOOKAHEAD'
    $sim = Join-Path $root 'sim/sampler_bitmap_edges_lookahead_work'
    $log = Join-Path $root 'reports/modelsim/sampler_bitmap_edges_lookahead.log'
}
if ($PrimeResidue) {
    $defines += '+define+HQC_S1_PRIME_RESIDUE'
    $sim += '_prime'
    $log = $log -replace '\.log$', '_prime.log'
}
New-Item -ItemType Directory -Force $sim | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:/modelsim/win64/vlib.exe' work }
    & 'E:/modelsim/win64/vlog.exe' -sv -work work @defines `
        "$root/src/rtl/common/hqc_kem_pkg.sv" `
        "$root/src/rtl/sampler/hqc_fast_range_const.sv" `
        "$root/src/rtl/sampler/hqc_sampler_fast.sv" `
        "$root/sim/tb_sampler_bitmap_edges.sv"
    if ($LASTEXITCODE -ne 0) { throw 'Bitmap edge compilation failed' }
    & 'E:/modelsim/win64/vsim.exe' -c -quiet work.tb_sampler_bitmap_edges -do 'run -all; quit -f' -l $log
    if ($LASTEXITCODE -ne 0) { throw 'Bitmap edge simulation failed' }
    $result = Get-Content -Raw $log
    if ($result -notmatch 'BITMAP EDGES: 15/15 PASSED' -or $result -notmatch '# Errors: 0,') {
        throw "Bitmap edge gate failed: $log"
    }
} finally { Pop-Location }
