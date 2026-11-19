param(
    [Parameter(Mandatory)][ValidatePattern('^enc5000[a-z0-9_]+$')][string]$Identity,
    [Parameter(Mandatory)][ValidatePattern('^[a-z0-9_]+$')][string]$RouteTag
)
$ErrorActionPreference = 'Stop'
$root = Join-Path (Split-Path $PSScriptRoot -Parent) 'reports/identities'
$evidence = Join-Path $root $Identity
$route = Join-Path $evidence "route_$RouteTag"
$base = Join-Path $root 'l8earlyfact_8ns'
$invariant = [cultureinfo]::InvariantCulture

function Read-Text($path) { Get-Content -LiteralPath $path -Raw }
function Read-Number($inputText, $pattern) {
    $m = [regex]::Match($inputText, $pattern)
    if (!$m.Success) { throw "Missing numeric evidence: $pattern" }
    [decimal]::Parse($m.Groups[1].Value, $invariant)
}
function Get-Area($lut, $ff, $bram) {
    [math]::Max(($lut + 848 * $bram) / 4, ($ff + 548 * $bram) / 8)
}

$records = @(Import-Csv -LiteralPath (Join-Path $evidence 'sha256.csv'))
if (!$records.Count) { throw 'Empty evidence hash manifest' }
foreach ($record in $records) {
    if ([IO.Path]::IsPathRooted($record.Path) -or $record.Path -match '(^|[\\/])\.\.([\\/]|$)') {
        throw "Invalid evidence path: $($record.Path)"
    }
    if ((Get-FileHash -LiteralPath (Join-Path $evidence $record.Path)).Hash -ne $record.Hash) {
        throw "Evidence hash mismatch: $($record.Path)"
    }
}

$summary = Read-Text (Join-Path $evidence 'sim/multikem_summary.txt')
foreach ($required in @('STATUS=PASS','FO_REJECT_CASES=10','ENTROPY_REPLAY=1',
                         'L8_EARLY_GROUP=1','SDP_VECTORS=1','RS_QUOTIENT_FACTORED=1')) {
    if ($summary -notmatch "(?m)^$required\s*$") { throw "Missing simulation evidence: $required" }
}
$cases = @(Get-ChildItem (Join-Path $evidence 'sim') -File -Filter 'multikem_case_*.log')
if ($cases.Count -ne 10) { throw 'Expected ten complete ModelSim case logs' }
$maximum = [ordered]@{keygen=0;encaps=0;decaps=0}
foreach ($case in $cases) {
    $log = Read-Text $case.FullName
    if ($log -notmatch 'SIM RESULT: FO REJECT PASSED' -or $log -notmatch '(?m)^# Errors: 0,') {
        throw "Incomplete reject or simulator errors: $($case.Name)"
    }
    foreach ($stage in @($maximum.Keys)) {
        $cycles = Read-Number $log "SIM RESULT: ALL TESTS PASSED\s+\($stage cycles=(\d+)\)"
        $maximum[$stage] = [math]::Max([int]$maximum[$stage], [int]$cycles)
    }
}

$baselineVectors = @(Import-Csv -LiteralPath (Join-Path $base 'sha256.csv') |
    Where-Object Path -Like 'vectors\*.mem')
$candidateVectors = @($records | Where-Object Path -Like 'vectors\*.mem')
if (!$baselineVectors.Count -or (Compare-Object $baselineVectors $candidateVectors -Property Path,Hash)) {
    throw 'Candidate and reference C vector bytes differ'
}

$gate = ConvertFrom-StringData (Read-Text (Join-Path $route 'route_gate.txt'))
$period = [decimal]::Parse($gate.PERIOD_NS, $invariant)
$setup = [decimal]::Parse($gate.WNS_NS, $invariant)
$hold = [decimal]::Parse($gate.WHS_NS, $invariant)
$timing = Read-Text (Join-Path $route 'timing_route.rpt')
$numbers = [regex]::Match($timing, 'WNS\(ns\)[^\r\n]*\r?\n[^\r\n]*\r?\n\s*(-?[\d.]+)\s+(-?[\d.]+)\s+\d+\s+\d+\s+(-?[\d.]+)\s+(-?[\d.]+)')
if (!$numbers.Success) { throw 'Missing routed WNS/TNS/WHS/THS summary' }
$tns = [decimal]::Parse($numbers.Groups[2].Value, $invariant)
$ths = [decimal]::Parse($numbers.Groups[4].Value, $invariant)
$status = Read-Text (Join-Path $route 'route_status.rpt')
$routeErrors = Read-Number $status 'nets with routing errors\.+\s*:\s*(\d+)'
$util = Read-Text (Join-Path $route 'utilization_route.rpt')
$hierarchy = Read-Text (Join-Path $route 'hierarchy_route.rpt')
$lut = Read-Number $util '(?m)^\|\s*Slice LUTs\*?\s*\|\s*(\d+)'
$ff = Read-Number $util '(?m)^\|\s*Slice Registers\s*\|\s*(\d+)'
$bram = Read-Number $util '(?m)^\|\s*Block RAM Tile\s*\|\s*(\d+(?:\.\d+)?)'
$banks = @([regex]::Matches($hierarchy, '(?m)^\|\s+g_bank\[(\d+)\]\.u_ram\s*\|\s*hqc_bram_sdpram(?:_\d+)?\s*\|\s*\d+\s*\|\s*\d+\s*\|\s*0\s*\|\s*0\s*\|\s*\d+\s*\|\s*2\s*\|\s*0\s*\|') |
    ForEach-Object { [int]$_.Groups[1].Value } | Sort-Object)
$topologyPass = ($banks -join ',') -eq '0,1,2,3,4,5,6,7' -and
    $hierarchy -match '(?m)^\|\s+u_mul\s*\|\s*hqc_sparse_mul_b128_l8\s*\|'
$routePass = $gate.TIMING_GATE -eq 'PASS' -and $gate.INTERNAL_TIMING_COVERAGE -eq 'PASS' -and
    $period -eq 8 -and $setup -ge 0 -and $hold -ge 0 -and $tns -eq 0 -and $ths -eq 0 -and $routeErrors -eq 0 -and
    $gate.DSP_COUNT -eq '0' -and $gate.LATCH_COUNT -eq '0' -and $gate.DRC_ERROR_CRITICAL_WARNING -eq '0'

$area = Get-Area $lut $ff $bram
$referenceArea = Get-Area 25750 15472 30
$referenceCycles = @{keygen=3086;encaps=5353;decaps=8226}
$passed = $routePass -and $topologyPass -and $bram -le 30 -and $maximum.encaps -le 5000
"ROUTE_PASS=${routePass} PERIOD_NS=$period WNS_NS=$setup TNS_NS=$tns WHS_NS=$hold THS_NS=$ths ROUTE_ERRORS=$routeErrors"
"LUT=$lut FF=$ff BRAM_TILE=$bram AREA_PROXY=$area REFERENCE_AREA_PROXY=$referenceArea"
"VECTOR_TOPOLOGY_PASS=$topologyPass BRAM36_VECTOR_BANKS=$($banks.Count)"
foreach ($stage in $maximum.Keys) {
    $at = $area * $maximum[$stage] * $period / 1000
    $reference = $referenceArea * $referenceCycles[$stage] * 8 / 1000
    $passAt = $at -le $reference
    $passed = $passed -and $passAt
    "$stage cycles=$($maximum[$stage]) at=$at reference_at=$reference at_pass=$passAt"
}
if (!$passed) { throw 'Enc5000 timing, BRAM, cycle or three-stage AT gate failed' }
'ENC5000_GATE=PASS'
