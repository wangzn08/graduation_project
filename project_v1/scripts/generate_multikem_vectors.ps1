param(
    [ValidateRange(1,1000)][int]$Cases = 10,
    [ValidatePattern('^[a-z0-9_]*$')][string]$RunTag = ''
)
$ErrorActionPreference = "Stop"
$ExpectedRejectMutations = @(
    @{ Name = 'u_body';                    Byte = 0;    Mask = '0x01' },
    @{ Name = 'v_body';                    Byte = 3313; Mask = '0x04' },
    @{ Name = 'u_tail_valid_bit0';         Byte = 2208; Mask = '0x01' },
    @{ Name = 'u_tail_unused_bit5';        Byte = 2208; Mask = '0x20' },
    @{ Name = 'u_tail_unused_bit7';        Byte = 2208; Mask = '0x80' },
    @{ Name = 'v_last_byte';               Byte = 4416; Mask = '0x01' },
    @{ Name = 'u_before_uv_boundary';      Byte = 2207; Mask = '0x40' },
    @{ Name = 'v_after_uv_boundary';       Byte = 2209; Mask = '0x08' },
    @{ Name = 'salt0_after_vs_boundary';   Byte = 4417; Mask = '0x10' },
    @{ Name = 'salt15_last_byte';          Byte = 4432; Mask = '0x80' }
)
$Project = Resolve-Path (Join-Path $PSScriptRoot "..")
$Golden = Join-Path $Project "golden\hqc_c_ref"
$Build = Join-Path $Project "sim\multikem_build"
$Vectors = Join-Path $Project "sim\multikem_vectors"
if ($RunTag) {
    $Build = Join-Path $Build "run_$RunTag"
    $Vectors = Join-Path $Vectors "run_$RunTag"
}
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

    if ($case -lt $ExpectedRejectMutations.Count) {
        $expected = $ExpectedRejectMutations[$case]
        $metadataPath = Join-Path $caseDir 'reject_mutation.txt'
        if (-not (Test-Path -LiteralPath $metadataPath)) {
            throw "missing FO-reject mutation metadata for case $case"
        }
        $metadata = @{}
        foreach ($line in Get-Content -LiteralPath $metadataPath) {
            $parts = $line -split '=', 2
            if ($parts.Count -eq 2) { $metadata[$parts[0]] = $parts[1] }
        }
        if ($metadata.CASE -ne [string]$case -or
            $metadata.NAME -ne $expected.Name -or
            $metadata.BYTE_OFFSET -ne [string]$expected.Byte -or
            $metadata.MASK -ne $expected.Mask) {
            throw "unexpected FO-reject mutation metadata for case $case"
        }
    }
}
$covered = [Math]::Min($Cases, $ExpectedRejectMutations.Count)
$coverage = for ($case = 0; $case -lt $covered; $case++) {
    $entry = $ExpectedRejectMutations[$case]
    "case={0} name={1} byte={2} mask={3}" -f $case,$entry.Name,$entry.Byte,$entry.Mask
}
Set-Content -LiteralPath (Join-Path $Vectors 'fo_reject_coverage.txt') -Value @(
    'HQC FO-REJECT MUTATION COVERAGE',
    "CASES=$covered"
    $coverage
) -Encoding ascii
Write-Host "GENERATED $Cases MULTIKEM VECTOR SETS in $Vectors"
Write-Host "FO-REJECT MUTATION COVERAGE: $($coverage -join '; ')"
