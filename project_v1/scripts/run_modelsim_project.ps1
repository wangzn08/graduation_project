param([int]$PVal = 2)

$ErrorActionPreference = "Stop"
$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$CleanRoot = Resolve-Path (Join-Path $ProjectRoot "..\clean_rtl")
$SimDir = Join-Path $CleanRoot "sim"
$Filelist = Join-Path $ProjectRoot "sim\modelsim_filelist_kem_project.f"
$LogDir = Join-Path $ProjectRoot "reports\modelsim"
$ModelSimBin = "E:\modelsim\win64"
$LicenseFile = "E:\modelsim\LICENSE.TXT"

$env:LM_LICENSE_FILE = $LicenseFile
$env:MGLS_LICENSE_FILE = $LicenseFile
$env:PATH = "$ModelSimBin;$env:PATH"
New-Item -ItemType Directory -Force $LogDir | Out-Null

Push-Location $SimDir
try {
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue work
    & vlib work
    if ($LASTEXITCODE -ne 0) { throw "vlib failed" }
    & vmap work work
    if ($LASTEXITCODE -ne 0) { throw "vmap failed" }
    & vlog -sv -work work "+define+PVAL=$PVal" "+define+VARIANT=1" "+define+WB=64" -f $Filelist -l (Join-Path $LogDir "compile.log")
    if ($LASTEXITCODE -ne 0) { throw "vlog failed" }
    & vsim -c -quiet -L work work.tb_hqc_kem -do "run -all; quit -f" -l (Join-Path $LogDir "simulation.log")
    if ($LASTEXITCODE -ne 0) { throw "vsim failed" }
    $text = Get-Content (Join-Path $LogDir "simulation.log") -Raw
    $passes = ([regex]::Matches($text, "SIM RESULT: ALL TESTS PASSED")).Count
    if ($passes -ne 3) { throw "Expected three KEM pass signatures, found $passes" }
    Write-Host "PASS project RTL KEM (P=$PVal, stages=$passes)"
}
finally {
    Pop-Location
}
