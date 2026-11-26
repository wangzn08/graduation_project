$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$tools = 'E:/modelsim/win64'
$out = Join-Path $root 'reports/thesis_v51/modelsim_dense_leaf_probe'
$env:LM_LICENSE_FILE = 'E:/modelsim/LICENSE.TXT'
$env:MGLS_LICENSE_FILE = $env:LM_LICENSE_FILE
New-Item -ItemType Directory -Force $out | Out-Null
Push-Location $out
try {
    if (!(Test-Path work)) {
        & "$tools/vlib.exe" work
        if ($LASTEXITCODE) { throw 'Cannot create leaf probe library' }
    }
    & "$tools/vlog.exe" -sv (Join-Path $root 'sim/hqc51_dense_leaf_probe.sv') `
        (Join-Path $root 'sim/tb_hqc51_dense_leaf_probe.sv')
    if ($LASTEXITCODE) { throw 'Leaf probe compile failed' }
    & "$tools/vsim.exe" -c -quiet work.tb_hqc51_dense_leaf_probe -do 'run -all; quit -f' -l leaf.log
    $result = Get-Content leaf.log -Raw
    if ($LASTEXITCODE -or $result -notmatch 'DENSE LEAF PASS: 17408 cases, width=128 stages=4 II=1' -or
        $result -notmatch '# Errors: 0,') { throw 'Leaf probe regression failed' }
} finally { Pop-Location }
