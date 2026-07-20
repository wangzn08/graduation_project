param(
    [int]$MaxLut = 64793,
    [switch]$RequireStrictLutReduction,
    [switch]$AreaFirst,
    [switch]$IgnoreCycles
)

$ErrorActionPreference = 'Stop'
$ReportRoot = Resolve-Path (Join-Path $PSScriptRoot '..\reports')
$simLog = Join-Path $ReportRoot 'modelsim\simulation.log'
$util = Join-Path $ReportRoot 'post_synth_utilization.rpt'
$resource = Join-Path $ReportRoot 'resource_gate.txt'

foreach ($path in @($simLog, $util, $resource)) {
    if (-not (Test-Path $path)) { throw "Missing report: $path" }
}

$sim = Get-Content $simLog -Raw
$kgMatch = [regex]::Match($sim, 'keygen cycles=(\d+)')
$enMatch = [regex]::Match($sim, 'encaps cycles=(\d+)')
$deMatch = [regex]::Match($sim, 'decaps cycles=(\d+)')
if (-not ($kgMatch.Success -and $enMatch.Success -and $deMatch.Success)) {
    throw 'Unable to parse all three KEM cycle counts'
}
$kg = [int]$kgMatch.Groups[1].Value
$en = [int]$enMatch.Groups[1].Value
$de = [int]$deMatch.Groups[1].Value
$passes = ([regex]::Matches($sim, 'SIM RESULT: ALL TESTS PASSED')).Count

$utilText = Get-Content $util -Raw
$lutMatch = [regex]::Match($utilText, '(?m)^\| Slice LUTs\*?\s+\|\s+(\d+)')
if (-not $lutMatch.Success) { throw 'Unable to parse Slice LUTs' }
$lut = [int]$lutMatch.Groups[1].Value

$resourceText = Get-Content $resource -Raw
$dspMatch = [regex]::Match($resourceText, 'DSP48_COUNT=(\d+)')
$bramMatch = [regex]::Match($resourceText, 'BRAM_PRIMITIVE_COUNT=(\d+)')
if (-not ($dspMatch.Success -and $bramMatch.Success)) {
    throw 'Unable to parse DSP/BRAM gate results'
}
$dsp = [int]$dspMatch.Groups[1].Value
$bram = [int]$bramMatch.Groups[1].Value

$errors = @()
$kgLimit = if ($AreaFirst) { 168700 } else { 16870 }
$enLimit = if ($AreaFirst) { 278240 } else { 27824 }
$deLimit = if ($AreaFirst) { 472220 } else { 47222 }
if ($passes -ne 3) { $errors += "PASS signatures=$passes, expected 3" }
if (-not $IgnoreCycles) {
    if ($kg -gt $kgLimit) { $errors += "KeyGen cycles=$kg, ceiling $kgLimit" }
    if ($en -gt $enLimit) { $errors += "Encaps cycles=$en, ceiling $enLimit" }
    if ($de -gt $deLimit) { $errors += "Decaps cycles=$de, ceiling $deLimit" }
}
if ($dsp -ne 0) { $errors += "DSP48_COUNT=$dsp, expected 0" }
if ($bram -lt 10) { $errors += "BRAM_PRIMITIVE_COUNT=$bram, expected at least 10" }
if ($bram -gt 64) { $errors += "BRAM_PRIMITIVE_COUNT=$bram, exceeds 32 BRAM tiles" }
if ($RequireStrictLutReduction -and $lut -ge $MaxLut) {
    $errors += "Slice LUTs=$lut, must be below $MaxLut"
}

$status = if ($errors.Count) { 'FAIL' } else { 'PASS' }
$summary = @(
    "KEYGEN_CYCLES=$kg"
    "ENCAPS_CYCLES=$en"
    "DECAPS_CYCLES=$de"
    "SLICE_LUTS=$lut"
    "DSP48_COUNT=$dsp"
    "BRAM_PRIMITIVE_COUNT=$bram"
    "STATUS=$status"
)
$summary | Set-Content (Join-Path $ReportRoot 'optimization_gate.txt')
$summary
if ($errors.Count) { throw ($errors -join '; ') }
