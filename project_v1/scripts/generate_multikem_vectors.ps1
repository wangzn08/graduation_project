param([ValidateRange(1,1000)][int]$Cases = 10)
$ErrorActionPreference = "Stop"
$Project = Resolve-Path (Join-Path $PSScriptRoot "..")
$Root = Resolve-Path (Join-Path $Project "..")
$Golden = Join-Path $Root "clean_rtl\golden\hqc_c_ref"
$Build = Join-Path $Project "sim\multikem_build"
$Vectors = Join-Path $Project "sim\multikem_vectors"
$Exe = Join-Path $Build "gen_multikem_vectors.exe"
$Gcc = (Get-Command gcc -ErrorAction Stop).Source
New-Item -ItemType Directory -Force $Build,$Vectors | Out-Null

$includes = @(
    "$Golden\src\common", "$Golden\src\common\hqc-1",
    "$Golden\src\ref", "$Golden\src\ref\hqc-1", "$Golden\lib\fips202"
)
$sources = @(
    Get-ChildItem "$Golden\src\common" -Filter *.c -File
    Get-ChildItem "$Golden\src\ref" -Filter *.c -File
    Get-Item "$Golden\lib\fips202\fips202.c"
) | ForEach-Object FullName
$args = @("-std=c11", "-O2", "-Wall", "-Wextra")
foreach ($include in $includes) { $args += "-I$include" }
$args += (Join-Path $Project "tools\gen_multikem_vectors.c")
$args += $sources
$args += @("-o", $Exe)
& $Gcc @args
if ($LASTEXITCODE -ne 0) { throw "multi-KEM C generator compilation failed" }

for ($case = 0; $case -lt $Cases; $case++) {
    $caseDir = Join-Path $Vectors ("case_{0:D2}" -f $case)
    New-Item -ItemType Directory -Force $caseDir | Out-Null
    & $Exe $case $caseDir
    if ($LASTEXITCODE -ne 0) { throw "multi-KEM generation failed for case $case" }
}
Write-Host "GENERATED $Cases MULTIKEM VECTOR SETS in $Vectors"
