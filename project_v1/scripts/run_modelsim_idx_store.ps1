$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
$Work = Join-Path $Root "sim\idx_store_work"
$Log = Join-Path $Root "reports\modelsim\idx_store_simulation.log"
$ModelSim = "E:\modelsim\win64"
$env:LM_LICENSE_FILE = "E:\modelsim\LICENSE.TXT"
$env:MGLS_LICENSE_FILE = "E:\modelsim\LICENSE.TXT"
Remove-Item -Recurse -Force $Work -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $Work,(Split-Path $Log) | Out-Null
Push-Location $Work
try {
    & "$ModelSim\vlib.exe" work
    & "$ModelSim\vlog.exe" -sv -work work `
        (Join-Path $Root "src\rtl\sampler\hqc_idx_store.sv") `
        (Join-Path $Root "sim\tb_idx_store.sv")
    if ($LASTEXITCODE -ne 0) { throw "idx_store compile failed" }
    & "$ModelSim\vsim.exe" -c -quiet work.tb_idx_store `
        -do "run -all; quit -f" -l $Log
    if ($LASTEXITCODE -ne 0) { throw "idx_store simulation failed" }
} finally { Pop-Location }
if (-not (Select-String -Quiet -Path $Log -Pattern "IDX STORE: ALL TESTS PASSED")) {
    throw "idx_store pass signature missing"
}
