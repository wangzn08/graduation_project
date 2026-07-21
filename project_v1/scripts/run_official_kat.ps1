$ErrorActionPreference = 'Stop'

$Project = Resolve-Path (Join-Path $PSScriptRoot '..')
$Golden = Join-Path $Project 'golden\hqc_c_ref'
$Build = Join-Path $Project 'sim\official_kat_build'
$Exe = Join-Path $Build 'test_kat.exe'
$Gcc = (Get-Command gcc -ErrorAction Stop).Source

& (Join-Path $PSScriptRoot 'audit_official_model.ps1')

New-Item -ItemType Directory -Force $Build | Out-Null
$Includes = @(
    (Join-Path $Golden 'src\common'),
    (Join-Path $Golden 'src\common\hqc-1'),
    (Join-Path $Golden 'src\ref'),
    (Join-Path $Golden 'src\ref\hqc-1'),
    (Join-Path $Golden 'lib\fips202')
)
$Sources = @(
    Get-ChildItem (Join-Path $Golden 'src\common') -Filter '*.c' -File
    Get-ChildItem (Join-Path $Golden 'src\ref') -Filter '*.c' -File
    Get-Item (Join-Path $Golden 'lib\fips202\fips202.c')
) | ForEach-Object FullName
$Args = @('-std=c11', '-O2', '-Wall', '-Wextra')
foreach ($Include in $Includes) { $Args += "-I$Include" }
$Args += (Join-Path $Golden 'tests\kats\test_kat.c')
$Args += $Sources
$Args += @('-o', $Exe)

& $Gcc @Args
if ($LASTEXITCODE -ne 0) { throw 'Official KAT compilation failed' }

Push-Location $Build
try {
    & $Exe
    if ($LASTEXITCODE -ne 0) { throw 'Official KAT executable failed' }
}
finally {
    Pop-Location
}

foreach ($Name in @('PQCkemKAT_2321.req', 'PQCkemKAT_2321.rsp')) {
    $Actual = Join-Path $Build $Name
    $Expected = Join-Path $Golden "kats\ref\hqc-1\$Name"
    if (-not (Test-Path $Actual)) { throw "Official KAT did not produce $Name" }
    $ActualHash = (Get-FileHash $Actual -Algorithm SHA256).Hash
    $ExpectedHash = (Get-FileHash $Expected -Algorithm SHA256).Hash
    if ($ActualHash -cne $ExpectedHash) { throw "Official KAT byte mismatch: $Name" }
    Write-Host "BYTE_MATCH $Name SHA256=$($ActualHash.ToLowerInvariant())"
}

Write-Host 'OFFICIAL_KAT_CASES=100'
Write-Host 'STATUS=PASS'
