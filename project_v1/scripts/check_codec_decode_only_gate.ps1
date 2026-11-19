param([Parameter(Mandatory)][string]$ReportDirectory)
$ErrorActionPreference='Stop'
$root=(Resolve-Path -LiteralPath $ReportDirectory).Path
function Read-Report($Name) { Get-Content -LiteralPath (Join-Path $root $Name) -Raw }
function Number($Text,$Pattern) {
    $m=[regex]::Match($Text,$Pattern)
    if(!$m.Success) { throw "Report field missing: $Pattern" }
    [decimal]::Parse($m.Groups[1].Value,[cultureinfo]::InvariantCulture)
}
foreach($index in 'inputs_sha256.csv','reports_sha256.csv') {
    $records=@(Import-Csv -LiteralPath (Join-Path $root $index))
    if(!$records.Count) { throw "Empty manifest: $index" }
    foreach($record in $records) {
        if((Get-FileHash -LiteralPath $record.Path).Hash -ne $record.Hash) { throw "Hash mismatch: $($record.Path)" }
    }
}
$sim=Read-Report modelsim.log
$util=Read-Report utilization_route.rpt
$timing=Read-Report timing_route.rpt
$status=Read-Report route_status.rpt
$coverage=Read-Report check_timing.rpt
$drc=Read-Report drc_route.rpt
$hierarchy=Read-Report hierarchy_route.rpt
$metrics=ConvertFrom-StringData (Read-Report route_metrics.txt)
$cycles=Number $sim 'bench_to_done=(\d+)'
$lut=Number $util '(?m)^\|\s*Slice LUTs\*?\s*\|\s*(\d+)'
$bram=Number $util '(?m)^\|\s*Block RAM Tile\s*\|\s*([\d.]+)'
$row=[regex]::Match($timing,'WNS\(ns\)[^\r\n]*\r?\n[^\r\n]*\r?\n\s*(-?[\d.]+)\s+(-?[\d.]+)\s+\d+\s+\d+\s+(-?[\d.]+)\s+(-?[\d.]+)')
if(!$row.Success) { throw 'Missing STA summary' }
$covered=$true
foreach($key in 'no_clock','unconstrained_internal_endpoints','multiple_clock','generated_clocks','loops','latch_loops'){
    $covered=$covered -and ($coverage -match "checking $key \(0\)")
}
$functional=$sim -match 'DECODE ONLY: 100 bounded decode cases PASSED' -and
    $sim -match 'bounded_rejects=5 C_invalid_payload_differences=5' -and $sim -match '(?m)^# Errors: 0,'
$physical=$metrics.PERIOD_NS -eq '8.000' -and $metrics.PART -eq 'xc7a200tfbg484-3' -and
    $metrics.DSP -eq '0' -and $metrics.LATCH -eq '0' -and $covered -and
    [decimal]$metrics.WNS -ge 0 -and [decimal]$metrics.WHS -ge 0 -and
    [decimal]$row.Groups[2].Value -eq 0 -and [decimal]$row.Groups[4].Value -eq 0 -and
    (Number $status 'nets with routing errors\.+\s*:\s*(\d+)') -eq 0 -and
    $hierarchy -notmatch 'u_encoder|hqc_codec_encode_only' -and
    $drc -match 'Violations found: 0'
"Decode-only: cycles=$cycles LUT=$lut BRAM=$bram WNS=$($metrics.WNS) WHS=$($metrics.WHS)"
"FUNCTIONAL=$functional PHYSICAL=$physical COVERAGE=$covered"
if(!$functional -or !$physical -or $cycles -gt 1300 -or $lut -gt 2500 -or $bram -gt 2.5) {
    throw 'Decode-only goal gate not met'
}
'DECODE_ONLY_GATE=PASS'
