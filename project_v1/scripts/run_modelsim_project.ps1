param([int]$PVal = 2)

$ErrorActionPreference = "Stop"
$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$CleanRoot = Resolve-Path (Join-Path $ProjectRoot "..\clean_rtl")
$SimDir = Join-Path $CleanRoot "sim"
$Filelist = Join-Path $ProjectRoot "sim\modelsim_filelist_kem_project.f"
$LogDir = Join-Path $ProjectRoot "reports\modelsim"
$ModelSimBin = "E:\modelsim\win64"
$LicenseFile = "E:\modelsim\LICENSE.TXT"
$VectorRoot = Join-Path $ProjectRoot "sim\multikem_vectors"

& (Join-Path $PSScriptRoot "generate_multikem_vectors.ps1") -Cases 1
if ($LASTEXITCODE -ne 0) { throw "official C project vector generation failed" }
$CaseDir = (Join-Path $VectorRoot "case_00").Replace('\','/')
$ExpectedKgs0 = (Get-Content (Join-Path $VectorRoot "case_00\kgs.mem") -TotalCount 1).Trim().ToLowerInvariant()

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
    & vsim -c -quiet -L work work.tb_hqc_kem "+VEC_DIR=$CaseDir" "+RUN_REJECT" "+USE_SERIALIZED_CT" -do "run -all; quit -f" -l (Join-Path $LogDir "simulation.log")
    if ($LASTEXITCODE -ne 0) { throw "vsim failed" }
    $text = Get-Content (Join-Path $LogDir "simulation.log") -Raw
    $configMarker = "SIM CONFIG: VEC_DIR=$CaseDir RUN_REJECT=1 USE_SERIALIZED_CT=1 KGS0=$ExpectedKgs0"
    if (-not $text.Contains($configMarker)) {
        throw "Simulation did not confirm the regenerated project vectors and required plusargs"
    }
    $passes = ([regex]::Matches($text, "SIM RESULT: ALL TESTS PASSED")).Count
    if ($passes -ne 3) { throw "Expected three KEM pass signatures, found $passes" }
    $rejectPasses = ([regex]::Matches($text, "SIM RESULT: FO REJECT PASSED")).Count
    if ($rejectPasses -ne 1) { throw "Expected one FO reject signature, found $rejectPasses" }
    Write-Host "PASS project RTL KEM (P=$PVal, stages=$passes, reject=$rejectPasses)"
}
finally {
    Pop-Location
}
