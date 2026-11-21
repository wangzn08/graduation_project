param(
    [Parameter(Mandatory)][ValidatePattern('^[a-z0-9_]+$')][string]$Candidate,
    [ValidatePattern('^[a-z0-9_]+$')][string]$Control = 'idxonescan'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
function Find-Run([string]$Tag) {
    $runs = @(Get-ChildItem (Join-Path $root 'reports/modelsim') -Recurse -Directory -Filter "run_$Tag")
    if ($runs.Count -ne 1) { throw "Expected one profiled run for $Tag, found $($runs.Count)" }
    $runs[0].FullName
}
function Assert-SameFile([string]$A, [string]$B) {
    if ((Get-FileHash -LiteralPath $A).Hash -ne (Get-FileHash -LiteralPath $B).Hash) {
        throw "SHA256 mismatch: $A versus $B"
    }
}

$run = Find-Run $Candidate
$baseline = Find-Run $Control
$vectors = (Resolve-Path (Join-Path $root "sim/multikem_vectors/run_$Candidate")).Path
$baselineVectors = (Resolve-Path (Join-Path $root "sim/multikem_vectors/run_$Control")).Path
$inputs = @(Get-ChildItem -LiteralPath $vectors -Recurse -File -Filter '*.mem')
$referenceInputs = @(Get-ChildItem -LiteralPath $baselineVectors -Recurse -File -Filter '*.mem')
if ($inputs.Count -ne 270 -or $referenceInputs.Count -ne 270) {
    throw 'Expected 270 C memory vectors in each run'
}
foreach ($f in $inputs) {
    Assert-SameFile $f.FullName (Join-Path $baselineVectors $f.FullName.Substring($vectors.Length+1))
}

$max = @(0,0,0,0)
for ($i = 0; $i -lt 10; $i++) {
    $case = 'case_{0:D2}' -f $i
    $p = Join-Path $run "profile_$case.csv"
    Assert-SameFile $p (Join-Path $baseline "profile_$case.csv")
    $log = Get-Content -LiteralPath (Join-Path $run "multikem_$case.log") -Raw
    if ([regex]::Matches($log, 'SIM RESULT: ALL TESTS PASSED').Count -ne 3 -or
        [regex]::Matches($log, 'SIM RESULT: FO REJECT PASSED').Count -ne 1 -or
        $log -notmatch '# Errors: 0,') { throw "Failed KEM case $case" }
    $totals = @(Import-Csv -LiteralPath $p | Where-Object kind -eq total)
    if (($totals.job -join ',') -ne '0,1,2,3' -or ($totals.mode -join ',') -ne '0,1,2,2') {
        throw "Unexpected KEM profile rows for $case"
    }
    for ($j = 0; $j -lt 4; $j++) { $max[$j] = [Math]::Max($max[$j], [int]$totals[$j].cycles) }
}
"PASS ${Candidate}: 10 unchanged C/FO cases and profiles; 270 vector hashes match ${Control}; maxima=$($max -join '/')"
