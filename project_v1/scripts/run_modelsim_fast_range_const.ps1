# Compare the pipelined range unit with generated exact C arithmetic vectors.
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$sim = Join-Path $root 'sim/fast_range_const_work'
$report = Join-Path $root 'reports/modelsim'
New-Item -ItemType Directory -Force -Path $sim,$report | Out-Null
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
& 'C:/msys64/mingw64/bin/gcc.exe' -O2 `
    "-I$(Join-Path $root 'golden/hqc_c_ref/src/ref/hqc-1')" `
    "-I$(Join-Path $root 'golden/hqc_c_ref/src/common/hqc-1')" `
    (Join-Path $root 'sim/generate_fast_range_cases.c') -o (Join-Path $sim 'generate.exe')
if ($LASTEXITCODE -ne 0) { throw 'Range C generator compilation failed' }
& (Join-Path $sim 'generate.exe') (Join-Path $sim 'fast_range_cases.txt')
if ($LASTEXITCODE -ne 0) { throw 'Range C vector generation failed' }
Push-Location $sim
try {
    if (-not (Test-Path work)) { & 'E:/modelsim/win64/vlib.exe' work }
    & 'E:/modelsim/win64/vmap.exe' work work
    & 'E:/modelsim/win64/vlog.exe' -sv -work work `
        (Join-Path $root 'src/rtl/sampler/hqc_fast_range_const.sv') `
        (Join-Path $root 'sim/tb_fast_range_const.sv')
    if ($LASTEXITCODE -ne 0) { throw 'Range RTL compilation failed' }
    $log = Join-Path $report 'fast_range_const.log'
    & 'E:/modelsim/win64/vsim.exe' -c -quiet work.tb_fast_range_const `
        -do 'run -all; quit -f' -l $log
    if ($LASTEXITCODE -ne 0) { throw 'Range simulation failed' }
    $text = Get-Content -LiteralPath $log -Raw
    if ($text -notmatch 'FAST RANGE C EQUIVALENCE: PASSED' -or
        $text -notmatch '# Errors: 0,') { throw 'Range comparison has no clean PASS' }
} finally { Pop-Location }
